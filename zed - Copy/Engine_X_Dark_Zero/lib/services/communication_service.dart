import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:msgpack_codec/msgpack_codec.dart';

class CommunicationService {
  static final CommunicationService _instance = CommunicationService._internal();
  factory CommunicationService() => _instance;
  CommunicationService._internal();

  Socket? _socket;
  final Map<String, Completer<Map<String, dynamic>>> _pendingRequests = {};
  final StreamController<Map<String, dynamic>> _messageStreamController = 
      StreamController<Map<String, dynamic>>.broadcast();
  
  bool _isConnected = false;
  Timer? _heartbeatTimer;
  int _messageId = 0;

  // Max pending requests limit
  int maxPendingRequests = 10;

  // Getters
  bool get isConnected => _isConnected;
  Stream<Map<String, dynamic>> get messageStream => _messageStreamController.stream;
  int get pendingRequestsCount => _pendingRequests.length;

  Future<void> connect() async {
    if (_isConnected) return;

    try {
      _socket = await Socket.connect('127.0.0.1', 8765);
      _isConnected = true;
      
      // Start listening for messages
      _listenForMessages();
      
      // Start heartbeat
      _startHeartbeat();
      
      print('Connected to Engine X Bridge');
    } catch (e) {
      print('Connection failed: $e');
      throw Exception('Failed to connect to Engine X Bridge: $e');
    }
  }

  void _listenForMessages() {
    _socket?.listen(
      (Uint8List data) {
        try {
          // Unpack MessagePack data
          final unpacked = msgPack.decode(data);
          _handleIncomingMessage(unpacked as Map<String, dynamic>);
        } catch (e) {
          print('Message unpacking error: $e');
        }
      },
      onError: (error) {
        print('Socket error: $error');
        _disconnect();
      },
      onDone: () {
        print('Socket connection closed');
        _disconnect();
      },
    );
  }

  void _handleIncomingMessage(Map<String, dynamic> message) {
    final messageId = message['id'] as String?;
    
    if (messageId != null && _pendingRequests.containsKey(messageId)) {
      // This is a response to a pending request
      final completer = _pendingRequests[messageId]!;
      _pendingRequests.remove(messageId);
      completer.complete(message);
    } else {
      // This is a broadcast message
      _messageStreamController.add(message);
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required String command,
    required Map<String, dynamic> data,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (!_isConnected) {
      throw Exception('Not connected to Engine X Bridge');
    }

    // Check if max pending requests limit is reached
    if (_pendingRequests.length >= maxPendingRequests) {
      throw Exception('Max pending requests limit reached ($maxPendingRequests). Please wait for pending requests to complete.');
    }

    final messageId = _generateMessageId();
    final message = {
      'id': messageId,
      'command': command,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    // Create completer for response
    final completer = Completer<Map<String, dynamic>>();
    _pendingRequests[messageId] = completer;

    try {
      // Pack and send message
      final packedData = msgPack.encode(message);
      _socket?.add(packedData);
      _socket?.flush();

      // Wait for response with timeout
      return await completer.future.timeout(timeout);
    } catch (e) {
      _pendingRequests.remove(messageId);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> sendUIInteraction({
    required String interactionType,
    required Map<String, dynamic> interactionData,
  }) async {
    return sendMessage(
      command: 'ui_interaction',
      data: {
        'type': interactionType,
        'interaction_data': interactionData,
      },
    );
  }

  Future<Map<String, dynamic>> requestDataAnalysis({
    required String analysisType,
    required Map<String, dynamic> data,
  }) async {
    return sendMessage(
      command: 'data_analysis',
      data: {
        'analysis_type': analysisType,
        'data': data,
      },
    );
  }

  Future<Map<String, dynamic>> sendSystemCommand({
    required String command,
    Map<String, dynamic>? parameters,
  }) async {
    return sendMessage(
      command: 'system_command',
      data: {
        'command': command,
        'parameters': parameters ?? {},
      },
    );
  }

  Future<Map<String, dynamic>> performHealthCheck() async {
    return sendMessage(
      command: 'system_command',
      data: {'command': 'health_check'},
    );
  }

  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(Duration(seconds: 30), (timer) async {
      try {
        await performHealthCheck();
      } catch (e) {
        print('Heartbeat failed: $e');
        _disconnect();
      }
    });
  }

  String _generateMessageId() {
    return 'flutter_${++_messageId}_${DateTime.now().millisecondsSinceEpoch}';
  }

  Map<String, dynamic> _convertToDartMap(dynamic unpacked) {
    if (unpacked is Map) {
      final result = <String, dynamic>{};
      unpacked.forEach((key, value) {
        result[key.toString()] = _convertValue(value);
      });
      return result;
    }
    return {'data': unpacked};
  }

  dynamic _convertValue(dynamic value) {
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((key, val) {
        result[key.toString()] = _convertValue(val);
      });
      return result;
    } else if (value is List) {
      return value.map(_convertValue).toList();
    }
    return value;
  }

  void _disconnect() {
    _isConnected = false;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    
    // Complete all pending requests with error
    _pendingRequests.forEach((id, completer) {
      if (!completer.isCompleted) {
        completer.completeError(Exception('Connection lost'));
      }
    });
    _pendingRequests.clear();
    
    _socket?.close();
    _socket = null;
  }

  Future<void> disconnect() async {
    _disconnect();
    await _messageStreamController.close();
  }

  // Set maximum pending requests limit
  void setMaxPendingRequests(int maxRequests) {
    if (maxRequests < 1) {
      throw ArgumentError('Max pending requests must be at least 1');
    }
    maxPendingRequests = maxRequests;
  }

  void dispose() {
    disconnect();
  }
}
