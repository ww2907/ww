package com.fenglin.springboottest.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fenglin.springboottest.entity.ChatConversation;
import com.fenglin.springboottest.entity.ChatMessage;
import com.fenglin.springboottest.mapper.ChatConversationMapper;
import com.fenglin.springboottest.mapper.ChatMessageMapper;
import com.fenglin.springboottest.service.AiReplyService;
import jakarta.annotation.PreDestroy;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

/**
 * 隐形客服：以商家身份在订单会话中自动回复用户消息。
 *
 * <p>优先走 OpenAI 兼容的 /chat/completions 接口（见 application.properties 的 ai.* 配置），
 * 未配置 api-key 或调用失败时使用内置规则回复。整体异步执行，失败不影响用户消息保存。</p>
 */
@Service
public class AiReplyServiceImpl implements AiReplyService {

    private static final Logger log = LoggerFactory.getLogger(AiReplyServiceImpl.class);
    private static final int MAX_REPLY_LENGTH = 500;

    private final ChatConversationMapper conversationMapper;
    private final ChatMessageMapper messageMapper;
    private final RestClient restClient;
    private final boolean enabled;
    private final long delayMs;
    private final String apiKey;
    private final String chatCompletionsUrl;
    private final String model;
    private final ExecutorService executor;
    private final Set<Long> inFlight = ConcurrentHashMap.newKeySet();

    public AiReplyServiceImpl(ChatConversationMapper conversationMapper,
                              ChatMessageMapper messageMapper,
                              RestClient.Builder restClientBuilder,
                              @Value("${ai.enabled:true}") boolean enabled,
                              @Value("${ai.delay-ms:900}") long delayMs,
                              @Value("${ai.api-key:}") String apiKey,
                              @Value("${ai.base-url:https://api.openai.com/v1}") String baseUrl,
                              @Value("${ai.model:gpt-4o-mini}") String model,
                              @Value("${ai.timeout-ms:12000}") int timeoutMs) {
        this.conversationMapper = conversationMapper;
        this.messageMapper = messageMapper;
        this.enabled = enabled;
        this.delayMs = Math.max(0, delayMs);
        this.apiKey = apiKey == null ? "" : apiKey.trim();
        this.chatCompletionsUrl = (baseUrl == null ? "" : baseUrl.trim().replaceAll("/+$", ""))
                + "/chat/completions";
        this.model = model == null || model.isBlank() ? "gpt-4o-mini" : model.trim();

        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Math.max(1000, timeoutMs));
        factory.setReadTimeout(Math.max(1000, timeoutMs));
        this.restClient = restClientBuilder.requestFactory(factory).build();

