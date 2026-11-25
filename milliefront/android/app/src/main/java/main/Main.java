package main;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import java.io.IOException;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import android.content.Context;
import java.io.InputStream;
import java.util.Properties;
import java.util.Scanner;
import java.sql.SQLException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.math.BigDecimal;
// Minhas Classes de Objetos de transferência de dados (DTO)
import main.dto.GeckoTrips;
import main.dto.GeckoFares;
import main.dto.Gecko_Request;
import main.dto.Gecko_Response;
import main.dto.GeckoJourneys;
import main.dto.GeckoPointsOptions;
import main.dto.Transferencia_Boni;
import main.dto.Compra_Boni;
import main.dto.Adesao_Boni;
import main.service.GeckoAPI;
import main.FlutterBridge;
import main.dto.Cotacao;
import main.dto.Passagem;
import main.Main;

public class Main {

    public static String origemPesquisa = "";
    public static String destinoPesquisa = "";
    public static String dataIdaPesquisa = "";
    public static String dataVoltaPesquisa = "";
    public static int adultosPesquisa = 1;
    public static int criancasPesquisa = 0;
    public static int bebesPesquisa = 0;
    public static List<Passagem> lista_passagens = new ArrayList<>();

    private static final String HOST_TAILSCALE = "100.79.171.116";
    private static final String PORTA = "3306";
    private static final String BANCO = "Banco_da_Millie";

    // Removido o 'final' para permitir o carregamento via AssetManager
    public static String MY_API_KEY = "";
    private static String USUARIO = "";
    private static String SENHA = "";
    // Variáveis para controle de processos Thread
    private static final Object lock = new Object();
    private static boolean workerIniciado = false;

