package com.fenglin.springboottest.service;

import java.util.Map;

/**
 * 鉴权业务：图片验证码由 {@link CaptchaService} 提供。
 * 账号为用户名（3-20 位字母、数字或下划线），与前端 src/api/auth.js 的规则一致。
 */
public interface AuthService {

    /**
     * 注册：校验图片验证码后创建账号。
     * 返回 { account, nickname, token }
     */
    Map<String, Object> register(String account, String password, String nickname,
                                 String captchaId, String captchaCode);

    /**
     * 登录：校验图片验证码后校验账号密码，签发服务端令牌。
     * 返回 { token, account, nickname }
     */
    Map<String, Object> login(String account, String password,
                              String captchaId, String captchaCode);

    /**
     * 修改密码：必须校验旧密码 + 图片验证码，防止仅凭账号直接重置他人密码。
     * 返回 { success: true, account }
     */
    Map<String, Object> changePassword(String account, String oldPassword, String newPassword,
                                       String captchaId, String captchaCode);
}
