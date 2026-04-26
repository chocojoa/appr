package com.lollipop.appr.dto;

import lombok.Data;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Data
public class AppDocDto {
    private String docId;
    private String formId;
    private String drafterId;
    private String title;
    private String content;
    private String docStatus; // WAIT, ING, DONE, REJECT
    private LocalDateTime regDt;
    
    // 조인 결과용
    private String drafterNm;
    private String formNm;

    public String getRegDtStr() {
        if (regDt == null) return "";
        return regDt.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
    }
}
