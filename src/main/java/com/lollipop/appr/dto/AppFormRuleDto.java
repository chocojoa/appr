package com.lollipop.appr.dto;

import lombok.Data;

@Data
public class AppFormRuleDto {
    private Integer ruleId;
    private String formId;
    private String formNm;
    private Integer appOrder;
    private String approverType; // MY_DEPT_LEADER, PARENT_DEPT_LEADER
}
