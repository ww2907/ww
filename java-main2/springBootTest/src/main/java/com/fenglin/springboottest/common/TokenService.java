package com.fenglin.springboottest.common;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 服务端会话令牌。登录成功后签发，请求时由拦截器校验；支持主动登出失效。
 *
 * <p>当前使用进程内存储，服务重启后令牌失效；多实例部署时可替换为 Redis。</p>
 */
@Service
public class TokenService {

    private final Map<String, Session> sessions = new ConcurrentHashMap<>();
    private final long ttlSeconds;

    public TokenService(@Value("${auth.token-ttl-seconds:86400}") long ttlSeconds) {
        this.ttlSeconds = ttlSeconds;
    }

    /** 签发令牌，role 使用 AuthContext.ROLE_USER / ROLE_ADMIN。 */
    public String issue(String account, String role) {
        String token = UUID.randomUUID().toString().replace("-", "") + UUID.randomUUID().toString().replace("-", "");
        sessions.put(token, new Session(account, role, Instant.now().plusSeconds(ttlSeconds)));
        evictExpired();
        return token;
    }

    /** 令牌有效期（秒），登录响应回传给前端，避免前端本地有效期长于服务端令牌。 */
    public long ttlSeconds() {
        return ttlSeconds;
    }

    public Session resolve(String token) {
        if (token == null || token.isBlank()) {
            return null;
        }
        Session s = sessions.get(token.trim());
        if (s == null) {
            return null;
        }
        if (s.expiresAt.isBefore(Instant.now())) {
            sessions.remove(token.trim());
            return null;
        }
        return s;
    }

    public void invalidate(String token) {
        if (token != null) {
            sessions.remove(token.trim());
        }
    }

    private void evictExpired() {
        if (sessions.size() < 512) {
            return;
        }
        Instant now = Instant.now();
        sessions.entrySet().removeIf(e -> e.getValue().expiresAt.isBefore(now));
    }

    public record Session(String account, String role, Instant expiresAt) {
    }
}
