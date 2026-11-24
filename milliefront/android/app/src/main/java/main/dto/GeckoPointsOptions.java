package main.dto;

import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoPointsOptions {

    public String passengerType;
    public Integer amountLevel;
    public Integer points;
    public Integer discountedPoints;
    public GeckoTotal fareMoney;
    public GeckoTotal taxesAndFees;
    public GeckoTotal convenienceFee;
    public GeckoTotal totalMoney;

    // Getters e Setters
    public String getPassengerType() {
        return passengerType;
    }

    public void setPassengerType(String passengerType) {
        this.passengerType = passengerType;
    }

    public Integer getAmountLevel() {
        return amountLevel;
    }

    public void setAmountLevel(Integer amountLevel) {
        this.amountLevel = amountLevel;
    }

    public Integer getPoints() {
        return points;
    }

    public void setPoints(Integer points) {
        this.points = points;
    }

    public Integer getDiscountedPoints() {
        return discountedPoints;
    }

    public void setDiscountedPoints(Integer discountedPoints) {
        this.discountedPoints = discountedPoints;
    }

    public GeckoTotal getFareMoney() {
        return fareMoney;
    }

    public void setFareMoney(GeckoTotal fareMoney) {
        this.fareMoney = fareMoney;
    }

    public GeckoTotal getTaxesAndFees() {
        return taxesAndFees;
    }

    public void setTaxesAndFees(GeckoTotal taxesAndFees) {
        this.taxesAndFees = taxesAndFees;
    }

    public GeckoTotal getConvenienceFee() {
        return convenienceFee;
    }

    public void setConvenienceFee(GeckoTotal convenienceFee) {
        this.convenienceFee = convenienceFee;
    }

    public GeckoTotal getTotalMoney() {
        return totalMoney;
    }

    public void setTotalMoney(GeckoTotal totalMoney) {
        this.totalMoney = totalMoney;
    }
}
