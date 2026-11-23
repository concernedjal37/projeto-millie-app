import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class JavaWorkerService {
  // Deve ser idêntico ao CHANNEL definido no MainActivity.kt
  static const MethodChannel _channel = MethodChannel(
    'com.example.milliefront/java_cli',
  );

  // Recebe os textos digitados na tela por parâmetro e já devolve a lista decodificada
  static Future<List<dynamic>> iniciarExtracao({
    required String origem,
    required String destino,
    required String dataIda,
    required String dataVolta,
    required int adultos,
    required int criancas,
    required int bebes,
  }) async {
    try {
      final String? respostaJson = await _channel.invokeMethod<String>(
        'enviarComando',
        {
          'cmd': 'start', // <-- vírgula adicionada
          'origem': origem.trim(),
          'destino': destino.trim(),
          'dataIda': dataIda.trim(),
          'dataVolta': dataVolta.trim(),
          'adultos': adultos,
          'criancas': criancas,
          'bebes': bebes,
        },
      );

      if (respostaJson == null || respostaJson.isEmpty) {
        return [];
      }

      // Converte a String JSON enviada pelo FlutterBridge.java em uma Lista Dart
      return jsonDecode(respostaJson) as List<dynamic>;
    } on PlatformException catch (e) {
      debugPrint('Erro ao acionar worker Java: ${e.code} - ${e.message}');
      rethrow;
    }
  }
}
