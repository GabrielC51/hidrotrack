import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'app_state.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  final notifications = NotificationService();
  try {
    await notifications.init();
  } catch (e) {
    debugPrint('Falha ao iniciar as notificações: $e');
  }
  final state = await AppState.load(notifications);
  final push = PushService();

  runApp(HydroTrackApp(state: state, push: push));

  // Depois que a tela abre: permissão, lembretes e push.
  try {
    await notifications.requestPermission();
  } catch (e) {
    debugPrint('Falha ao pedir permissão: $e');
  }
  await state.rescheduleAll();
  await push.init();
}
