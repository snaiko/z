import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../services/communication_service.dart';

class GameStateProvider extends ChangeNotifier {
  final CommunicationService _communicationService;
  
  // Game state
  bool isGameRunning = false;
  double fps = 60.0;
  double latency = 0.0;
  double pythonFps = 60.0;
  double memoryUsage = 0.0;
  
  // Game objects
  Map<String, dynamic> player = {
    'x': 400.0,
    'y': 300.0,
    'vx': 0.0,
    'vy': 0.0,
    'size': 30.0,
    'color': 'blue',
  };
  
  List<Map<String, dynamic>> gameObjects = [];
  List<Map<String, dynamic>> particles = [];
  
  // Input state
  Set<LogicalKeyboardKey> pressedKeys = {};
  
  // Performance tracking
  int frameCount = 0;
  Stopwatch fpsTimer = Stopwatch()..start();
  Stopwatch latencyTimer = Stopwatch();
  
  GameStateProvider() : _communicationService = CommunicationService() {
    _initializeGame();
  }
  
  Future<void> _initializeGame() async {
    try {
      await _communicationService.connect();
      
      // Initialize game objects
      _initializeGameObjects();
      
      // Start game loop
      startGameLoop();
      
    } catch (e) {
      print('Game initialization failed: $e');
    }
  }
  
  void _initializeGameObjects() {
    // Add some initial game objects
    gameObjects = [
      {
        'id': 'enemy_1',
        'type': 'enemy',
        'x': 200.0,
        'y': 200.0,
        'vx': 2.0,
        'vy': 1.0,
        'size': 25.0,
      },
      {
        'id': 'coin_1',
        'type': 'coin',
        'x': 600.0,
        'y': 400.0,
        'vx': 0.0,
        'vy': 0.0,
        'size': 15.0,
      },
      {
        'id': 'wall_1',
        'type': 'wall',
        'x': 100.0,
        'y': 500.0,
        'vx': 0.0,
        'vy': 0.0,
        'size': 40.0,
      },
    ];
  }
  
  void startGameLoop() {
    isGameRunning = true;
    notifyListeners();
  }
  
  void updateGame() {
    if (!isGameRunning) return;
    
    // Update FPS
    frameCount++;
    if (fpsTimer.elapsedMilliseconds >= 1000) {
      fps = frameCount * 1000.0 / fpsTimer.elapsedMilliseconds;
      frameCount = 0;
      fpsTimer.reset();
    }
    
    // Process input
    _processInput();
    
    // Update physics
    _updatePhysics();
    
    // Update game objects
    _updateGameObjects();
    
    // Check collisions
    _checkCollisions();
    
    // Update particles
    _updateParticles();
    
    // Send state to Python engine periodically
    if (frameCount % 30 == 0) { // Every 0.5 seconds at 60 FPS
      _sendStateToPython();
    }
  }
  
  void _processInput() {
    // Player movement
    if (pressedKeys.contains(LogicalKeyboardKey.arrowLeft)) {
      player['vx'] = -5.0;
    } else if (pressedKeys.contains(LogicalKeyboardKey.arrowRight)) {
      player['vx'] = 5.0;
    } else {
      player['vx'] *= 0.9; // Friction
    }
    
    if (pressedKeys.contains(LogicalKeyboardKey.arrowUp)) {
      player['vy'] = -5.0;
    } else if (pressedKeys.contains(LogicalKeyboardKey.arrowDown)) {
      player['vy'] = 5.0;
    } else {
      player['vy'] *= 0.9; // Friction
    }
    
    // Jump
    if (pressedKeys.contains(LogicalKeyboardKey.space)) {
      if (player['y'] >= 550.0) { // Ground level
        player['vy'] = -15.0;
        _createJumpParticles();
      }
    }
  }
  
  void _updatePhysics() {
    // Update player position
    player['x'] = (player['x'] + player['vx']) % 800.0;
    player['y'] = (player['y'] + player['vy']) % 600.0;
    
    // Apply gravity
    if (player['y'] < 550.0) {
      player['vy'] += 0.5; // Gravity
    } else {
      player['y'] = 550.0;
      if (player['vy'] > 0) player['vy'] = 0;
    }
    
    // Limit player speed
    player['vx'] = player['vx'].clamp(-10.0, 10.0);
    player['vy'] = player['vy'].clamp(-20.0, 20.0);
  }
  
