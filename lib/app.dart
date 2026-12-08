import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/home_screen.dart';
import 'services/push_service.dart';

class HydroTrackApp extends StatelessWidget {
  const HydroTrackApp({super.key, required this.state, required this.push});

  final AppState state;
  final PushService push;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HydroTrack',
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeScreen(state: state, push: push),
    );
  }
}
