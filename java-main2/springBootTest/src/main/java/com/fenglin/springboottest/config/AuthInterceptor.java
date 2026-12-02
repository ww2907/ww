package com.fenglin.springboottest.config;

import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.BusinessException;
import com.fenglin.springboottest.common.TokenService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 对所有写操作和敏感读操作强制校验服务端令牌。
 * 白名单只保留登录/注册/验证码和公开的店铺浏览接口。
 */
@Component
public class AuthInterceptor implements HandlerInterceptor {

    private final TokenService tokenService;

    public AuthInterceptor(TokenService tokenService) {
        this.tokenService = tokenService;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        String path = request.getRequestURI();
        if ("OPTIONS".equalsIgnoreCase(request.getMethod()) || isPublic(path)) {
            return true;
        }

        String token = extractToken(request);
        TokenService.Session session = tokenService.resolve(token);
        if (session == null) {
            throw new BusinessException(401, "登录已失效，请重新登录");
        }
        request.setAttribute(AuthContext.ATTR_ACCOUNT, session.account());
        request.setAttribute(AuthContext.ATTR_ROLE, session.role());

        boolean adminPath = path.startsWith("/api/admin/") && !path.equals("/api/admin/login");
        if (adminPath && !AuthContext.ROLE_ADMIN.equals(session.role())) {
            throw new BusinessException(403, "无后台管理权限");
        }
        return true;
    }

    private boolean isPublic(String path) {
        if (!path.startsWith("/api/")) {
            return true;
        }
        if (path.startsWith("/api/auth/")) {
            return true;
        }
        if (path.equals("/api/admin/login")) {
            return true;
        }
        // 店铺/菜品浏览属于公开信息
        return "GET".equalsIgnoreCase(currentMethod()) && path.startsWith("/api/restaurants");
    }

    private String currentMethod() {
        var attrs = org.springframework.web.context.request.RequestContextHolder.getRequestAttributes();
        if (attrs instanceof org.springframework.web.context.request.ServletRequestAttributes servletAttrs) {
            return servletAttrs.getRequest().getMethod();
        }
        return "";
    }

    private String extractToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            return header.substring(7).trim();
        }
        return null;
    }
}
