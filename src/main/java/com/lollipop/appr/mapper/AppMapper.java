package com.lollipop.appr.mapper;

import com.lollipop.appr.dto.AppDocDto;
import com.lollipop.appr.dto.AppLineDto;
import com.lollipop.appr.dto.AppFormDto;
import com.lollipop.appr.dto.UserDto;
import com.lollipop.appr.dto.AppFormRuleDto;
import com.lollipop.appr.dto.ProxyConfigDto;
import org.apache.ibatis.annotations.Mapper;
import java.util.List;

@Mapper
public interface AppMapper {
    List<AppDocDto> selectDocList();
    AppDocDto selectDocById(String docId);
    List<AppLineDto> selectAppLineByDocId(String docId);
    
    void insertDoc(AppDocDto doc);
    void insertAppLine(AppLineDto line);
    
    void updateAppLineStatus(AppLineDto line);
    void updateDocStatus(AppDocDto doc);
    
    List<AppFormDto> selectFormList();
    List<UserDto> selectUserList();
    UserDto selectUserById(String userId);

    List<AppDocDto> selectDocListByType(@org.apache.ibatis.annotations.Param("type") String type, @org.apache.ibatis.annotations.Param("userId") String userId);

    int selectTodayDocSeq(String prefix);

    List<com.lollipop.appr.dto.AppFormRuleDto> selectFormRuleByFormId(String formId);
    String selectDeptCdByUserId(String userId);
    String selectLeaderIdByDeptCd(String deptCd);
    String selectParentDeptCdByDeptCd(String deptCd);

    // Rule 설정
    List<AppFormRuleDto> selectAllFormRules();
    void insertFormRule(AppFormRuleDto ruleDto);
    void deleteFormRule(Integer ruleId);

    // Proxy 설정
    int checkProxy(@org.apache.ibatis.annotations.Param("proxyId") String proxyId, @org.apache.ibatis.annotations.Param("absenteeId") String absenteeId);
    List<ProxyConfigDto> selectProxyConfigByAbsenteeId(String absenteeId);
    void insertProxyConfig(ProxyConfigDto configDto);
    void updateProxyConfigUseYn(@org.apache.ibatis.annotations.Param("configId") Integer configId, @org.apache.ibatis.annotations.Param("useYn") String useYn);
}