    //---------------------------------------------------------------------------------------------------
    //=======================================Iínicio do Trabalho=========================================
    //---------------------------------------------------------------------------------------------------
    public static synchronized void iniciarWorker() {
        if (workerIniciado) {
            return;
        }
        workerIniciado = true;
        System.out.println("Iniciando programa");
        // -------------------------------------------------------------------------------------------------
        // ===========================THREAD de Trabalho processamento PRINCIPAL ===========================
        // -------------------------------------------------------------------------------------------------
        Thread workerThread = new Thread(() -> {
            // Iteração contínua para aguardar start (standby) e execução do trabalho
            while (true) {
                // Script de aguarde de gatilho -> "Start"
                synchronized (lock) {
                    try {
                        System.out.println("[worker] em stand by. aguardando start...");
                        lock.wait(); // Execução pause até receber start
                    } catch (InterruptedException e) {
                        Thread.currentThread().interrupt();
                        break;
                    }
                }
                // Script contínuo do código a ser executado
                //Extração de dados do GeckoAPI "passagens aéreas"
                Gecko_Response responseDTO = scrapingData();

                if (responseDTO == null || responseDTO.getData() == null || responseDTO.getData().getTrips() == null) {
                    System.err.println("[ERRO] Aguardando novo comando...");
                    FlutterBridge.devolverPassagens("[]");
                    continue; // Volta para o início do loop e aguarda novo start
                }

// Lista todos os resultados encontrados
List<GeckoTrips> Trips = listTrips(responseDTO.getData().getTrips());

// Identifica a viagem e a jornada de menor preço em dinheiro
GeckoTrips trip_menor_preco = null;
GeckoJourneys journey_menor_preco = null;

BigDecimal menor_preco = null;

for (GeckoTrips trip : Trips) {

    if (trip == null || trip.getJourneys() == null) {
        continue;
    }

    for (GeckoJourneys journey_atual : trip.getJourneys()) {

        if (journey_atual == null
                || !journey_atual.isAvailable()
                || journey_atual.getCheapestFare() == null
                || journey_atual.getCheapestFare().getTotal() == null
                || journey_atual.getCheapestFare().getTotal().getAmount() == null) {
            continue;
        }

        BigDecimal preco_atual = journey_atual.getCheapestFare()
                .getTotal()
                .getAmount();

        if (menor_preco == null || preco_atual.compareTo(menor_preco) < 0) {

            menor_preco = preco_atual;
            trip_menor_preco = trip;
            journey_menor_preco = journey_atual;
        }
    }
}

// Verifica se encontrou alguma jornada válida
if (trip_menor_preco == null || journey_menor_preco == null) {

    System.err.println("[ERRO] Nenhuma jornada disponível com tarifa válida.");
    FlutterBridge.devolverPassagens("[]");
    continue;
}

// Jornada mais barata encontrada
GeckoJourneys journey = journey_menor_preco;

                // Extraindo valor do itinerário mais barato
                BigDecimal precoDinheiro = journey.getCheapestFare()
                        .getTotal()
                        .getAmount();

                String moeda = journey.getCheapestFare()
                        .getTotal()
                        .getCurrency();

                // Extraindo preço em milhas
int precoMilhas = 0;

if (journey.getFares() != null) {

    for (GeckoFares fare : journey.getFares()) {

        if (fare == null || fare.getPointsOptions() == null) {
            continue;
        }

        for (GeckoPointsOptions points : fare.getPointsOptions()) {

            if (points != null && points.getPoints() > 0) {
                precoMilhas = points.getPoints();
                break;
            }
        }

        if (precoMilhas > 0) {
            break;
        }
    }
}

if (precoMilhas == 0) {
    System.out.println("[AVISO] Não foi encontrado valor válido em milhas para esta jornada.");
}

                System.out.println("=".repeat(40) + "\nViagem mais econômica (Dinheiro)");
                System.out.println("Origem: " + trip_menor_preco.getOrigin());
                System.out.println("Destino: " + trip_menor_preco.getDestination());
                System.out.println("Número de paradas: " + journey.getStopsCount());
                System.out.println("Preço: " + moeda + " " + String.format("%.2f", precoDinheiro));
                System.out.println("Milhas: " + String.format("%d", precoMilhas));

                // ====================================================================
                // EXTRAÇÃO DE DADOS PARA COMPARAÇÃO DE MODALIDADES DE PAGAMENTO
                // ====================================================================
                // Estabelecendo valor da passagem mais barata
                List<Transferencia_Boni> lista_transferencias = new ArrayList<>();
                List<Compra_Boni> lista_compras = new ArrayList<>();
                List<Adesao_Boni> lista_adesao = new ArrayList<>();
                // função de busca das promoções no banco de dados
                extrairPromo_BD(lista_transferencias, lista_compras, lista_adesao);

                // função de extrair tabela com os valores de cotação de cada agencia de milhas
                List<Cotacao> lista_cotacoes = extrairCota_BD();

                System.out.println("[SISTEMA] Imprimindo todas as listas extraidas do banco de dados");
                // Impressão das listas extraidas
                // Imprimindo Lista de Transferencia Bonificada
                if (!lista_transferencias.isEmpty()) {
                    System.out.println("Tabela Transferencia Bonificada");
                    System.out.println("  id  |  Origem  |  Destino  |  Valor Mínimo  |  Valor Máximo  |");
                    for (Transferencia_Boni transferencia : lista_transferencias) {
                        transferencia.printTransf();
                    }
                } else {
                    System.out.println("Lista de transferencia bonificada vazia");
                }

                // Imprimindo Lista de Compra Bonificada
                if (!lista_compras.isEmpty()) {
                    System.out.println("Tabela Compra Bonificada");
                    System.out.println("  id  |  Origem   |  Valor Mínimo  |  Valor Máximo  |");
                    for (Compra_Boni compra : lista_compras) {
                        compra.printCompra();
                    }
                } else {
                    System.out.println("Lista de compra bonificada vazia");
                }

                // Imprimindo Lista de Adesão Bonificada
                if (!lista_adesao.isEmpty()) {
                    System.out.println("Tabela Adesao Bonificada");
                    System.out.println("  id  |  Origem  |  Destino  |  Valor Mínimo  |  Valor Máximo  |");
                    for (Adesao_Boni Adesao : lista_adesao) {
                        Adesao.printAdesao();
                    }
                } else {
                    System.out.println("Lista de adesao bonificada vazia");
                }

                // Imprimindo Lista de Cotações
                if (!lista_cotacoes.isEmpty()) {
                    System.out.println("Tabela Cotacoes");
                    System.out.println("  id  |  Origem  |  Destino  |  Valor Mínimo  |  Valor Máximo  |");
                    for (Cotacao cota : lista_cotacoes) {
                        cota.printCota();
                    }
                } else {
                    System.out.println("Lista de cotacoes vazia");
                }

                System.out.println("[SISTEMA] Promoções e cotações extraidas com sucesso");

                //=============================================================================================================
                // Dados da passagem em milhas (simulação) *tal valor vem direto da pesquisa da gecko no site da smiles ou azul 
                //double preco_passagem_milhas = 40000.0;
                //=============================================================================================================
                //Calculando valores chave               
                // ============================================================
                // 1º Valor por milheiro na transferência bonificada
                // ============================================================
                double valor_milheiro_transf = 0.0;

                if (lista_transferencias != null && !lista_transferencias.isEmpty()) {

                    Transferencia_Boni maior_transf = null;

                    for (Transferencia_Boni transferencia : lista_transferencias) {

                        if ("AZUL".equalsIgnoreCase(transferencia.getDestino())) {

                            if (maior_transf == null
                                    || transferencia.getPercentMax() > maior_transf.getPercentMax()) {
                                maior_transf = transferencia;
                            }
                        }
                    }

                    if (maior_transf != null) {

                        valor_milheiro_transf
                                = maior_transf.getValorMilhasOrigem()
                                / (1 + maior_transf.getPercentMax() / 100.0);

                        maior_transf.printTransf();

                    } else {
                        System.out.println("Não existe transferência bonificada para AZUL.");
                    }

                } else {
                    System.out.println("Não existem promoções de transferência bonificada.");
                }

                // ============================================================
                // 2º Valor por milheiro da compra bonificada
                // ============================================================
                double valor_milheiro_compra = 0.0;

                if (lista_compras != null && !lista_compras.isEmpty()) {

                    Compra_Boni maior_compra = null;

                    for (Compra_Boni compra : lista_compras) {

                        if ("AZUL".equalsIgnoreCase(compra.getOrigem())) {

                            if (maior_compra == null
                                    || compra.getPercentMax() > maior_compra.getPercentMax()) {
                                maior_compra = compra;
                            }
                        }
                    }

                    if (maior_compra != null) {

                        valor_milheiro_compra
                                = maior_compra.getValorMilhasOrigem()
                                / (1 + maior_compra.getPercentMax() / 100.0);

                        maior_compra.printCompra();

                    } else {
                        System.out.println("Não existe compra bonificada para AZUL.");
                    }

                } else {
                    System.out.println("Não existem promoções de compra bonificada.");
                }

                // ============================================================
                // 3º Avaliando cotação
                // ============================================================
                Cotacao cota_azul = null;
                double valor_cotacao = 0.0;

                if (lista_cotacoes != null && !lista_cotacoes.isEmpty()) {

                    for (Cotacao cota : lista_cotacoes) {

                        if ("AZUL".equalsIgnoreCase(cota.getAgencia())) {

                            if (cota_azul == null
                                    || cota.getValorMin() < cota_azul.getValorMin()) {
                                cota_azul = cota;
                            }
                        }
                    }

                    if (cota_azul != null) {

                        cota_azul.printCota();
                        valor_cotacao = cota_azul.getValorMin();

                    } else {
                        System.out.println("Não existe cotação para AZUL.");
                    }

                } else {
                    System.out.println("Não existe lista de cotações no banco de dados.");
                }

                // ============================================================
                // 4º Enviando passagens para o Flutter
                // ============================================================
                sendPassagens(
                        Trips,
                        lista_passagens,
                        valor_milheiro_transf,
                        valor_milheiro_compra,
                        valor_cotacao
                );
            }
        });
        workerThread.start();
    }

