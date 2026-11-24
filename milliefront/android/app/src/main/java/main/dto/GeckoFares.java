package main.dto;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoFares {

    private String key;
    private GeckoProductClass productClass;
    private String classOfService;
    private String cabin;
    private Boolean lowestFare;
    private Boolean recommended;
    private GeckoTotal total;
    private List<GeckoPointsOptions> pointsOptions;

    //Getters e Setters
    public String getKey() {
        return key;
    }

    public void setKey(String key) {
        this.key = key;
    }

    public GeckoProductClass getProductClass() {
        return productClass;
    }

    public void setProductClass(GeckoProductClass productClass) {
        this.productClass = productClass;
    }

    public String getClassOfService() {
        return classOfService;
    }

    public void setClassOfService(String classOfService) {
        this.classOfService = classOfService;
    }

    public String getCabin() {
        return cabin;
    }

    public void setCabin(String cabin) {
        this.cabin = cabin;
    }

    public Boolean isLowestFare() {
        return lowestFare;
    }

    public void setLowestFare(Boolean lowestFare) {
        this.lowestFare = lowestFare;
    }

    public Boolean isRecommended() {
        return recommended;
    }

    public void setRecommended(Boolean recommended) {
        this.recommended = recommended;
    }

    public GeckoTotal getTotal() {
        return total;
    }

    public void setTotal(GeckoTotal total) {
        this.total = total;
    }

    public List<GeckoPointsOptions> getPointsOptions() {
        return pointsOptions;
    }

    public void setPointsOptions(List<GeckoPointsOptions> pointsOptions) {
        this.pointsOptions = pointsOptions;
    }
}
