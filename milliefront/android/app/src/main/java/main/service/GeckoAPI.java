package main.service;

import java.io.IOException;
import java.util.concurrent.TimeUnit;

import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

import main.dto.Gecko_Request;
import main.dto.Gecko_Response;

public class GeckoAPI {

    private final OkHttpClient client = new OkHttpClient.Builder()
            .connectTimeout(30, TimeUnit.SECONDS)
            .readTimeout(90, TimeUnit.SECONDS)
            .writeTimeout(30, TimeUnit.SECONDS)
            .build();

    private final ObjectMapper mapper = new ObjectMapper();

    private static final int MAX_TENTATIVAS = 3;

    private static final long TEMPO_ESPERA_MS = 3000;

    private static final MediaType JSON_MEDIA_TYPE
            = MediaType.get("application/json; charset=utf-8");

    public Gecko_Response extrairDados(
            String apiKey,
            Gecko_Request requestDto) {

        // 1. Validação inicial
        if (apiKey == null || apiKey.trim().isEmpty()) {
            System.err.println("[ERRO] API Key inválida.");
            return null;
        }

        if (requestDto == null) {
            System.err.println("[ERRO] Request DTO nulo.");
            return null;
        }

        // 2. Serialização do DTO
        final String jsonBody;

        try {
            System.out.println("Traduzindo Objeto para JSON " + "=".repeat(40));

            jsonBody = mapper.writeValueAsString(requestDto);

            System.out.println("JSON enviado: " + jsonBody);

        } catch (JsonProcessingException e) {

            System.err.println("[ERRO JSON] Falha na serialização: "
                    + e.getMessage());

            return null;
        }

        // 3. Configuração da requisição
        RequestBody body = RequestBody.create(
                jsonBody,
                JSON_MEDIA_TYPE
        );

        Request request = new Request.Builder()
                .url("https://api.geckoapi.com.br/v1/extract")
                .header("Authorization", "Bearer " + apiKey)
                .header("Content-Type", "application/json")
                .header("Accept", "application/json")
                .post(body)
                .build();

        // 4. Loop de tentativas
        for (int tentativa = 1;
                tentativa <= MAX_TENTATIVAS;
                tentativa++) {

            long tempoEspera = TEMPO_ESPERA_MS * tentativa;

            boolean tentarNovamente = false;

            System.out.printf(
                    "[HTTP] Enviando requisição (Tentativa %d/%d)...%n",
                    tentativa,
                    MAX_TENTATIVAS
            );

            try (Response response = client.newCall(request).execute()) {

                int status = response.code();

                String responseBody = response.body() != null
                        ? response.body().string()
                        : "";

                System.out.println("[HTTP] Status: " + status);

                System.out.println("[HTTP] Body bruto: "
                        + responseBody);

                System.out.println("=".repeat(40));

                // 5. Sucesso HTTP
                if (response.isSuccessful()) {

                    try {

                        Gecko_Response resultado = mapper.readValue(
                                responseBody,
                                Gecko_Response.class
                        );

                        System.out.println(
                                "[SUCESSO] Resposta Gecko convertida!"
                        );

                        return resultado;

                    } catch (JsonProcessingException e) {

                        System.err.println(
                                "[ERRO JSON] Resposta incompatível com Gecko_Response: "
                                + e.getMessage()
                        );

                        return null;
                    }
                }

                // 6. Verifica se o erro permite nova tentativa
                if (!deveRepetir(status)) {

                    System.err.println(
                            "[ERRO HTTP] Status não recuperável: " + status
                    );

                    return null;
                }

                System.err.printf(
                        "[AVISO] Falha HTTP %d na tentativa %d/%d.%n",
                        status,
                        tentativa,
                        MAX_TENTATIVAS
                );

                tentarNovamente = true;

                // Respeita Retry-After em respostas 429
                if (status == 429) {

                    String retryAfter = response.header("Retry-After");

                    if (retryAfter != null) {

                        try {
                            tempoEspera = TimeUnit.SECONDS.toMillis(
                                    Long.parseLong(retryAfter.trim())
                            );

                        } catch (NumberFormatException e) {

                            System.err.println(
                                    "[AVISO] Retry-After inválido. "
                                    + "Utilizando espera progressiva."
                            );
                        }
                    }
                }

            } catch (IOException e) {

                // 7. Erros de conexão e timeout
                System.err.printf(
                        "[ERRO I/O] Tentativa %d/%d: %s%n",
                        tentativa,
                        MAX_TENTATIVAS,
                        e.getMessage()
                );

                tentarNovamente = true;
            }

            // 8. Aguarda antes da próxima tentativa
            if (tentarNovamente && tentativa < MAX_TENTATIVAS) {

                try {

                    System.out.println(
                            "[RETRY] Aguardando "
                            + tempoEspera / 1000
                            + " segundos..."
                    );

                    Thread.sleep(tempoEspera);

                } catch (InterruptedException e) {

                    Thread.currentThread().interrupt();

                    System.err.println(
                            "[CANCELADO] Retry interrompido."
                    );

                    return null;
                }
            }
        }

        // 9. Esgotamento das tentativas
        System.err.println(
                "[FALHA FINAL] Todas as "
                + MAX_TENTATIVAS
                + " tentativas falharam."
        );

        return null;
    }

    // Define quais erros HTTP permitem nova tentativa
    private boolean deveRepetir(int status) {

        return status == 408
                || status == 429
                || status == 500
                || status == 502
                || status == 503
                || status == 504;
    }
}
