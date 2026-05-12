import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/engine_state_provider.dart';
import '../widgets/status_card.dart';
import '../widgets/control_panel.dart';
import '../widgets/metrics_display.dart';
import '../widgets/processing_history.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize connection when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Connection is handled in EngineStateProvider
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.blue.withOpacity(0.2),
              ),
              child: Icon(
                Icons.engineering,
                color: Colors.blue,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Engine X (Dark Zero)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<EngineStateProvider>(
            builder: (context, provider, child) {
              return Container(
                margin: EdgeInsets.only(right: 16),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: provider.isConnected 
                      ? Colors.green.withOpacity(0.2)
                      : Colors.red.withOpacity(0.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: provider.isConnected ? Colors.green : Colors.red,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      provider.isConnected ? 'Connected' : 'Disconnected',
                      style: TextStyle(
                        color: provider.isConnected ? Colors.green : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<EngineStateProvider>(
        builder: (context, provider, child) {
          if (provider.errorMessage.isNotEmpty) {
            return _buildErrorView(provider);
          }
          
          return RefreshIndicator(
            onRefresh: () async {
              await provider.performHealthCheck();
            },
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: StatusCard(
                          title: 'Connection Status',
                          value: provider.isConnected ? 'Online' : 'Offline',
                          icon: provider.isConnected 
                              ? Icons.cloud_done 
                              : Icons.cloud_off,
                          color: provider.isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: StatusCard(
                          title: 'Processing',
                          value: provider.isProcessing ? 'Active' : 'Idle',
                          icon: provider.isProcessing 
                              ? Icons.sync 
                              : Icons.pause_circle_outline,
                          color: provider.isProcessing ? Colors.blue : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Engine Metrics
                  MetricsDisplay(metrics: provider.engineMetrics),
                  
                  SizedBox(height: 20),
                  
                  // Control Panel
                  ControlPanel(
                    isProcessing: provider.isProcessing,
                    isConnected: provider.isConnected,
                    onUIInteraction: (type, data) {
                      provider.sendUIInteraction(
                        interactionType: type,
                        interactionData: data,
                      );
                    },
                    onDataAnalysis: (type, data) {
                      provider.requestDataAnalysis(
                        analysisType: type,
                        data: data,
                      );
                    },
                    onSystemCommand: (command, params) {
                      provider.sendSystemCommand(
                        command: command,
                        parameters: params,
                      );
                    },
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Processing History
                  ProcessingHistory(
                    history: provider.processingHistory,
                    onClear: () => provider.clearHistory(),
                  ),
                  
                  SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorView(EngineStateProvider provider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Connection Error',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 8),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[400],
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                provider.clearError();
                // Attempt reconnection
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MainScreen()),
                );
              },
              icon: Icon(Icons.refresh),
              label: Text('Retry Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
