package main.service;

import java.io.IOException;
import java.util.concurrent.TimeUnit;

import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;

import com.fasterxml.jackson.databind.ObjectMapper;
import main.dto.Gecko_Request;
import main.dto.Gecko_Response;

public class GeckoAPI {

    private final OkHttpClient client = new OkHttpClient.Builder()
            .connectTimeout(30, TimeUnit.SECONDS)
            .readTimeout(60, TimeUnit.SECONDS)
            .writeTimeout(30, TimeUnit.SECONDS)
            .build();

    private final ObjectMapper mapper = new ObjectMapper();

    private static final int MAX_TENTATIVAS = 3;
    private static final long TEMPO_ESPERA_MS = 3000; // 3 segundos de intervalo entre chamadas
    private static final MediaType JSON_MEDIA_TYPE = MediaType.get("application/json; charset=utf-8");

    public Gecko_Response extrairDados(String apiKey, Gecko_Request requestDto) {
        String jsonBody;

        // 1. Serialização do DTO
        try {
            System.out.println("Traduzindo Objeto para arquivo JSON " + "=".repeat(40));
            jsonBody = mapper.writeValueAsString(requestDto);
            System.out.println("JSON enviado: " + jsonBody);
        } catch (IOException e) {
            System.err.println("[ERRO] Falha ao converter DTO para JSON: " + e.getMessage());
            return null;
        }

        RequestBody body = RequestBody.create(jsonBody, JSON_MEDIA_TYPE);

        Request request = new Request.Builder()
                .url("https://api.geckoapi.com.br/v1/extract")
                .header("Authorization", "Bearer " + apiKey)
                .header("Content-Type", "application/json")
                .header("Accept", "application/json")
                .post(body)
                .build();

        // 2. Loop de tentativas com sleep
        for (int tentativa = 1; tentativa <= MAX_TENTATIVAS; tentativa++) {
            try (Response response = client.newCall(request).execute()) {
                System.out.printf("Criando e enviando HttpRequest (Tentativa %d/%d)...%n", tentativa, MAX_TENTATIVAS);

                int status = response.code();
                String responseBody = response.body() != null ? response.body().string() : "";

                System.out.println("Status: " + status);
                System.out.println("Body bruto: " + responseBody + "\n" + "=".repeat(40));

                // Caso de Sucesso (HTTP 200 a 299)
                if (status >= 200 && status < 300) {
                    System.out.println("Resposta capturada com sucesso " + "=".repeat(40));
                    return mapper.readValue(responseBody, Gecko_Response.class);
                }

                System.err.printf("[AVISO] Falha na tentativa %d. Status HTTP: %d%n", tentativa, status);

            } catch (IOException e) {
                System.err.printf("[ERRO I/O] Tentativa %d falhou: %s%n", tentativa, e.getMessage());
            }

            // 3. Aplica o sleep apenas se ainda houverem tentativas restantes
            if (tentativa < MAX_TENTATIVAS) {
                try {
                    System.out.println("Aguardando " + (TEMPO_ESPERA_MS / 1000) + " segundos para a próxima tentativa...");
                    Thread.sleep(TEMPO_ESPERA_MS);
                } catch (InterruptedException e) {
                    System.err.println("Sleep interrompido. Prosseguindo...");
                }
            }
        }

        // 4. Se o loop de tentativas esgotar e nada funcionar, retorna null limpo para a Main
        System.err.println("[FALHA FINAL] Todas as " + MAX_TENTATIVAS + " tentativas falharam. Retornando ao menu principal...");
        return null;
    }
}