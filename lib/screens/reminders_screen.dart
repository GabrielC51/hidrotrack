import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/reminder.dart';
import '../widgets/confirm_dialog.dart';
import 'reminder_form_screen.dart';

/// Lista de lembretes: consultar, ativar, editar e excluir.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final reminders = state.reminders;
    if (reminders.isEmpty) {
      return const Center(child: Text('Nenhum lembrete cadastrado.'));
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final reminder in reminders)
          ListTile(
            key: ValueKey(reminder.id),
            title: Text(
              reminder.timeLabel,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            subtitle: Text('${reminder.message}\n${reminder.weekdaysLabel}'),
            isThreeLine: true,
            onTap: () => openReminderForm(context, state, reminder: reminder),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: reminder.active,
                  onChanged: (active) async {
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await state.saveReminder(
                      reminder.copyWith(active: active),
                    );
                    if (!ok) showScheduleError(messenger);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Excluir lembrete',
                  onPressed: () => _delete(context, reminder),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, Reminder reminder) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDelete(
      context,
      'Excluir o lembrete das ${reminder.timeLabel}?',
    );
    if (!confirmed) return;
    if (!await state.deleteReminder(reminder.id)) showScheduleError(messenger);
  }
}

void showScheduleError(ScaffoldMessengerState messenger) {
  messenger.showSnackBar(
    const SnackBar(
      content: Text(
        'Alteração salva, mas não foi possível atualizar a notificação.',
      ),
    ),
  );
}

Future<void> openReminderForm(
  BuildContext context,
  AppState state, {
  Reminder? reminder,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ReminderFormScreen(state: state, reminder: reminder),
    ),
  );
}
