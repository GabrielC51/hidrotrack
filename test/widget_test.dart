import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidraja/app.dart';
import 'package:hidraja/app_state.dart';
import 'package:hidraja/models/goal_estimate.dart';
import 'package:hidraja/models/reminder.dart';
import 'package:hidraja/models/water_record.dart';
import 'package:hidraja/services/notification_service.dart';
import 'package:hidraja/services/push_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class FakeScheduler implements ReminderScheduler {
  final scheduled = <int, Reminder>{};

  @override
  Future<void> schedule(Reminder reminder) async {
    scheduled.remove(reminder.id);
    if (reminder.active) scheduled[reminder.id] = reminder;
  }

  @override
  Future<void> cancel(int reminderId) async => scheduled.remove(reminderId);
}

const reminder = Reminder(
  id: 0,
  hour: 9,
  minute: 30,
  weekdays: {1, 3},
  message: 'Beba água',
);

void main() {
  late FakeScheduler scheduler;

  setUpAll(() async {
    tz_data.initializeTimeZones();
    await initializeDateFormatting('pt_BR');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    scheduler = FakeScheduler();
  });

  test('CRUD de registros é salvo e soma o total do dia', () async {
    final state = await AppState.load(scheduler);
    final today = DateTime(2026, 5, 10, 8);
    await state.addRecord(300, today);
    await state.addRecord(200, today.add(const Duration(hours: 2)));
    await state.addRecord(500, today.subtract(const Duration(days: 1)));

    expect(state.totalOn(today), 500);
    expect(state.daysWithRecords.length, 2);

    final first = state.recordsOn(today).last;
    await state.updateRecord(
      WaterRecord(id: first.id, amountMl: 400, dateTime: first.dateTime),
    );
    await state.deleteRecord(state.recordsOn(today).first.id);

    final reloaded = await AppState.load(scheduler);
    expect(reloaded.totalOn(today), 400);
    expect(reloaded.recordsOn(today).single.id, first.id);
  });

  test('meta é salva', () async {
    final state = await AppState.load(scheduler);
    expect(state.goalMl, AppState.defaultGoalMl);
    await state.setGoal(2750);
    expect((await AppState.load(scheduler)).goalMl, 2750);
  });

  test('estimativa usa peso e exercício', () {
    expect(estimateGoalMl(70, ExerciseLevel.sedentary), 2450);
    expect(estimateGoalMl(70, ExerciseLevel.moderate), 3150);
    expect(estimateGoalMl(61, ExerciseLevel.light), 2500);
  });

  test('CRUD de lembretes é salvo e atualiza o agendamento', () async {
    final state = await AppState.load(scheduler);
    await state.saveReminder(reminder);
    final created = state.reminders.single;
    expect(created.id, isNot(0));
    expect(scheduler.scheduled.keys, [created.id]);

    await state.saveReminder(created.copyWith(active: false));
    expect(scheduler.scheduled, isEmpty);

    final reloaded = await AppState.load(scheduler);
    expect(reloaded.reminders.single.active, isFalse);
    expect(reloaded.reminders.single.weekdays, {1, 3});

    await reloaded.saveReminder(
      reloaded.reminders.single.copyWith(active: true),
    );
    await reloaded.deleteReminder(created.id);
    expect(scheduler.scheduled, isEmpty);
    expect((await AppState.load(scheduler)).reminders, isEmpty);
  });

  test('próxima ocorrência do lembrete', () {
    final location = tz.getLocation('America/Bahia');
    // 25/11/2026 é uma quarta-feira.
    final now = tz.TZDateTime(location, 2026, 11, 25, 10);

    final laterToday = nextOccurrence(now, DateTime.wednesday, 11, 0);
    expect(laterToday, tz.TZDateTime(location, 2026, 11, 25, 11));

    final nextWeek = nextOccurrence(now, DateTime.wednesday, 10, 0);
    expect(nextWeek, tz.TZDateTime(location, 2026, 12, 2, 10));

    final monday = nextOccurrence(now, DateTime.monday, 8, 15);
    expect(monday, tz.TZDateTime(location, 2026, 11, 30, 8, 15));
  });

  testWidgets('registrar, ajustar a meta e criar lembrete pela tela', (
    tester,
  ) async {
    // Tela com tamanho de celular.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = await AppState.load(scheduler);
    await tester.pumpWidget(HydroTrackApp(state: state, push: PushService()));
    expect(find.text('Faltam 2000 ml para a meta'), findsOneWidget);

    await tester.tap(find.text('+300 ml'));
    await tester.pumpAndSettle();
    expect(find.text('Faltam 1700 ml para a meta'), findsOneWidget);

    // Corrige o registro.
    await tester.tap(find.text('300 ml').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '450');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Faltam 1550 ml para a meta'), findsOneWidget);

    // Exclui o registro.
    await tester.tap(find.byTooltip('Excluir registro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum consumo registrado hoje.'), findsOneWidget);

    // Ajusta a meta pela estimativa.
    await tester.tap(find.text('Ajustar meta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '70');
    await tester.tap(find.text('Calcular estimativa'));
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar meta'));
    await tester.tap(find.text('Salvar meta'));
    await tester.pumpAndSettle();
    expect(find.text('Faltam 2450 ml para a meta'), findsOneWidget);

    // Cria um lembrete.
    await tester.tap(find.text('Lembretes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_alarm));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Todos os dias'), findsOneWidget);
    expect(scheduler.scheduled.length, 1);

    // Outras abas abrem sem erro.
    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dicas'));
    await tester.pumpAndSettle();
    expect(find.text('Dicas por notificação'), findsOneWidget);
  });
}
