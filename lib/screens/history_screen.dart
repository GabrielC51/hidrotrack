import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_state.dart';
import '../widgets/record_actions.dart';

/// Registros agrupados por dia.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final days = state.daysWithRecords;
    if (days.isEmpty) {
      return const Center(child: Text('Ainda não há registros.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final total = state.totalOn(day);
        return ExpansionTile(
          key: ValueKey(day),
          title: Text(DateFormat("EEEE, dd/MM/yyyy", 'pt_BR').format(day)),
          subtitle: Text(
            '$total ml · ${(total * 100 / state.goalMl).floor()}% da meta atual',
          ),
          children: [
            for (final record in state.recordsOn(day))
              RecordTile(state: state, record: record),
          ],
        );
      },
    );
  }
}
