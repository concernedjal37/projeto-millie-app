package main.dto;

import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class GeckoFlexibleDays {

    private String origin;
    private String destination;
    private List<GeckoLowestFares> lowestFares;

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

    public List<GeckoLowestFares> getLowestFares() {
        return lowestFares;
    }

    public void setLowestFares(List<GeckoLowestFares> lowestFares) {
        this.lowestFares = lowestFares;
    }
}
