package main;

import android.os.Handler;
import android.os.Looper;
import io.flutter.plugin.common.MethodChannel;

public class FlutterBridge {
    private static MethodChannel.Result pendingResult;
    private static final Handler uiHandler = new Handler(Looper.getMainLooper());

    // Guarda o "pedido" do Flutter enquanto a thread trabalha
    public static void setPendingResult(MethodChannel.Result result) {
        pendingResult = result;
    }

    // Chame isso no final do ciclo da sua workerThread (antes dela voltar pro lock.wait())
    public static void devolverPassagens(String jsonPassagens) {
        if (pendingResult != null) {
            final MethodChannel.Result resultToSend = pendingResult;
            pendingResult = null; // Limpa para a próxima busca

            // Envia pela UI Thread com segurança
            uiHandler.post(() -> {
                resultToSend.success(jsonPassagens);
            });
        }
    }
}
