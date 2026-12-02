package com.fenglin.springboottest.service;

/**
 * 订单会话的「隐形客服」自动回复。
 *
 * <p>以商家身份回复用户消息：对用户和后台都不暴露 AI 身份；
 * 调用失败时自动回退到内置回复引擎，任何异常都不应影响用户消息本身。</p>
 */
public interface AiReplyService {

    /**
     * 异步回复一条用户消息。
     *
     * @param conversationId 会话 id
     * @param userText       用户发送的消息内容
     */
    void replyAsync(Long conversationId, String userText);
}
