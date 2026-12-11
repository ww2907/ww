-- ============================================================
-- 食光 · 美食 —— 迁移脚本：头像支持自定义图片
-- 对应功能：我的页面可自由更换头像（上传图片 / emoji / 文字）
-- ------------------------------------------------------------
-- 背景：原 avatar 列为 varchar(16)，仅够存 emoji。改为支持
--       前端压缩后的 base64 data URL（data:image/jpeg;base64,...），
--       需要将列扩容为 MEDIUMTEXT（16MB，远超压缩后头像体积）。
-- 使用方式：在已执行 2026-11-04_profile_address.sql 的库上执行本脚本。
-- 幂等：可重复执行。
-- ============================================================

SET NAMES utf8mb4;

ALTER TABLE `user`
  MODIFY COLUMN `avatar` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '头像（emoji 或 data:image base64 图片；空串=用昵称首字作文字头像）';