    // THREAD de Controle (gatilho Start / Finish)
    public static void disparaStart() {
        synchronized (lock) {
            System.out.println("[Gatilho] sinal de start enviado");
            lock.notify();
        }
    }

    // Função de extração de dados da API da GeckoAPI
    public static Gecko_Response scrapingData() {

        // Verifica a chave da API
        if (MY_API_KEY == null || MY_API_KEY.isEmpty()) {
            System.err.println("[ERRO FATAL] MY_API_KEY não foi carregada do .env!");
            return null;
        }

        System.out.println("Estabelecendo Objeto de Request");

        // Instanciando objetos
        GeckoAPI geckoAPI = new GeckoAPI();
        Gecko_Request requestDto = new Gecko_Request();

        // Configurando Request
        setRequest(geckoAPI, requestDto);

        // Enviando Request
        System.out.println("Iniciando scraping...");

        Gecko_Response response = geckoAPI.extrairDados(
                MY_API_KEY,
                requestDto
        );

        // Verifica resposta nula
        if (response == null) {
            System.err.println("[ERRO] Resposta nula da API Gecko");
            return null;
        }

        // Exibindo informações
        System.out.println("Request ID: " + response.getRequestId());
        System.out.println("Execution ID: " + response.getExecutionId());

        if (response.getData() != null) {
            System.out.println("Link: " + response.getData().getUrl());
        }

        // Verifica estrutura dos dados
        if (response.getData() == null
                || response.getData().getTrips() == null
                || response.getData().getTrips().isEmpty()) {

            System.err.println("[ERRO] Falha ao obter itinerários da API Gecko.");
            return null;
        }

        // Sucesso
        System.out.println("[SISTEMA] Dados extraídos com sucesso:");
        System.out.println("Fonte de Pesquisa: " + response.getData().getSource());
        System.out.println("Tipo de Pesquisa: " + response.getData().getSearchType());
        System.out.println("*=*".repeat(50));

        return response;
    }

