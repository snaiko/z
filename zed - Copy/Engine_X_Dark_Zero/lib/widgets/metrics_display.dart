import 'package:flutter/material.dart';

class MetricsDisplay extends StatelessWidget {
  final Map<String, dynamic> metrics;

  const MetricsDisplay({
    Key? key,
    required this.metrics,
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
              'Engine Metrics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),
            
            if (metrics.isEmpty)
              Text(
                'No metrics available',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              )
            else
              _buildMetricsGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Column(
      children: [
        _buildMetricRow(
          'Requests Processed',
          '${metrics['requests_processed'] ?? 0}',
          Icons.analytics,
          Colors.blue,
        ),
        _buildMetricRow(
          'Avg Processing Time',
          '${((metrics['avg_processing_time'] ?? 0.0) * 1000).toStringAsFixed(2)}ms',
          Icons.timer,
          Colors.green,
        ),
        _buildMetricRow(
          'Error Count',
          '${metrics['error_count'] ?? 0}',
          Icons.error_outline,
          Colors.red,
        ),
        _buildMetricRow(
          'System Status',
          '${metrics['status'] ?? 'Unknown'}',
          Icons.health_and_safety,
          Colors.cyan,
        ),
      ],
    );
  }

  Widget _buildMetricRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 16,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
