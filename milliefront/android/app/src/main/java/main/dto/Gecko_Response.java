package main.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public class Gecko_Response {

    private String requestId;
    private String executionId;
    private GeckoData data;

    // Getters e Setters
    public String getRequestId() {
        return requestId;
    }

    public void setRequestId(String requestId) {
        this.requestId = requestId;
    }

    public String getExecutionId() {
        return executionId;
    }

    public void setExcutionId(String executionId) {
        this.executionId = executionId;
    }

    public GeckoData getData() {
        return data;
    }

    public void setData(GeckoData data) {
        this.data = data;
    }
}