    // Método para carregar as variáveis enviadas do flutter
    public static synchronized void setDadosPesquisa(String origem,
            String destino,
            String dataIda,
            String dataVolta,
            int adultos,
            int criancas,
            int bebes
    ) {
        origemPesquisa = origem;
        destinoPesquisa = destino;
        dataIdaPesquisa = dataIda;
        dataVoltaPesquisa = dataVolta;
        adultosPesquisa = adultos;
        criancasPesquisa = criancas;
        bebesPesquisa = bebes;

    }

    // Função para estabelecer valores para a pesquisa de dados na GeckoAPI
    public static void setRequest(GeckoAPI geckoAPI, Gecko_Request requestDto) {
        System.out.println("Estabelecendo Objeto de Request");

        System.out.println("Set Valores de Objeto Request\n" + "=".repeat(40));
        requestDto.setTarget("voeazul.com.br");
        requestDto.setType("plp");
        requestDto.setFrom(origemPesquisa);
        requestDto.setTo(destinoPesquisa);
        requestDto.setDepartureDate(dataIdaPesquisa);
        requestDto.setReturnDate(dataVoltaPesquisa);
        requestDto.setNumAdults(adultosPesquisa);
        requestDto.setNumChildren(criancasPesquisa);
        requestDto.setNumInfants(bebesPesquisa);
        requestDto.setCurrency("BRL");
        requestDto.setPoints(true);
    }

