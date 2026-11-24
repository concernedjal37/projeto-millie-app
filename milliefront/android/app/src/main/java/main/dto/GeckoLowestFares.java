package main.dto;

import java.math.BigDecimal;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoLowestFares {

    private String date;
    private BigDecimal totalLowFareAmount;
    private BigDecimal totalLowFarePoints;

    // Getterss e Setters
    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public BigDecimal getTotalLowFareAmount() {
        return totalLowFareAmount;
    }

    public void setTotalLowFareAmount(BigDecimal totalLowFareAmount) {
        this.totalLowFareAmount = totalLowFareAmount;
    }

    public BigDecimal getTotalLowFarePoints() {
        return totalLowFarePoints;
    }

    public void setTotalLowFarePoints(BigDecimal totalLowFarePoints) {
        this.totalLowFarePoints = totalLowFarePoints;
    }
}
