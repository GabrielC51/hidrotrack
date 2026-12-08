import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/record_actions.dart';
import 'goal_screen.dart';

/// Meta, progresso e registros do dia.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.state});

  final AppState state;

  static const _quickAmounts = [200, 300, 500];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final records = state.recordsOn(today);
    final total = state.totalOn(today);
    final goal = state.goalMl;
    final remaining = goal - total;
    final progress = (total / goal).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('$total ml', style: theme.textTheme.displaySmall),
                Text('de $goal ml (${(total * 100 / goal).floor()}%)'),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 12),
                Text(
                  remaining > 0
                      ? 'Faltam $remaining ml para a meta'
                      : 'Meta do dia alcançada! 🎉',
                  style: theme.textTheme.titleMedium,
                ),
                TextButton.icon(
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Ajustar meta'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => GoalScreen(state: state),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Registro rápido', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final ml in _quickAmounts)
                    FilledButton.tonal(
                      onPressed: () => state.addRecord(ml, DateTime.now()),
                      child: Text('+$ml ml'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Registros de hoje', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
        if (records.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Nenhum consumo registrado hoje.'),
          ),
        for (final record in records) RecordTile(state: state, record: record),
      ],
    );
  }
}
