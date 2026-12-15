package main.dto;

import java.math.BigDecimal;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoFareInformation {

    private BigDecimal lowestAmount;
    private BigDecimal highestAmount;
    private Integer lowestPoints;
    private Integer highestPoints;

    public BigDecimal getLowestAmount() {
        return lowestAmount;
    }

    public void setLowestAmount(BigDecimal lowestAmount) {
        this.lowestAmount = lowestAmount;
    }

    public BigDecimal getHighestAmount() {
        return highestAmount;
    }

    public void setHighestAmount(BigDecimal highestAmount) {
        this.highestAmount = highestAmount;
    }

    public Integer getLowestPoints() {
        return lowestPoints;
    }

    public void setLowestPoints(Integer lowestPoints) {
        this.lowestPoints = lowestPoints;
    }

    public Integer getHighestPoints() {
        return highestPoints;
    }

    public void setHighestPoints(Integer highestPoints) {
        this.highestPoints = highestPoints;
    }
}
