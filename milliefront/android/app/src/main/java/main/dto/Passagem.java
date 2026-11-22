package main.dto; // Ajuste o package conforme a pasta onde o arquivo está salvo

import java.util.HashMap;
import java.util.Map;

public class Passagem {
    private String agencia;
    private String origem;
    private String destino;
    private double valor_original;
    private double valor_transf_boni;
    private double valor_compra_boni;
    private double valor_cotacao;
    private String duracao;

    // Construtor vazio (padrão)
    public Passagem() {
    }

    // Construtor completo
    public Passagem(String agencia, String origem, String destino, double valor_original,
                    double valor_transf_boni, double valor_compra_boni, double valor_cotacao, String duracao) {
        this.agencia = agencia;
        this.origem = origem;
        this.destino = destino;
        this.valor_original = valor_original;
        this.valor_transf_boni = valor_transf_boni;
        this.valor_compra_boni = valor_compra_boni;
        this.valor_cotacao = valor_cotacao;
        this.duracao = duracao;
    }

    // Converte o objeto em Map para retornar diretamente pelo MethodChannel do Flutter
    public Map<String, Object> toMap() {
        Map<String, Object> map = new HashMap<>();
        map.put("agencia", agencia);
        map.put("origem", origem);
        map.put("destino", destino);
        map.put("valor_original", valor_original);
        map.put("valor_transf_boni", valor_transf_boni);
        map.put("valor_compra_boni", valor_compra_boni);
        map.put("valor_cotacao", valor_cotacao);
        map.put("duracao", duracao);
        return map;
    }

    // Getters e Setters
    public String getAgencia() {
        return agencia;
    }

    public void setAgencia(String agencia) {
        this.agencia = agencia;
    }

    public String getOrigem() {
        return origem;
    }

    public void setOrigem(String origem) {
        this.origem = origem;
    }

    public String getDestino() {
        return destino;
    }

    public void setDestino(String destino) {
        this.destino = destino;
    }

    public double getValor_original() {
        return valor_original;
    }

    public void setValor_original(double valor_original) {
        this.valor_original = valor_original;
    }

    public double getValor_transf_boni() {
        return valor_transf_boni;
    }

    public void setValor_transf_boni(double valor_transf_boni) {
        this.valor_transf_boni = valor_transf_boni;
    }

    public double getValor_compra_boni() {
        return valor_compra_boni;
    }

    public void setValor_compra_boni(double valor_compra_boni) {
        this.valor_compra_boni = valor_compra_boni;
    }

    public double getValor_cotacao() {
        return valor_cotacao;
    }

    public void setValor_cotacao(double valor_cotacao) {
        this.valor_cotacao = valor_cotacao;
    }

    public String getDuracao() {
        return duracao;
    }

    public void setDuracao(String duracao) {
        this.duracao = duracao;
    }
}