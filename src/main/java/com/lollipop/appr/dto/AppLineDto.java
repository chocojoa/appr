package com.lollipop.appr.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class AppLineDto {
    private Long lineId;
    private String docId;
    private String approverId;
    private String actualAppId;
    private Integer appOrder;
    private String appStatus; // WAIT, APPROVE, REJECT
    private String isProxy;
    private LocalDateTime processDt;
    private String appComment;
    
    // 조인 결과용
    private String approverNm;
    private String positionNm;
    private String actualAppNm; // 대결 처리 시 실제 결재자 이름
}
