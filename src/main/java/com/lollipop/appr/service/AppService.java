package com.lollipop.appr.service;

import com.lollipop.appr.dto.AppDocDto;
import com.lollipop.appr.dto.AppLineDto;
import com.lollipop.appr.dto.AppFormDto;
import com.lollipop.appr.dto.AppFormRuleDto;
import com.lollipop.appr.dto.ProxyConfigDto;
import com.lollipop.appr.dto.UserDto;
import com.lollipop.appr.mapper.AppMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

@Service
public class AppService {


    private final AppMapper appMapper;

    public AppService(AppMapper appMapper) {
        this.appMapper = appMapper;
    }

    public List<AppDocDto> getDocListByType(String type, UserDto currentUser) {
        if (currentUser == null) {
            return appMapper.selectDocList();
        }
        // 추후 MyBatis 매퍼에서 type에 따라 분기처리 (draft, pending, done, all)
        return appMapper.selectDocListByType(type, currentUser.getUserId());
    }

    public List<AppDocDto> getDocList() {
        return appMapper.selectDocList();
    }

    public AppDocDto getDocDetail(String docId) {
        return appMapper.selectDocById(docId);
    }

    public List<AppLineDto> getAppLine(String docId) {
        return appMapper.selectAppLineByDocId(docId);
    }

    public List<AppFormDto> getFormList() {
        return appMapper.selectFormList();
    }

    public List<UserDto> getUserList() {
        return appMapper.selectUserList();
    }

    public UserDto getUserById(String userId) {
        return appMapper.selectUserById(userId);
    }

    public boolean canApprove(String userId, String approverId) {
        if (userId == null || approverId == null) return false;
        if (userId.equals(approverId)) return true;
        return appMapper.checkProxy(userId, approverId) > 0;
    }

    public List<UserDto> getDefaultApprovers(String formId, String drafterId) {
        List<AppFormRuleDto> rules = appMapper.selectFormRuleByFormId(formId);
        List<UserDto> approvers = new ArrayList<>();

        String currentDeptCd = appMapper.selectDeptCdByUserId(drafterId);

        for (AppFormRuleDto rule : rules) {
            String targetLeaderId = null;
            if ("MY_DEPT_LEADER".equals(rule.getApproverType())) {
                targetLeaderId = appMapper.selectLeaderIdByDeptCd(currentDeptCd);
            } else if ("PARENT_DEPT_LEADER".equals(rule.getApproverType())) {
                String parentDeptCd = appMapper.selectParentDeptCdByDeptCd(currentDeptCd);
                if (parentDeptCd != null) {
                    targetLeaderId = appMapper.selectLeaderIdByDeptCd(parentDeptCd);
                }
            }

            final String leaderId = targetLeaderId;
            if (leaderId != null
                    && approvers.stream().noneMatch(u -> u.getUserId().equals(leaderId))) {
                UserDto leader = appMapper.selectUserById(leaderId);
                if (leader != null) {
                    approvers.add(leader);
                }
            }
        }
        return approvers;
    }

    @Transactional
    public void draft(AppDocDto docDto, List<String> approverIds) {
        String today = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        int seq = appMapper.selectTodayDocSeq("DOC-" + today + "-%") + 1;
        String docId = String.format("DOC-%s-%03d", today, seq);
        docDto.setDocId(docId);
        
        // 문서 상신 (기본 상태 WAIT)
        appMapper.insertDoc(docDto);
        
        // 결재선 지정 (선택된 결재자들을 순서대로)
        int order = 1;
        for (String approverId : approverIds) {
            AppLineDto lineDto = new AppLineDto();
            lineDto.setDocId(docId);
            lineDto.setApproverId(approverId);
            lineDto.setAppOrder(order++);
            appMapper.insertAppLine(lineDto);
        }
    }

    @Transactional
    public void processApproval(Long lineId, String docId, String status, String comment, String actualAppId) {
        // 결재선 상태 업데이트 (APPROVE or REJECT)
        AppLineDto lineDto = new AppLineDto();
        lineDto.setLineId(lineId);
        lineDto.setAppStatus(status);
        lineDto.setAppComment(comment);
        lineDto.setActualAppId(actualAppId);

        // 원 결재자와 실제 결재자가 다르면 대결(IS_PROXY = 'Y')로 처리
        List<AppLineDto> lines = appMapper.selectAppLineByDocId(docId);
        for (AppLineDto l : lines) {
            if (l.getLineId().equals(lineId)) {
                if (actualAppId != null && !actualAppId.equals(l.getApproverId())) {
                    lineDto.setIsProxy("Y");
                } else {
                    lineDto.setIsProxy("N");
                }
                break;
            }
        }

        appMapper.updateAppLineStatus(lineDto);
        
        AppDocDto docDto = new AppDocDto();
        docDto.setDocId(docId);
        
        if ("REJECT".equals(status)) {
            // 반려인 경우 문서 전체를 반려 상태로 변경
            docDto.setDocStatus("REJECT");
            appMapper.updateDocStatus(docDto);
        } else if ("APPROVE".equals(status)) {
            // 승인인 경우, 다음 결재자가 있는지 확인
            List<AppLineDto> updatedLines = appMapper.selectAppLineByDocId(docId);
            boolean allApproved = true;
            for (AppLineDto line : updatedLines) {
                if (!"APPROVE".equals(line.getAppStatus())) {
                    allApproved = false;
                    break;
                }
            }
            
            // 모두 승인되었으면 문서를 완료(DONE)로 변경
            if (allApproved) {
                docDto.setDocStatus("DONE");
                appMapper.updateDocStatus(docDto);
            } else {
                // 문서 상태를 진행중(ING)으로 변경
                docDto.setDocStatus("ING");
                appMapper.updateDocStatus(docDto);
            }
        }
    }
    // Admin Rule 관리
    public List<AppFormRuleDto> getAllFormRules() {
        return appMapper.selectAllFormRules();
    }

    @Transactional
    public void addFormRule(AppFormRuleDto ruleDto) {
        appMapper.insertFormRule(ruleDto);
    }

    @Transactional
    public void deleteFormRule(Integer ruleId) {
        appMapper.deleteFormRule(ruleId);
    }

    // Proxy 관리
    public List<ProxyConfigDto> getProxyConfigs(String absenteeId) {
        return appMapper.selectProxyConfigByAbsenteeId(absenteeId);
    }

    @Transactional
    public void addProxyConfig(ProxyConfigDto configDto) {
        appMapper.insertProxyConfig(configDto);
    }

    @Transactional
    public void disableProxyConfig(Integer configId) {
        appMapper.updateProxyConfigUseYn(configId, "N");
    }
}
