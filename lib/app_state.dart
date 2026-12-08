import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/reminder.dart';
import 'models/water_record.dart';

/// Quem agenda as notificações dos lembretes.
abstract class ReminderScheduler {
  /// Cancela o que havia para o lembrete e, se estiver ativo, agenda de novo.
  Future<void> schedule(Reminder reminder);

  Future<void> cancel(int reminderId);
}

/// Estado do app. Tudo é salvo no próprio celular com SharedPreferences.
class AppState extends ChangeNotifier {
  AppState._(this._prefs, this._scheduler);

  static const defaultGoalMl = 2000;
  static const _recordsKey = 'records';
  static const _remindersKey = 'reminders';
  static const _goalKey = 'goalMl';
  static const _nextIdKey = 'nextId';

  final SharedPreferences _prefs;
  final ReminderScheduler _scheduler;

  final List<WaterRecord> _records = [];
  final List<Reminder> _reminders = [];
  int _goalMl = defaultGoalMl;

  static Future<AppState> load(ReminderScheduler scheduler) async {
    final state = AppState._(await SharedPreferences.getInstance(), scheduler);
    state._records.addAll(
      state._readList(_recordsKey).map(WaterRecord.fromJson),
    );
    state._reminders.addAll(
      state._readList(_remindersKey).map(Reminder.fromJson),
    );
    state._goalMl = state._prefs.getInt(_goalKey) ?? defaultGoalMl;
    return state;
  }

  Iterable<Map<String, dynamic>> _readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return const [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<int> _newId() async {
    final id = _prefs.getInt(_nextIdKey) ?? 1;
    await _prefs.setInt(_nextIdKey, id + 1);
    return id;
  }

  // ---------- Meta ----------

  int get goalMl => _goalMl;

  Future<void> setGoal(int ml) async {
    _goalMl = ml;
    await _prefs.setInt(_goalKey, ml);
    notifyListeners();
  }

  // ---------- Registros de consumo ----------

  /// Registros de um dia, do mais recente para o mais antigo.
  List<WaterRecord> recordsOn(DateTime day) =>
      _records.where((r) => _dateOnly(r.dateTime) == _dateOnly(day)).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  int totalOn(DateTime day) =>
      recordsOn(day).fold(0, (sum, r) => sum + r.amountMl);

  /// Dias que têm registros, do mais recente para o mais antigo.
  List<DateTime> get daysWithRecords =>
      _records.map((r) => _dateOnly(r.dateTime)).toSet().toList()
        ..sort((a, b) => b.compareTo(a));

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> addRecord(int amountMl, DateTime dateTime) async {
    _records.add(
      WaterRecord(id: await _newId(), amountMl: amountMl, dateTime: dateTime),
    );
    await _saveRecords();
  }

  Future<void> updateRecord(WaterRecord record) async {
    final index = _records.indexWhere((r) => r.id == record.id);
    if (index < 0) return;
    _records[index] = record;
    await _saveRecords();
  }

  Future<void> deleteRecord(int id) async {
    _records.removeWhere((r) => r.id == id);
    await _saveRecords();
  }

  Future<void> _saveRecords() async {
    await _prefs.setString(
      _recordsKey,
      jsonEncode([for (final r in _records) r.toJson()]),
    );
    notifyListeners();
  }

  // ---------- Lembretes ----------

  /// Lembretes ordenados por horário.
  List<Reminder> get reminders =>
      _reminders.toList()
        ..sort((a, b) => (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute));

  /// Cria (id == 0) ou atualiza um lembrete.
  /// Retorna false se ele foi salvo, mas a notificação não pôde ser agendada.
  Future<bool> saveReminder(Reminder reminder) async {
    var saved = reminder;
    if (reminder.id == 0) {
      saved = reminder.copyWith(id: await _newId());
      _reminders.add(saved);
    } else {
      final index = _reminders.indexWhere((r) => r.id == reminder.id);
      if (index < 0) return false;
      _reminders[index] = saved;
    }
    await _saveReminders();
    return _trySchedule(() => _scheduler.schedule(saved));
  }

  Future<bool> deleteReminder(int id) async {
    _reminders.removeWhere((r) => r.id == id);
    await _saveReminders();
    return _trySchedule(() => _scheduler.cancel(id));
  }

  /// Reagenda tudo ao abrir o app (ex.: após mudança de fuso ou permissão).
  Future<void> rescheduleAll() async {
    for (final reminder in _reminders.toList()) {
      await _trySchedule(() => _scheduler.schedule(reminder));
    }
  }

  Future<bool> _trySchedule(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (e) {
      debugPrint('Falha ao agendar notificação: $e');
      return false;
    }
  }

  Future<void> _saveReminders() async {
    await _prefs.setString(
      _remindersKey,
      jsonEncode([for (final r in _reminders) r.toJson()]),
    );
    notifyListeners();
  }
}
