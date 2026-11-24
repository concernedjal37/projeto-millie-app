package main.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoCheapestFare {

    private String key;
    private GeckoTotal total;

    //Getters e Setters
    public String getKey() {
        return key;
    }

    public void setKey(String key) {
        this.key = key;
    }

    public GeckoTotal getTotal() {
        return total;
    }

    public void setTotal(GeckoTotal total) {
        this.total = total;
    }
}
