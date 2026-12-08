import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/push_service.dart';

/// Dicas fixas e a situação do push do Firebase.
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key, required this.push});

  final PushService push;

  static const _tips = [
    'Beba água ao longo do dia, sem esperar sentir muita sede.',
    'Deixe uma garrafa sempre por perto.',
    'Em dias quentes ou durante exercícios, aumente a ingestão de água.',
    'Frutas como melancia, laranja e melão também ajudam a hidratar.',
    'Em dias frios a sede diminui, mas o corpo continua precisando de água.',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListenableBuilder(
          listenable: push,
          builder: (context, _) {
            final token = push.token;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dicas por notificação',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(push.status),
                    if (token != null)
                      TextButton.icon(
                        icon: const Icon(Icons.copy),
                        label: const Text('Copiar token do aparelho'),
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await Clipboard.setData(ClipboardData(text: token));
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Token copiado.')),
                          );
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        for (final tip in _tips)
          ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(tip),
          ),
      ],
    );
  }
}
