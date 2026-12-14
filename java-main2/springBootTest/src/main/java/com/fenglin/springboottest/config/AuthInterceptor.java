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
 *
 * <p>公开名单按「具体路径」逐个列出，不再整段放行 /api/auth/**，
 * 避免以后新增的敏感接口因为挂在 auth 前缀下而默认裸奔。</p>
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
        if ("OPTIONS".equalsIgnoreCase(request.getMethod()) || isPublic(path, request.getMethod())) {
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

    private boolean isPublic(String path, String method) {
        if (!path.startsWith("/api/")) {
            return true;
        }
        // 后台上传的图片：由 <img src> 直接加载，带不上 Authorization 头，
        // 只放行 GET（上传本身仍要走 /api/admin/upload 的令牌校验）
        if ("GET".equalsIgnoreCase(method) && path.startsWith("/api/uploads/")) {
            return true;
        }
        // 只放行确实需要匿名的入口；登出、配置查询等仍走令牌校验。
        if (path.equals("/api/auth/captcha")
                || path.equals("/api/auth/login")
                || path.equals("/api/auth/register")
                || path.equals("/api/auth/forgot")
                || path.equals("/api/auth/config")
                || path.equals("/api/admin/login")) {
            return true;
        }
        // 店铺 / 菜品浏览属于公开信息
        return "GET".equalsIgnoreCase(method) && path.startsWith("/api/restaurants");
    }

    private String extractToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            return header.substring(7).trim();
        }
        return null;
    }
}
