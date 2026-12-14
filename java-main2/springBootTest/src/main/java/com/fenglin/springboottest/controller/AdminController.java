package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.controller.dto.AdminLoginRequest;
import com.fenglin.springboottest.controller.dto.PriceUpdateRequest;
import com.fenglin.springboottest.controller.dto.PriceBatchRequest;
import com.fenglin.springboottest.entity.*;
import com.fenglin.springboottest.service.AdminService;
import com.fenglin.springboottest.vo.AdminDishVO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 后台管理系统接口，统一挂在 /api/admin 下，与前端 src/api/admin.js 的约定一致。
 * 返回结构统一为 { code: 0, message: 'ok', data: {...} }，code === 0 视为成功。
 */
@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final AdminService adminService;

    @Autowired
    public AdminController(AdminService adminService) {
        this.adminService = adminService;
    }

    /** 登录（仅登录，无注册）：POST /api/admin/login */
    @PostMapping("/login")
    public Result<?> login(@RequestBody AdminLoginRequest req) {
        return Result.success(adminService.adminLogin(
                req.getAccount(), req.getPassword(), req.getCaptchaId(), req.getCaptchaCode()));
    }

    // ---------- 1. 导航配置（顶部 + 底部）----------
    @GetMapping("/nav")
    public Result<?> getNav() {
        return Result.success(adminService.getNavConfig());
    }

    @PutMapping("/nav")
    public Result<?> updateNav(@RequestBody Map<String, Object> body) {
        adminService.updateNavConfig(body);
        return Result.success();
    }

    // ---------- 2. 搜索配置 ----------
    @GetMapping("/search")
    public Result<?> getSearch() {
        return Result.success(adminService.getSearchConfig());
    }

    @PutMapping("/search")
    public Result<?> updateSearch(@RequestBody Map<String, Object> body) {
        adminService.updateSearchConfig(body);
        return Result.success();
    }

    // ---------- 3. 推荐配置 ----------
    @GetMapping("/recommend")
    public Result<?> getRecommend() {
        return Result.success(adminService.getRecommend());
    }

    @PutMapping("/recommend")
    public Result<?> updateRecommend(@RequestBody Map<String, Object> body) {
        Object ids = body.get("ids");
        adminService.updateRecommend(ids instanceof List ? (List<?>) ids : List.of());
        return Result.success();
    }

    // ---------- 4. 分类（真实 category 表：level/path 由后端维护）----------
    @GetMapping("/category")
    public Result<?> listCategory() {
        return Result.success(adminService.listCategories());
    }

    @PostMapping("/category")
    public Result<?> addCategory(@RequestBody Category cat) {
        adminService.saveCategory(cat);
        return Result.success();
    }

    @PutMapping("/category")
    public Result<?> updCategory(@RequestBody Category cat) {
        adminService.saveCategory(cat);
        return Result.success();
    }

    @DeleteMapping("/category/{id}")
    public Result<?> delCategory(@PathVariable Long id) {
        adminService.removeCategory(id);
        return Result.success();
    }

    // ---------- 5. 菜品（真实 dish 表，按店铺隔离）----------
    /** 店铺下拉：GET /api/admin/restaurant/options → [{id,name}] */
    @GetMapping("/restaurant/options")
    public Result<?> restaurantOptions() {
        return Result.success(adminService.listRestaurantOptions());
    }

    // ---------- 5.1 店铺起送价管理（写 restaurant.min_order / delivery_fee）----------
    /**
     * 店铺列表（含店名 / 门头图 / 分类 / 简介 / 起送价 / 营业状态）：GET /api/admin/restaurant
     * 后台「店铺管理」的列表数据源，字段与前台 restaurant 表一一对应。
     */
    @GetMapping("/restaurant")
    public Result<?> listRestaurantDeliveryRules() {
        return Result.success(adminService.listRestaurantDeliveryRules());
    }

    /** 新增店铺：POST /api/admin/restaurant  body: { name, image?, cat?, desc?, minOrder?, ... } */
    @PostMapping("/restaurant")
    public Result<?> addRestaurant(@RequestBody Map<String, Object> body) {
        return Result.success(adminService.saveRestaurant(body));
    }

    /** 编辑店铺（店名 / 图片 / 简介 / 分类 / 起送价 / 营业状态等）：PUT /api/admin/restaurant */
    @PutMapping("/restaurant")
    public Result<?> updRestaurant(@RequestBody Map<String, Object> body) {
        return Result.success(adminService.saveRestaurant(body));
    }

    /** 删除店铺（连带删除店内菜品）：DELETE /api/admin/restaurant/{id} */
    @DeleteMapping("/restaurant/{id}")
    public Result<?> delRestaurant(@PathVariable Long id) {
        return Result.success(adminService.removeRestaurant(id));
    }

    /**
     * 改起送价 / 配送费：PUT /api/admin/restaurant/{id}/delivery
     * body: { minOrder, deliveryFee, eta?, openStatus?, operator? }
     */
    @PutMapping("/restaurant/{id}/delivery")
    public Result<?> updateRestaurantDelivery(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        return Result.success(adminService.updateRestaurantDelivery(id, body));
    }

    /** 起送价调整流水：GET /api/admin/restaurant/min-order-logs?limit=20 */
    @GetMapping("/restaurant/min-order-logs")
    public Result<?> listMinOrderLogs(@RequestParam(required = false) Integer limit) {
        return Result.success(adminService.listMinOrderLogs(limit));
    }

    /** 某店菜品：GET /api/admin/dish?restaurantId=1（不传则取第一家店） */
    @GetMapping("/dish")
    public Result<?> listDish(@RequestParam(required = false) Long restaurantId) {
        return Result.success(adminService.listDishes(restaurantId));
    }

    @PostMapping("/dish")
    public Result<?> addDish(@RequestBody AdminDishVO dish) {
        adminService.saveDish(dish);
        return Result.success();
    }

    @PutMapping("/dish")
    public Result<?> updDish(@RequestBody AdminDishVO dish) {
        adminService.saveDish(dish);
        return Result.success();
    }

    @DeleteMapping("/dish/{id}")
    public Result<?> delDish(@PathVariable Long id) {
        adminService.removeDish(id);
        return Result.success();
    }

    // ---------- 8. 价格（数字管理）----------
    /** 单条改价：PUT /api/admin/dish/{id}/price  body: { price: 12.50 } */
    @PutMapping("/dish/{id}/price")
    public Result<?> updateDishPrice(@PathVariable Long id, @RequestBody PriceUpdateRequest req) {
        adminService.updateDishPrice(id, req.getPrice());
        return Result.success();
    }

    /** 批量改价：POST /api/admin/dish/price/batch  body: { mode, value, ids } */
    @PostMapping("/dish/price/batch")
    public Result<?> batchUpdatePrice(@RequestBody PriceBatchRequest req) {
        int n = adminService.batchUpdatePrice(req.getMode(), req.getValue(), req.getIds());
        return Result.success(n);
    }

    // ---------- 6. 用户 ----------
    @GetMapping("/user")
    public Result<?> listUser() {
        return Result.success(adminService.listUsers());
    }

    // ---------- 9. 数字管理 · 经营数据看板 ----------
    /** 经营数据看板聚合指标：GET /api/admin/stats */
    @GetMapping("/stats")
    public Result<?> dashboardStats() {
        return Result.success(adminService.getDashboardStats());
    }

    @PutMapping("/user")
    public Result<?> updUser(@RequestBody AdminUser u) {
        adminService.updateUser(u);
        return Result.success();
    }

    @DeleteMapping("/user/{id}")
    public Result<?> delUser(@PathVariable Long id) {
        adminService.removeUser(id);
        return Result.success();
    }

    /** 查看某位用户的收货地址（对应前台「我的 → 收货地址管理」）：GET /api/admin/user/{id}/address */
    @GetMapping("/user/{id}/address")
    public Result<?> listUserAddress(@PathVariable Long id) {
        return Result.success(adminService.listUserAddresses(id));
    }

    /** 删除某位用户的收货地址：DELETE /api/admin/user/{id}/address/{addressId} */
    @DeleteMapping("/user/{id}/address/{addressId}")
    public Result<?> delUserAddress(@PathVariable Long id, @PathVariable Long addressId) {
        adminService.removeUserAddress(id, addressId);
        return Result.success();
    }

    // ---------- 7. 订单 ----------
    @GetMapping("/order")
    public Result<?> listOrder() {
        return Result.success(adminService.listOrders());
    }

    @PutMapping("/order/{id}/status")
    public Result<?> updOrderStatus(@PathVariable String id, @RequestBody Map<String, Object> body) {
        adminService.updateOrderStatus(id, (String) body.get("status"));
        return Result.success();
    }

    @DeleteMapping("/order/{id}")
    public Result<?> delOrder(@PathVariable String id) {
        adminService.removeOrder(id);
        return Result.success();
    }
}
