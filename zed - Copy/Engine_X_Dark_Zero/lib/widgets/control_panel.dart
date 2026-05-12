import 'package:flutter/material.dart';

class ControlPanel extends StatelessWidget {
  final bool isProcessing;
  final bool isConnected;
  final Function(String, Map<String, dynamic>) onUIInteraction;
  final Function(String, Map<String, dynamic>) onDataAnalysis;
  final Function(String, Map<String, dynamic>?) onSystemCommand;

  const ControlPanel({
    Key? key,
    required this.isProcessing,
    required this.isConnected,
    required this.onUIInteraction,
    required this.onDataAnalysis,
    required this.onSystemCommand,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Control Panel',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),
            
            // UI Interaction Controls
            _buildSection(
              title: 'UI Interactions',
              children: [
                _buildButton(
                  'Gesture Test',
                  Icons.touch_app,
                  Colors.blue,
                  onPressed: isConnected && !isProcessing
                      ? () => onUIInteraction('gesture', {'type': 'swipe', 'direction': 'right'})
                      : null,
                ),
                SizedBox(width: 8),
                _buildButton(
                  'Voice Test',
                  Icons.mic,
                  Colors.green,
                  onPressed: isConnected && !isProcessing
                      ? () => onUIInteraction('voice', {'command': 'test'})
                      : null,
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // Data Analysis Controls
            _buildSection(
              title: 'Data Analysis',
              children: [
                _buildButton(
                  'Pattern Analysis',
                  Icons.analytics,
                  Colors.purple,
                  onPressed: isConnected && !isProcessing
                      ? () => onDataAnalysis('pattern', {'data': 'test_pattern'})
                      : null,
                ),
                SizedBox(width: 8),
                _buildButton(
                  'Performance Test',
                  Icons.speed,
                  Colors.orange,
                  onPressed: isConnected && !isProcessing
                      ? () => onDataAnalysis('performance', {'test': 'latency'})
                      : null,
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // System Commands
            _buildSection(
              title: 'System Commands',
              children: [
                _buildButton(
                  'Health Check',
                  Icons.health_and_safety,
                  Colors.cyan,
                  onPressed: isConnected && !isProcessing
                      ? () => onSystemCommand('health_check', null)
                      : null,
                ),
                SizedBox(width: 8),
                _buildButton(
                  'Restart Engine',
                  Icons.refresh,
                  Colors.red,
                  onPressed: isConnected && !isProcessing
                      ? () => onSystemCommand('restart', {'component': 'engine'})
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[300],
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: children,
        ),
      ],
    );
  }

  Widget _buildButton(
    String label,
    IconData icon,
    Color color, {
    VoidCallback? onPressed,
  }) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: TextStyle(fontSize: 12),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: onPressed != null ? color : Colors.grey[700],
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          elevation: onPressed != null ? 2 : 0,
        ),
      ),
    );
  }
}
