import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../services/communication_service.dart';
import '../providers/game_state_provider.dart';

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameStateProvider _gameStateProvider;
  late AnimationController _gameLoopController;
  final GlobalKey _gameCanvasKey = GlobalKey();
  
  @override
  void initState() {
    super.initState();
    _gameStateProvider = GameStateProvider();
    
    // Initialize game loop at 60 FPS
    _gameLoopController = AnimationController(
      duration: const Duration(milliseconds: 16), // ~60 FPS
      vsync: this,
    )..repeat();
    
    _gameLoopController.addListener(_updateGame);
    
    // Set up keyboard input
    RawKeyboard.instance.addListener(_handleKeyboardInput);
  }
  
  @override
  void dispose() {
    _gameLoopController.dispose();
    RawKeyboard.instance.removeListener(_handleKeyboardInput);
    _gameStateProvider.dispose();
    super.dispose();
  }
  
  void _updateGame() {
    if (_gameStateProvider.isGameRunning) {
      setState(() {
        _gameStateProvider.updateGame();
      });
    }
  }
  
  void _handleKeyboardInput(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      _gameStateProvider.handleInput(event.logicalKey);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      appBar: AppBar(
        title: Text('Engine X - 2D Game Engine'),
        backgroundColor: Color(0xFF1A1A1A),
        actions: [
          IconButton(
            icon: Icon(_gameStateProvider.isGameRunning ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                _gameStateProvider.toggleGamePlay();
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _gameStateProvider.resetGame();
              });
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Game Canvas
          Expanded(
            flex: 2,
            child: Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF1A1A1A),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomPaint(
                painter: GamePainter(_gameStateProvider),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ),
          
          // Game Controls Panel
          Expanded(
            flex: 1,
            child: Container(
              margin: EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildGameInfo(),
                  SizedBox(height: 16),
                  _buildControls(),
                  SizedBox(height: 16),
                  _buildGameObjects(),
                  SizedBox(height: 16),
                  _buildPerformanceMonitor(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildGameInfo() {
    return Card(
      color: Color(0xFF2A2A2A),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Game Info',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            _buildInfoRow('FPS', '${_gameStateProvider.fps.toStringAsFixed(1)}'),
            _buildInfoRow('Objects', '${_gameStateProvider.gameObjects.length}'),
            _buildInfoRow('Status', _gameStateProvider.isGameRunning ? 'Running' : 'Paused'),
            _buildInfoRow('Engine', 'Python/Kotlin/Dart'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(color: Colors.blue[300], fontSize: 12),
          ),
        ],
      ),
    );
  }
  
  Widget _buildControls() {
    return Card(
      color: Color(0xFF2A2A2A),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Controls',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Arrow Keys: Move player\nSpace: Jump\nR: Reset\nP: Pause',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _gameStateProvider.spawnGameObject('enemy');
                    },
                    child: Text('Spawn Enemy'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _gameStateProvider.spawnGameObject('coin');
                    },
                    child: Text('Spawn Coin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGameObjects() {
    return Card(
      color: Color(0xFF2A2A2A),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Game Objects',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Container(
              height: 150,
              child: ListView.builder(
                itemCount: _gameStateProvider.gameObjects.length,
                itemBuilder: (context, index) {
                  final obj = _gameStateProvider.gameObjects[index];
                  return Container(
                    margin: EdgeInsets.symmetric(vertical: 2),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF3A3A3A),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _getObjectColor(obj['type']),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${obj['type']} - (${obj['x'].toStringAsFixed(1)}, ${obj['y'].toStringAsFixed(1)})',
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPerformanceMonitor() {
    return Card(
      color: Color(0xFF2A2A2A),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            _buildInfoRow('Latency', '${_gameStateProvider.latency.toStringAsFixed(2)}ms'),
            _buildInfoRow('Python FPS', '${_gameStateProvider.pythonFps.toStringAsFixed(1)}'),
            _buildInfoRow('Memory', '${_gameStateProvider.memoryUsage.toStringAsFixed(1)}MB'),
          ],
        ),
      ),
    );
  }
  
  Color _getObjectColor(String type) {
    switch (type) {
      case 'player':
        return Colors.blue;
      case 'enemy':
        return Colors.red;
      case 'coin':
        return Colors.yellow;
      case 'wall':
        return Colors.grey;
      default:
        return Colors.white;
    }
  }
}

class GamePainter extends CustomPainter {
  final GameStateProvider gameState;
  
  GamePainter(this.gameState);
  
  @override
  void paint(Canvas canvas, Size size) {
    // Clear canvas
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Color(0xFF0F0F0F),
    );
    
    // Draw grid
    _drawGrid(canvas, size);
    
    // Draw game objects
    for (final obj in gameState.gameObjects) {
      _drawGameObject(canvas, obj, size);
    }
    
    // Draw player
    _drawPlayer(canvas, gameState.player, size);
  }
  
  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.1)
      ..strokeWidth = 1;
    
    final gridSize = 50.0;
    
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }
  
  void _drawGameObject(Canvas canvas, Map<String, dynamic> obj, Size canvasSize) {
    final objectSize = obj['size'] as double? ?? 20.0;
    final x = (obj['x'] as double) * canvasSize.width / 800; // Scale to canvas
    final y = (obj['y'] as double) * canvasSize.height / 600;
    
    final paint = Paint()
      ..color = _getObjectColor(obj['type'])
      ..style = PaintingStyle.fill;
    
    if (obj['type'] == 'coin') {
      // Draw circle for coins
      canvas.drawCircle(Offset(x, y), objectSize, paint);
    } else {
      // Draw rectangle for other objects
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: objectSize * 2, height: objectSize * 2),
        paint,
      );
    }
  }
  
  void _drawPlayer(Canvas canvas, Map<String, dynamic> player, Size canvasSize) {
    final playerSize = player['size'] as double? ?? 30.0;
    final x = (player['x'] as double) * canvasSize.width / 800;
    final y = (player['y'] as double) * canvasSize.height / 600;
    
    // Draw player as a triangle
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    final path = Path()
      ..moveTo(x, y - playerSize)
      ..lineTo(x - playerSize, y + playerSize)
      ..lineTo(x + playerSize, y + playerSize)
      ..close();
    
    canvas.drawPath(path, paint);
  }
  
  Color _getObjectColor(String type) {
    switch (type) {
      case 'enemy':
        return Colors.red;
      case 'coin':
        return Colors.yellow;
      case 'wall':
        return Colors.grey;
      default:
        return Colors.white;
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
