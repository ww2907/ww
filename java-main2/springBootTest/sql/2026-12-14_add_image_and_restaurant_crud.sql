-- ============================================================
-- 2026-12-14 后台支持「菜品 / 店铺」的图片与完整增删改查
-- ------------------------------------------------------------
-- 变更内容：
--   1) dish.image       菜品图片（同源地址，如 /api/uploads/dish-xxx.webp）
--   2) restaurant.image 店铺门头图（同上）
-- 均为可空新增列，历史数据 image 为空时前端继续按菜名/店名自动匹配图库，行为不变。
-- 执行方式：mysql -uroot -p123456 shiguang_food < 2026-12-14_add_image_and_restaurant_crud.sql
-- ============================================================

ALTER TABLE `dish`
  ADD COLUMN `image` VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '菜品图片地址（同源）' AFTER `emoji`;

ALTER TABLE `restaurant`
  ADD COLUMN `image` VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '店铺门头图地址（同源）' AFTER `emoji`;
