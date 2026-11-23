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
// Minhas Classes de Objetos de transferência de dados (DTO)
import main.dto.GeckoItineraries;
import main.dto.GeckoOffers;
import main.dto.Gecko_Request;
import main.dto.Gecko_Response;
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
        if (workerIniciado) return;
        workerIniciado = true;
        System.out.println("Iniciando programa");
        // -------------------------------------------------------------------------------------------------
        // ===========================THREAD de Trabalho processamento PRINCIPAL ===========================
        // -------------------------------------------------------------------------------------------------
        Thread workerThread = new Thread(() -> {
            // Iteração contínua para aguardar start (standby) e execução do trabalho
            while(true){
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

                if (responseDTO == null || responseDTO.getData() == null || responseDTO.getData().getItineraries() == null) {
                    System.err.println("[ERRO] Aguardando novo comando...");
                    FlutterBridge.devolverPassagens("[]");
                    continue; // Volta para o início do loop e aguarda novo start
                }
                
                // Lista os resultados encontrados
                List<GeckoItineraries> itineraries = listItineraries(responseDTO.getData().getItineraries());
                // Identifica o itinerário de menor preço em dinheiro
                GeckoItineraries itinerary_menor_preco = encontraMenor(responseDTO.getData().getItineraries());
                // extraindo valor do itinerario mais barato
                double precoDinheiro = itinerary_menor_preco.getCheapestOffer().getTotal().getAmount();
                String moeda = itinerary_menor_preco.getCheapestOffer().getTotal().getCurrency();

                System.out.println("=".repeat(40) + "\nViagem mais econômica (Dinheiro)");
                System.out.println("Origem: " + itinerary_menor_preco.getOrigin());
                System.out.println("Destino: " + itinerary_menor_preco.getDestination());
                System.out.println("Duração: " + formatDuration(itinerary_menor_preco.getDuration()));
                System.out.println("Número de paradas: " + itinerary_menor_preco.getStopCount());
                System.out.println("Valor: " + moeda + " " + String.format("%.2f", precoDinheiro));

                // ====================================================================
                // CÁLCULO E COMPARAÇÃO DE MODALIDADES DE PAGAMENTO
                // ====================================================================
                // Estabelecendo valor da passagem mais barata
                double preco_passagem_barata = itinerary_menor_preco.getCheapestOffer().getTotal().getAmount();
                // Instanciando as listas de promoções no banco de dados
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
                if(!lista_transferencias.isEmpty()){
                    System.out.println("Tabela Transferencia Bonificada");
                    System.out.println("  id  |  Origem  |  Destino  |  Valor Mínimo  |  Valor Máximo  |");
                    for(Transferencia_Boni transferencia: lista_transferencias){
                        transferencia.printTransf();
                    }
                }else{System.out.println("Lista de transferencia bonificada vazia");}

                // Imprimindo Lista de Compra Bonificada
                if(!lista_compras.isEmpty()){
                    System.out.println("Tabela Compra Bonificada");
                    System.out.println("  id  |  Origem   |  Valor Mínimo  |  Valor Máximo  |");
                    for(Compra_Boni compra: lista_compras){
                        compra.printCompra();
                    }
                }else{System.out.println("Lista de compra bonificada vazia");}

                // Imprimindo Lista de Adesão Bonificada
                if(!lista_adesao.isEmpty()){
                    System.out.println("Tabela Adesao Bonificada");
                    System.out.println("  id  |  Origem  |  Destino  |  Valor Mínimo  |  Valor Máximo  |");
                    for(Adesao_Boni Adesao: lista_adesao){
                        Adesao.printAdesao();
                    }
                }else{System.out.println("Lista de adesao bonificada vazia");}

                // Imprimindo Lista de Cotações
                if(!lista_cotacoes.isEmpty()){
                    System.out.println("Tabela Cotacoes");
                    System.out.println("  id  |  Origem  |  Destino  |  Valor Mínimo  |  Valor Máximo  |");
                    for(Cotacao cota: lista_cotacoes){
                        cota.printCota();
                    }
                }else{System.out.println("Lista de cotacoes vazia");}


                System.out.println("[SISTEMA] Promoções e cotações extraidas com sucesso");

                //=============================================================================================================
                // Dados da passagem em milhas (simulação) *tal valor vem direto da pesquisa da gecko no site da smiles ou azul 
                double preco_passagem_milhas = 40000.0;
                //=============================================================================================================
                //Calculando valores chave
                
                // 1º Valor por milheiro na agencia de origem (transferencia bonificada)                
                double valor_milheiro_transf = 0.0;
                if(!lista_transferencias.isEmpty()){
                    int conta_promo = 0;
                    Transferencia_Boni maior_transf = lista_transferencias.get(0);
                    for(Transferencia_Boni transferencia:lista_transferencias){
                        if(transferencia.getDestino().equalsIgnoreCase("AZUL")){
                            maior_transf = transferencia;
                            conta_promo++;
                        }
                    } // selecionando somente valor da Azul para iniciar verificação
                    if(conta_promo>0){
                        for(Transferencia_Boni transferencia : lista_transferencias){
                            if(transferencia.getDestino().equalsIgnoreCase("AZUL")&&
                                (transferencia.getPercentMax()>maior_transf.getPercentMax())){
                                    maior_transf = transferencia;
                            }
                        }
                        // Cálculo do valor do milheiro por meio da promoção
                        valor_milheiro_transf = maior_transf.getValorMilhasOrigem()/(1+(maior_transf.getPercentMax()/100.0));

                        maior_transf.printTransf();
                        // Aprimorar para enviar dados ao flutter (identificando melhor opção)
                        boolean opcao_transf = avaliarOpcao(
                            "Transferência de pontos",
                            preco_passagem_barata,
                            preco_passagem_milhas,
                            valor_milheiro_transf
                        );
                        

                    }else{System.out.println("Não existe transferencias bonificadas para AZUL");}   
                }else{System.out.println("Não existe promoções de transferencia bonificada");}
                
                // 2º passo Valor por milheiro da compra bonificada
                double valor_milheiro_compra = 0.0;
                if(!lista_compras.isEmpty()){
                    int conta_promo = 0;
                    Compra_Boni maior_compra = lista_compras.get(0);
                    for(Compra_Boni compra: lista_compras){
                        if(compra.getOrigem().equalsIgnoreCase("AZUL"))
                            maior_compra = compra;
                            conta_promo++;
                    }// selecionar compras da azul
                    if(conta_promo >0){
                        for(Compra_Boni compra : lista_compras){
                            if(compra.getOrigem().equalsIgnoreCase("AZUL") && 
                                (compra.getPercentMax()>maior_compra.getPercentMax())){
                                    maior_compra = compra;      
                            }
                        }
                        // Cálculo do valor do milheiro por meio da promoção
                        valor_milheiro_compra = maior_compra.getValorMilhasOrigem()/(1+(maior_compra.getPercentMax()/100.0));

                        // Comparativo: Compra Bonificada
                        // Aprimorar para enviar dados ao flutter (identificando melhor opção)
                        maior_compra.printCompra();
                        boolean opcao_compra =avaliarOpcao(
                            "Compra bonificada de pontos",
                            preco_passagem_barata,
                            preco_passagem_milhas,
                            valor_milheiro_compra
                        );
                    }else{System.out.println("Não existe compra bonificada para AZUL");}
                }else{System.out.println("Não existe promoções de compra bonificada");}
                
                // Avaliando cotação
                Cotacao cota_azul = new Cotacao();
                if(!lista_cotacoes.isEmpty()){
                    int conta_cota = 0;
                    for(Cotacao cota: lista_cotacoes){
                        if(cota.getAgencia().equalsIgnoreCase("AZUL")){
                            cota_azul = cota;
                            conta_cota++;
                        }
                    }// selecionando dentro da lista apenas as cotações da azul
                    // Extração de cotação de milhas da companhia operadora da viagem
                    if(conta_cota>0){
                        for (Cotacao cota: lista_cotacoes) {
                            if(cota.getAgencia().equalsIgnoreCase("AZUL") && cota.getValorMin()<cota_azul.getValorMin()){
                                cota_azul = cota;
                            }
                        }
                        // Comparando com contacoes
                        // Aprimorar para enviar dados ao flutter (identificando melhor opção)
                        cota_azul.printCota();
                        boolean opcao_cota = avaliarOpcao(
                            "Compra via cotação",
                            preco_passagem_barata,
                            preco_passagem_milhas,
                            cota_azul.getValorMin()
                        );
                    }else{System.out.println("Não existe cotação para AZUL");}
                }else{System.out.println("Não existe lista de cotações no banco de dados.");}
                sendPassagens(
                    itineraries, 
                    lista_passagens, 
                    valor_milheiro_transf, 
                    valor_milheiro_compra,
                    cota_azul.getValorMin(),
                    preco_passagem_milhas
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
        // Garante que a chave carregada pelo AssetManager não está vazia antes de chamar a API
        if (MY_API_KEY == null || MY_API_KEY.isEmpty()) {
            System.err.println("[ERRO FATAL] MY_API_KEY não foi carregada do .env via AssetManager!");
            return null;
        }

        System.out.println("Estabelecendo Objeto de Request");
        // Instanciando Objetos de Request
        GeckoAPI geckoAPI = new GeckoAPI();
        Gecko_Request requestDto = new Gecko_Request();
        // Set Valores para Objetos Request
        setRequest(geckoAPI, requestDto);
        
        // Enviando Request para Gecko API
        System.out.println("Iniciando scraping...");
        Gecko_Response response = geckoAPI.extrairDados(MY_API_KEY, requestDto);
        
        if (response == null) {
            System.err.println("[ERRO] Resposta nula da API Gecko\n" + "=".repeat(40));
            return null;
        }

        // Imprimindo Resposta recebida do scraping de dados
        System.out.println("Request ID: " + response.getRequestId());
        System.out.println("Execution Time: " + response.getexecutionId());
        System.out.println("Not Found: " + response.getNotFound());
        if (response.getData() != null) {
            System.out.println("Link: " + response.getData().getUrl());
        }

        // 1. Verifica primeiro se a pesquisa simplesmente não encontrou voos
        if (Boolean.TRUE.equals(response.getNotFound())) {
            System.out.println("[AVISO] Nenhum resultado encontrado para a pesquisa.");
            return response;
        }

        // 2. Verifica se os dados e itinerários vieram preenchidos
        if (response.getData() != null && response.getData().getItineraries() != null) {
            System.out.println("[SISTEMA] Dados extraídos com sucesso:");
            System.out.println("Fonte de Pesquisa: " + response.getData().getSource());
            System.out.println("Tipo de Pesquisa: " + response.getData().getSearchType() + "\n" + "*=*".repeat(50));
            return response;
        }

        // 3. Caso contrário, houve falha na estrutura retornada
        System.err.println("[ERRO] Falha ao obter itinerários da API Gecko (resposta sem dados).\n" + "=".repeat(40));
        return null;
    }
    // Método para carregar as variáveis enviadas do flutter
    public static synchronized void setDadosPesquisa(String origem,
            String destino,
            String dataIda,
            String dataVolta,
            int adultos,
            int criancas,
            int bebes
        ){
        origemPesquisa = origem;
        destinoPesquisa = destino;
        dataIdaPesquisa = dataIda;
        dataVoltaPesquisa = dataVolta;
        adultosPesquisa = adultos;
        criancasPesquisa = criancas;
        bebesPesquisa = bebes;
        
    }
    // Função para estabelecer valores para a pesquisa de dados na GeckoAPI
    public static void setRequest(GeckoAPI geckoAPI, Gecko_Request requestDto){
        System.out.println("Estabelecendo Objeto de Request");

        System.out.println("Set Valores de Objeto Request\n" + "=".repeat(40));
            requestDto.setTarget("voegol.com.br");
            requestDto.setType("plp");
            requestDto.setFrom(origemPesquisa);
            requestDto.setTo(destinoPesquisa);
            requestDto.setDepartureDate(dataIdaPesquisa);
            requestDto.setReturnDate(dataVoltaPesquisa);
            requestDto.setNumAdults(adultosPesquisa);
            requestDto.setNumChildren(criancasPesquisa);
            requestDto.setNumInfants(bebesPesquisa);
    }
    // Função para Listagem de todos os itinerarios encontrados
    public static List<GeckoItineraries> listItineraries(List<GeckoItineraries> itineraries){
        if(itineraries != null){
            for(GeckoItineraries itinerary : itineraries){
                System.out.println("=".repeat(40));
                System.out.println("Companhia aérea GOL");
                System.out.println("Origem: " + itinerary.getOrigin());
                System.out.println("Destino: " + itinerary.getDestination());
                System.out.println("Duração: " + formatDuration(itinerary.getDuration()));

                for(GeckoOffers offer: itinerary.getGeckoOffers()){
                    System.out.print("Tipo de Tarifa: ");
                    switch (offer.getBrandId()) {
                        case "LI":
                            System.out.println("Light");
                            break;
                        case "CL":
                            System.out.println("Classic");
                            break;
                        case "FL":
                            System.out.println("Flex");
                            break;
                        default:
                            System.err.println("N/A");
                            break;
                    }
                    System.out.println("Moeda: " + offer.getTotal().getCurrency());
                    System.out.println("Preço: " + offer.getTotal().getAmount());
                    System.out.println("=".repeat(40));
                }
            }
            return itineraries;
        }else{
            System.out.println("A lista de itinerarios está vazia");
            return itineraries;
        }
    }
    // Método de formatação de datas dentro do código (String -> date time)
    public static String formatDuration(String isoDuration){
        Duration duration = Duration.parse(isoDuration);
        Long hours = duration.toHours();
        Long minutes = duration.toMinutes() %60;

        return hours + " H " + minutes + " Min";
    }
    // Função para encontrar o itinerário com menor valor dentre todos
    public static GeckoItineraries encontraMenor(List<GeckoItineraries> itineraries){
        GeckoItineraries itineraryBarato = null;
        double menorPreco = Double.MAX_VALUE;

        if(itineraries != null){
            for(GeckoItineraries itinerary : itineraries){
                double preco = itinerary.getCheapestOffer().getTotal().getAmount();
                if(preco < menorPreco){
                    menorPreco = preco;
                    itineraryBarato = itinerary;
                }
            }
            if(itineraryBarato != null){
                return  itineraryBarato;
            }
        }
        return null;
    }
    // Método de criação da conexão com o banco de dados.
    private static String getUrlConexao() {
        System.out.println("[DEBUG DB] HOST=" + HOST_TAILSCALE + " PORTA=" + PORTA + " BANCO=" + BANCO
                + " USER=" + USUARIO + " SENHA_VAZIA=" + (SENHA == null || SENHA.isEmpty()));
        return "jdbc:mariadb://100.79.171.116:3306/Banco_da_Millie?user=java_user&password=50BMG"
                + "&connectTimeout=20000"
                + "&socketTimeout=50000";
    }

    // Função de extração de dados de promoções de dentro do banco de dados
    public static void extrairPromo_BD(List<Transferencia_Boni> transferencias, List<Compra_Boni> compras, List<Adesao_Boni> adesoes) {
        System.out.println("[SISTEMA] construindo ponto de acesso...");

        try {
            Class.forName("org.mariadb.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[ERRO FATAL] Driver JDBC MariaDB não encontrado: " + e.getMessage());
            return;
        }

        String url = getUrlConexao();

        System.out.println("[SISTEMA] Conectando ao banco de dados Millie...");

        // Abre a conexão uma única vez e reutiliza nas 3 extrações
        try (Connection connection = DriverManager.getConnection(url)) {

            // [1/3] Transferências Bonificadas
            String sqlTransferencia = "SELECT * FROM Verificar_Transferencia_Boni;";
            System.out.println("[SISTEMA] extraindo dados de transferencias bonificadas");
            try (PreparedStatement stmt = connection.prepareStatement(sqlTransferencia);
                 ResultSet resultado = stmt.executeQuery()) {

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
            try (PreparedStatement stmt = connection.prepareStatement(sqlCompra);
                 ResultSet resultado = stmt.executeQuery()) {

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
            try (PreparedStatement stmt = connection.prepareStatement(sqlAdesao);
                 ResultSet resultado = stmt.executeQuery()) {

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
            Class.forName("org.mariadb.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[ERRO FATAL] Driver JDBC MariaDB não encontrado: " + e.getMessage());
            return cotacoes;
        }

        String url = getUrlConexao();
        String sql = "SELECT * FROM cotacoes;";

        try (Connection connection = DriverManager.getConnection(url);
             PreparedStatement stmt = connection.prepareStatement(sql);
             ResultSet resultado = stmt.executeQuery()) {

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
            double preco_milheiro_passagem = (preco_passagem/preco_passagem_milhas)*1000.0;
            double custo_opcao = (preco_passagem_milhas/1000.0) * milheiro_Opcao;
            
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
        List<GeckoItineraries> itineraries, 
        List<Passagem> lista_passagens, 
        double valor_milheiro_transf, 
        double valor_milheiro_compra, 
        double valor_cota, 
        double preco_passagem_milhas){
            lista_passagens.clear(); 
            // por equanto preco passagem milhas é constante
            double preco_transf = 0.0;              
            double preco_compra = 0.0;
            double preco_cota = 0.0;
            for (GeckoItineraries itinerario : itineraries) {
                for (GeckoOffers offer : itinerario.getGeckoOffers()) {
                    // O preco da passagem em milhas depois será retirado em cada oferta de itinerário
                    preco_transf = (preco_passagem_milhas * valor_milheiro_transf)/1000.0;
                    preco_compra = (preco_passagem_milhas * valor_milheiro_compra)/1000.0;
                    preco_cota = (preco_passagem_milhas * valor_cota)/1000.0;
                    Passagem passagem = new Passagem("GOL", itinerario.getOrigin(),itinerario.getDestination(), 
                    offer.getTotal().getAmount(),preco_transf, preco_compra, preco_cota, itinerario.getDuration());
                    lista_passagens.add(passagem);
                }
            }
            JSONArray arrayJson = new JSONArray();
            for (Passagem p : lista_passagens) {
                try {
                    JSONObject obj = new JSONObject();
                    obj.put("agencia", p.getAgencia());
                    obj.put("origem", p.getOrigem());
                    obj.put("destino", p.getDestino());
                    obj.put("valor_original", p.getValor_original());
                    obj.put("valor_transf_boni", p.getValor_transf_boni());
                    obj.put("valor_compra_boni", p.getValor_compra_boni());
                    obj.put("valor_cotacao", p.getValor_cotacao());
                    obj.put("duracao", p.getDuracao());
                    arrayJson.put(obj);
                } catch (JSONException e) {
                    System.err.println("Erro ao serializar Passagem para JSON: " + e.getMessage());
                }
            }
            String jsonFinal = arrayJson.toString();
            FlutterBridge.devolverPassagens(jsonFinal); 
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