    // Função para Listagem de todos os itinerarios encontrados
    public static List<GeckoTrips> listTrips(List<GeckoTrips> trips) {

        if (trips == null || trips.isEmpty()) {
            System.out.println("A lista de itinerários está vazia.");
            return trips;
        }

        for (GeckoTrips trip : trips) {

            if (trip == null) {
                continue;
            }

            System.out.println("=".repeat(40));
            System.out.println("Companhia aérea: Azul");
            System.out.println("Origem: " + trip.getOrigin());
            System.out.println("Destino: " + trip.getDestination());

            if (trip.getJourneys() == null || trip.getJourneys().isEmpty()) {
                System.out.println("Nenhuma jornada encontrada.");
                continue;
            }

            for (GeckoJourneys journey : trip.getJourneys()) {

                if (journey == null) {
                    continue;
                }

                System.out.println("-".repeat(40));
                System.out.println("Horário de partida: " + journey.getDeparture());
                System.out.println("Horário de chegada: " + journey.getArrival());
                System.out.println("Duração: " + formatDuration(journey.getDuration()));
                System.out.println("Escalas: " + journey.getStopsCount());
                System.out.println("Disponível: " + journey.isAvailable());

                if (journey.getFares() == null || journey.getFares().isEmpty()) {
                    System.out.println("Nenhuma tarifa encontrada.");
                    continue;
                }

                for (GeckoFares fare : journey.getFares()) {

                    System.out.print("Tipo de Tarifa: ");

                    if (fare.getProductClass() != null) {
                        System.out.println(fare.getProductClass().getName());
                    } else {
                        System.out.println("N/A");
                    }

                    if (fare.getTotal() != null) {
                        System.out.println("Moeda: " + fare.getTotal().getCurrency());
                        System.out.println("Preço: " + fare.getTotal().getAmount());
                    }

                    System.out.println("=".repeat(40));
                }
            }
        }

        return trips;
    }

    // Método de formatação de datas dentro do código (String -> date time)
    public static String formatDuration(String duracao) {

        if (duracao == null || duracao.trim().isEmpty()) {
            return "Duração indisponível";
        }

        try {
            int horas = 0;
            int minutos = 0;

            String valor = duracao.toUpperCase().trim();

            if (valor.contains("H")) {
                String[] partes = valor.split("H");

                horas = Integer.parseInt(partes[0]);

                if (partes.length > 1 && partes[1].contains("M")) {
                    minutos = Integer.parseInt(
                            partes[1].replace("M", "")
                    );
                }

            } else if (valor.contains("M")) {
                minutos = Integer.parseInt(
                        valor.replace("M", "")
                );
            }

            return horas + " H " + minutos + " Min";

        } catch (NumberFormatException e) {
            System.err.println(
                    "[ERRO] Não foi possível interpretar a duração: " + duracao
            );

            return duracao;
        }
    }

    // Função para encontrar o itinerário com menor valor dentre todos
    public static GeckoTrips encontraMenor(List<GeckoTrips> trips) {
        GeckoTrips tripBarato = null;
        double menorPreco = Double.MAX_VALUE;
        if (trips == null || trips.isEmpty()) {
            return null;
        }
        for (GeckoTrips trip : trips) {
            if (trip == null || trip.getJourneys() == null) {
                continue;
            }
            for (GeckoJourneys journey : trip.getJourneys()) {
                if (journey == null
                        || !journey.isAvailable()
                        || journey.getCheapestFare() == null
                        || journey.getCheapestFare().getTotal() == null) {
                    continue;
                }
                double preco = journey.getCheapestFare()
                        .getTotal()
                        .getAmount()
                        .doubleValue();
                if (preco < menorPreco) {
                    menorPreco = preco;
                    tripBarato = trip;
                }
            }
        }
        return tripBarato;
    }

    // Método de criação da conexão com o banco de dados.
    private static String getUrlConexao() {
        // imprimindo os dados para verificar se realmente está tudo correto
        System.out.println("[DEBUG DB] HOST=" + HOST_TAILSCALE + " PORTA=" + PORTA + " BANCO=" + BANCO
                + " USER=" + USUARIO + "Password=" + SENHA + " SENHA_VAZIA=" + (SENHA == null || SENHA.isEmpty()));
        return "jdbc:mysql://" + HOST_TAILSCALE + ":" + PORTA + "/" + BANCO
                + "?user=" + USUARIO
                + "&password=" + SENHA
                + "&useSSL=false"
                + "&connectTimeout=5000"
                + "&socketTimeout=10000";
    }

