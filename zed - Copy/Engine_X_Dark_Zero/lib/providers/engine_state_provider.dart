import 'package:flutter/foundation.dart';
import 'services/communication_service.dart';

class EngineStateProvider extends ChangeNotifier {
  final CommunicationService _communicationService;
  
  bool _isConnected = false;
  bool _isProcessing = false;
  Map<String, dynamic> _lastResponse = {};
  Map<String, dynamic> _engineMetrics = {};
  String _errorMessage = '';
  List<Map<String, dynamic>> _processingHistory = [];

  EngineStateProvider() : _communicationService = CommunicationService() {
    _initializeConnection();
  }

  // Getters
  bool get isConnected => _isConnected;
  bool get isProcessing => _isProcessing;
  Map<String, dynamic> get lastResponse => _lastResponse;
  Map<String, dynamic> get engineMetrics => _engineMetrics;
  String get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get processingHistory => _processingHistory;

  Future<void> _initializeConnection() async {
    try {
      await _communicationService.connect();
      _isConnected = true;
      _errorMessage = '';
      notifyListeners();
      
      // Start listening for messages
      _communicationService.messageStream.listen(_handleIncomingMessage);
      
      // Perform initial health check
      await performHealthCheck();
    } catch (e) {
      _errorMessage = 'Connection failed: $e';
      notifyListeners();
    }
  }

  void _handleIncomingMessage(Map<String, dynamic> message) {
    _lastResponse = message;
    
    // Update processing history
    _processingHistory.insert(0, {
      'timestamp': DateTime.now().toIso8601String(),
      'message': message,
    });
    
    // Keep only last 50 entries
    if (_processingHistory.length > 50) {
      _processingHistory.removeRange(50, _processingHistory.length);
    }
    
    notifyListeners();
  }

  Future<void> sendUIInteraction({
    required String interactionType,
    required Map<String, dynamic> interactionData,
  }) async {
    if (!_isConnected) {
      _errorMessage = 'Not connected to engine';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await _communicationService.sendUIInteraction(
        interactionType: interactionType,
        interactionData: interactionData,
      );
      
      _handleIncomingMessage(response);
    } catch (e) {
      _errorMessage = 'UI Interaction failed: $e';
      notifyListeners();
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> requestDataAnalysis({
    required String analysisType,
    required Map<String, dynamic> data,
  }) async {
    if (!_isConnected) {
      _errorMessage = 'Not connected to engine';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await _communicationService.requestDataAnalysis(
        analysisType: analysisType,
        data: data,
      );
      
      _handleIncomingMessage(response);
    } catch (e) {
      _errorMessage = 'Data analysis failed: $e';
      notifyListeners();
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> performHealthCheck() async {
    if (!_isConnected) return;

    try {
      final response = await _communicationService.performHealthCheck();
      
      if (response['status'] == 'success' && response['result'] != null) {
        _engineMetrics = response['result'];
      }
      
      _handleIncomingMessage(response);
    } catch (e) {
      _errorMessage = 'Health check failed: $e';
      notifyListeners();
    }
  }

  Future<void> sendSystemCommand({
    required String command,
    Map<String, dynamic>? parameters,
  }) async {
    if (!_isConnected) {
      _errorMessage = 'Not connected to engine';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await _communicationService.sendSystemCommand(
        command: command,
        parameters: parameters,
      );
      
      _handleIncomingMessage(response);
    } catch (e) {
      _errorMessage = 'System command failed: $e';
      notifyListeners();
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  void clearHistory() {
    _processingHistory.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _communicationService.dispose();
    super.dispose();
  }
}
