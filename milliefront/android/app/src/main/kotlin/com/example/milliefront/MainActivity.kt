package com.example.milliefront

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Importações das suas classes Java
import main.Main
import main.dto.GeckoItineraries
import main.dto.GeckoOffers
import main.dto.Gecko_Request
import main.dto.Gecko_Response
import main.dto.Transferencia_Boni
import main.dto.Compra_Boni
import main.dto.Adesao_Boni
import main.dto.Cotacao
import main.service.GeckoAPI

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
                    // 2. Acorda a workerThread enviando o sinal de start
                    Main.disparaStart()
                    result.success("Comando '$comando' enviado ao worker Java")
                } else {
                    result.error("COMANDO_INVALIDO", "Comando '$comando' não reconhecido", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}