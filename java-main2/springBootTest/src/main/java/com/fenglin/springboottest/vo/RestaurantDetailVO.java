package com.fenglin.springboottest.vo;

import lombok.Data;

import java.util.List;

/**
 * 店铺详情展示对象（店内美食 + 用户评价）。
 * 组合 RestaurantVO 的字段 + menu + reviews + avgRating + reviewCount，
 * 与前端 RestaurantView.vue 的 store 结构保持一致。
 */
@Data
public class RestaurantDetailVO {

    private Long id;
    private String name;
    private String emoji;

    /** 店铺门头图（后台可编辑；为空时前端按店名自动配图） */
    private String image;

    private Double rating;
    private String desc;
    private String cat;
    private String distance;
    private List<String> tags;

    /** 起送价（元） */
    private Double minOrder;

    /** 配送费（元） */
    private Double deliveryFee;

    /** 预估送达时间文案（如 30分钟） */
    private String eta;

    /** 营业状态：1=营业中 0=已打烊 */
    private Integer openStatus;

    /** 店内美食 */
    private List<DishVO> menu;

    /** 用户评价 */
    private List<ReviewVO> reviews;

    /** 平均评分（由评价动态计算） */
    private Double avgRating;

    /** 评价条数 */
    private Integer reviewCount;
}
