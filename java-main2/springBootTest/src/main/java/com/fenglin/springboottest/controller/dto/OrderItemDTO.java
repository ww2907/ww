package com.fenglin.springboottest.controller.dto;

import lombok.Data;

import java.math.BigDecimal;

/**
 * 下单明细项（前端入参）。
 * 字段命名与前端 src/api/order.js 的 createOrder items 保持一致：
 *   dishId / name / price / qty
 */
@Data
public class OrderItemDTO {

    /** 菜品 id（真实模式下为数字 id，mock 模式下可空） */
    private Long dishId;

    /** 菜品名称 */
    private String name;

    /** 单价（后端不信任此值，仅作兼容；真实价格按 dish 表 + 规格核价） */
    private BigDecimal price;

    /** 数量 */
    private Integer qty;

    /**
     * 规格描述（如「大份 / 微辣」）。购物车下单时前端传入，
     * 后端据此按 dish.specs 计算规格加价，保证与前端展示价、起送价判断一致。
     */
    private String specText;
}