    // Função de extração de dados de promoções de dentro do banco de dados
    public static void extrairPromo_BD(List<Transferencia_Boni> transferencias, List<Compra_Boni> compras, List<Adesao_Boni> adesoes) {
        System.out.println("[SISTEMA] construindo ponto de acesso...");

        // Usa o driver compatível com a VM do Android (mysql-connector-java 5.1.49)
        try {
            Class.forName("com.mysql.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[ERRO FATAL] Driver JDBC não encontrado no APK: " + e.getMessage());
            return;
        }

        String url = getUrlConexao();

        System.out.println("[SISTEMA] Conectando ao banco de dados Millie...");

        // Abre a conexão uma única vez e reutiliza nas 3 extrações
        try (Connection connection = DriverManager.getConnection(url)) {

            // [1/3] Transferências Bonificadas
            String sqlTransferencia = "SELECT * FROM Verificar_Transferencia_Boni;";
            System.out.println("[SISTEMA] extraindo dados de transferencias bonificadas");
            try (PreparedStatement stmt = connection.prepareStatement(sqlTransferencia); ResultSet resultado = stmt.executeQuery()) {

                while (resultado.next()) {
                    int id = resultado.getInt("id");
                    String link = resultado.getString("link");
                    String origem = resultado.getString("plataforma_de_origem");
                    String data_vencimento = resultado.getString("data_limite");
                    double valor_milheiro_origem = resultado.getDouble("valor_milheiro_origem");
                    String destino = resultado.getString("plataforma_de_destino");
                    double percent_max = resultado.getDouble("percentual_MAX");
                    double percent_min = resultado.getDouble("percentual_MIN");

                    Transferencia_Boni obj = new Transferencia_Boni(
                            id, link, origem, destino, percent_min, percent_max, valor_milheiro_origem, data_vencimento
                    );
                    transferencias.add(obj);
                }
                System.out.println("[SISTEMA] Extração completa [1/3]\n" + "=".repeat(50));
            } catch (Exception e) {
                System.err.println("Erro ao extrair dados de transferência bonificada!!\n[ERRO] " + e);
            }

            // [2/3] Compras Bonificadas
            String sqlCompra = "SELECT * FROM Verificar_Compra_Boni;";
            System.out.println("[SISTEMA] extraindo dados de compras bonificadas");
            try (PreparedStatement stmt = connection.prepareStatement(sqlCompra); ResultSet resultado = stmt.executeQuery()) {

                while (resultado.next()) {
                    int id = resultado.getInt("id");
                    String link = resultado.getString("link");
                    String origem = resultado.getString("plataforma_de_origem");
                    String data_vencimento = resultado.getString("data_limite");
                    double valor_milheiro_agencia = resultado.getDouble("valor_milheiro_agencia");
                    double percent_max = resultado.getDouble("percentual_MAX");
                    double percent_min = resultado.getDouble("percentual_MIN");

                    Compra_Boni obj = new Compra_Boni(
                            id, link, origem, percent_min, percent_max, valor_milheiro_agencia, data_vencimento
                    );
                    compras.add(obj);
                }
                System.out.println("[SISTEMA] Extração completa [2/3]\n" + "=".repeat(50));
            } catch (Exception e) {
                System.err.println("Erro ao extrair dados de compra bonificada!!\n[ERRO] " + e);
            }

            // [3/3] Adesões Bonificadas
            String sqlAdesao = "SELECT * FROM Verificar_Adesao_Boni;";
            System.out.println("[SISTEMA] extraindo dados de adesões bonificadas");
            try (PreparedStatement stmt = connection.prepareStatement(sqlAdesao); ResultSet resultado = stmt.executeQuery()) {

                while (resultado.next()) {
                    int id = resultado.getInt("id");
                    String link = resultado.getString("link");
                    String origem = resultado.getString("plataforma_de_origem");
                    String data_vencimento = resultado.getString("data_limite");
                    double valor_milheiro_origem = resultado.getDouble("valor_milheiro_origem");
                    int quantidade_milhas = resultado.getInt("quantidade_milhas");

                    Adesao_Boni obj = new Adesao_Boni(
                            id, link, origem, quantidade_milhas, data_vencimento
                    );
                    adesoes.add(obj);
                }
                System.out.println("[SISTEMA] Extração completa [3/3]\n" + "=".repeat(50));
            } catch (Exception e) {
                System.err.println("Erro ao extrair dados de adesão bonificada!!\n[ERRO] " + e);
            }

        } catch (SQLException e) {
            System.err.println("[ERRO] Falha ao conectar ao Banco_da_Millie:\n[ERRO] " + e);
        }
    }

