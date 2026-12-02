package com.fenglin.springboottest.service;

import com.fenglin.springboottest.controller.dto.DirectOrderRequest;
import com.fenglin.springboottest.controller.dto.OrderCreateRequest;
import com.fenglin.springboottest.vo.OrderStatsVO;
import com.fenglin.springboottest.vo.OrderVO;

import java.util.List;

/**
 * 订单业务。account 参数一律由服务端从登录态传入，禁止信任客户端传值。
 */
public interface OrderService {

    /** 创建订单（购物车结算）；服务端按 dish 表核价，忽略前端价格。 */
    OrderVO createOrder(OrderCreateRequest req, String account);

    /** 立即下单：服务端按 dish 表核价。 */
    OrderVO createDirectOrder(DirectOrderRequest req, String account);

    /** 按账号查询订单（最新在前）。 */
    List<OrderVO> listByAccount(String account, Integer status);

    /** 个人中心统计。 */
    OrderStatsVO getStats(String account);

    /** 订单详情：必须校验归属。 */
    OrderVO getById(Long id, String account);

    /** 变更订单状态：必须校验归属。 */
    OrderVO updateStatus(Long id, Integer status, String account);
}
