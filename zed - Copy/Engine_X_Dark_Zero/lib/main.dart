import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/communication_service.dart';
import 'game_engine/game_screen.dart';
import 'providers/game_state_provider.dart';

void main() {
  runApp(EngineXDarkZero());
}

class EngineXDarkZero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CommunicationService>(
          create: (_) => CommunicationService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider(
          create: (_) => GameStateProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Engine X (Dark Zero) - 2D Game Engine',
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Color(0xFF0A0A0A),
          appBarTheme: AppBarTheme(
            backgroundColor: Color(0xFF1A1A1A),
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            color: Color(0xFF1A1A1A),
            elevation: 4,
          ),
        ),
        home: GameScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
