package com.lollipop.appr.controller;

import com.lollipop.appr.dto.ProxyConfigDto;
import com.lollipop.appr.dto.UserDto;
import com.lollipop.appr.service.AppService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/mypage")
public class MyPageController {

    private final AppService appService;

    public MyPageController(AppService appService) {
        this.appService = appService;
    }

    @GetMapping("/proxy")
    public String proxy(HttpSession session, Model model) {
        UserDto currentUser = (UserDto) session.getAttribute("currentUser");
        model.addAttribute("proxies", appService.getProxyConfigs(currentUser.getUserId()));
        model.addAttribute("users", appService.getUserList());
        return "mypage/proxy";
    }

    @PostMapping("/proxy/add")
    public String addProxy(@ModelAttribute ProxyConfigDto configDto, HttpSession session) {
        UserDto currentUser = (UserDto) session.getAttribute("currentUser");
        if (currentUser != null) {
            configDto.setAbsenteeId(currentUser.getUserId());
            // <input type="date">는 yyyy-MM-dd만 전송 → DATETIME 컬럼에 맞게 시간 보정
            if (configDto.getStartDt() != null && configDto.getStartDt().length() == 10) {
                configDto.setStartDt(configDto.getStartDt() + " 00:00:00");
            }
            if (configDto.getEndDt() != null && configDto.getEndDt().length() == 10) {
                configDto.setEndDt(configDto.getEndDt() + " 23:59:59");
            }
            appService.addProxyConfig(configDto);
        }
        return "redirect:/mypage/proxy";
    }

    @PostMapping("/proxy/disable")
    public String disableProxy(@RequestParam Integer configId) {
        appService.disableProxyConfig(configId);
        return "redirect:/mypage/proxy";
    }
}
