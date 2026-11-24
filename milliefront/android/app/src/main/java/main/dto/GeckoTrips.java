package main.dto;

import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoTrips {

    private String id;
    private Integer position;
    private String origin;
    private String destination;
    private String date;
    private String currency;
    private String flightType;
    private String region;
    private GeckoFareInformation fareInformation;
    private Integer totalResults;
    private List<GeckoJourneys> journeys;

    // Getters e Setters
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public Integer getPosition() {
        return position;
    }

    public void setPosition(Integer position) {
        this.position = position;
    }

    public String getOrigin() {
        return origin;
    }

    public void setOrigin(String origin) {
        this.origin = origin;
    }

    public String getDestination() {
        return destination;
    }

    public void setDestination(String destination) {
        this.destination = destination;
    }

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public String getCurrency() {
        return currency;
    }

    public void setCurrency(String currency) {
        this.currency = currency;
    }

    public String getFlightType() {
        return flightType;
    }

    public void setFlightType(String flightType) {
        this.flightType = flightType;
    }

    public String getRegion() {
        return region;
    }

    public void setRegion(String region) {
        this.region = region;
    }

    public GeckoFareInformation getFareInformation() {
        return fareInformation;
    }

    public void setFareInformation(GeckoFareInformation fareInformation) {
        this.fareInformation = fareInformation;
    }

    public Integer getTotalResults() {
        return totalResults;
    }

    public void setTotalResults(Integer totalResults) {
        this.totalResults = totalResults;
    }

    public List<GeckoJourneys> getJourneys() {
        return journeys;
    }

    public void setJourneys(List<GeckoJourneys> journeys) {
        this.journeys = journeys;
    }
}
