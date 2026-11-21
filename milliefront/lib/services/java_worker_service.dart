import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class JavaWorkerService {
  // Deve ser idêntico ao CHANNEL definido no MainActivity.kt
  static const MethodChannel _channel = MethodChannel(
    'com.example.milliefront/java_cli',
  );

  static Future<String> iniciarExtracao() async {
    try {
      final String? resposta = await _channel.invokeMethod<String>(
        'enviarComando',
        {'cmd': 'start'},
      );
      return resposta ?? 'Sinal enviado sem mensagem de retorno.';
    } on PlatformException catch (e) {
      debugPrint('Erro ao acionar worker Java: ${e.code} - ${e.message}');
      rethrow;
    }
  }
}