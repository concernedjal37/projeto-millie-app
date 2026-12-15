package com.example.milliefront

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Importações das suas classes Java
import main.Main
import main.FlutterBridge

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.milliefront/java_cli"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 1. Deixa a workerThread do Java em standby assim que o app inicia
        Main.iniciarWorker()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "enviarComando") {
                val comando = call.argument<String>("cmd") ?: ""

                if (comando.equals("start", ignoreCase = true)) {
                    // 0. Carrega as variáveis do .env via AssetManager ANTES de iniciar o worker
                    Main.carregarVariaveisAmbiente(applicationContext)

                    // 2. Extrai os dados das TextBoxes enviados pelo Flutter
                    val origem = call.argument<String>("origem") ?: ""
                    val destino = call.argument<String>("destino") ?: ""
                    val dataIda = call.argument<String>("dataIda") ?: ""
                    val dataVolta = call.argument<String>("dataVolta") ?: ""
                    val adultos = call.argument<Int>("adultos") ?: 1
                    val criancas = call.argument<Int>("criancas") ?: 0
                    val bebes = call.argument<Int>("bebes") ?: 0

                    // 3. Repassa os dados da pesquisa para o Main.java
                    Main.setDadosPesquisa(origem, destino, dataIda, dataVolta,adultos,criancas,bebes)

                    // 4. Guarda o 'result' para responder SÓ quando o Java terminar a busca
                    FlutterBridge.setPendingResult(result)

                    // 5. Acorda a workerThread enviando o sinal de start
                    Main.disparaStart()
                } else {
                    result.error("COMANDO_INVALIDO", "Comando '$comando' não reconhecido", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}