package com.fenglin.springboottest.service.impl;

import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.BusinessException;
import com.fenglin.springboottest.common.RateLimiter;
import com.fenglin.springboottest.common.TokenService;
import com.fenglin.springboottest.entity.User;
import com.fenglin.springboottest.service.AuthService;
import com.fenglin.springboottest.service.CaptchaService;
import com.fenglin.springboottest.service.UserService;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Pattern;

/**
 * 鉴权实现：
 *  - 图片验证码一次性消费；
 *  - 账号规则 3-20 位字母数字下划线，密码 6-12 位；
 *  - BCrypt 加密存储；登录/注册签发服务端令牌；
 *  - 修改密码必须校验旧密码，杜绝仅凭账号接管。
 */
@Service
public class AuthServiceImpl implements AuthService {

    private final UserService userService;
    private final CaptchaService captchaService;
    private final TokenService tokenService;
    private final RateLimiter rateLimiter;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    private static final Pattern USERNAME = Pattern.compile("^[a-zA-Z0-9_]{3,20}$");

    public AuthServiceImpl(UserService userService, CaptchaService captchaService,
                           TokenService tokenService, RateLimiter rateLimiter) {
        this.userService = userService;
        this.captchaService = captchaService;
        this.tokenService = tokenService;
        this.rateLimiter = rateLimiter;
    }

    private void checkAccount(String account) {
        if (account == null || !USERNAME.matcher(account).matches()) {
            throw new BusinessException("用户名需为3-20位字母、数字或下划线");
        }
    }

    private void checkPassword(String password) {
        if (password == null || password.length() < 6 || password.length() > 12) {
            throw new BusinessException("密码长度需为6-12位");
        }
    }

    private void limit(String action, String account, int max, long windowMs) {
        String key = action + ":" + AuthContext.clientIp() + ":" + (account == null ? "" : account);
        if (!rateLimiter.tryAcquire(key, max, windowMs)) {
            throw new BusinessException(429, "操作过于频繁，请稍后再试");
        }
    }

    @Override
    public Map<String, Object> register(String account, String password, String nickname,
                                        String captchaId, String captchaCode) {
        checkAccount(account);
        checkPassword(password);
        limit("register", account, 5, 60 * 60 * 1000L);
        captchaService.validate(captchaId, captchaCode);

        if (userService.lambdaQuery().eq(User::getAccount, account).count() > 0) {
            throw new BusinessException("该用户名已被注册");
        }

        User user = new User();
        user.setAccount(account);
        user.setPassword(encoder.encode(password));
        user.setNickname((nickname == null || nickname.isBlank()) ? "美食家" : nickname.trim());
        user.setAccountType(0);
        user.setStatus(1);
        user.setCreatedAt(LocalDateTime.now());
        user.setUpdatedAt(LocalDateTime.now());
        userService.save(user);

        Map<String, Object> result = new HashMap<>(4);
        result.put("account", account);
        result.put("nickname", user.getNickname());
        result.put("token", tokenService.issue(account, AuthContext.ROLE_USER));
        result.put("expiresIn", tokenService.ttlSeconds());
        return result;
    }

    @Override
    public Map<String, Object> login(String account, String password,
                                      String captchaId, String captchaCode) {
        checkAccount(account);
        limit("login", account, 10, 5 * 60 * 1000L);
        captchaService.validate(captchaId, captchaCode);

        User user = userService.lambdaQuery().eq(User::getAccount, account).one();
        if (user == null || !encoder.matches(password, user.getPassword())) {
            throw new BusinessException("账号或密码错误");
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new BusinessException("该账号已被禁用");
        }

        Map<String, Object> result = new HashMap<>(4);
        result.put("token", tokenService.issue(account, AuthContext.ROLE_USER));
        result.put("account", account);
        result.put("nickname", user.getNickname());
        result.put("expiresIn", tokenService.ttlSeconds());
        return result;
    }

    @Override
    public Map<String, Object> changePassword(String account, String oldPassword, String newPassword,
                                              String captchaId, String captchaCode) {
        checkAccount(account);
        checkPassword(newPassword);
        limit("change-password", account, 5, 60 * 60 * 1000L);
        captchaService.validate(captchaId, captchaCode);

        User user = userService.lambdaQuery().eq(User::getAccount, account).one();
        if (user == null) {
            throw new BusinessException("该账号不存在");
        }
        if (user.getPassword() == null || !encoder.matches(oldPassword, user.getPassword())) {
            throw new BusinessException("原密码不正确");
        }

        user.setPassword(encoder.encode(newPassword));
        user.setUpdatedAt(LocalDateTime.now());
        userService.updateById(user);

        Map<String, Object> result = new HashMap<>(4);
        result.put("success", true);
        result.put("account", account);
        return result;
    }
}