  void _updateGameObjects() {
    for (final obj in gameObjects) {
      // Update enemy movement (simple AI)
      if (obj['type'] == 'enemy') {
        // Move towards player
        final dx = player['x'] - obj['x'];
        final dy = player['y'] - obj['y'];
        final distance = math.sqrt(dx * dx + dy * dy);
        
        if (distance > 0) {
          obj['vx'] = (dx / distance) * 2.0;
          obj['vy'] = (dy / distance) * 2.0;
        }
        
        obj['x'] = (obj['x'] + obj['vx']) % 800.0;
        obj['y'] = (obj['y'] + obj['vy']) % 600.0;
      }
      
      // Rotate coins
      if (obj['type'] == 'coin') {
        obj['rotation'] = (obj['rotation'] ?? 0.0) + 0.1;
      }
    }
  }
  
  void _checkCollisions() {
    // Check player collisions with objects
    for (int i = gameObjects.length - 1; i >= 0; i--) {
      final obj = gameObjects[i];
      final distance = math.sqrt(math.pow((player['x'] - obj['x']), 2) + math.pow((player['y'] - obj['y']), 2));
      
      if (distance < (player['size'] + obj['size'])) {
        if (obj['type'] == 'coin') {
          // Collect coin
          gameObjects.removeAt(i);
          _createCollectParticles(obj['x'], obj['y']);
        } else if (obj['type'] == 'enemy') {
          // Hit enemy
          _createHitParticles(player['x'], player['y']);
          player['x'] = 400.0; // Reset position
          player['y'] = 300.0;
        }
      }
    }
  }
  
  void _updateParticles() {
    for (int i = particles.length - 1; i >= 0; i--) {
      final particle = particles[i];
      particle['x'] += particle['vx'];
      particle['y'] += particle['vy'];
      particle['life']--;
      
      if (particle['life'] <= 0) {
        particles.removeAt(i);
      }
    }
  }
  
  void _createJumpParticles() {
    for (int i = 0; i < 5; i++) {
      particles.add({
        'x': player['x'],
        'y': player['y'] + player['size'],
        'vx': (math.Random().nextDouble() - 0.5) * 4,
        'vy': -math.Random().nextDouble() * 3,
        'life': 20,
        'color': 'blue',
      });
    }
  }
  
  void _createCollectParticles(double x, double y) {
    for (int i = 0; i < 10; i++) {
      particles.add({
        'x': x,
        'y': y,
        'vx': (math.Random().nextDouble() - 0.5) * 6,
        'vy': (math.Random().nextDouble() - 0.5) * 6,
        'life': 30,
        'color': 'yellow',
      });
    }
  }
  
  void _createHitParticles(double x, double y) {
    for (int i = 0; i < 8; i++) {
      particles.add({
        'x': x,
        'y': y,
        'vx': (math.Random().nextDouble() - 0.5) * 8,
        'vy': (math.Random().nextDouble() - 0.5) * 8,
        'life': 25,
        'color': 'red',
      });
    }
  }
  
  Future<void> _sendStateToPython() async {
    latencyTimer.start();
    
    try {
      final gameState = {
        'player': player,
        'objects': gameObjects,
        'particles': particles,
        'fps': fps,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      final response = await _communicationService.sendMessage(
        command: 'game_update',
        data: gameState,
      );
      
      latencyTimer.stop();
      latency = latencyTimer.elapsedMilliseconds.toDouble();
      latencyTimer.reset();
      
      // Update Python metrics
      if (response['result'] != null) {
        pythonFps = response['result']['python_fps'] ?? pythonFps;
        memoryUsage = response['result']['memory_usage'] ?? memoryUsage;
      }
      
    } catch (e) {
      print('Failed to send state to Python: $e');
    }
  }
  
  void handleInput(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.keyP) {
      toggleGamePlay();
    } else if (key == LogicalKeyboardKey.keyR) {
      resetGame();
    } else {
      pressedKeys.add(key);
    }
  }
  
  void onKeyReleased(LogicalKeyboardKey key) {
    pressedKeys.remove(key);
  }
  
  void toggleGamePlay() {
    isGameRunning = !isGameRunning;
    notifyListeners();
  }
  
  void resetGame() {
    player = {
      'x': 400.0,
      'y': 300.0,
      'vx': 0.0,
      'vy': 0.0,
      'size': 30.0,
      'color': 'blue',
    };
    
    _initializeGameObjects();
    particles.clear();
    pressedKeys.clear();
    
    notifyListeners();
  }
  
  void spawnGameObject(String type) {
    final id = '${type}_${gameObjects.length + 1}';
    final x = math.Random().nextDouble() * 800;
    final y = math.Random().nextDouble() * 600;
    
    gameObjects.add({
      'id': id,
      'type': type,
      'x': x,
      'y': y,
      'vx': 0.0,
      'vy': 0.0,
      'size': type == 'enemy' ? 25.0 : 15.0,
    });
    
    notifyListeners();
  }
  
  @override
  void dispose() {
    fpsTimer.stop();
    latencyTimer.stop();
    _communicationService.dispose();
    super.dispose();
  }
}
