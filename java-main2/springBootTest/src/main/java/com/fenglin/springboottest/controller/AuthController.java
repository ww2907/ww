package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.BusinessException;
import com.fenglin.springboottest.common.RateLimiter;
import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.common.TokenService;
import com.fenglin.springboottest.controller.dto.AuthRequest;
import com.fenglin.springboottest.service.AuthService;
import com.fenglin.springboottest.service.CaptchaService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 鉴权接口，统一挂在 /api/auth 下。
 * 登录/注册/修改密码均使用一次性图片验证码；修改密码额外校验原密码。
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final CaptchaService captchaService;
    private final RateLimiter rateLimiter;
    private final TokenService tokenService;
    private final boolean adminCaptchaRequired;

    public AuthController(AuthService authService, CaptchaService captchaService,
                          RateLimiter rateLimiter, TokenService tokenService,
                          @Value("${admin.login-captcha:true}") boolean adminCaptchaRequired) {
        this.authService = authService;
        this.captchaService = captchaService;
        this.rateLimiter = rateLimiter;
        this.tokenService = tokenService;
        this.adminCaptchaRequired = adminCaptchaRequired;
    }

    /** 获取图片验证码：POST /api/auth/captcha */
    @PostMapping("/captcha")
    public Result<?> captcha() {
        if (!rateLimiter.tryAcquire("captcha:" + AuthContext.clientIp(), 30, 10 * 60 * 1000L)) {
            throw new BusinessException(429, "验证码请求过于频繁，请稍后再试");
        }
        return Result.success(captchaService.generate());
    }

    /**
     * 公开的非敏感开关：后台登录是否需要验证码。
     * dev 为自动化脚本关闭，生产默认开启；前端据此渲染验证码输入框。
     */
    @GetMapping("/config")
    public Result<?> config() {
        Map<String, Object> config = new LinkedHashMap<>();
        config.put("adminCaptchaRequired", adminCaptchaRequired);
        return Result.success(config);
    }

    /** 注册：POST /api/auth/register */
    @PostMapping("/register")
    public Result<?> register(@RequestBody AuthRequest req) {
        return Result.success(authService.register(
                req.getAccount(), req.getPassword(), req.getNickname(),
                req.getCaptchaId(), req.getCaptchaCode()));
    }

    /** 登录：POST /api/auth/login */
    @PostMapping("/login")
    public Result<?> login(@RequestBody AuthRequest req) {
        return Result.success(authService.login(
                req.getAccount(), req.getPassword(),
                req.getCaptchaId(), req.getCaptchaCode()));
    }

    /**
     * 修改密码：POST /api/auth/forgot
     * 兼容前端既有接口名，但语义改为「校验原密码后修改密码」。
     */
    @PostMapping("/forgot")
    public Result<?> forgot(@RequestBody AuthRequest req) {
        return Result.success(authService.changePassword(
                req.getAccount(), req.getOldPassword(), req.getNewPassword(),
                req.getCaptchaId(), req.getCaptchaCode()));
    }

    /** 登出：POST /api/auth/logout，主动失效服务端令牌（需带 Bearer token）。 */
    @PostMapping("/logout")
    public Result<?> logout(@RequestHeader(value = "Authorization", required = false) String authorization) {
        if (authorization != null && authorization.startsWith("Bearer ")) {
            tokenService.invalidate(authorization.substring(7).trim());
        }
        return Result.success();
    }
}
