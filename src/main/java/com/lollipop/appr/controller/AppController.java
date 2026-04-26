package com.lollipop.appr.controller;

import com.lollipop.appr.dto.AppDocDto;
import com.lollipop.appr.dto.UserDto;
import com.lollipop.appr.dto.AppLineDto;
import com.lollipop.appr.service.AppService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@Controller
@RequestMapping("/appr")
public class AppController {

    private final AppService appService;

    public AppController(AppService appService) {
        this.appService = appService;
    }

    @ModelAttribute("currentUser")
    public UserDto currentUser(HttpSession session) {
        return (UserDto) session.getAttribute("currentUser");
    }

    @GetMapping("/login")
    public String loginForm(Model model) {
        model.addAttribute("users", appService.getUserList());
        return "appr/login";
    }

    @PostMapping("/login")
    public String loginSubmit(@RequestParam String userId, HttpSession session) {
        UserDto user = appService.getUserById(userId);
        session.setAttribute("currentUser", user);
        return "redirect:/appr/list";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/appr/login";
    }

    @GetMapping("/api/default-approvers")
    @ResponseBody
    public List<UserDto> getDefaultApprovers(@RequestParam String formId, @RequestParam String drafterId) {
        return appService.getDefaultApprovers(formId, drafterId);
    }

    @GetMapping("/list")
    public String list(@RequestParam(defaultValue = "pending") String type, HttpSession session, Model model) {
        UserDto currentUser = (UserDto) session.getAttribute("currentUser");
        model.addAttribute("docList", appService.getDocListByType(type, currentUser));
        model.addAttribute("currentType", type);
        return "appr/list";
    }

    @GetMapping("/detail")
    public String detail(@RequestParam String docId, Model model) {
        model.addAttribute("doc", appService.getDocDetail(docId));
        List<AppLineDto> lines = appService.getAppLine(docId);
        model.addAttribute("appLines", lines);
        
        // 현재 결재 차례 계산 (상태가 WAIT인 가장 빠른 순서)
        int currentAppOrder = -1;
        boolean canApprove = false;
        UserDto currentUser = (UserDto) model.getAttribute("currentUser");
        
        for (AppLineDto line : lines) {
            if ("WAIT".equals(line.getAppStatus())) {
                currentAppOrder = line.getAppOrder();
                if (currentUser != null) {
                    canApprove = appService.canApprove(currentUser.getUserId(), line.getApproverId());
                }
                break;
            }
        }
        model.addAttribute("currentAppOrder", currentAppOrder);
        model.addAttribute("canApprove", canApprove);
        
        return "appr/detail";
    }

    @GetMapping("/draft")
    public String draftForm(Model model) {
        model.addAttribute("forms", appService.getFormList());
        model.addAttribute("users", appService.getUserList());
        return "appr/draft";
    }

    @PostMapping("/draft")
    public String draftSubmit(
            @ModelAttribute AppDocDto docDto,
            @RequestParam(value = "approverIds", required = false) String[] approverIds
    ) {
        if (approverIds == null || approverIds.length == 0) {
            throw new IllegalArgumentException("결재자를 선택해야 합니다.");
        }
        for (String approverId : approverIds) {
            if (approverId.equals(docDto.getDrafterId())) {
                throw new IllegalArgumentException("기안자 본인은 결재자로 지정할 수 없습니다.");
            }
        }
        appService.draft(docDto, Arrays.asList(approverIds));
        return "redirect:/appr/list";
    }

    @PostMapping("/process")
    public String processApproval(
            @RequestParam Long lineId,
            @RequestParam String docId,
            @RequestParam String status,
            @RequestParam(required = false) String comment,
            @RequestParam String actualAppId // 편의상 UI에서 현재 접속자라고 가정하고 보냄
    ) {
        appService.processApproval(lineId, docId, status, comment, actualAppId);
        return "redirect:/appr/detail?docId=" + docId;
    }
}
