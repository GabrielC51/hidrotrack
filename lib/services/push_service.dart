import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Push do Firebase Cloud Messaging.
///
/// Com o app em segundo plano, o próprio Android exibe as mensagens do tipo
/// "notificação" enviadas pelo Console do Firebase.
class PushService extends ChangeNotifier {
  /// Tópico em que todos os aparelhos com o app são inscritos.
  static const topic = 'dicas';

  String status = 'Conectando ao Firebase...';
  String? token;

  Future<void> init() async {
    try {
      // Lê a configuração de android/app/google-services.json.
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase não configurado: $e');
      _update(
        'Firebase não configurado. Adicione o google-services.json '
        '(veja o README).',
      );
      return;
    }
    try {
      final messaging = FirebaseMessaging.instance;
      // O pacote marcou o token como obsoleto, mas é ele que o botão
      // "Enviar mensagem de teste" do Console do Firebase pede.
      // ignore: deprecated_member_use
      token = await messaging.getToken();
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen((value) {
        token = value;
        notifyListeners();
      });
      await messaging.subscribeToTopic(topic);
      _update('Pronto para receber dicas (tópico "$topic").');
    } catch (e) {
      debugPrint('Falha ao ativar o push: $e');
      _update(
        'Não foi possível ativar as dicas. Verifique a internet e '
        'abra o app novamente.',
      );
    }
  }

  void _update(String value) {
    status = value;
    notifyListeners();
  }
}
