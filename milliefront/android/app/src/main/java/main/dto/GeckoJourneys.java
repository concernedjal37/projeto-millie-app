package main.dto;

import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoJourneys {

    private Integer position;
    private String id;
    private String journeyKey;
    private String origin;
    private String destination;
    private String departure;
    private String arrival;
    private Integer stopsCount;
    private boolean available;
    private String duration;

    private List<GeckoSegments> segments;
    private List<GeckoFares> fares;

    private GeckoCheapestFare cheapestFare;

    // Getters e Setters
    public Integer getPosition() {
        return position;
    }

    public void setPosition(Integer position) {
        this.position = position;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getJourneyKey() {
        return journeyKey;
    }

    public void setJourneyKey(String journeyKey) {
        this.journeyKey = journeyKey;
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

    public String getDeparture() {
        return departure;
    }

    public void setDeparture(String departure) {
        this.departure = departure;
    }

    public String getArrival() {
        return arrival;
    }

    public void setArrival(String arrival) {
        this.arrival = arrival;
    }

    public Integer getStopsCount() {
        return stopsCount;
    }

    public void setStopsCount(Integer stopsCount) {
        this.stopsCount = stopsCount;
    }

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean available) {
        this.available = available;
    }

    public String getDuration() {
        return duration;
    }

    public void setDuration(String duration) {
        this.duration = duration;
    }

    public List<GeckoSegments> getSegments() {
        return segments;
    }

    public void setSegments(List<GeckoSegments> segments) {
        this.segments = segments;
    }

    public List<GeckoFares> getFares() {
        return fares;
    }

    public void setFares(List<GeckoFares> fares) {
        this.fares = fares;
    }

    public GeckoCheapestFare getCheapestFare() {
        return cheapestFare;
    }

    public void setCheapestFare(GeckoCheapestFare cheapestFare) {
        this.cheapestFare = cheapestFare;
    }
}
