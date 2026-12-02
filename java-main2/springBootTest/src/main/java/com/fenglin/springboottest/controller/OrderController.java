package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.controller.dto.DirectOrderRequest;
import com.fenglin.springboottest.controller.dto.OrderCreateRequest;
import com.fenglin.springboottest.service.OrderService;
import com.fenglin.springboottest.vo.OrderStatsVO;
import com.fenglin.springboottest.vo.OrderVO;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 订单接口。所有身份取自服务端令牌，忽略客户端传入的 account。
 */
@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping
    public Result<OrderVO> create(@RequestBody OrderCreateRequest req) {
        return Result.success(orderService.createOrder(req, AuthContext.requireAccount()));
    }

    @PostMapping("/direct")
    public Result<OrderVO> createDirect(@RequestBody DirectOrderRequest req) {
        return Result.success(orderService.createDirectOrder(req, AuthContext.requireAccount()));
    }

    @GetMapping
    public Result<List<OrderVO>> list(@RequestParam(required = false) Integer status) {
        return Result.success(orderService.listByAccount(AuthContext.requireAccount(), status));
    }

    @GetMapping("/stats")
    public Result<OrderStatsVO> stats() {
        return Result.success(orderService.getStats(AuthContext.requireAccount()));
    }

    @GetMapping("/{id}")
    public Result<OrderVO> detail(@PathVariable Long id) {
        return Result.success(orderService.getById(id, AuthContext.requireAccount()));
    }

    @PostMapping("/{id}/status")
    public Result<OrderVO> updateStatus(@PathVariable Long id, @RequestParam int status) {
        return Result.success(orderService.updateStatus(id, status, AuthContext.requireAccount()));
    }
}
