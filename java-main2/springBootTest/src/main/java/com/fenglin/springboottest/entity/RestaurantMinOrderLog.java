package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 店铺起送价调整记录，对应数据表 restaurant_min_order_log。
 * 后台每改一次起送价 / 配送费就追加一条，店铺当前值仍以 restaurant.min_order 为准。
 */
@Data
@TableName("restaurant_min_order_log")
public class RestaurantMinOrderLog {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 店铺 id */
    private Long restaurantId;

    /** 店铺名称快照（店铺改名后历史记录仍可读） */
    private String restaurantName;

    /** 调整前起送价 */
    private BigDecimal oldMinOrder;

    /** 调整后起送价 */
    private BigDecimal newMinOrder;

    /** 调整前配送费 */
    private BigDecimal oldDeliveryFee;

    /** 调整后配送费 */
    private BigDecimal newDeliveryFee;

    /** 操作人（后台账号） */
    private String operator;

    private LocalDateTime createdAt;
}
