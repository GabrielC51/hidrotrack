import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/reminder.dart';
import 'reminders_screen.dart';

/// Cadastro e edição de um lembrete.
class ReminderFormScreen extends StatefulWidget {
  const ReminderFormScreen({super.key, required this.state, this.reminder});

  final AppState state;
  final Reminder? reminder;

  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TimeOfDay _time = widget.reminder == null
      ? TimeOfDay.now()
      : TimeOfDay(hour: widget.reminder!.hour, minute: widget.reminder!.minute);
  late final Set<int> _weekdays = {
    ...widget.reminder?.weekdays ?? Reminder.weekdayNames.keys,
  };
  late final _message = TextEditingController(
    text: widget.reminder?.message ?? 'Hora de beber água!',
  );
  late bool _active = widget.reminder?.active ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null) setState(() => _time = time);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    if (_weekdays.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Escolha pelo menos um dia.')),
      );
      return;
    }
    _saving = true;
    final ok = await widget.state.saveReminder(
      Reminder(
        id: widget.reminder?.id ?? 0,
        hour: _time.hour,
        minute: _time.minute,
        weekdays: {..._weekdays},
        message: _message.text.trim(),
        active: _active,
      ),
    );
    if (!ok) showScheduleError(messenger);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.reminder == null ? 'Novo lembrete' : 'Editar lembrete',
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                title: const Text('Horário'),
                trailing: Text(
                  _time.format(context),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                onTap: _pickTime,
              ),
              const SizedBox(height: 8),
              const Text('Dias da semana'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final day in Reminder.weekdayNames.entries)
                    FilterChip(
                      label: Text(day.value),
                      selected: _weekdays.contains(day.key),
                      onSelected: (selected) => setState(() {
                        selected
                            ? _weekdays.add(day.key)
                            : _weekdays.remove(day.key);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _message,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Mensagem',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Escreva uma mensagem'
                    : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ativo'),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: const Text('Salvar')),
            ],
          ),
        ),
      ),
    );
  }
}
