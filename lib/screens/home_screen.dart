import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/push_service.dart';
import '../widgets/record_actions.dart';
import 'history_screen.dart';
import 'reminders_screen.dart';
import 'tips_screen.dart';
import 'today_screen.dart';

/// Tela principal com a barra de navegação.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state, required this.push});

  final AppState state;
  final PushService push;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _titles = ['HydroTrack', 'Histórico', 'Lembretes', 'Dicas'];
  int _tab = 0;

  /// Atualiza "hoje" quando o app volta depois da virada do dia.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab])),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => switch (_tab) {
          0 => TodayScreen(state: state),
          1 => HistoryScreen(state: state),
          2 => RemindersScreen(state: state),
          _ => TipsScreen(push: widget.push),
        },
      ),
      floatingActionButton: switch (_tab) {
        0 || 1 => FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Registrar'),
          onPressed: () => showRecordForm(context, state),
        ),
        2 => FloatingActionButton.extended(
          icon: const Icon(Icons.add_alarm),
          label: const Text('Lembrete'),
          onPressed: () => openReminderForm(context, state),
        ),
        _ => null,
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.water_drop), label: 'Hoje'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Histórico'),
          NavigationDestination(icon: Icon(Icons.alarm), label: 'Lembretes'),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Dicas',
          ),
        ],
      ),
    );
  }
}
