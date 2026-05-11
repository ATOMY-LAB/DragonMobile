import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'minimal_session_screen.dart';
import 'session/session_recorder.dart';

class EpaddleApp extends StatelessWidget {
  const EpaddleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionRecorder(),
      child: MaterialApp(
        title: 'ePaddle',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.black,
          colorScheme: const ColorScheme.dark(
            surface: Colors.black,
            surfaceContainerHighest: Color(0xFF1C1C1E),
            primary: Color(0xFFF97316),
            onPrimary: Colors.white,
            error: Color(0xFFFF453A),
          ),
          textTheme: Typography.whiteCupertino.apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
          splashFactory: InkSparkle.splashFactory,
        ),
        home: const MinimalSessionScreen(),
      ),
    );
  }
}