    // Função de extração de dados de Cotações de dentro do banco de dados
    public static List<Cotacao> extrairCota_BD() {
        List<Cotacao> cotacoes = new ArrayList<>();

        try {
            Class.forName("com.mysql.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[ERRO FATAL] Driver JDBC não encontrado: " + e.getMessage());
            return cotacoes;
        }

        String url = getUrlConexao();
        String sql = "SELECT * FROM cotacoes;";

        try (Connection connection = DriverManager.getConnection(url); PreparedStatement stmt = connection.prepareStatement(sql); ResultSet resultado = stmt.executeQuery()) {

            while (resultado.next()) {
                int id = resultado.getInt("id");
                String plataforma = resultado.getString("plataforma");
                String agencia = resultado.getString("agencia");
                double valor_min = resultado.getDouble("valor_min");
                double valor_max = resultado.getDouble("valor_max");

                Cotacao obj = new Cotacao(id, plataforma, agencia, valor_min, valor_max);
                cotacoes.add(obj);
            }
        } catch (Exception e) {
            System.err.println("Erro ao extrair dados de cotações de milhas!!\n[ERRO] " + e);
        }
        return cotacoes;
    }

    // Função para avaliar melhores opções para cada passagem aérea
    private static boolean avaliarOpcao(String nomeOpcao, double preco_passagem,
            double preco_passagem_milhas, double milheiro_Opcao) {
        // Calculando valores chave para avaliação
        double preco_milheiro_passagem = (preco_passagem / preco_passagem_milhas) * 1000.0;
        double custo_opcao = (preco_passagem_milhas / 1000.0) * milheiro_Opcao;

        // Nota: Se o objetivo é gastar MENOS, a opção é recomendada quando custoOpcao < preco_passagem.
        boolean recomendada = custo_opcao < preco_passagem;
        String status = recomendada ? "Opção recomendada" : "Opção não recomendada";

        // impressão dos resultados no terminal / 
        // possível troca para tambem salvar dados em lista de passagens para enviar ao flutter
        System.out.printf("%s - %s%n\n", nomeOpcao, status);
        System.out.printf("Valor referência do milheiro na passagem %.2fn\n", preco_milheiro_passagem);
        System.out.printf("Valor utilizando %s do milheiro na passagem %.2fn\n", nomeOpcao, milheiro_Opcao);
        System.out.printf("Custo opcao %s = %.2f  |  Custo de referência = %.2f\n", nomeOpcao, custo_opcao, preco_passagem);
        System.out.println("=".repeat(50));

        return recomendada;
    }

