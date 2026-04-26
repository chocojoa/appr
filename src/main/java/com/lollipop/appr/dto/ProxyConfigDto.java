package com.lollipop.appr.dto;

public class ProxyConfigDto {
    private Integer configId;
    private String absenteeId;
    private String proxyId;
    private String startDt;
    private String endDt;
    private String useYn;

    private String proxyNm; // UI 표시용

    public Integer getConfigId() {
        return configId;
    }

    public void setConfigId(Integer configId) {
        this.configId = configId;
    }

    public String getAbsenteeId() {
        return absenteeId;
    }

    public void setAbsenteeId(String absenteeId) {
        this.absenteeId = absenteeId;
    }

    public String getProxyId() {
        return proxyId;
    }

    public void setProxyId(String proxyId) {
        this.proxyId = proxyId;
    }

    public String getStartDt() {
        return startDt;
    }

    public void setStartDt(String startDt) {
        this.startDt = startDt;
    }

    public String getEndDt() {
        return endDt;
    }

    public void setEndDt(String endDt) {
        this.endDt = endDt;
    }

    public String getUseYn() {
        return useYn;
    }

    public void setUseYn(String useYn) {
        this.useYn = useYn;
    }

    public String getProxyNm() {
        return proxyNm;
    }

    public void setProxyNm(String proxyNm) {
        this.proxyNm = proxyNm;
    }
}
