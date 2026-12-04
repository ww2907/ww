package com.fenglin.springboottest.common;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * 当前登录上下文。所有用户身份都从这里取，禁止信任客户端传来的 account。
 */
public final class AuthContext {

    public static final String ATTR_ACCOUNT = "auth.account";
    public static final String ATTR_ROLE = "auth.role";
    public static final String ROLE_USER = "USER";
    public static final String ROLE_ADMIN = "ADMIN";

    private AuthContext() {
    }

    public static String account() {
        HttpServletRequest request = request();
        if (request == null) {
            return null;
        }
        Object v = request.getAttribute(ATTR_ACCOUNT);
        return v == null ? null : v.toString();
    }

    public static String role() {
        HttpServletRequest request = request();
        if (request == null) {
            return null;
        }
        Object v = request.getAttribute(ATTR_ROLE);
        return v == null ? null : v.toString();
    }

    /** 取当前登录账号，未登录直接抛 401。 */
    public static String requireAccount() {
        String account = account();
        if (account == null || account.isBlank()) {
            throw new BusinessException(401, "请先登录");
        }
        return account;
    }

    public static boolean isAdmin() {
        return ROLE_ADMIN.equals(role());
    }

    /**
     * 限流使用的客户端 IP。
     *
     * <p>安全约定：绝不读取 X-Forwarded-For 等客户端可伪造的请求头，
     * 否则攻击者只需换个头就能绕过登录/注册/验证码的限流。
     * 部署在可信反向代理之后时，应由代理层正确设置 remoteAddr，
     * 或把限流后端换成 Redis 并按网关校验后的 IP 计数。</p>
     */
    public static String clientIp() {
        HttpServletRequest request = request();
        if (request == null) {
            return "unknown";
        }
        return request.getRemoteAddr();
    }

    private static HttpServletRequest request() {
        var attrs = RequestContextHolder.getRequestAttributes();
        if (attrs instanceof ServletRequestAttributes servletAttrs) {
            return servletAttrs.getRequest();
        }
        return null;
    }
}