    // Função para listar passagens e enviar para flutter
    public static void sendPassagens(
            List<GeckoTrips> trips,
            List<Passagem> lista_passagens,
            double valor_milheiro_transf,
            double valor_milheiro_compra,
            double valor_cota) {

        lista_passagens.clear();

        if (trips == null || trips.isEmpty()) {
            System.out.println("Nenhuma passagem encontrada.");
            FlutterBridge.devolverPassagens("[]");
            return;
        }

        for (GeckoTrips trip : trips) {

            if (trip == null || trip.getJourneys() == null) {
                continue;
            }

            for (GeckoJourneys journey : trip.getJourneys()) {

                if (journey == null || !journey.isAvailable()
                        || journey.getFares() == null) {
                    continue;
                }

                for (GeckoFares fare : journey.getFares()) {

                    if (fare == null || fare.getPointsOptions() == null) {
                        continue;
                    }

                    for (GeckoPointsOptions points : fare.getPointsOptions()) {

                        if (points == null) {
                            continue;
                        }

                        // Quantidade de milhas da passagem
                        double preco_passagem_milhas
                                = points.getDiscountedPoints() != null
                                && points.getDiscountedPoints() > 0
                                ? points.getDiscountedPoints()
                                : points.getPoints();
                        double preco_passagem_reais
                                = points.getTotalMoney() != null
                                && points.getTotalMoney().getAmount() != null
                                ? points.getTotalMoney().getAmount().doubleValue()
                                : 0.0;
                        if (preco_passagem_milhas <= 0) {
                            continue;
                        }

                        // Calculando os custos de cada estratégia
                        double preco_transf
                                = (preco_passagem_milhas * valor_milheiro_transf) / 1000.0;

                        double preco_compra
                                = (preco_passagem_milhas * valor_milheiro_compra) / 1000.0;

                        double preco_cota
                                = (preco_passagem_milhas * valor_cota) / 1000.0;

                        // Custos adicionais da passagem em milhas
                        double taxas = 0.0;

                        if (points.getTotalMoney() != null
                                && points.getTotalMoney().getAmount() != null) {
                            taxas = points.getTotalMoney().getAmount().doubleValue();
                        }

                        Passagem passagem = new Passagem(
                                points.getPassengerType(),
                                trip.getOrigin(),
                                trip.getDestination(),
                                preco_passagem_reais,
                                preco_transf + taxas,
                                preco_compra + taxas,
                                preco_cota + taxas,
                                journey.getDuration()
                        );

                        lista_passagens.add(passagem);
                    }
                }
            }
        }

        // Serialização para JSON
        JSONArray arrayJson = new JSONArray();

        for (Passagem p : lista_passagens) {
            try {
                JSONObject obj = new JSONObject();

                obj.put("agencia", p.getAgencia());
                obj.put("origem", p.getOrigem());
                obj.put("destino", p.getDestino());
                obj.put("valor_transf_boni", p.getValor_transf_boni());
                obj.put("valor_compra_boni", p.getValor_compra_boni());
                obj.put("valor_cotacao", p.getValor_cotacao());
                obj.put("duracao", p.getDuracao());

                arrayJson.put(obj);

            } catch (JSONException e) {
                System.err.println("Erro ao serializar Passagem: " + e.getMessage());
            }
        }

        FlutterBridge.devolverPassagens(arrayJson.toString());
    }

    public static synchronized void carregarVariaveisAmbiente(Context context) {
        if (context == null) {
            System.err.println("[ENV] Context nulo ao tentar carregar .env");
            return;
        }

        Properties properties = new Properties();
        try (InputStream inputStream = context.getAssets().open("env.proprieties")) {
            properties.load(inputStream);

            MY_API_KEY = properties.getProperty("GECKO_API_KEY", "").replace("\"", "").trim();
            USUARIO = properties.getProperty("USER", "").replace("\"", "").trim();
            SENHA = properties.getProperty("PASSWORD", "").replace("\"", "").trim();

            System.out.println("[ENV] Carregado com sucesso. GECKO_API_KEY vazia? " + MY_API_KEY.isEmpty()
                    + " | USER: " + USUARIO);
        } catch (Exception e) {
            System.err.println("[ENV] Falha ao abrir/ler assets/.env: " + e.getClass().getName() + " - " + e.getMessage());
            e.printStackTrace();
        }
    }
}
