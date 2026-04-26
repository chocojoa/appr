package com.lollipop.appr.controller;

import com.lollipop.appr.dto.AppFormRuleDto;
import com.lollipop.appr.service.AppService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
@RequestMapping("/admin")
public class AdminController {

    private final AppService appService;

    public AdminController(AppService appService) {
        this.appService = appService;
    }

    @GetMapping("/rules")
    public String rules(Model model) {
        model.addAttribute("rules", appService.getAllFormRules());
        model.addAttribute("forms", appService.getFormList());
        return "admin/rules";
    }

    @PostMapping("/rules/add")
    public String addRule(@ModelAttribute AppFormRuleDto ruleDto) {
        appService.addFormRule(ruleDto);
        return "redirect:/admin/rules";
    }

    @PostMapping("/rules/delete")
    public String deleteRule(@RequestParam Integer ruleId) {
        appService.deleteFormRule(ruleId);
        return "redirect:/admin/rules";
    }
}
