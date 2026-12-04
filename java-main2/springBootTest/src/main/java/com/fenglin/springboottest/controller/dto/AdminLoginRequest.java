package com.fenglin.springboottest.controller.dto;

import lombok.Data;

/**
 * 后台管理员登录请求体：{ account, password, captchaId, captchaCode }。
 * 验证码字段在生产环境必填，dev 环境可省略（由 admin.login-captcha 控制）。
 */
@Data
public class AdminLoginRequest {
    private String account;
    private String password;
    private String captchaId;
    private String captchaCode;
}
