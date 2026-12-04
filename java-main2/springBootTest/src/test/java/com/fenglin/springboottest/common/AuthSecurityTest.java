package com.fenglin.springboottest.common;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;

/** 安全修复的回归测试：限流 IP 不可伪造、令牌可主动失效。 */
class AuthSecurityTest {

    @AfterEach
    void clearContext() {
        RequestContextHolder.resetRequestAttributes();
    }

    @Test
    void clientIpIgnoresSpoofedForwardedFor() {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRemoteAddr("10.0.0.8");
        request.addHeader("X-Forwarded-For", "1.2.3.4");
        request.addHeader("X-Real-IP", "5.6.7.8");
        RequestContextHolder.setRequestAttributes(new ServletRequestAttributes(request));

        assertEquals("10.0.0.8", AuthContext.clientIp());
    }

    @Test
    void tokenCanBeInvalidatedOnLogout() {
        TokenService tokens = new TokenService(3600);
        String token = tokens.issue("demo", AuthContext.ROLE_USER);

        TokenService.Session resolved = tokens.resolve(token);
        assertNotNull(resolved);
        assertEquals("demo", resolved.account());
        assertEquals(AuthContext.ROLE_USER, resolved.role());

        tokens.invalidate(token);
        assertNull(tokens.resolve(token));
    }

    @Test
    void rateLimiterStopsAfterLimit() {
        RateLimiter limiter = new RateLimiter();
        assertEquals(true, limiter.tryAcquire("login:10.0.0.8", 2, 60_000));
        assertEquals(true, limiter.tryAcquire("login:10.0.0.8", 2, 60_000));
        assertEquals(false, limiter.tryAcquire("login:10.0.0.8", 2, 60_000));
    }
}
