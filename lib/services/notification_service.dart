import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../app_state.dart';
import '../models/reminder.dart';

/// Próxima data/hora (a partir de [now]) que cai no dia da semana e horário.
tz.TZDateTime nextOccurrence(
  tz.TZDateTime now,
  int weekday,
  int hour,
  int minute,
) {
  // Soma dias pelo construtor para o horário não mudar com horário de verão.
  for (var offset = 0; ; offset++) {
    final date = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + offset,
      hour,
      minute,
    );
    if (date.weekday == weekday && date.isAfter(now)) return date;
  }
}

/// Id da notificação de um lembrete em um dia da semana.
int notificationId(int reminderId, int weekday) => reminderId * 10 + weekday;

/// Notificações locais dos lembretes.
class NotificationService implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'lembretes',
      'Lembretes de água',
      channelDescription: 'Lembretes definidos por você',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Canal usado pelas dicas do Firebase (ver AndroidManifest.xml).
  static const _tipsChannel = AndroidNotificationChannel(
    'dicas',
    'Dicas de hidratação',
    description: 'Dicas de hidratação e saúde',
    importance: Importance.high,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('Fuso do aparelho não reconhecido: $e');
      tz.setLocalLocation(tz.getLocation('America/Bahia'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_gota'),
      ),
    );
    await _android?.createNotificationChannel(_tipsChannel);
  }

  /// Pede a permissão de notificações (Android 13 ou superior).
  Future<void> requestPermission() async {
    await _android?.requestNotificationsPermission();
  }

  Future<bool> areEnabled() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<void> schedule(Reminder reminder) async {
    await cancel(reminder.id);
    if (!reminder.active) return;

    final exact = await _android?.canScheduleExactNotifications() ?? false;
    final now = tz.TZDateTime.now(tz.local);
    for (final weekday in reminder.weekdays) {
      await _plugin.zonedSchedule(
        id: notificationId(reminder.id, weekday),
        title: 'HydroTrack 💧',
        body: reminder.message,
        scheduledDate: nextOccurrence(
          now,
          weekday,
          reminder.hour,
          reminder.minute,
        ),
        notificationDetails: _reminderDetails,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        // Repete toda semana no mesmo dia e horário.
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> cancel(int reminderId) async {
    for (var weekday = 1; weekday <= 7; weekday++) {
      await _plugin.cancel(id: notificationId(reminderId, weekday));
    }
  }
}
