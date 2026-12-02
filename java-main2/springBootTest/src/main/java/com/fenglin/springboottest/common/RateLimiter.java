package com.fenglin.springboottest.common;

import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 简易滑动窗口限流器，用于登录/注册/验证码/AI 调用等防刷场景。
 * 多实例部署时应替换为 Redis 实现。
 */
@Component
public class RateLimiter {

    private final Map<String, Bucket> buckets = new ConcurrentHashMap<>();

    /** windowMs 内最多 limit 次；超过返回 false。 */
    public boolean tryAcquire(String key, int limit, long windowMs) {
        long now = System.currentTimeMillis();
        Bucket bucket = buckets.computeIfAbsent(key, k -> new Bucket(now, 0));
        synchronized (bucket) {
            if (now - bucket.startedAt >= windowMs) {
                bucket.startedAt = now;
                bucket.count = 0;
            }
            if (bucket.count >= limit) {
                return false;
            }
            bucket.count += 1;
            if (buckets.size() > 4096) {
                buckets.entrySet().removeIf(e -> now - e.getValue().startedAt >= windowMs);
            }
            return true;
        }
    }

    private static class Bucket {
        long startedAt;
        int count;

        Bucket(long startedAt, int count) {
            this.startedAt = startedAt;
            this.count = count;
        }
    }
}
