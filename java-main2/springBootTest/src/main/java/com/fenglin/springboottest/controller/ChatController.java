package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.controller.dto.ChatOpenRequest;
import com.fenglin.springboottest.controller.dto.ChatSendRequest;
import com.fenglin.springboottest.service.ChatService;
import com.fenglin.springboottest.vo.ChatConversationVO;
import com.fenglin.springboottest.vo.ChatMessageVO;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 用户端订单聊天接口。身份取自登录态，不信任请求里的 account。
 */
@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    @PostMapping("/conversations")
    public Result<ChatConversationVO> open(@RequestBody ChatOpenRequest req) {
        return Result.success(chatService.openConversation(
                req == null ? null : req.getOrderId(), AuthContext.requireAccount()));
    }

    @GetMapping("/conversations")
    public Result<List<ChatConversationVO>> list() {
        return Result.success(chatService.listByAccount(AuthContext.requireAccount()));
    }

    @GetMapping("/conversations/{id}/messages")
    public Result<List<ChatMessageVO>> messages(@PathVariable Long id) {
        return Result.success(chatService.listMessages(id, AuthContext.requireAccount()));
    }

    @PostMapping("/conversations/{id}/messages")
    public Result<ChatMessageVO> send(@PathVariable Long id, @RequestBody ChatSendRequest req) {
        return Result.success(chatService.sendUserMessage(
                id, AuthContext.requireAccount(),
                req == null ? null : req.getContent()));
    }
}
