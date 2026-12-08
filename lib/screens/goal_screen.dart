import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models/goal_estimate.dart';

/// Define a meta diária manualmente ou por estimativa.
class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key, required this.state});

  final AppState state;

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _goal = TextEditingController(text: '${widget.state.goalMl}');
  final _weight = TextEditingController();
  ExerciseLevel _level = ExerciseLevel.sedentary;
  String? _weightError;

  @override
  void dispose() {
    _goal.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _estimate() {
    final weight = double.tryParse(_weight.text.replaceAll(',', '.'));
    if (weight == null || weight < 20 || weight > 300) {
      setState(() => _weightError = 'Informe um peso entre 20 e 300 kg');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _weightError = null;
      _goal.text = '${estimateGoalMl(weight, _level)}';
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.state.setGoal(int.parse(_goal.text));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Meta diária')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Estimar a meta', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Peso',
                  suffixText: 'kg',
                  border: const OutlineInputBorder(),
                  errorText: _weightError,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ExerciseLevel>(
                initialValue: _level,
                decoration: const InputDecoration(
                  labelText: 'Exercício físico',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final level in ExerciseLevel.values)
                    DropdownMenuItem(value: level, child: Text(level.label)),
                ],
                onChanged: (value) => _level = value!,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _estimate,
                child: const Text('Calcular estimativa'),
              ),
              const SizedBox(height: 8),
              Text(
                'A estimativa pode ser ajustada e não substitui orientação '
                'profissional.',
                style: theme.textTheme.bodySmall,
              ),
              const Divider(height: 32),
              Text('Sua meta', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _goal,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Meta diária',
                  suffixText: 'ml',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final ml = int.tryParse(value ?? '');
                  if (ml == null || ml < 500 || ml > 15000) {
                    return 'Informe um valor entre 500 e 15000 ml';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: const Text('Salvar meta')),
            ],
          ),
        ),
      ),
    );
  }
}
