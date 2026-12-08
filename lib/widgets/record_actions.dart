import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../app_state.dart';
import '../models/water_record.dart';
import 'confirm_dialog.dart';

/// Item de lista de um registro, com editar (toque) e excluir.
class RecordTile extends StatelessWidget {
  const RecordTile({super.key, required this.state, required this.record});

  final AppState state;
  final WaterRecord record;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.water_drop),
      title: Text('${record.amountMl} ml'),
      subtitle: Text(DateFormat('HH:mm').format(record.dateTime)),
      onTap: () => showRecordForm(context, state, record: record),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: 'Excluir registro',
        onPressed: () async {
          final confirmed = await confirmDelete(
            context,
            'Excluir o registro de ${record.amountMl} ml?',
          );
          if (confirmed) await state.deleteRecord(record.id);
        },
      ),
    );
  }
}

/// Abre o formulário para criar um registro ou corrigir [record].
Future<void> showRecordForm(
  BuildContext context,
  AppState state, {
  WaterRecord? record,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _RecordForm(state: state, record: record),
  );
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({required this.state, this.record});

  final AppState state;
  final WaterRecord? record;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.record?.amountMl.toString() ?? '',
  );
  late DateTime _dateTime = widget.record?.dateTime ?? DateTime.now();
  String? _dateError;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null) return;
    setState(() {
      _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        _dateTime.hour,
        _dateTime.minute,
      );
      _dateError = null;
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null) return;
    setState(() {
      _dateTime = DateTime(
        _dateTime.year,
        _dateTime.month,
        _dateTime.day,
        time.hour,
        time.minute,
      );
      _dateError = null;
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_dateTime.isAfter(DateTime.now())) {
      setState(() => _dateError = 'O horário não pode estar no futuro.');
      return;
    }
    _saving = true;
    final amount = int.parse(_amount.text);
    final record = widget.record;
    if (record == null) {
      await widget.state.addRecord(amount, _dateTime);
    } else {
      await widget.state.updateRecord(
        WaterRecord(id: record.id, amountMl: amount, dateTime: _dateTime),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.record == null ? 'Registrar consumo' : 'Corrigir registro',
      ),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amount,
              autofocus: widget.record == null,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Quantidade',
                suffixText: 'ml',
              ),
              validator: (value) {
                final ml = int.tryParse(value ?? '');
                if (ml == null || ml < 1 || ml > 5000) {
                  return 'Informe um valor entre 1 e 5000 ml';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(DateFormat('dd/MM/yyyy').format(_dateTime)),
              onTap: _pickDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time),
              title: Text(DateFormat('HH:mm').format(_dateTime)),
              onTap: _pickTime,
            ),
            if (_dateError != null)
              Text(
                _dateError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Salvar')),
      ],
    );
  }
}