        this.executor = Executors.newFixedThreadPool(2, r -> {
            Thread t = new Thread(r, "ai-reply-worker");
            t.setDaemon(true);
            return t;
        });
    }

    @Override
    public void replyAsync(Long conversationId, String userText) {
        if (!enabled || conversationId == null || userText == null || userText.isBlank()) {
            return;
        }
        // 同一会话不并发回复，避免消息顺序错乱
        if (!inFlight.add(conversationId)) {
            return;
        }
        final String text = userText.trim();
        executor.execute(() -> {
            try {
                if (delayMs > 0) {
                    Thread.sleep(delayMs);
                }
                ChatConversation conv = conversationMapper.selectById(conversationId);
                if (conv == null) {
                    return;
                }
                String reply = generateReply(conv, text);
                if (reply != null && !reply.isBlank()) {
                    saveMerchantReply(conv, reply);
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            } catch (Exception e) {
                // 自动回复是增强功能，任何异常都不能影响已提交的用户消息
                log.warn("自动回复失败：{}", e.getMessage());
            } finally {
                inFlight.remove(conversationId);
            }
        });
    }

    @PreDestroy
    public void shutdown() {
        executor.shutdown();
        try {
            if (!executor.awaitTermination(2, TimeUnit.SECONDS)) {
                executor.shutdownNow();
            }
        } catch (InterruptedException e) {
            executor.shutdownNow();
            Thread.currentThread().interrupt();
        }
    }

    private String generateReply(ChatConversation conv, String userText) {
        String reply = callModel(conv, userText);
        return reply == null || reply.isBlank() ? builtinReply(userText) : trimReply(reply);
    }

    /** 调用 OpenAI 兼容接口；未配置密钥或调用失败时返回 null，由内置引擎兜底。 */
    private String callModel(ChatConversation conv, String userText) {
        if (apiKey.isEmpty()) {
            return null;
        }
        try {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("model", model);
            body.put("temperature", 0.7);
            body.put("max_tokens", 200);
            body.put("messages", List.of(
                    Map.of("role", "system", "content", systemPrompt(conv)),
                    Map.of("role", "user", "content", userText)
            ));

            JsonNode response = restClient.post()
                    .uri(chatCompletionsUrl)
                    .header("Authorization", "Bearer " + apiKey)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(body)
                    .retrieve()
                    .body(JsonNode.class);
            if (response == null) {
                return null;
            }
            return response.path("choices").path(0).path("message").path("content").asText("");
        } catch (Exception e) {
            log.warn("大模型回复调用失败，改用内置回复：{}", e.getMessage());
            return null;
        }
    }

    private String systemPrompt(ChatConversation conv) {
        String shop = conv.getRestaurantName() == null || conv.getRestaurantName().isBlank()
                ? "本店" : conv.getRestaurantName().trim();
        String orderNo = conv.getOrderNo() == null || conv.getOrderNo().isBlank()
                ? "未提供" : conv.getOrderNo().trim();
        return "你是「" + shop + "」的在线客服，正在订单号 " + orderNo
                + " 的售后会话中回复顾客。请以真实商家身份用简体中文直接回复，"
                + "不要提及 AI、机器人、自动回复或系统提示。语气亲切、简洁，一般 1~3 句话。"
                + "不要编造物流进度、退款结果、库存或优惠等具体信息；不确定时说明会核实并尽快回复。";
    }

    /** 无外部模型时的内置回复引擎，按用户意图给出稳妥、不编造事实的商家口吻回复。 */
    private String builtinReply(String text) {
        String t = text.toLowerCase(Locale.ROOT);
        if (containsAny(t, "投诉", "差评", "不满意", "太差", "生气")) {
            return "非常抱歉给您带来不好的体验，我马上记录并核实情况，稍后给您答复。";
        }
        if (containsAny(t, "退款", "退货", "退钱", "售后")) {
            return "您好，退款需要先核实订单状态，请把订单号发我，我这边帮您提交处理。";
        }
        if (containsAny(t, "发票", "开票")) {
            return "您好，发票信息我这边帮您登记，请提供抬头和税号，核实后回复您。";
        }
        if (containsAny(t, "取消", "不想要", "不要了")) {
            return "您好，取消订单需要看当前是否已备货或发货，我先帮您核实，稍后回复您。";
        }
        if (containsAny(t, "配送", "发货", "物流", "送到", "多久", "什么时候", "几天", "催单")) {
            return "您好，我这边马上帮您核实订单的备货和配送进度，有结果第一时间在这里回复您。";
        }
        if (containsAny(t, "地址", "电话", "手机号", "收货信息")) {
            return "您好，请确认需要修改的收货信息，我这边核实后尽快回复您。";
        }
        if (containsAny(t, "优惠", "便宜", "折扣", "满减", "活动")) {
            return "您好，当前优惠以店铺页面展示为准，有活动我会第一时间在这里告诉您。";
        }
        if (containsAny(t, "推荐", "口味", "好吃", "菜品", "招牌")) {
            return "您好，招牌菜和口味我这边可以给您推荐，您更偏好辣的还是清淡的呢？";
        }
        if (containsAny(t, "谢谢", "感谢", "好的", "收到")) {
            return "不客气，有其他需要随时找我～";
        }
        if (containsAny(t, "你好", "在吗", "在不在", "hi", "hello")) {
            return "您好，在的～订单有任何问题都可以直接告诉我。";
        }
        return "您好，消息已收到，我先帮您核实一下，稍后在这里回复您。";
    }

    private boolean containsAny(String text, String... keywords) {
        for (String keyword : keywords) {
            if (text.contains(keyword)) {
                return true;
            }
        }
        return false;
    }

    private String trimReply(String reply) {
        String text = reply.trim();
        return text.length() > MAX_REPLY_LENGTH ? text.substring(0, MAX_REPLY_LENGTH) : text;
    }

    /** 以商家身份落库，并同步会话列表的最后一消息与用户未读数。 */
    private void saveMerchantReply(ChatConversation conv, String reply) {
        ChatMessage msg = new ChatMessage();
        msg.setConversationId(conv.getId());
        msg.setSenderType("merchant");
        msg.setSenderName(conv.getRestaurantName() == null ? "" : conv.getRestaurantName());
        msg.setContent(trimReply(reply));
        msg.setCreatedAt(LocalDateTime.now());
        messageMapper.insert(msg);

        conv.setLastMessage(msg.getContent());
        conv.setLastMessageAt(msg.getCreatedAt());
        conv.setUserUnread((conv.getUserUnread() == null ? 0 : conv.getUserUnread()) + 1);
        conversationMapper.updateById(conv);
    }
}
