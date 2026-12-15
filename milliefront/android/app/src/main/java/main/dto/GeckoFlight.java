package main.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoFlight {

    private String carrierCode;
    private String flightNumber;
    private String operatedBy;
    private String equipamentName;
    private String equipamentType;

    // Getters e Setters
    public String getCarrierCode() {
        return carrierCode;
    }

    public void setCarrierCode(String carrierCode) {
        this.carrierCode = carrierCode;
    }

    public String getFlightNumber() {
        return flightNumber;
    }

    public void setFlightNumber(String flightNumber) {
        this.flightNumber = flightNumber;
    }

    public String getOperatedBy() {
        return operatedBy;
    }

    public void setOperatedBy(String operatedBy) {
        this.operatedBy = operatedBy;
    }

    public String getEquipamentName() {
        return equipamentName;
    }

    public void setEquipamentName(String equipamentName) {
        this.equipamentName = equipamentName;
    }

    public String getEquipamentType() {
        return equipamentType;
    }

    public void setEquipamentType(String equipamentType) {
        this.equipamentType = equipamentType;
    }
}
