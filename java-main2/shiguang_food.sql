/*
 Navicat Premium Dump SQL

 Source Server         : test
 Source Server Type    : MySQL
 Source Server Version : 80039 (8.0.39)
 Source Host           : localhost:3306
 Source Schema         : shiguang_food

 Target Server Type    : MySQL
 Target Server Version : 80039 (8.0.39)
 File Encoding         : 65001

 Date: 14/12/2026 11:56:37
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for admin_account
-- ----------------------------
DROP TABLE IF EXISTS `admin_account`;
CREATE TABLE `admin_account`  (
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`account`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '后台管理员账号（BCrypt 密码，仅白名单账号可登录）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_account
-- ----------------------------
INSERT INTO `admin_account` VALUES ('www', '$2a$10$VgURhD5pSY/BOx3nw2cbNOQtaw0Yu3JoVg2HgzleQpPaxFALOjU8y');

-- ----------------------------
-- Table structure for admin_config
-- ----------------------------
DROP TABLE IF EXISTS `admin_config`;
CREATE TABLE `admin_config`  (
  `config_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `config_value` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`config_key`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '后台首页配置（导航 / 搜索 / 推荐，JSON 文本）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_config
-- ----------------------------
INSERT INTO `admin_config` VALUES ('nav', '{\"top\":[{\"id\":\"home\",\"label\":\"首页\",\"icon\":\"🏠\",\"sort\":1,\"enabled\":true},{\"id\":\"food\",\"label\":\"美食\",\"icon\":\"🍽️\",\"sort\":2,\"enabled\":true},{\"id\":\"order\",\"label\":\"订单\",\"icon\":\"🧾\",\"sort\":3,\"enabled\":true},{\"id\":\"mine\",\"label\":\"我的\",\"icon\":\"👤\",\"sort\":4,\"enabled\":true},{\"id\":\"cart\",\"label\":\"购物车\",\"icon\":\"🛒\",\"sort\":5,\"enabled\":true}],\"bottom\":[{\"id\":\"home\",\"label\":\"首页\",\"icon\":\"🏠\",\"sort\":1,\"enabled\":true},{\"id\":\"food\",\"label\":\"美食\",\"icon\":\"🍽️\",\"sort\":2,\"enabled\":true},{\"id\":\"order\",\"label\":\"订单\",\"icon\":\"🧾\",\"sort\":3,\"enabled\":true},{\"id\":\"mine\",\"label\":\"我的\",\"icon\":\"👤\",\"sort\":4,\"enabled\":true}]}');
INSERT INTO `admin_config` VALUES ('recommend', '{\"ids\":[62,63,46,43,21,13,3,1,2]}');
INSERT INTO `admin_config` VALUES ('search', '{\"placeholder\":\"想要找到你心中的白月光吗，那就点我吧！！！！！\",\"hotwords\":[\"牛肉面\",\"火锅\",\"轻食\",\"奶茶\",\"沙拉\",\"炸鸡\"]}');

-- ----------------------------
-- Table structure for admin_dashboard_stat
-- ----------------------------
DROP TABLE IF EXISTS `admin_dashboard_stat`;
CREATE TABLE `admin_dashboard_stat`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stat_group` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '指标组 overview/category_dist/price_dist/order_trend/top_dishes',
  `stat_key` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '指标键',
  `stat_label` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '指标名称',
  `stat_value` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '指标值',
  `stat_extra` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '补充值(金额/价格合计等)',
  `stat_date` date NULL DEFAULT NULL COMMENT '日期(订单趋势用)',
  `synced_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '同步时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台数字管理-经营指标快照(非实时数据源,重跑sync脚本刷新)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_dashboard_stat
-- ----------------------------
INSERT INTO `admin_dashboard_stat` VALUES (1, 'overview', 'orderTotal', '累计订单数', '35', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (2, 'overview', 'gmv', '累计营业额', '2025.00', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (3, 'overview', 'userTotal', '注册用户数', '15', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (4, 'overview', 'dishTotal', '菜品总数', '350', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (5, 'overview', 'dishOnSale', '在售菜品数', '350', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (6, 'overview', 'categoryTotal', '分类数', '25', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (7, 'overview', 'todayOrder', '今日订单数', '4', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (8, 'overview', 'todayGmv', '今日营业额', '0.00', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (9, 'category_dist', '19', '奶茶果茶', '50', '1060.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (10, 'category_dist', '16', '蛋糕千层', '39', '1022.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (11, 'category_dist', '24', '涮菜', '37', '1170.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (12, 'category_dist', '8', '汤面', '26', '599.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (13, 'category_dist', '21', '碗卷三明治', '26', '632.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (14, 'category_dist', '9', '拌面', '21', '436.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (15, 'category_dist', '12', '汉堡披萨', '18', '474.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (16, 'category_dist', '13', '炸鸡烤翅', '17', '409.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (17, 'category_dist', '17', '布丁芋泥', '16', '328.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (18, 'category_dist', '20', '沙拉', '15', '384.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (19, 'category_dist', '18', '咖啡', '15', '330.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (20, 'category_dist', '22', '浓汤饮品', '14', '224.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (21, 'category_dist', '15', '薯条小食', '14', '194.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (22, 'category_dist', '25', '火锅小食', '12', '264.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (23, 'category_dist', '14', '卷饭塔可', '11', '237.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (24, 'category_dist', '10', '馄饨抄手', '8', '133.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (25, 'category_dist', '23', '锅底', '6', '348.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (26, 'category_dist', '11', '粥粉小食', '5', '60.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (27, 'price_dist', '0-15', '0-15 元', '21', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (28, 'price_dist', '15-25', '15-25 元', '208', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (29, 'price_dist', '25-35', '25-35 元', '94', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (30, 'price_dist', '35-50', '35-50 元', '21', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (31, 'price_dist', '50+', '50+ 元', '6', '', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (32, 'order_trend', '2026-11-05', '2026-11-05', '0', '0.00', '2026-11-05', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (33, 'order_trend', '2026-11-06', '2026-11-06', '0', '0.00', '2026-11-06', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (34, 'order_trend', '2026-11-07', '2026-11-07', '0', '0.00', '2026-11-07', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (35, 'order_trend', '2026-11-08', '2026-11-08', '0', '0.00', '2026-11-08', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (36, 'order_trend', '2026-11-09', '2026-11-09', '1', '44.00', '2026-11-09', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (37, 'order_trend', '2026-11-10', '2026-11-10', '0', '0.00', '2026-11-10', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (38, 'order_trend', '2026-11-11', '2026-11-11', '1', '67.00', '2026-11-11', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (39, 'order_trend', '2026-11-12', '2026-11-12', '0', '0.00', '2026-11-12', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (40, 'order_trend', '2026-11-13', '2026-11-13', '0', '0.00', '2026-11-13', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (41, 'order_trend', '2026-11-14', '2026-11-14', '0', '0.00', '2026-11-14', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (42, 'order_trend', '2026-11-15', '2026-11-15', '0', '0.00', '2026-11-15', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (43, 'order_trend', '2026-11-16', '2026-11-16', '2', '69.00', '2026-11-16', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (44, 'order_trend', '2026-11-17', '2026-11-17', '0', '0.00', '2026-11-17', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (45, 'order_trend', '2026-11-18', '2026-11-18', '4', '226.00', '2026-11-18', '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (46, 'top_dishes', '藜麦时蔬碗', '藜麦时蔬碗', '15', '450.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (47, 'top_dishes', '深烘手冲单品', '深烘手冲单品', '14', '392.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (48, 'top_dishes', '红油抄手', '红油抄手', '10', '220.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (49, 'top_dishes', '韩式雪花炸鸡', '韩式雪花炸鸡', '10', '360.00', NULL, '2026-11-18 09:35:04');
INSERT INTO `admin_dashboard_stat` VALUES (50, 'top_dishes', '招牌牛肉面', '招牌牛肉面', '9', '252.00', NULL, '2026-11-18 09:35:04');

-- ----------------------------
-- Table structure for admin_dish
-- ----------------------------
DROP TABLE IF EXISTS `admin_dish`;
CREATE TABLE `admin_dish`  (
  `id` bigint NOT NULL COMMENT '菜品id(源自dish)',
  `restaurant_id` bigint NOT NULL COMMENT '所属店铺id',
  `restaurant_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '所属店铺名称',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '菜品名称',
  `price` decimal(8, 2) NOT NULL COMMENT '价格',
  `emoji` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '图标 emoji',
  `category_id` bigint NULL DEFAULT NULL COMMENT '三级分类id',
  `category_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '分类名称',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '描述',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `enabled` tinyint NULL DEFAULT 1 COMMENT '上架状态',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台菜品管理-数据快照(非实时数据源,后台实时CRUD走dish表)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_dish
-- ----------------------------
INSERT INTO `admin_dish` VALUES (1, 1, '巷子口牛肉面', '招牌牛肉面', 21.00, '🍜', 8, '汤面', '牛骨熬汤 8 小时，手工现拉，一勺辣油封神。', 1, 1);
INSERT INTO `admin_dish` VALUES (2, 1, '巷子口牛肉面', '红油抄手', 15.00, '🥟', 10, '馄饨抄手', '皮薄馅大，麻辣鲜香直冲天灵盖。', 2, 1);
INSERT INTO `admin_dish` VALUES (3, 1, '巷子口牛肉面', '酸辣肥肠面', 19.00, '🍜', 8, '汤面', '肥肠处理干净无异味，酸辣开胃。', 3, 1);
INSERT INTO `admin_dish` VALUES (4, 1, '巷子口牛肉面', '卤香豆干', 3.00, '🍢', 11, '粥粉小食', '老卤慢浸，越嚼越香的下饭小菜。', 4, 1);
INSERT INTO `admin_dish` VALUES (5, 1, '巷子口牛肉面', '冰镇酸梅汤', 1.00, '🥤', 11, '粥粉小食', '古法熬煮，解辣神器。', 5, 1);
INSERT INTO `admin_dish` VALUES (6, 2, '麦奇轻食沙拉', '鸡胸蔬菜沙拉', 26.00, '🥗', 20, '沙拉', '高蛋白低脂，油醋汁现拌。', 1, 1);
INSERT INTO `admin_dish` VALUES (7, 2, '麦奇轻食沙拉', '牛油果鸡蛋三明治', 24.00, '🥪', 21, '碗卷三明治', '全麦面包夹现切牛油果，给得慷慨。', 2, 1);
INSERT INTO `admin_dish` VALUES (8, 2, '麦奇轻食沙拉', '藜麦时蔬碗', 30.00, '🍚', 21, '碗卷三明治', '藜麦配当季时蔬，饱腹无负担。', 3, 1);
INSERT INTO `admin_dish` VALUES (9, 2, '麦奇轻食沙拉', '烤时蔬卷', 22.00, '🥙', 21, '碗卷三明治', '彩椒西葫芦现烤，清爽不油腻。', 4, 1);
INSERT INTO `admin_dish` VALUES (10, 2, '麦奇轻食沙拉', '鲜榨羽衣甘蓝汁', 16.00, '🥤', 22, '浓汤饮品', '当季果蔬冷压，微苦回甘。', 5, 1);
INSERT INTO `admin_dish` VALUES (11, 3, '糖潮甜品铺', '现烤舒芙蕾', 32.00, '🍮', 16, '蛋糕千层', '出炉即食，端上来还在抖，入口即化。', 1, 1);
INSERT INTO `admin_dish` VALUES (12, 3, '糖潮甜品铺', '海盐提拉米苏', 28.00, '🍰', 16, '蛋糕千层', '马斯卡彭配海盐，酒香恰到好处不齁。', 2, 1);
INSERT INTO `admin_dish` VALUES (13, 3, '糖潮甜品铺', '莓果千层', 30.00, '🍓', 16, '蛋糕千层', '层层奶油夹鲜莓，酸得清醒。', 3, 1);
INSERT INTO `admin_dish` VALUES (14, 3, '糖潮甜品铺', '焦糖布丁', 20.00, '🍮', 17, '布丁芋泥', '丝滑布丁淋焦糖脆壳。', 4, 1);
INSERT INTO `admin_dish` VALUES (15, 3, '糖潮甜品铺', '芋泥啵啵杯', 24.00, '🧋', 17, '布丁芋泥', '手捣芋泥配 Q 弹啵啵，料足。', 5, 1);
INSERT INTO `admin_dish` VALUES (16, 4, '拾光咖啡', '深烘手冲单品', 28.00, '☕', 18, '咖啡', '埃塞俄比亚豆，风味干净带果酸。', 1, 1);
INSERT INTO `admin_dish` VALUES (17, 4, '拾光咖啡', '生椰拿铁', 22.00, '🥥', 18, '咖啡', '椰香浓郁顺滑，每天续命。', 2, 1);
INSERT INTO `admin_dish` VALUES (18, 4, '拾光咖啡', '桂花乌龙拿铁', 26.00, '🍵', 18, '咖啡', '桂花清香配乌龙尾韵，悠长。', 3, 1);
INSERT INTO `admin_dish` VALUES (19, 4, '拾光咖啡', '气泡美式', 20.00, '🥤', 18, '咖啡', '清爽气泡配醇厚咖啡。', 4, 1);
INSERT INTO `admin_dish` VALUES (20, 4, '拾光咖啡', '脏脏可可', 24.00, '🍫', 18, '咖啡', '可可碎配奶盖，罪恶但满足。', 5, 1);
INSERT INTO `admin_dish` VALUES (21, 5, '老成都火锅', '麻辣牛油锅', 58.00, '🍲', 23, '锅底', '牛油锅底，越煮越香。', 1, 1);
INSERT INTO `admin_dish` VALUES (22, 5, '老成都火锅', '鲜切黄喉', 42.00, '🥩', 24, '涮菜', '脆嫩弹牙，七上八下。', 2, 1);
INSERT INTO `admin_dish` VALUES (23, 5, '老成都火锅', '手打虾滑', 32.00, '🦐', 24, '涮菜', '现打虾滑，弹到弹牙。', 3, 1);
INSERT INTO `admin_dish` VALUES (24, 5, '老成都火锅', '现炸酥肉', 28.00, '🍗', 25, '火锅小食', '外酥里嫩，直接吃或下锅都香。', 4, 1);
INSERT INTO `admin_dish` VALUES (25, 5, '老成都火锅', '红糖糍粑', 16.00, '🍡', 25, '火锅小食', '现炸糍粑裹黄豆粉，软糯。', 5, 1);
INSERT INTO `admin_dish` VALUES (26, 6, '脆脆炸鸡铺', '韩式雪花炸鸡', 36.00, '🍗', 13, '炸鸡烤翅', '外皮酥到掉渣，裹韩式甜辣酱。', 1, 1);
INSERT INTO `admin_dish` VALUES (27, 6, '脆脆炸鸡铺', '安格斯牛肉堡', 28.00, '🍔', 12, '汉堡披萨', '现煎牛肉饼多汁，一口爆汁。', 2, 1);
INSERT INTO `admin_dish` VALUES (28, 6, '脆脆炸鸡铺', '黄金薯条', 12.00, '🍟', 15, '薯条小食', '现炸金黄，外脆内软。', 3, 1);
INSERT INTO `admin_dish` VALUES (29, 6, '脆脆炸鸡铺', '芝士薯泥', 14.00, '🧀', 15, '薯条小食', '拉丝芝士，绵密。', 4, 1);
INSERT INTO `admin_dish` VALUES (30, 6, '脆脆炸鸡铺', '蜂蜜芥末鸡块', 20.00, '🍗', 13, '炸鸡烤翅', '蘸酱解腻，一口一个。', 5, 1);
INSERT INTO `admin_dish` VALUES (31, 7, '阿婆云吞面', '鲜虾云吞面', 24.00, '🍜', 8, '汤面', '手工云吞，整只鲜虾弹牙。', 1, 1);
INSERT INTO `admin_dish` VALUES (32, 7, '阿婆云吞面', '老北京炸酱面', 20.00, '🍜', 9, '拌面', '老味道还原，咸香浓郁。', 2, 1);
INSERT INTO `admin_dish` VALUES (33, 7, '阿婆云吞面', '鲜虾仁肠粉', 18.00, '🍥', 11, '粥粉小食', '米皮滑嫩，酱油鲜甜。', 3, 1);
INSERT INTO `admin_dish` VALUES (34, 7, '阿婆云吞面', '艇仔粥', 16.00, '🥣', 11, '粥粉小食', '料足绵滑，暖到心里。', 4, 1);
INSERT INTO `admin_dish` VALUES (35, 7, '阿婆云吞面', '萝卜牛杂', 22.00, '🍲', 11, '粥粉小食', '慢炖入味，软烂鲜香。', 5, 1);
INSERT INTO `admin_dish` VALUES (36, 8, '莓日茶研', '草莓啵啵鲜奶茶', 22.00, '🧋', 19, '奶茶果茶', '当季鲜草莓现打，料足。', 1, 1);
INSERT INTO `admin_dish` VALUES (37, 8, '莓日茶研', '多肉葡萄', 24.00, '🍇', 19, '奶茶果茶', '整颗去皮葡萄，清爽不涩。', 2, 1);
INSERT INTO `admin_dish` VALUES (38, 8, '莓日茶研', '茉莉奶绿', 18.00, '🍵', 19, '奶茶果茶', '茉莉清香配奶绿。', 3, 1);
INSERT INTO `admin_dish` VALUES (39, 8, '莓日茶研', '杨枝甘露', 26.00, '🥭', 19, '奶茶果茶', '芒果西柚椰浆，港式地道。', 4, 1);
INSERT INTO `admin_dish` VALUES (40, 8, '莓日茶研', '柠檬冷萃', 20.00, '🍋', 19, '奶茶果茶', '冷萃茶配鲜柠檬，夏天续命水。', 5, 1);
INSERT INTO `admin_dish` VALUES (41, 9, '老街口面馆', '老街口招牌牛肉面', 28.00, '🍜', 8, '汤面', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 1, 1);
INSERT INTO `admin_dish` VALUES (42, 9, '老街口面馆', '老街口番茄鸡蛋面', 22.00, '🍜', 8, '汤面', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 2, 1);
INSERT INTO `admin_dish` VALUES (43, 9, '老街口面馆', '老街口红油拌面', 20.00, '🍜', 9, '拌面', '芝麻酱配辣油，拌匀每一根面。', 3, 1);
INSERT INTO `admin_dish` VALUES (44, 9, '老街口面馆', '老街口酸菜肉丝面', 24.00, '🍜', 8, '汤面', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 4, 1);
INSERT INTO `admin_dish` VALUES (45, 9, '老街口面馆', '老街口葱油拌面', 18.00, '🍜', 9, '拌面', '小葱熬油，香气扑鼻，简单却上瘾。', 5, 1);
INSERT INTO `admin_dish` VALUES (46, 10, '小满面馆', '小满红烧排骨面', 30.00, '🍜', 8, '汤面', '排骨炖到脱骨，汤浓肉香。', 1, 1);
INSERT INTO `admin_dish` VALUES (47, 10, '小满面馆', '小满三鲜馄饨', 16.00, '🥟', 10, '馄饨抄手', '皮薄馅大，整只鲜虾弹牙。', 2, 1);
INSERT INTO `admin_dish` VALUES (48, 10, '小满面馆', '小满炸酱面', 20.00, '🍜', 9, '拌面', '老北京风味，咸香浓郁。', 3, 1);
INSERT INTO `admin_dish` VALUES (49, 10, '小满面馆', '小满担担面', 22.00, '🍜', 9, '拌面', '麻麻辣辣，芽菜肉臊铺满碗。', 4, 1);
INSERT INTO `admin_dish` VALUES (50, 10, '小满面馆', '小满阳春面', 14.00, '🍜', 8, '汤面', '清汤挂面，猪油葱花，朴素暖心。', 5, 1);
INSERT INTO `admin_dish` VALUES (51, 11, '见一面面馆', '见一面油泼面', 24.00, '🍜', 9, '拌面', '滚油一泼，辣香四起。', 1, 1);
INSERT INTO `admin_dish` VALUES (52, 11, '见一面面馆', '见一面雪菜肉丝面', 21.00, '🍜', 8, '汤面', '雪菜提鲜，肉丝爽滑。', 2, 1);
INSERT INTO `admin_dish` VALUES (53, 11, '见一面面馆', '见一面小笼汤包', 18.00, '🥟', 10, '馄饨抄手', '皮薄汁多，轻轻一咬爆汤。', 3, 1);
INSERT INTO `admin_dish` VALUES (54, 11, '见一面面馆', '见一面招牌牛肉面', 28.00, '🍜', 8, '汤面', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 4, 1);
INSERT INTO `admin_dish` VALUES (55, 11, '见一面面馆', '见一面番茄鸡蛋面', 22.00, '🍜', 8, '汤面', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 5, 1);
INSERT INTO `admin_dish` VALUES (56, 12, '煮意面馆', '煮意红油拌面', 20.00, '🍜', 9, '拌面', '芝麻酱配辣油，拌匀每一根面。', 1, 1);
INSERT INTO `admin_dish` VALUES (57, 12, '煮意面馆', '煮意酸菜肉丝面', 24.00, '🍜', 8, '汤面', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 2, 1);
INSERT INTO `admin_dish` VALUES (58, 12, '煮意面馆', '煮意葱油拌面', 18.00, '🍜', 9, '拌面', '小葱熬油，香气扑鼻，简单却上瘾。', 3, 1);
INSERT INTO `admin_dish` VALUES (59, 12, '煮意面馆', '煮意红烧排骨面', 30.00, '🍜', 8, '汤面', '排骨炖到脱骨，汤浓肉香。', 4, 1);
INSERT INTO `admin_dish` VALUES (60, 12, '煮意面馆', '煮意三鲜馄饨', 16.00, '🥟', 10, '馄饨抄手', '皮薄馅大，整只鲜虾弹牙。', 5, 1);
INSERT INTO `admin_dish` VALUES (61, 13, '汤先生面馆', '汤先生炸酱面', 20.00, '🍜', 9, '拌面', '老北京风味，咸香浓郁。', 1, 1);
INSERT INTO `admin_dish` VALUES (62, 13, '汤先生面馆', '汤先生担担面', 22.00, '🍜', 9, '拌面', '麻麻辣辣，芽菜肉臊铺满碗。', 2, 1);
INSERT INTO `admin_dish` VALUES (63, 13, '汤先生面馆', '汤先生阳春面', 14.00, '🍜', 8, '汤面', '清汤挂面，猪油葱花，朴素暖心。', 3, 1);
INSERT INTO `admin_dish` VALUES (64, 13, '汤先生面馆', '汤先生油泼面', 24.00, '🍜', 9, '拌面', '滚油一泼，辣香四起。', 4, 1);
INSERT INTO `admin_dish` VALUES (65, 13, '汤先生面馆', '汤先生雪菜肉丝面', 21.00, '🍜', 8, '汤面', '雪菜提鲜，肉丝爽滑。', 5, 1);
INSERT INTO `admin_dish` VALUES (66, 14, '暖食面馆', '暖食小笼汤包', 18.00, '🥟', 10, '馄饨抄手', '皮薄汁多，轻轻一咬爆汤。', 1, 1);
INSERT INTO `admin_dish` VALUES (67, 14, '暖食面馆', '暖食招牌牛肉面', 28.00, '🍜', 8, '汤面', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 2, 1);
INSERT INTO `admin_dish` VALUES (68, 14, '暖食面馆', '暖食番茄鸡蛋面', 22.00, '🍜', 8, '汤面', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 3, 1);
INSERT INTO `admin_dish` VALUES (69, 14, '暖食面馆', '暖食红油拌面', 20.00, '🍜', 9, '拌面', '芝麻酱配辣油，拌匀每一根面。', 4, 1);
INSERT INTO `admin_dish` VALUES (70, 14, '暖食面馆', '暖食酸菜肉丝面', 24.00, '🍜', 8, '汤面', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 5, 1);
INSERT INTO `admin_dish` VALUES (71, 15, '晨光面馆', '晨光葱油拌面', 18.00, '🍜', 9, '拌面', '小葱熬油，香气扑鼻，简单却上瘾。', 1, 1);
INSERT INTO `admin_dish` VALUES (72, 15, '晨光面馆', '晨光红烧排骨面', 30.00, '🍜', 8, '汤面', '排骨炖到脱骨，汤浓肉香。', 2, 1);
INSERT INTO `admin_dish` VALUES (73, 15, '晨光面馆', '晨光三鲜馄饨', 16.00, '🥟', 10, '馄饨抄手', '皮薄馅大，整只鲜虾弹牙。', 3, 1);
INSERT INTO `admin_dish` VALUES (74, 15, '晨光面馆', '晨光炸酱面', 20.00, '🍜', 9, '拌面', '老北京风味，咸香浓郁。', 4, 1);
INSERT INTO `admin_dish` VALUES (75, 15, '晨光面馆', '晨光担担面', 22.00, '🍜', 9, '拌面', '麻麻辣辣，芽菜肉臊铺满碗。', 5, 1);
INSERT INTO `admin_dish` VALUES (76, 16, '巷尾面馆', '巷尾阳春面', 14.00, '🍜', 8, '汤面', '清汤挂面，猪油葱花，朴素暖心。', 1, 1);
INSERT INTO `admin_dish` VALUES (77, 16, '巷尾面馆', '巷尾油泼面', 24.00, '🍜', 9, '拌面', '滚油一泼，辣香四起。', 2, 1);
INSERT INTO `admin_dish` VALUES (78, 16, '巷尾面馆', '巷尾雪菜肉丝面', 21.00, '🍜', 8, '汤面', '雪菜提鲜，肉丝爽滑。', 3, 1);
INSERT INTO `admin_dish` VALUES (79, 16, '巷尾面馆', '巷尾小笼汤包', 18.00, '🥟', 10, '馄饨抄手', '皮薄汁多，轻轻一咬爆汤。', 4, 1);
INSERT INTO `admin_dish` VALUES (80, 16, '巷尾面馆', '巷尾招牌牛肉面', 28.00, '🍜', 8, '汤面', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 5, 1);
INSERT INTO `admin_dish` VALUES (81, 17, '面香居面馆', '面香居番茄鸡蛋面', 22.00, '🍜', 8, '汤面', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 1, 1);
INSERT INTO `admin_dish` VALUES (82, 17, '面香居面馆', '面香居红油拌面', 20.00, '🍜', 9, '拌面', '芝麻酱配辣油，拌匀每一根面。', 2, 1);
INSERT INTO `admin_dish` VALUES (83, 17, '面香居面馆', '面香居酸菜肉丝面', 24.00, '🍜', 8, '汤面', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 3, 1);
INSERT INTO `admin_dish` VALUES (84, 17, '面香居面馆', '面香居葱油拌面', 18.00, '🍜', 9, '拌面', '小葱熬油，香气扑鼻，简单却上瘾。', 4, 1);
INSERT INTO `admin_dish` VALUES (85, 17, '面香居面馆', '面香居红烧排骨面', 30.00, '🍜', 8, '汤面', '排骨炖到脱骨，汤浓肉香。', 5, 1);
INSERT INTO `admin_dish` VALUES (86, 18, '北方味面馆', '北方味三鲜馄饨', 16.00, '🥟', 10, '馄饨抄手', '皮薄馅大，整只鲜虾弹牙。', 1, 1);
INSERT INTO `admin_dish` VALUES (87, 18, '北方味面馆', '北方味炸酱面', 20.00, '🍜', 9, '拌面', '老北京风味，咸香浓郁。', 2, 1);
INSERT INTO `admin_dish` VALUES (88, 18, '北方味面馆', '北方味担担面', 22.00, '🍜', 9, '拌面', '麻麻辣辣，芽菜肉臊铺满碗。', 3, 1);
INSERT INTO `admin_dish` VALUES (89, 18, '北方味面馆', '北方味阳春面', 14.00, '🍜', 8, '汤面', '清汤挂面，猪油葱花，朴素暖心。', 4, 1);
INSERT INTO `admin_dish` VALUES (90, 18, '北方味面馆', '北方味油泼面', 24.00, '🍜', 9, '拌面', '滚油一泼，辣香四起。', 5, 1);
INSERT INTO `admin_dish` VALUES (91, 19, '饱饱快餐', '饱饱韩式雪花炸鸡', 36.00, '🍗', 13, '炸鸡烤翅', '外皮酥到掉渣，裹韩式甜辣酱。', 1, 1);
INSERT INTO `admin_dish` VALUES (92, 19, '饱饱快餐', '饱饱安格斯牛肉堡', 28.00, '🍔', 12, '汉堡披萨', '现煎牛肉饼多汁，一口爆汁。', 2, 1);
INSERT INTO `admin_dish` VALUES (93, 19, '饱饱快餐', '饱饱黄金薯条', 12.00, '🍟', 15, '薯条小食', '现炸金黄，外脆内软。', 3, 1);
INSERT INTO `admin_dish` VALUES (94, 19, '饱饱快餐', '饱饱芝士薯泥', 14.00, '🧀', 15, '薯条小食', '拉丝芝士，绵密。', 4, 1);
INSERT INTO `admin_dish` VALUES (95, 19, '饱饱快餐', '饱饱蜂蜜芥末鸡块', 20.00, '🍗', 13, '炸鸡烤翅', '蘸酱解腻，一口一个。', 5, 1);
INSERT INTO `admin_dish` VALUES (96, 20, '大口快餐', '大口夏威夷披萨', 32.00, '🍕', 12, '汉堡披萨', '菠萝配培根，咸甜交织。', 1, 1);
INSERT INTO `admin_dish` VALUES (97, 20, '大口快餐', '大口鸡肉卷', 26.00, '🥙', 14, '卷饭塔可', '现烤饼皮裹嫩鸡，清爽不腻。', 2, 1);
INSERT INTO `admin_dish` VALUES (98, 20, '大口快餐', '大口香辣鸡翅', 18.00, '🍗', 13, '炸鸡烤翅', '外皮焦香，咬开汁水四溢。', 3, 1);
INSERT INTO `admin_dish` VALUES (99, 20, '大口快餐', '大口照烧鸡腿饭', 22.00, '🍚', 14, '卷饭塔可', '鸡腿煎香淋照烧，配米饭绝了。', 4, 1);
INSERT INTO `admin_dish` VALUES (100, 20, '大口快餐', '大口冰镇可乐', 16.00, '🥤', 15, '薯条小食', '气足冰爽，炸鸡最佳拍档。', 5, 1);
INSERT INTO `admin_dish` VALUES (101, 21, '急急快餐', '急急双层芝士堡', 24.00, '🍔', 12, '汉堡披萨', '两片牛肉饼夹芝士，罪恶满足。', 1, 1);
INSERT INTO `admin_dish` VALUES (102, 21, '急急快餐', '急急墨西哥塔可', 15.00, '🌮', 14, '卷饭塔可', '脆壳裹牛肉丁，酸辣开胃。', 2, 1);
INSERT INTO `admin_dish` VALUES (103, 21, '急急快餐', '急急盐酥鸡', 19.00, '🍗', 13, '炸鸡烤翅', '九层塔加持，越嚼越香。', 3, 1);
INSERT INTO `admin_dish` VALUES (104, 21, '急急快餐', '急急韩式雪花炸鸡', 36.00, '🍗', 13, '炸鸡烤翅', '外皮酥到掉渣，裹韩式甜辣酱。', 4, 1);
INSERT INTO `admin_dish` VALUES (105, 21, '急急快餐', '急急安格斯牛肉堡', 28.00, '🍔', 12, '汉堡披萨', '现煎牛肉饼多汁，一口爆汁。', 5, 1);
INSERT INTO `admin_dish` VALUES (106, 22, '饱嗝快餐', '饱嗝黄金薯条', 12.00, '🍟', 15, '薯条小食', '现炸金黄，外脆内软。', 1, 1);
INSERT INTO `admin_dish` VALUES (107, 22, '饱嗝快餐', '饱嗝芝士薯泥', 14.00, '🧀', 15, '薯条小食', '拉丝芝士，绵密。', 2, 1);
INSERT INTO `admin_dish` VALUES (108, 22, '饱嗝快餐', '饱嗝蜂蜜芥末鸡块', 20.00, '🍗', 13, '炸鸡烤翅', '蘸酱解腻，一口一个。', 3, 1);
INSERT INTO `admin_dish` VALUES (109, 22, '饱嗝快餐', '饱嗝夏威夷披萨', 32.00, '🍕', 12, '汉堡披萨', '菠萝配培根，咸甜交织。', 4, 1);
INSERT INTO `admin_dish` VALUES (110, 22, '饱嗝快餐', '饱嗝鸡肉卷', 26.00, '🥙', 14, '卷饭塔可', '现烤饼皮裹嫩鸡，清爽不腻。', 5, 1);
INSERT INTO `admin_dish` VALUES (111, 23, '快乐快餐', '快乐香辣鸡翅', 18.00, '🍗', 13, '炸鸡烤翅', '外皮焦香，咬开汁水四溢。', 1, 1);
INSERT INTO `admin_dish` VALUES (112, 23, '快乐快餐', '快乐照烧鸡腿饭', 22.00, '🍚', 14, '卷饭塔可', '鸡腿煎香淋照烧，配米饭绝了。', 2, 1);
INSERT INTO `admin_dish` VALUES (113, 23, '快乐快餐', '快乐冰镇可乐', 16.00, '🥤', 15, '薯条小食', '气足冰爽，炸鸡最佳拍档。', 3, 1);
INSERT INTO `admin_dish` VALUES (114, 23, '快乐快餐', '快乐双层芝士堡', 24.00, '🍔', 12, '汉堡披萨', '两片牛肉饼夹芝士，罪恶满足。', 4, 1);
INSERT INTO `admin_dish` VALUES (115, 23, '快乐快餐', '快乐墨西哥塔可', 15.00, '🌮', 14, '卷饭塔可', '脆壳裹牛肉丁，酸辣开胃。', 5, 1);
INSERT INTO `admin_dish` VALUES (116, 24, '薯叔快餐', '薯叔盐酥鸡', 19.00, '🍗', 13, '炸鸡烤翅', '九层塔加持，越嚼越香。', 1, 1);
INSERT INTO `admin_dish` VALUES (117, 24, '薯叔快餐', '薯叔韩式雪花炸鸡', 36.00, '🍗', 13, '炸鸡烤翅', '外皮酥到掉渣，裹韩式甜辣酱。', 2, 1);
INSERT INTO `admin_dish` VALUES (118, 24, '薯叔快餐', '薯叔安格斯牛肉堡', 28.00, '🍔', 12, '汉堡披萨', '现煎牛肉饼多汁，一口爆汁。', 3, 1);
INSERT INTO `admin_dish` VALUES (119, 24, '薯叔快餐', '薯叔黄金薯条', 12.00, '🍟', 15, '薯条小食', '现炸金黄，外脆内软。', 4, 1);
INSERT INTO `admin_dish` VALUES (120, 24, '薯叔快餐', '薯叔芝士薯泥', 14.00, '🧀', 15, '薯条小食', '拉丝芝士，绵密。', 5, 1);
INSERT INTO `admin_dish` VALUES (121, 25, '炸物快餐', '炸物蜂蜜芥末鸡块', 20.00, '🍗', 13, '炸鸡烤翅', '蘸酱解腻，一口一个。', 1, 1);
INSERT INTO `admin_dish` VALUES (122, 25, '炸物快餐', '炸物夏威夷披萨', 32.00, '🍕', 12, '汉堡披萨', '菠萝配培根，咸甜交织。', 2, 1);
INSERT INTO `admin_dish` VALUES (123, 25, '炸物快餐', '炸物鸡肉卷', 26.00, '🥙', 14, '卷饭塔可', '现烤饼皮裹嫩鸡，清爽不腻。', 3, 1);
INSERT INTO `admin_dish` VALUES (124, 25, '炸物快餐', '炸物香辣鸡翅', 18.00, '🍗', 13, '炸鸡烤翅', '外皮焦香，咬开汁水四溢。', 4, 1);
INSERT INTO `admin_dish` VALUES (125, 25, '炸物快餐', '炸物照烧鸡腿饭', 22.00, '🍚', 14, '卷饭塔可', '鸡腿煎香淋照烧，配米饭绝了。', 5, 1);
INSERT INTO `admin_dish` VALUES (126, 26, '饱了快餐', '饱了冰镇可乐', 16.00, '🥤', 15, '薯条小食', '气足冰爽，炸鸡最佳拍档。', 1, 1);
INSERT INTO `admin_dish` VALUES (127, 26, '饱了快餐', '饱了双层芝士堡', 24.00, '🍔', 12, '汉堡披萨', '两片牛肉饼夹芝士，罪恶满足。', 2, 1);
INSERT INTO `admin_dish` VALUES (128, 26, '饱了快餐', '饱了墨西哥塔可', 15.00, '🌮', 14, '卷饭塔可', '脆壳裹牛肉丁，酸辣开胃。', 3, 1);
INSERT INTO `admin_dish` VALUES (129, 26, '饱了快餐', '饱了盐酥鸡', 19.00, '🍗', 13, '炸鸡烤翅', '九层塔加持，越嚼越香。', 4, 1);
INSERT INTO `admin_dish` VALUES (130, 26, '饱了快餐', '饱了韩式雪花炸鸡', 36.00, '🍗', 13, '炸鸡烤翅', '外皮酥到掉渣，裹韩式甜辣酱。', 5, 1);
INSERT INTO `admin_dish` VALUES (131, 27, '嗨吃快餐', '嗨吃安格斯牛肉堡', 28.00, '🍔', 12, '汉堡披萨', '现煎牛肉饼多汁，一口爆汁。', 1, 1);
INSERT INTO `admin_dish` VALUES (132, 27, '嗨吃快餐', '嗨吃黄金薯条', 12.00, '🍟', 15, '薯条小食', '现炸金黄，外脆内软。', 2, 1);
INSERT INTO `admin_dish` VALUES (133, 27, '嗨吃快餐', '嗨吃芝士薯泥', 14.00, '🧀', 15, '薯条小食', '拉丝芝士，绵密。', 3, 1);
INSERT INTO `admin_dish` VALUES (134, 27, '嗨吃快餐', '嗨吃蜂蜜芥末鸡块', 20.00, '🍗', 13, '炸鸡烤翅', '蘸酱解腻，一口一个。', 4, 1);
INSERT INTO `admin_dish` VALUES (135, 27, '嗨吃快餐', '嗨吃夏威夷披萨', 32.00, '🍕', 12, '汉堡披萨', '菠萝配培根，咸甜交织。', 5, 1);
INSERT INTO `admin_dish` VALUES (136, 28, '速达快餐', '速达鸡肉卷', 26.00, '🥙', 14, '卷饭塔可', '现烤饼皮裹嫩鸡，清爽不腻。', 1, 1);
INSERT INTO `admin_dish` VALUES (137, 28, '速达快餐', '速达香辣鸡翅', 18.00, '🍗', 13, '炸鸡烤翅', '外皮焦香，咬开汁水四溢。', 2, 1);
INSERT INTO `admin_dish` VALUES (138, 28, '速达快餐', '速达照烧鸡腿饭', 22.00, '🍚', 14, '卷饭塔可', '鸡腿煎香淋照烧，配米饭绝了。', 3, 1);
INSERT INTO `admin_dish` VALUES (139, 28, '速达快餐', '速达冰镇可乐', 16.00, '🥤', 15, '薯条小食', '气足冰爽，炸鸡最佳拍档。', 4, 1);
INSERT INTO `admin_dish` VALUES (140, 28, '速达快餐', '速达双层芝士堡', 24.00, '🍔', 12, '汉堡披萨', '两片牛肉饼夹芝士，罪恶满足。', 5, 1);
INSERT INTO `admin_dish` VALUES (141, 29, '汉堡侠快餐', '汉堡侠墨西哥塔可', 15.00, '🌮', 12, '汉堡披萨', '脆壳裹牛肉丁，酸辣开胃。', 1, 1);
INSERT INTO `admin_dish` VALUES (142, 29, '汉堡侠快餐', '汉堡侠盐酥鸡', 19.00, '🍗', 12, '汉堡披萨', '九层塔加持，越嚼越香。', 2, 1);
INSERT INTO `admin_dish` VALUES (143, 29, '汉堡侠快餐', '汉堡侠韩式雪花炸鸡', 36.00, '🍗', 12, '汉堡披萨', '外皮酥到掉渣，裹韩式甜辣酱。', 3, 1);
INSERT INTO `admin_dish` VALUES (144, 29, '汉堡侠快餐', '汉堡侠安格斯牛肉堡', 28.00, '🍔', 12, '汉堡披萨', '现煎牛肉饼多汁，一口爆汁。', 4, 1);
INSERT INTO `admin_dish` VALUES (145, 29, '汉堡侠快餐', '汉堡侠黄金薯条', 12.00, '🍟', 12, '汉堡披萨', '现炸金黄，外脆内软。', 5, 1);
INSERT INTO `admin_dish` VALUES (146, 30, '甜心甜品', '甜心现烤舒芙蕾', 32.00, '🍮', 16, '蛋糕千层', '出炉即食，端上来还在抖，入口即化。', 1, 1);
INSERT INTO `admin_dish` VALUES (147, 30, '甜心甜品', '甜心海盐提拉米苏', 28.00, '🍰', 16, '蛋糕千层', '马斯卡彭配海盐，酒香恰到好处不齁。', 2, 1);
INSERT INTO `admin_dish` VALUES (148, 30, '甜心甜品', '甜心莓果千层', 30.00, '🍓', 16, '蛋糕千层', '层层奶油夹鲜莓，酸得清醒。', 3, 1);
INSERT INTO `admin_dish` VALUES (149, 30, '甜心甜品', '甜心焦糖布丁', 20.00, '🍮', 17, '布丁芋泥', '丝滑布丁淋焦糖脆壳。', 4, 1);
INSERT INTO `admin_dish` VALUES (150, 30, '甜心甜品', '甜心芋泥啵啵杯', 24.00, '🧋', 17, '布丁芋泥', '手捣芋泥配 Q 弹啵啵，料足。', 5, 1);
INSERT INTO `admin_dish` VALUES (151, 31, '奶油甜品', '奶油香草纸杯蛋糕', 26.00, '🧁', 16, '蛋糕千层', '绵软蛋糕配香草奶油，童年的味道。', 1, 1);
INSERT INTO `admin_dish` VALUES (152, 31, '奶油甜品', '奶油爆浆甜甜圈', 22.00, '🍩', 16, '蛋糕千层', '咬开流心，甜度刚刚好。', 2, 1);
INSERT INTO `admin_dish` VALUES (153, 31, '奶油甜品', '奶油黄油曲奇', 18.00, '🍪', 16, '蛋糕千层', '现烤酥香，奶味十足。', 3, 1);
INSERT INTO `admin_dish` VALUES (154, 31, '奶油甜品', '奶油巧克力熔岩', 28.00, '🍫', 16, '蛋糕千层', '切开爆浆，热吃最佳。', 4, 1);
INSERT INTO `admin_dish` VALUES (155, 31, '奶油甜品', '奶油苹果派', 20.00, '🥧', 16, '蛋糕千层', '肉桂苹果馅，外皮酥脆。', 5, 1);
INSERT INTO `admin_dish` VALUES (156, 32, '莓好甜品', '莓好大福团子', 16.00, '🍡', 17, '布丁芋泥', '软糯麻薯裹豆沙，一口一个。', 1, 1);
INSERT INTO `admin_dish` VALUES (157, 32, '莓好甜品', '莓好现烤舒芙蕾', 32.00, '🍮', 16, '蛋糕千层', '出炉即食，端上来还在抖，入口即化。', 2, 1);
INSERT INTO `admin_dish` VALUES (158, 32, '莓好甜品', '莓好海盐提拉米苏', 28.00, '🍰', 16, '蛋糕千层', '马斯卡彭配海盐，酒香恰到好处不齁。', 3, 1);
INSERT INTO `admin_dish` VALUES (159, 32, '莓好甜品', '莓好莓果千层', 30.00, '🍓', 16, '蛋糕千层', '层层奶油夹鲜莓，酸得清醒。', 4, 1);
INSERT INTO `admin_dish` VALUES (160, 32, '莓好甜品', '莓好焦糖布丁', 20.00, '🍮', 17, '布丁芋泥', '丝滑布丁淋焦糖脆壳。', 5, 1);
INSERT INTO `admin_dish` VALUES (161, 33, '半糖甜品', '半糖芋泥啵啵杯', 24.00, '🧋', 17, '布丁芋泥', '手捣芋泥配 Q 弹啵啵，料足。', 1, 1);
INSERT INTO `admin_dish` VALUES (162, 33, '半糖甜品', '半糖香草纸杯蛋糕', 26.00, '🧁', 16, '蛋糕千层', '绵软蛋糕配香草奶油，童年的味道。', 2, 1);
INSERT INTO `admin_dish` VALUES (163, 33, '半糖甜品', '半糖爆浆甜甜圈', 22.00, '🍩', 16, '蛋糕千层', '咬开流心，甜度刚刚好。', 3, 1);
INSERT INTO `admin_dish` VALUES (164, 33, '半糖甜品', '半糖黄油曲奇', 18.00, '🍪', 16, '蛋糕千层', '现烤酥香，奶味十足。', 4, 1);
INSERT INTO `admin_dish` VALUES (165, 33, '半糖甜品', '半糖巧克力熔岩', 28.00, '🍫', 16, '蛋糕千层', '切开爆浆，热吃最佳。', 5, 1);
INSERT INTO `admin_dish` VALUES (166, 34, '糯糯甜品', '糯糯苹果派', 20.00, '🥧', 16, '蛋糕千层', '肉桂苹果馅，外皮酥脆。', 1, 1);
INSERT INTO `admin_dish` VALUES (167, 34, '糯糯甜品', '糯糯大福团子', 16.00, '🍡', 17, '布丁芋泥', '软糯麻薯裹豆沙，一口一个。', 2, 1);
INSERT INTO `admin_dish` VALUES (168, 34, '糯糯甜品', '糯糯现烤舒芙蕾', 32.00, '🍮', 16, '蛋糕千层', '出炉即食，端上来还在抖，入口即化。', 3, 1);
INSERT INTO `admin_dish` VALUES (169, 34, '糯糯甜品', '糯糯海盐提拉米苏', 28.00, '🍰', 16, '蛋糕千层', '马斯卡彭配海盐，酒香恰到好处不齁。', 4, 1);
INSERT INTO `admin_dish` VALUES (170, 34, '糯糯甜品', '糯糯莓果千层', 30.00, '🍓', 16, '蛋糕千层', '层层奶油夹鲜莓，酸得清醒。', 5, 1);
INSERT INTO `admin_dish` VALUES (171, 35, '焙焙甜品', '焙焙焦糖布丁', 20.00, '🍮', 17, '布丁芋泥', '丝滑布丁淋焦糖脆壳。', 1, 1);
INSERT INTO `admin_dish` VALUES (172, 35, '焙焙甜品', '焙焙芋泥啵啵杯', 24.00, '🧋', 17, '布丁芋泥', '手捣芋泥配 Q 弹啵啵，料足。', 2, 1);
INSERT INTO `admin_dish` VALUES (173, 35, '焙焙甜品', '焙焙香草纸杯蛋糕', 26.00, '🧁', 16, '蛋糕千层', '绵软蛋糕配香草奶油，童年的味道。', 3, 1);
INSERT INTO `admin_dish` VALUES (174, 35, '焙焙甜品', '焙焙爆浆甜甜圈', 22.00, '🍩', 16, '蛋糕千层', '咬开流心，甜度刚刚好。', 4, 1);
INSERT INTO `admin_dish` VALUES (175, 35, '焙焙甜品', '焙焙黄油曲奇', 18.00, '🍪', 16, '蛋糕千层', '现烤酥香，奶味十足。', 5, 1);
INSERT INTO `admin_dish` VALUES (176, 36, '小甜甜品', '小甜巧克力熔岩', 28.00, '🍫', 16, '蛋糕千层', '切开爆浆，热吃最佳。', 1, 1);
INSERT INTO `admin_dish` VALUES (177, 36, '小甜甜品', '小甜苹果派', 20.00, '🥧', 16, '蛋糕千层', '肉桂苹果馅，外皮酥脆。', 2, 1);
INSERT INTO `admin_dish` VALUES (178, 36, '小甜甜品', '小甜大福团子', 16.00, '🍡', 17, '布丁芋泥', '软糯麻薯裹豆沙，一口一个。', 3, 1);
INSERT INTO `admin_dish` VALUES (179, 36, '小甜甜品', '小甜现烤舒芙蕾', 32.00, '🍮', 16, '蛋糕千层', '出炉即食，端上来还在抖，入口即化。', 4, 1);
INSERT INTO `admin_dish` VALUES (180, 36, '小甜甜品', '小甜海盐提拉米苏', 28.00, '🍰', 16, '蛋糕千层', '马斯卡彭配海盐，酒香恰到好处不齁。', 5, 1);
INSERT INTO `admin_dish` VALUES (181, 37, '糖罐甜品', '糖罐莓果千层', 30.00, '🍓', 16, '蛋糕千层', '层层奶油夹鲜莓，酸得清醒。', 1, 1);
INSERT INTO `admin_dish` VALUES (182, 37, '糖罐甜品', '糖罐焦糖布丁', 20.00, '🍮', 17, '布丁芋泥', '丝滑布丁淋焦糖脆壳。', 2, 1);
INSERT INTO `admin_dish` VALUES (183, 37, '糖罐甜品', '糖罐芋泥啵啵杯', 24.00, '🧋', 17, '布丁芋泥', '手捣芋泥配 Q 弹啵啵，料足。', 3, 1);
INSERT INTO `admin_dish` VALUES (184, 37, '糖罐甜品', '糖罐香草纸杯蛋糕', 26.00, '🧁', 16, '蛋糕千层', '绵软蛋糕配香草奶油，童年的味道。', 4, 1);
INSERT INTO `admin_dish` VALUES (185, 37, '糖罐甜品', '糖罐爆浆甜甜圈', 22.00, '🍩', 16, '蛋糕千层', '咬开流心，甜度刚刚好。', 5, 1);
INSERT INTO `admin_dish` VALUES (186, 38, '芋见甜品', '芋见黄油曲奇', 18.00, '🍪', 16, '蛋糕千层', '现烤酥香，奶味十足。', 1, 1);
INSERT INTO `admin_dish` VALUES (187, 38, '芋见甜品', '芋见巧克力熔岩', 28.00, '🍫', 16, '蛋糕千层', '切开爆浆，热吃最佳。', 2, 1);
INSERT INTO `admin_dish` VALUES (188, 38, '芋见甜品', '芋见苹果派', 20.00, '🥧', 16, '蛋糕千层', '肉桂苹果馅，外皮酥脆。', 3, 1);
INSERT INTO `admin_dish` VALUES (189, 38, '芋见甜品', '芋见大福团子', 16.00, '🍡', 17, '布丁芋泥', '软糯麻薯裹豆沙，一口一个。', 4, 1);
INSERT INTO `admin_dish` VALUES (190, 38, '芋见甜品', '芋见现烤舒芙蕾', 32.00, '🍮', 16, '蛋糕千层', '出炉即食，端上来还在抖，入口即化。', 5, 1);
INSERT INTO `admin_dish` VALUES (191, 39, '暖糖甜品', '暖糖海盐提拉米苏', 28.00, '🍰', 16, '蛋糕千层', '马斯卡彭配海盐，酒香恰到好处不齁。', 1, 1);
INSERT INTO `admin_dish` VALUES (192, 39, '暖糖甜品', '暖糖莓果千层', 30.00, '🍓', 16, '蛋糕千层', '层层奶油夹鲜莓，酸得清醒。', 2, 1);
INSERT INTO `admin_dish` VALUES (193, 39, '暖糖甜品', '暖糖焦糖布丁', 20.00, '🍮', 17, '布丁芋泥', '丝滑布丁淋焦糖脆壳。', 3, 1);
INSERT INTO `admin_dish` VALUES (194, 39, '暖糖甜品', '暖糖芋泥啵啵杯', 24.00, '🧋', 17, '布丁芋泥', '手捣芋泥配 Q 弹啵啵，料足。', 4, 1);
INSERT INTO `admin_dish` VALUES (195, 39, '暖糖甜品', '暖糖香草纸杯蛋糕', 26.00, '🧁', 16, '蛋糕千层', '绵软蛋糕配香草奶油，童年的味道。', 5, 1);
INSERT INTO `admin_dish` VALUES (196, 40, '半杯茶饮', '半杯珍珠奶茶', 22.00, '🧋', 19, '奶茶果茶', 'Q 弹珍珠配醇香奶茶，经典不败。', 1, 1);
INSERT INTO `admin_dish` VALUES (197, 40, '半杯茶饮', '半杯生椰拿铁', 22.00, '🥥', 18, '咖啡', '椰香浓郁顺滑，每天续命。', 2, 1);
INSERT INTO `admin_dish` VALUES (198, 40, '半杯茶饮', '半杯气泡美式', 20.00, '🥤', 18, '咖啡', '清爽气泡配醇厚咖啡。', 3, 1);
INSERT INTO `admin_dish` VALUES (199, 40, '半杯茶饮', '半杯茉莉奶绿', 18.00, '🍵', 19, '奶茶果茶', '茉莉清香配奶绿。', 4, 1);
INSERT INTO `admin_dish` VALUES (200, 40, '半杯茶饮', '半杯杨枝甘露', 26.00, '🥭', 19, '奶茶果茶', '芒果西柚椰浆，港式地道。', 5, 1);
INSERT INTO `admin_dish` VALUES (201, 41, '柠夏茶饮', '柠夏多肉葡萄', 24.00, '🍇', 19, '奶茶果茶', '整颗去皮葡萄，清爽不涩。', 1, 1);
INSERT INTO `admin_dish` VALUES (202, 41, '柠夏茶饮', '柠夏柠檬冷萃', 20.00, '🍋', 19, '奶茶果茶', '冷萃茶配鲜柠檬，夏天续命水。', 2, 1);
INSERT INTO `admin_dish` VALUES (203, 41, '柠夏茶饮', '柠夏鲜榨橙汁', 16.00, '🥤', 19, '奶茶果茶', '整颗鲜橙现榨，维 C 满满。', 3, 1);
INSERT INTO `admin_dish` VALUES (204, 41, '柠夏茶饮', '柠夏桂花乌龙', 24.00, '🍵', 19, '奶茶果茶', '桂花清香配乌龙尾韵，悠长。', 4, 1);
INSERT INTO `admin_dish` VALUES (205, 41, '柠夏茶饮', '柠夏椰子水', 18.00, '🥥', 19, '奶茶果茶', '天然清甜，解渴神器。', 5, 1);
INSERT INTO `admin_dish` VALUES (206, 42, '椰岛茶饮', '椰岛黑糖波波', 22.00, '🧋', 19, '奶茶果茶', '黑糖挂壁，奶香浓郁。', 1, 1);
INSERT INTO `admin_dish` VALUES (207, 42, '椰岛茶饮', '椰岛白桃乌龙', 20.00, '🍑', 19, '奶茶果茶', '白桃清甜配乌龙，温柔好喝。', 2, 1);
INSERT INTO `admin_dish` VALUES (208, 42, '椰岛茶饮', '椰岛珍珠奶茶', 22.00, '🧋', 19, '奶茶果茶', 'Q 弹珍珠配醇香奶茶，经典不败。', 3, 1);
INSERT INTO `admin_dish` VALUES (209, 42, '椰岛茶饮', '椰岛生椰拿铁', 22.00, '🥥', 18, '咖啡', '椰香浓郁顺滑，每天续命。', 4, 1);
INSERT INTO `admin_dish` VALUES (210, 42, '椰岛茶饮', '椰岛气泡美式', 20.00, '🥤', 18, '咖啡', '清爽气泡配醇厚咖啡。', 5, 1);
INSERT INTO `admin_dish` VALUES (211, 43, '煮茶茶饮', '煮茶茉莉奶绿', 18.00, '🍵', 19, '奶茶果茶', '茉莉清香配奶绿。', 1, 1);
INSERT INTO `admin_dish` VALUES (212, 43, '煮茶茶饮', '煮茶杨枝甘露', 26.00, '🥭', 19, '奶茶果茶', '芒果西柚椰浆，港式地道。', 2, 1);
INSERT INTO `admin_dish` VALUES (213, 43, '煮茶茶饮', '煮茶多肉葡萄', 24.00, '🍇', 19, '奶茶果茶', '整颗去皮葡萄，清爽不涩。', 3, 1);
INSERT INTO `admin_dish` VALUES (214, 43, '煮茶茶饮', '煮茶柠檬冷萃', 20.00, '🍋', 19, '奶茶果茶', '冷萃茶配鲜柠檬，夏天续命水。', 4, 1);
INSERT INTO `admin_dish` VALUES (215, 43, '煮茶茶饮', '煮茶鲜榨橙汁', 16.00, '🥤', 19, '奶茶果茶', '整颗鲜橙现榨，维 C 满满。', 5, 1);
INSERT INTO `admin_dish` VALUES (216, 44, '鲜果茶饮', '鲜果桂花乌龙', 24.00, '🍵', 19, '奶茶果茶', '桂花清香配乌龙尾韵，悠长。', 1, 1);
INSERT INTO `admin_dish` VALUES (217, 44, '鲜果茶饮', '鲜果椰子水', 18.00, '🥥', 19, '奶茶果茶', '天然清甜，解渴神器。', 2, 1);
INSERT INTO `admin_dish` VALUES (218, 44, '鲜果茶饮', '鲜果黑糖波波', 22.00, '🧋', 19, '奶茶果茶', '黑糖挂壁，奶香浓郁。', 3, 1);
INSERT INTO `admin_dish` VALUES (219, 44, '鲜果茶饮', '鲜果白桃乌龙', 20.00, '🍑', 19, '奶茶果茶', '白桃清甜配乌龙，温柔好喝。', 4, 1);
INSERT INTO `admin_dish` VALUES (220, 44, '鲜果茶饮', '鲜果珍珠奶茶', 22.00, '🧋', 19, '奶茶果茶', 'Q 弹珍珠配醇香奶茶，经典不败。', 5, 1);
INSERT INTO `admin_dish` VALUES (221, 45, '慢茶茶饮', '慢茶生椰拿铁', 22.00, '🥥', 18, '咖啡', '椰香浓郁顺滑，每天续命。', 1, 1);
INSERT INTO `admin_dish` VALUES (222, 45, '慢茶茶饮', '慢茶气泡美式', 20.00, '🥤', 18, '咖啡', '清爽气泡配醇厚咖啡。', 2, 1);
INSERT INTO `admin_dish` VALUES (223, 45, '慢茶茶饮', '慢茶茉莉奶绿', 18.00, '🍵', 19, '奶茶果茶', '茉莉清香配奶绿。', 3, 1);
INSERT INTO `admin_dish` VALUES (224, 45, '慢茶茶饮', '慢茶杨枝甘露', 26.00, '🥭', 19, '奶茶果茶', '芒果西柚椰浆，港式地道。', 4, 1);
INSERT INTO `admin_dish` VALUES (225, 45, '慢茶茶饮', '慢茶多肉葡萄', 24.00, '🍇', 19, '奶茶果茶', '整颗去皮葡萄，清爽不涩。', 5, 1);
INSERT INTO `admin_dish` VALUES (226, 46, '青柚茶饮', '青柚柠檬冷萃', 20.00, '🍋', 19, '奶茶果茶', '冷萃茶配鲜柠檬，夏天续命水。', 1, 1);
INSERT INTO `admin_dish` VALUES (227, 46, '青柚茶饮', '青柚鲜榨橙汁', 16.00, '🥤', 19, '奶茶果茶', '整颗鲜橙现榨，维 C 满满。', 2, 1);
INSERT INTO `admin_dish` VALUES (228, 46, '青柚茶饮', '青柚桂花乌龙', 24.00, '🍵', 19, '奶茶果茶', '桂花清香配乌龙尾韵，悠长。', 3, 1);
INSERT INTO `admin_dish` VALUES (229, 46, '青柚茶饮', '青柚椰子水', 18.00, '🥥', 19, '奶茶果茶', '天然清甜，解渴神器。', 4, 1);
INSERT INTO `admin_dish` VALUES (230, 46, '青柚茶饮', '青柚黑糖波波', 22.00, '🧋', 19, '奶茶果茶', '黑糖挂壁，奶香浓郁。', 5, 1);
INSERT INTO `admin_dish` VALUES (231, 47, '茶叔茶饮', '茶叔白桃乌龙', 20.00, '🍑', 19, '奶茶果茶', '白桃清甜配乌龙，温柔好喝。', 1, 1);
INSERT INTO `admin_dish` VALUES (232, 47, '茶叔茶饮', '茶叔珍珠奶茶', 22.00, '🧋', 19, '奶茶果茶', 'Q 弹珍珠配醇香奶茶，经典不败。', 2, 1);
INSERT INTO `admin_dish` VALUES (233, 47, '茶叔茶饮', '茶叔生椰拿铁', 22.00, '🥥', 18, '咖啡', '椰香浓郁顺滑，每天续命。', 3, 1);
INSERT INTO `admin_dish` VALUES (234, 47, '茶叔茶饮', '茶叔气泡美式', 20.00, '🥤', 18, '咖啡', '清爽气泡配醇厚咖啡。', 4, 1);
INSERT INTO `admin_dish` VALUES (235, 47, '茶叔茶饮', '茶叔茉莉奶绿', 18.00, '🍵', 19, '奶茶果茶', '茉莉清香配奶绿。', 5, 1);
INSERT INTO `admin_dish` VALUES (236, 48, '一杯茶饮', '一杯杨枝甘露', 26.00, '🥭', 19, '奶茶果茶', '芒果西柚椰浆，港式地道。', 1, 1);
INSERT INTO `admin_dish` VALUES (237, 48, '一杯茶饮', '一杯多肉葡萄', 24.00, '🍇', 19, '奶茶果茶', '整颗去皮葡萄，清爽不涩。', 2, 1);
INSERT INTO `admin_dish` VALUES (238, 48, '一杯茶饮', '一杯柠檬冷萃', 20.00, '🍋', 19, '奶茶果茶', '冷萃茶配鲜柠檬，夏天续命水。', 3, 1);
INSERT INTO `admin_dish` VALUES (239, 48, '一杯茶饮', '一杯鲜榨橙汁', 16.00, '🥤', 19, '奶茶果茶', '整颗鲜橙现榨，维 C 满满。', 4, 1);
INSERT INTO `admin_dish` VALUES (240, 48, '一杯茶饮', '一杯桂花乌龙', 24.00, '🍵', 19, '奶茶果茶', '桂花清香配乌龙尾韵，悠长。', 5, 1);
INSERT INTO `admin_dish` VALUES (241, 49, '柚见茶饮', '柚见椰子水', 18.00, '🥥', 19, '奶茶果茶', '天然清甜，解渴神器。', 1, 1);
INSERT INTO `admin_dish` VALUES (242, 49, '柚见茶饮', '柚见黑糖波波', 22.00, '🧋', 19, '奶茶果茶', '黑糖挂壁，奶香浓郁。', 2, 1);
INSERT INTO `admin_dish` VALUES (243, 49, '柚见茶饮', '柚见白桃乌龙', 20.00, '🍑', 19, '奶茶果茶', '白桃清甜配乌龙，温柔好喝。', 3, 1);
INSERT INTO `admin_dish` VALUES (244, 49, '柚见茶饮', '柚见珍珠奶茶', 22.00, '🧋', 19, '奶茶果茶', 'Q 弹珍珠配醇香奶茶，经典不败。', 4, 1);
INSERT INTO `admin_dish` VALUES (245, 49, '柚见茶饮', '柚见生椰拿铁', 22.00, '🥥', 18, '咖啡', '椰香浓郁顺滑，每天续命。', 5, 1);
INSERT INTO `admin_dish` VALUES (246, 50, '甘露茶饮', '甘露气泡美式', 20.00, '🥤', 18, '咖啡', '清爽气泡配醇厚咖啡。', 1, 1);
INSERT INTO `admin_dish` VALUES (247, 50, '甘露茶饮', '甘露茉莉奶绿', 18.00, '🍵', 19, '奶茶果茶', '茉莉清香配奶绿。', 2, 1);
INSERT INTO `admin_dish` VALUES (248, 50, '甘露茶饮', '甘露杨枝甘露', 26.00, '🥭', 19, '奶茶果茶', '芒果西柚椰浆，港式地道。', 3, 1);
INSERT INTO `admin_dish` VALUES (249, 50, '甘露茶饮', '甘露多肉葡萄', 24.00, '🍇', 19, '奶茶果茶', '整颗去皮葡萄，清爽不涩。', 4, 1);
INSERT INTO `admin_dish` VALUES (250, 50, '甘露茶饮', '甘露柠檬冷萃', 20.00, '🍋', 19, '奶茶果茶', '冷萃茶配鲜柠檬，夏天续命水。', 5, 1);
INSERT INTO `admin_dish` VALUES (251, 51, '绿野轻食', '绿野鸡胸蔬菜沙拉', 26.00, '🥗', 20, '沙拉', '高蛋白低脂，油醋汁现拌。', 1, 1);
INSERT INTO `admin_dish` VALUES (252, 51, '绿野轻食', '绿野牛油果鸡蛋三明治', 24.00, '🥪', 21, '碗卷三明治', '全麦面包夹现切牛油果，给得慷慨。', 2, 1);
INSERT INTO `admin_dish` VALUES (253, 51, '绿野轻食', '绿野藜麦时蔬碗', 30.00, '🍚', 21, '碗卷三明治', '藜麦配当季时蔬，饱腹无负担。', 3, 1);
INSERT INTO `admin_dish` VALUES (254, 51, '绿野轻食', '绿野烤时蔬卷', 22.00, '🥙', 21, '碗卷三明治', '彩椒西葫芦现烤，清爽不油腻。', 4, 1);
INSERT INTO `admin_dish` VALUES (255, 51, '绿野轻食', '绿野鲜榨羽衣甘蓝汁', 16.00, '🥤', 22, '浓汤饮品', '当季果蔬冷压，微苦回甘。', 5, 1);
INSERT INTO `admin_dish` VALUES (256, 52, '轻氧轻食', '轻氧三文鱼牛油果沙拉', 28.00, '🥗', 20, '沙拉', '深海鱼配牛油果，优质脂肪。', 1, 1);
INSERT INTO `admin_dish` VALUES (257, 52, '轻氧轻食', '轻氧全麦照烧卷', 20.00, '🥪', 21, '碗卷三明治', '照烧鸡配全麦，低负担也满足。', 2, 1);
INSERT INTO `admin_dish` VALUES (258, 52, '轻氧轻食', '轻氧南瓜浓汤', 18.00, '🥣', 22, '浓汤饮品', '现熬南瓜，丝滑暖胃。', 3, 1);
INSERT INTO `admin_dish` VALUES (259, 52, '轻氧轻食', '轻氧鹰嘴豆沙拉', 22.00, '🥗', 20, '沙拉', '饱腹高纤，越嚼越香。', 4, 1);
INSERT INTO `admin_dish` VALUES (260, 52, '轻氧轻食', '轻氧希腊酸奶杯', 14.00, '🥛', 22, '浓汤饮品', '浓稠酸奶配坚果莓果。', 5, 1);
INSERT INTO `admin_dish` VALUES (261, 53, '纤纤轻食', '纤纤能量碗', 24.00, '🍱', 21, '碗卷三明治', '碳水蛋白蔬菜一锅端，均衡。', 1, 1);
INSERT INTO `admin_dish` VALUES (262, 53, '纤纤轻食', '纤纤鸡胸蔬菜沙拉', 26.00, '🥗', 20, '沙拉', '高蛋白低脂，油醋汁现拌。', 2, 1);
INSERT INTO `admin_dish` VALUES (263, 53, '纤纤轻食', '纤纤牛油果鸡蛋三明治', 24.00, '🥪', 21, '碗卷三明治', '全麦面包夹现切牛油果，给得慷慨。', 3, 1);
INSERT INTO `admin_dish` VALUES (264, 53, '纤纤轻食', '纤纤藜麦时蔬碗', 30.00, '🍚', 21, '碗卷三明治', '藜麦配当季时蔬，饱腹无负担。', 4, 1);
INSERT INTO `admin_dish` VALUES (265, 53, '纤纤轻食', '纤纤烤时蔬卷', 22.00, '🥙', 21, '碗卷三明治', '彩椒西葫芦现烤，清爽不油腻。', 5, 1);
INSERT INTO `admin_dish` VALUES (266, 54, '每日轻食', '每日鲜榨羽衣甘蓝汁', 16.00, '🥤', 22, '浓汤饮品', '当季果蔬冷压，微苦回甘。', 1, 1);
INSERT INTO `admin_dish` VALUES (267, 54, '每日轻食', '每日三文鱼牛油果沙拉', 28.00, '🥗', 20, '沙拉', '深海鱼配牛油果，优质脂肪。', 2, 1);
INSERT INTO `admin_dish` VALUES (268, 54, '每日轻食', '每日全麦照烧卷', 20.00, '🥪', 21, '碗卷三明治', '照烧鸡配全麦，低负担也满足。', 3, 1);
INSERT INTO `admin_dish` VALUES (269, 54, '每日轻食', '每日南瓜浓汤', 18.00, '🥣', 22, '浓汤饮品', '现熬南瓜，丝滑暖胃。', 4, 1);
INSERT INTO `admin_dish` VALUES (270, 54, '每日轻食', '每日鹰嘴豆沙拉', 22.00, '🥗', 20, '沙拉', '饱腹高纤，越嚼越香。', 5, 1);
INSERT INTO `admin_dish` VALUES (271, 55, '鲜野轻食', '鲜野希腊酸奶杯', 14.00, '🥛', 22, '浓汤饮品', '浓稠酸奶配坚果莓果。', 1, 1);
INSERT INTO `admin_dish` VALUES (272, 55, '鲜野轻食', '鲜野能量碗', 24.00, '🍱', 21, '碗卷三明治', '碳水蛋白蔬菜一锅端，均衡。', 2, 1);
INSERT INTO `admin_dish` VALUES (273, 55, '鲜野轻食', '鲜野鸡胸蔬菜沙拉', 26.00, '🥗', 20, '沙拉', '高蛋白低脂，油醋汁现拌。', 3, 1);
INSERT INTO `admin_dish` VALUES (274, 55, '鲜野轻食', '鲜野牛油果鸡蛋三明治', 24.00, '🥪', 21, '碗卷三明治', '全麦面包夹现切牛油果，给得慷慨。', 4, 1);
INSERT INTO `admin_dish` VALUES (275, 55, '鲜野轻食', '鲜野藜麦时蔬碗', 30.00, '🍚', 21, '碗卷三明治', '藜麦配当季时蔬，饱腹无负担。', 5, 1);
INSERT INTO `admin_dish` VALUES (276, 56, '素拾轻食', '素拾烤时蔬卷', 22.00, '🥙', 21, '碗卷三明治', '彩椒西葫芦现烤，清爽不油腻。', 1, 1);
INSERT INTO `admin_dish` VALUES (277, 56, '素拾轻食', '素拾鲜榨羽衣甘蓝汁', 16.00, '🥤', 22, '浓汤饮品', '当季果蔬冷压，微苦回甘。', 2, 1);
INSERT INTO `admin_dish` VALUES (278, 56, '素拾轻食', '素拾三文鱼牛油果沙拉', 28.00, '🥗', 20, '沙拉', '深海鱼配牛油果，优质脂肪。', 3, 1);
INSERT INTO `admin_dish` VALUES (279, 56, '素拾轻食', '素拾全麦照烧卷', 20.00, '🥪', 21, '碗卷三明治', '照烧鸡配全麦，低负担也满足。', 4, 1);
INSERT INTO `admin_dish` VALUES (280, 56, '素拾轻食', '素拾南瓜浓汤', 18.00, '🥣', 22, '浓汤饮品', '现熬南瓜，丝滑暖胃。', 5, 1);
INSERT INTO `admin_dish` VALUES (281, 57, '轻拌轻食', '轻拌鹰嘴豆沙拉', 22.00, '🥗', 20, '沙拉', '饱腹高纤，越嚼越香。', 1, 1);
INSERT INTO `admin_dish` VALUES (282, 57, '轻拌轻食', '轻拌希腊酸奶杯', 14.00, '🥛', 22, '浓汤饮品', '浓稠酸奶配坚果莓果。', 2, 1);
INSERT INTO `admin_dish` VALUES (283, 57, '轻拌轻食', '轻拌能量碗', 24.00, '🍱', 21, '碗卷三明治', '碳水蛋白蔬菜一锅端，均衡。', 3, 1);
INSERT INTO `admin_dish` VALUES (284, 57, '轻拌轻食', '轻拌鸡胸蔬菜沙拉', 26.00, '🥗', 20, '沙拉', '高蛋白低脂，油醋汁现拌。', 4, 1);
INSERT INTO `admin_dish` VALUES (285, 57, '轻拌轻食', '轻拌牛油果鸡蛋三明治', 24.00, '🥪', 21, '碗卷三明治', '全麦面包夹现切牛油果，给得慷慨。', 5, 1);
INSERT INTO `admin_dish` VALUES (286, 58, '藜麦轻食', '藜麦藜麦时蔬碗', 30.00, '🍚', 21, '碗卷三明治', '藜麦配当季时蔬，饱腹无负担。', 1, 1);
INSERT INTO `admin_dish` VALUES (287, 58, '藜麦轻食', '藜麦烤时蔬卷', 22.00, '🥙', 21, '碗卷三明治', '彩椒西葫芦现烤，清爽不油腻。', 2, 1);
INSERT INTO `admin_dish` VALUES (288, 58, '藜麦轻食', '藜麦鲜榨羽衣甘蓝汁', 16.00, '🥤', 22, '浓汤饮品', '当季果蔬冷压，微苦回甘。', 3, 1);
INSERT INTO `admin_dish` VALUES (289, 58, '藜麦轻食', '藜麦三文鱼牛油果沙拉', 28.00, '🥗', 20, '沙拉', '深海鱼配牛油果，优质脂肪。', 4, 1);
INSERT INTO `admin_dish` VALUES (290, 58, '藜麦轻食', '藜麦全麦照烧卷', 20.00, '🥪', 21, '碗卷三明治', '照烧鸡配全麦，低负担也满足。', 5, 1);
INSERT INTO `admin_dish` VALUES (291, 59, '元气轻食', '元气南瓜浓汤', 18.00, '🥣', 22, '浓汤饮品', '现熬南瓜，丝滑暖胃。', 1, 1);
INSERT INTO `admin_dish` VALUES (292, 59, '元气轻食', '元气鹰嘴豆沙拉', 22.00, '🥗', 20, '沙拉', '饱腹高纤，越嚼越香。', 2, 1);
INSERT INTO `admin_dish` VALUES (293, 59, '元气轻食', '元气希腊酸奶杯', 14.00, '🥛', 22, '浓汤饮品', '浓稠酸奶配坚果莓果。', 3, 1);
INSERT INTO `admin_dish` VALUES (294, 59, '元气轻食', '元气能量碗', 24.00, '🍱', 21, '碗卷三明治', '碳水蛋白蔬菜一锅端，均衡。', 4, 1);
INSERT INTO `admin_dish` VALUES (295, 59, '元气轻食', '元气鸡胸蔬菜沙拉', 26.00, '🥗', 20, '沙拉', '高蛋白低脂，油醋汁现拌。', 5, 1);
INSERT INTO `admin_dish` VALUES (296, 60, '青蔬轻食', '青蔬牛油果鸡蛋三明治', 24.00, '🥪', 21, '碗卷三明治', '全麦面包夹现切牛油果，给得慷慨。', 1, 1);
INSERT INTO `admin_dish` VALUES (297, 60, '青蔬轻食', '青蔬藜麦时蔬碗', 30.00, '🍚', 21, '碗卷三明治', '藜麦配当季时蔬，饱腹无负担。', 2, 1);
INSERT INTO `admin_dish` VALUES (298, 60, '青蔬轻食', '青蔬烤时蔬卷', 22.00, '🥙', 21, '碗卷三明治', '彩椒西葫芦现烤，清爽不油腻。', 3, 1);
INSERT INTO `admin_dish` VALUES (299, 60, '青蔬轻食', '青蔬鲜榨羽衣甘蓝汁', 16.00, '🥤', 22, '浓汤饮品', '当季果蔬冷压，微苦回甘。', 4, 1);
INSERT INTO `admin_dish` VALUES (300, 60, '青蔬轻食', '青蔬三文鱼牛油果沙拉', 28.00, '🥗', 20, '沙拉', '深海鱼配牛油果，优质脂肪。', 5, 1);
INSERT INTO `admin_dish` VALUES (301, 61, '巴蜀火锅', '巴蜀麻辣牛油锅', 58.00, '🍲', 23, '锅底', '牛油锅底，越煮越香。', 1, 1);
INSERT INTO `admin_dish` VALUES (302, 61, '巴蜀火锅', '巴蜀鲜切黄喉', 42.00, '🥩', 24, '涮菜', '脆嫩弹牙，七上八下。', 2, 1);
INSERT INTO `admin_dish` VALUES (303, 61, '巴蜀火锅', '巴蜀手打虾滑', 32.00, '🦐', 24, '涮菜', '现打虾滑，弹到弹牙。', 3, 1);
INSERT INTO `admin_dish` VALUES (304, 61, '巴蜀火锅', '巴蜀现炸酥肉', 28.00, '🍗', 25, '火锅小食', '外酥里嫩，直接吃或下锅都香。', 4, 1);
INSERT INTO `admin_dish` VALUES (305, 61, '巴蜀火锅', '巴蜀红糖糍粑', 16.00, '🍡', 25, '火锅小食', '现炸糍粑裹黄豆粉，软糯。', 5, 1);
INSERT INTO `admin_dish` VALUES (306, 62, '椒麻火锅', '椒麻鲜切牛肉', 38.00, '🥩', 24, '涮菜', '当天现切，涮几秒就嫩。', 1, 1);
INSERT INTO `admin_dish` VALUES (307, 62, '椒麻火锅', '椒麻鸭肠', 30.00, '🍲', 24, '涮菜', '脆爽弹牙，涮烫即食。', 2, 1);
INSERT INTO `admin_dish` VALUES (308, 62, '椒麻火锅', '椒麻蔬菜拼盘', 26.00, '🥬', 24, '涮菜', '当季时蔬，解腻清口。', 3, 1);
INSERT INTO `admin_dish` VALUES (309, 62, '椒麻火锅', '椒麻手工豆皮', 22.00, '🍢', 24, '涮菜', '吸饱汤汁，一口爆汁。', 4, 1);
INSERT INTO `admin_dish` VALUES (310, 62, '椒麻火锅', '椒麻鱼丸拼盘', 36.00, '🐟', 24, '涮菜', '手打鱼丸，弹嫩鲜香。', 5, 1);
INSERT INTO `admin_dish` VALUES (311, 63, '渝味火锅', '渝味宽粉', 20.00, '🍡', 24, '涮菜', '软糯入味，嗦一口满足。', 1, 1);
INSERT INTO `admin_dish` VALUES (312, 63, '渝味火锅', '渝味麻辣牛油锅', 58.00, '🍲', 23, '锅底', '牛油锅底，越煮越香。', 2, 1);
INSERT INTO `admin_dish` VALUES (313, 63, '渝味火锅', '渝味鲜切黄喉', 42.00, '🥩', 24, '涮菜', '脆嫩弹牙，七上八下。', 3, 1);
INSERT INTO `admin_dish` VALUES (314, 63, '渝味火锅', '渝味手打虾滑', 32.00, '🦐', 24, '涮菜', '现打虾滑，弹到弹牙。', 4, 1);
INSERT INTO `admin_dish` VALUES (315, 63, '渝味火锅', '渝味现炸酥肉', 28.00, '🍗', 25, '火锅小食', '外酥里嫩，直接吃或下锅都香。', 5, 1);
INSERT INTO `admin_dish` VALUES (316, 64, '锅气火锅', '锅气红糖糍粑', 16.00, '🍡', 25, '火锅小食', '现炸糍粑裹黄豆粉，软糯。', 1, 1);
INSERT INTO `admin_dish` VALUES (317, 64, '锅气火锅', '锅气鲜切牛肉', 38.00, '🥩', 24, '涮菜', '当天现切，涮几秒就嫩。', 2, 1);
INSERT INTO `admin_dish` VALUES (318, 64, '锅气火锅', '锅气鸭肠', 30.00, '🍲', 24, '涮菜', '脆爽弹牙，涮烫即食。', 3, 1);
INSERT INTO `admin_dish` VALUES (319, 64, '锅气火锅', '锅气蔬菜拼盘', 26.00, '🥬', 24, '涮菜', '当季时蔬，解腻清口。', 4, 1);
INSERT INTO `admin_dish` VALUES (320, 64, '锅气火锅', '锅气手工豆皮', 22.00, '🍢', 24, '涮菜', '吸饱汤汁，一口爆汁。', 5, 1);
INSERT INTO `admin_dish` VALUES (321, 65, '辣府火锅', '辣府鱼丸拼盘', 36.00, '🐟', 24, '涮菜', '手打鱼丸，弹嫩鲜香。', 1, 1);
INSERT INTO `admin_dish` VALUES (322, 65, '辣府火锅', '辣府宽粉', 20.00, '🍡', 24, '涮菜', '软糯入味，嗦一口满足。', 2, 1);
INSERT INTO `admin_dish` VALUES (323, 65, '辣府火锅', '辣府麻辣牛油锅', 58.00, '🍲', 23, '锅底', '牛油锅底，越煮越香。', 3, 1);
INSERT INTO `admin_dish` VALUES (324, 65, '辣府火锅', '辣府鲜切黄喉', 42.00, '🥩', 24, '涮菜', '脆嫩弹牙，七上八下。', 4, 1);
INSERT INTO `admin_dish` VALUES (325, 65, '辣府火锅', '辣府手打虾滑', 32.00, '🦐', 24, '涮菜', '现打虾滑，弹到弹牙。', 5, 1);
INSERT INTO `admin_dish` VALUES (326, 66, '红汤火锅', '红汤现炸酥肉', 28.00, '🍗', 25, '火锅小食', '外酥里嫩，直接吃或下锅都香。', 1, 1);
INSERT INTO `admin_dish` VALUES (327, 66, '红汤火锅', '红汤红糖糍粑', 16.00, '🍡', 25, '火锅小食', '现炸糍粑裹黄豆粉，软糯。', 2, 1);
INSERT INTO `admin_dish` VALUES (328, 66, '红汤火锅', '红汤鲜切牛肉', 38.00, '🥩', 24, '涮菜', '当天现切，涮几秒就嫩。', 3, 1);
INSERT INTO `admin_dish` VALUES (329, 66, '红汤火锅', '红汤鸭肠', 30.00, '🍲', 24, '涮菜', '脆爽弹牙，涮烫即食。', 4, 1);
INSERT INTO `admin_dish` VALUES (330, 66, '红汤火锅', '红汤蔬菜拼盘', 26.00, '🥬', 24, '涮菜', '当季时蔬，解腻清口。', 5, 1);
INSERT INTO `admin_dish` VALUES (331, 67, '沸腾火锅', '沸腾手工豆皮', 22.00, '🍢', 24, '涮菜', '吸饱汤汁，一口爆汁。', 1, 1);
INSERT INTO `admin_dish` VALUES (332, 67, '沸腾火锅', '沸腾鱼丸拼盘', 36.00, '🐟', 24, '涮菜', '手打鱼丸，弹嫩鲜香。', 2, 1);
INSERT INTO `admin_dish` VALUES (333, 67, '沸腾火锅', '沸腾宽粉', 20.00, '🍡', 24, '涮菜', '软糯入味，嗦一口满足。', 3, 1);
INSERT INTO `admin_dish` VALUES (334, 67, '沸腾火锅', '沸腾麻辣牛油锅', 58.00, '🍲', 23, '锅底', '牛油锅底，越煮越香。', 4, 1);
INSERT INTO `admin_dish` VALUES (335, 67, '沸腾火锅', '沸腾鲜切黄喉', 42.00, '🥩', 24, '涮菜', '脆嫩弹牙，七上八下。', 5, 1);
INSERT INTO `admin_dish` VALUES (336, 68, '渝记火锅', '渝记手打虾滑', 32.00, '🦐', 24, '涮菜', '现打虾滑，弹到弹牙。', 1, 1);
INSERT INTO `admin_dish` VALUES (337, 68, '渝记火锅', '渝记现炸酥肉', 28.00, '🍗', 25, '火锅小食', '外酥里嫩，直接吃或下锅都香。', 2, 1);
INSERT INTO `admin_dish` VALUES (338, 68, '渝记火锅', '渝记红糖糍粑', 16.00, '🍡', 25, '火锅小食', '现炸糍粑裹黄豆粉，软糯。', 3, 1);
INSERT INTO `admin_dish` VALUES (339, 68, '渝记火锅', '渝记鲜切牛肉', 38.00, '🥩', 24, '涮菜', '当天现切，涮几秒就嫩。', 4, 1);
INSERT INTO `admin_dish` VALUES (340, 68, '渝记火锅', '渝记鸭肠', 30.00, '🍲', 24, '涮菜', '脆爽弹牙，涮烫即食。', 5, 1);
INSERT INTO `admin_dish` VALUES (341, 69, '椒香火锅', '椒香蔬菜拼盘', 26.00, '🥬', 24, '涮菜', '当季时蔬，解腻清口。', 1, 1);
INSERT INTO `admin_dish` VALUES (342, 69, '椒香火锅', '椒香手工豆皮', 22.00, '🍢', 24, '涮菜', '吸饱汤汁，一口爆汁。', 2, 1);
INSERT INTO `admin_dish` VALUES (343, 69, '椒香火锅', '椒香鱼丸拼盘', 36.00, '🐟', 24, '涮菜', '手打鱼丸，弹嫩鲜香。', 3, 1);
INSERT INTO `admin_dish` VALUES (344, 69, '椒香火锅', '椒香宽粉', 20.00, '🍡', 24, '涮菜', '软糯入味，嗦一口满足。', 4, 1);
INSERT INTO `admin_dish` VALUES (345, 69, '椒香火锅', '椒香麻辣牛油锅', 58.00, '🍲', 23, '锅底', '牛油锅底，越煮越香。', 5, 1);
INSERT INTO `admin_dish` VALUES (346, 70, '蜀大火锅', '蜀大鲜切黄喉', 42.00, '🥩', 24, '涮菜', '脆嫩弹牙，七上八下。', 1, 1);
INSERT INTO `admin_dish` VALUES (347, 70, '蜀大火锅', '蜀大手打虾滑', 32.00, '🦐', 24, '涮菜', '现打虾滑，弹到弹牙。', 2, 1);
INSERT INTO `admin_dish` VALUES (348, 70, '蜀大火锅', '蜀大现炸酥肉', 28.00, '🍗', 25, '火锅小食', '外酥里嫩，直接吃或下锅都香。', 3, 1);
INSERT INTO `admin_dish` VALUES (349, 70, '蜀大火锅', '蜀大红糖糍粑', 16.00, '🍡', 25, '火锅小食', '现炸糍粑裹黄豆粉，软糯。', 4, 1);
INSERT INTO `admin_dish` VALUES (350, 70, '蜀大火锅', '蜀大鲜切牛肉', 38.00, '🥩', 24, '涮菜', '当天现切，涮几秒就嫩。', 5, 1);

-- ----------------------------
-- Table structure for admin_nav
-- ----------------------------
DROP TABLE IF EXISTS `admin_nav`;
CREATE TABLE `admin_nav`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `area` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '区域 top-顶部 / bottom-底部',
  `item_key` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '菜单标识 home/food/order/mine',
  `label` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '菜单名称',
  `icon` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '图标 emoji',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `enabled` tinyint NULL DEFAULT 1 COMMENT '是否显示 1-是 0-否',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台导航管理-数据快照(非实时数据源,重跑sync脚本刷新)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_nav
-- ----------------------------
INSERT INTO `admin_nav` VALUES (1, 'top', 'home', '首页', '🏠', 1, 1);
INSERT INTO `admin_nav` VALUES (2, 'top', 'food', '美食', '🍽️', 2, 1);
INSERT INTO `admin_nav` VALUES (3, 'top', 'order', '订单', '🧾', 3, 1);
INSERT INTO `admin_nav` VALUES (4, 'top', 'mine', '我的', '👤', 4, 1);
INSERT INTO `admin_nav` VALUES (5, 'top', 'cart', '购物车', '🛒', 5, 1);
INSERT INTO `admin_nav` VALUES (6, 'bottom', 'home', '首页', '🏠', 1, 1);
INSERT INTO `admin_nav` VALUES (7, 'bottom', 'food', '美食', '🍽️', 2, 1);
INSERT INTO `admin_nav` VALUES (8, 'bottom', 'order', '订单', '🧾', 3, 1);
INSERT INTO `admin_nav` VALUES (9, 'bottom', 'mine', '我的', '👤', 4, 1);

-- ----------------------------
-- Table structure for admin_order
-- ----------------------------
DROP TABLE IF EXISTS `admin_order`;
CREATE TABLE `admin_order`  (
  `id` bigint NOT NULL COMMENT '订单id(源自orders)',
  `order_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '订单编号',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '下单账号',
  `restaurant` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '店铺名称',
  `items` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '菜品明细快照',
  `amount` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '订单金额',
  `status_code` tinyint NULL DEFAULT 0 COMMENT '状态码 0-3',
  `status` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '状态中文',
  `receiver_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '收货人',
  `receiver_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '收货电话',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '收货地址快照',
  `created_at` datetime NULL DEFAULT NULL COMMENT '下单时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台订单管理-数据快照(非实时数据源,后台实时CRUD走orders表)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_order
-- ----------------------------
INSERT INTO `admin_order` VALUES (1, '17929862034082201', 'www', '蜀大火锅', '蜀大鲜切黄喉 x1, 蜀大手打虾滑 x1', 74.00, 3, '已取消', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-10-26 11:43:23');
INSERT INTO `admin_order` VALUES (2, '17929863292598620', 'www', '糖潮甜品铺', '现烤舒芙蕾 x2, 海盐提拉米苏 x2, 莓果千层 x2', 180.00, 2, '已完成', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-10-26 11:45:29');
INSERT INTO `admin_order` VALUES (3, '17933476306833235', 'www', '暖糖甜品', '暖糖海盐提拉米苏 x2', 56.00, 3, '已取消', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-10-30 16:07:10');
INSERT INTO `admin_order` VALUES (4, 'SG20261025001', 'user001', '阿婆云吞面', '红油抄手 x3', 66.00, 2, '已完成', '', '', '', '2026-10-25 09:40:05');
INSERT INTO `admin_order` VALUES (5, 'SG20261028002', 'user010', '麦奇轻食沙拉', '藜麦时蔬碗 x3, 红油抄手 x3', 156.00, 3, '已取消', '', '', '', '2026-10-28 18:34:04');
INSERT INTO `admin_order` VALUES (6, 'SG20261024003', 'user005', '糖潮甜品铺', '现烤舒芙蕾 x3', 96.00, 3, '已取消', '', '', '', '2026-10-24 17:34:27');
INSERT INTO `admin_order` VALUES (7, 'SG20261026004', 'user008', '脆脆炸鸡铺', '韩式雪花炸鸡 x2, 深烘手冲单品 x1', 100.00, 1, '已支付', '', '', '', '2026-10-26 20:56:01');
INSERT INTO `admin_order` VALUES (8, 'SG20261029005', 'user005', '脆脆炸鸡铺', '韩式雪花炸鸡 x2', 72.00, 2, '已完成', '', '', '', '2026-10-29 09:17:19');
INSERT INTO `admin_order` VALUES (9, 'SG20261025006', 'user003', '阿婆云吞面', '红油抄手 x3', 66.00, 3, '已取消', '', '', '', '2026-10-25 16:04:49');
INSERT INTO `admin_order` VALUES (10, 'SG20261021007', 'user011', '老成都火锅', '麻辣牛油锅 x2', 116.00, 1, '已支付', '', '', '', '2026-10-21 21:45:11');
INSERT INTO `admin_order` VALUES (11, 'SG20261025008', 'user001', '老成都火锅', '麻辣牛油锅 x2, 生椰拿铁 x3', 182.00, 2, '已完成', '', '', '', '2026-10-25 20:26:33');
INSERT INTO `admin_order` VALUES (12, 'SG20261029009', 'user004', '麦奇轻食沙拉', '藜麦时蔬碗 x1', 30.00, 2, '已完成', '', '', '', '2026-10-29 15:56:04');
INSERT INTO `admin_order` VALUES (13, 'SG20261024010', 'user010', '莓日茶研', '生椰拿铁 x1, 安格斯牛肉堡 x1', 50.00, 2, '已完成', '', '', '', '2026-10-24 19:24:07');
INSERT INTO `admin_order` VALUES (14, 'SG20261028011', 'user009', '拾光咖啡', '深烘手冲单品 x2', 56.00, 2, '已完成', '', '', '', '2026-10-28 13:24:32');
INSERT INTO `admin_order` VALUES (15, 'SG20261030012', 'user012', '糖潮甜品铺', '现烤舒芙蕾 x2, 深烘手冲单品 x2, 藜麦时蔬碗 x3', 210.00, 2, '已完成', '', '', '', '2026-10-30 18:44:25');
INSERT INTO `admin_order` VALUES (16, 'SG20261101013', 'user006', '莓日茶研', '深烘手冲单品 x2, 招牌牛肉面 x2', 112.00, 2, '已完成', '', '', '', '2026-11-01 16:11:03');
INSERT INTO `admin_order` VALUES (17, 'SG20261102014', 'user008', '糖潮甜品铺', '现烤舒芙蕾 x1, 韩式雪花炸鸡 x2, 鸡胸蔬菜沙拉 x1', 130.00, 3, '已取消', '', '', '', '2026-11-02 10:52:00');
INSERT INTO `admin_order` VALUES (18, 'SG20261024015', 'user012', '莓日茶研', '生椰拿铁 x3, 藜麦时蔬碗 x1, 红油抄手 x1', 118.00, 2, '已完成', '', '', '', '2026-10-24 12:25:25');
INSERT INTO `admin_order` VALUES (19, 'SG20261031016', 'user012', '拾光咖啡', '深烘手冲单品 x3, 韩式雪花炸鸡 x3, 招牌牛肉面 x2', 248.00, 1, '已支付', '', '', '', '2026-10-31 11:02:26');
INSERT INTO `admin_order` VALUES (20, 'SG20261028017', 'user002', '脆脆炸鸡铺', '安格斯牛肉堡 x3, 藜麦时蔬碗 x3, 深烘手冲单品 x1', 202.00, 2, '已完成', '', '', '', '2026-10-28 13:45:59');
INSERT INTO `admin_order` VALUES (21, 'SG20261026018', 'user001', '麦奇轻食沙拉', '藜麦时蔬碗 x3, 深烘手冲单品 x3', 174.00, 3, '已取消', '', '', '', '2026-10-26 19:42:14');
INSERT INTO `admin_order` VALUES (22, 'SG20261027019', 'user002', '脆脆炸鸡铺', '安格斯牛肉堡 x1', 28.00, 1, '已支付', '', '', '', '2026-10-27 09:09:33');
INSERT INTO `admin_order` VALUES (23, 'SG20261022020', 'user003', '老成都火锅', '麻辣牛油锅 x1, 招牌牛肉面 x2, 韩式雪花炸鸡 x1', 150.00, 3, '已取消', '', '', '', '2026-10-22 20:15:31');
INSERT INTO `admin_order` VALUES (24, 'SG20261021021', 'user003', '老成都火锅', '麻辣牛油锅 x3', 174.00, 3, '已取消', '', '', '', '2026-10-21 19:02:05');
INSERT INTO `admin_order` VALUES (25, 'SG20261101022', 'user006', '麦奇轻食沙拉', '藜麦时蔬碗 x1, 生椰拿铁 x1, 鸡胸蔬菜沙拉 x3', 130.00, 2, '已完成', '', '', '', '2026-11-01 13:50:13');
INSERT INTO `admin_order` VALUES (26, '17937573875403050', 'demo', '巷子口牛肉面', '招牌牛肉面 x2', 56.00, 1, '已支付', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501', '2026-11-04 09:56:27');
INSERT INTO `admin_order` VALUES (27, '17937574461047919', 'demo', '巷子口牛肉面', '招牌牛肉面 x1', 28.00, 0, '待支付', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501', '2026-11-04 09:57:26');
INSERT INTO `admin_order` VALUES (41, '17941944651139942', 'www', '糖潮甜品铺', '焦糖布丁（正常） x1, 芋泥啵啵杯（正常） x1', 44.00, 3, '已取消', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-11-09 11:21:05');
INSERT INTO `admin_order` VALUES (42, '17943605744754076', 'www', '糖潮甜品铺', '现烤舒芙蕾（正常 / 加水果） x1, 莓果千层（正常） x1', 67.00, 3, '已取消', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-11-11 09:29:34');
INSERT INTO `admin_order` VALUES (43, '17947966255342507', 'www', '糖潮甜品铺', '现烤舒芙蕾（无糖 / 加水果） x1', 37.00, 1, '已支付', 'www', '12345678901', 'jxs www 00', '2026-11-16 10:37:06');
INSERT INTO `admin_order` VALUES (46, '17947982398008404', 'www', '芋见甜品', '芋见大福团子（正常） x2', 32.00, 2, '已完成', 'www', '12345678901', 'jxs www 00', '2026-11-16 11:04:00');
INSERT INTO `admin_order` VALUES (47, '17949622405753793', 'www', '渝记火锅', '渝记手打虾滑（牛油锅 / 微辣 / 虾滑） x1, 渝记现炸酥肉（牛油锅 / 微辣 / 虾滑） x1', 92.00, 3, '已取消', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-11-18 08:37:21');
INSERT INTO `admin_order` VALUES (48, '17949622727992878', 'www', '莓好甜品', '莓好焦糖布丁（正常） x1, 莓好大福团子（正常） x1', 36.00, 0, '待支付', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-11-18 08:37:53');
INSERT INTO `admin_order` VALUES (49, '17949622803023566', 'www', '茶叔茶饮', '茶叔茉莉奶绿（正常 / 正常冰） x1, 茶叔白桃乌龙（正常 / 正常冰） x1', 38.00, 0, '待支付', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-11-18 08:38:00');
INSERT INTO `admin_order` VALUES (50, '17949647199191684', 'www', '糖潮甜品铺', '现烤舒芙蕾（正常） x1, 海盐提拉米苏（正常） x1', 60.00, 3, '已取消', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村', '2026-11-18 09:18:40');

-- ----------------------------
-- Table structure for admin_recommend
-- ----------------------------
DROP TABLE IF EXISTS `admin_recommend`;
CREATE TABLE `admin_recommend`  (
  `restaurant_id` bigint NOT NULL COMMENT '店铺id(源自restaurant)',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '店铺名称',
  `emoji` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '图标 emoji',
  `cat` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '分类',
  `rating` decimal(2, 1) NULL DEFAULT 0.0 COMMENT '评分',
  `distance` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '距离',
  `recommended` tinyint NULL DEFAULT 0 COMMENT '是否推荐 1-是 0-否',
  `sort` int NULL DEFAULT 0 COMMENT '推荐顺序(0-未推荐)',
  PRIMARY KEY (`restaurant_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台推荐管理-数据快照(非实时数据源,重跑sync脚本刷新)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_recommend
-- ----------------------------
INSERT INTO `admin_recommend` VALUES (1, '巷子口牛肉面', '🍜', '面食', 4.8, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (2, '麦奇轻食沙拉', '🥗', '轻食', 4.6, '680m', 0, 0);
INSERT INTO `admin_recommend` VALUES (3, '糖潮甜品铺', '🍰', '甜点', 4.9, '1.1km', 1, 1);
INSERT INTO `admin_recommend` VALUES (4, '拾光咖啡', '☕', '饮品', 4.7, '450m', 0, 0);
INSERT INTO `admin_recommend` VALUES (5, '老成都火锅', '🍲', '火锅', 4.8, '2.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (6, '脆脆炸鸡铺', '🍔', '快餐', 4.5, '900m', 0, 0);
INSERT INTO `admin_recommend` VALUES (7, '阿婆云吞面', '🍜', '面食', 4.7, '1.5km', 0, 0);
INSERT INTO `admin_recommend` VALUES (8, '莓日茶研', '🧋', '饮品', 4.6, '700m', 0, 0);
INSERT INTO `admin_recommend` VALUES (9, '老街口面馆', '🍜', '面食', 4.8, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (10, '小满面馆', '🍜', '面食', 4.7, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (11, '见一面面馆', '🍜', '面食', 4.6, '450m', 0, 0);
INSERT INTO `admin_recommend` VALUES (12, '煮意面馆', '🍜', '面食', 4.9, '1.5km', 1, 2);
INSERT INTO `admin_recommend` VALUES (13, '汤先生面馆', '🍜', '面食', 4.5, '1.8km', 0, 0);
INSERT INTO `admin_recommend` VALUES (14, '暖食面馆', '🍜', '面食', 4.8, '1.2km', 0, 0);
INSERT INTO `admin_recommend` VALUES (15, '晨光面馆', '🍜', '面食', 4.7, '3.1km', 0, 0);
INSERT INTO `admin_recommend` VALUES (16, '巷尾面馆', '🍜', '面食', 4.6, '760m', 0, 0);
INSERT INTO `admin_recommend` VALUES (17, '面香居面馆', '🍜', '面食', 4.9, '2.9km', 1, 3);
INSERT INTO `admin_recommend` VALUES (18, '北方味面馆', '🍜', '面食', 4.8, '610m', 0, 0);
INSERT INTO `admin_recommend` VALUES (19, '饱饱快餐', '🍔', '快餐', 4.7, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (20, '大口快餐', '🍔', '快餐', 4.6, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (21, '急急快餐', '🍔', '快餐', 4.9, '450m', 1, 4);
INSERT INTO `admin_recommend` VALUES (22, '饱嗝快餐', '🍔', '快餐', 4.7, '1.5km', 0, 0);
INSERT INTO `admin_recommend` VALUES (23, '快乐快餐', '🍔', '快餐', 4.8, '1.8km', 0, 0);
INSERT INTO `admin_recommend` VALUES (24, '薯叔快餐', '🍔', '快餐', 4.5, '1.2km', 0, 0);
INSERT INTO `admin_recommend` VALUES (25, '炸物快餐', '🍔', '快餐', 4.9, '3.1km', 1, 5);
INSERT INTO `admin_recommend` VALUES (26, '饱了快餐', '🍔', '快餐', 4.6, '760m', 0, 0);
INSERT INTO `admin_recommend` VALUES (27, '嗨吃快餐', '🍔', '快餐', 4.7, '2.9km', 0, 0);
INSERT INTO `admin_recommend` VALUES (28, '速达快餐', '🍔', '快餐', 4.8, '610m', 0, 0);
INSERT INTO `admin_recommend` VALUES (29, '汉堡侠快餐', '🍔', '快餐', 4.6, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (30, '甜心甜品', '🍰', '甜点', 4.8, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (31, '奶油甜品', '🍰', '甜点', 4.6, '450m', 0, 0);
INSERT INTO `admin_recommend` VALUES (32, '莓好甜品', '🍰', '甜点', 4.9, '1.5km', 1, 6);
INSERT INTO `admin_recommend` VALUES (33, '半糖甜品', '🍰', '甜点', 4.7, '1.8km', 0, 0);
INSERT INTO `admin_recommend` VALUES (34, '糯糯甜品', '🍰', '甜点', 4.8, '1.2km', 0, 0);
INSERT INTO `admin_recommend` VALUES (35, '焙焙甜品', '🍰', '甜点', 4.5, '3.1km', 0, 0);
INSERT INTO `admin_recommend` VALUES (36, '小甜甜品', '🍰', '甜点', 4.7, '760m', 0, 0);
INSERT INTO `admin_recommend` VALUES (37, '糖罐甜品', '🍰', '甜点', 4.6, '2.9km', 0, 0);
INSERT INTO `admin_recommend` VALUES (38, '芋见甜品', '🍰', '甜点', 4.9, '610m', 1, 7);
INSERT INTO `admin_recommend` VALUES (39, '暖糖甜品', '🍰', '甜点', 4.8, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (40, '半杯茶饮', '🧋', '饮品', 4.7, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (41, '柠夏茶饮', '🧋', '饮品', 4.6, '450m', 0, 0);
INSERT INTO `admin_recommend` VALUES (42, '椰岛茶饮', '🧋', '饮品', 4.9, '1.5km', 1, 8);
INSERT INTO `admin_recommend` VALUES (43, '煮茶茶饮', '🧋', '饮品', 4.5, '1.8km', 0, 0);
INSERT INTO `admin_recommend` VALUES (44, '鲜果茶饮', '🧋', '饮品', 4.8, '1.2km', 0, 0);
INSERT INTO `admin_recommend` VALUES (45, '慢茶茶饮', '🧋', '饮品', 4.7, '3.1km', 0, 0);
INSERT INTO `admin_recommend` VALUES (46, '青柚茶饮', '🧋', '饮品', 4.6, '760m', 0, 0);
INSERT INTO `admin_recommend` VALUES (47, '茶叔茶饮', '🧋', '饮品', 4.9, '2.9km', 1, 9);
INSERT INTO `admin_recommend` VALUES (48, '一杯茶饮', '🧋', '饮品', 4.8, '610m', 0, 0);
INSERT INTO `admin_recommend` VALUES (49, '柚见茶饮', '🧋', '饮品', 4.7, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (50, '甘露茶饮', '🧋', '饮品', 4.6, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (51, '绿野轻食', '🥗', '轻食', 4.9, '450m', 1, 10);
INSERT INTO `admin_recommend` VALUES (52, '轻氧轻食', '🥗', '轻食', 4.7, '1.5km', 0, 0);
INSERT INTO `admin_recommend` VALUES (53, '纤纤轻食', '🥗', '轻食', 4.8, '1.8km', 0, 0);
INSERT INTO `admin_recommend` VALUES (54, '每日轻食', '🥗', '轻食', 4.5, '1.2km', 0, 0);
INSERT INTO `admin_recommend` VALUES (55, '鲜野轻食', '🥗', '轻食', 4.9, '3.1km', 1, 11);
INSERT INTO `admin_recommend` VALUES (56, '素拾轻食', '🥗', '轻食', 4.6, '760m', 0, 0);
INSERT INTO `admin_recommend` VALUES (57, '轻拌轻食', '🥗', '轻食', 4.7, '2.9km', 0, 0);
INSERT INTO `admin_recommend` VALUES (58, '藜麦轻食', '🥗', '轻食', 4.8, '610m', 0, 0);
INSERT INTO `admin_recommend` VALUES (59, '元气轻食', '🥗', '轻食', 4.6, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (60, '青蔬轻食', '🥗', '轻食', 4.8, '320m', 0, 0);
INSERT INTO `admin_recommend` VALUES (61, '巴蜀火锅', '🍲', '火锅', 4.6, '450m', 0, 0);
INSERT INTO `admin_recommend` VALUES (62, '椒麻火锅', '🍲', '火锅', 4.9, '1.5km', 1, 12);
INSERT INTO `admin_recommend` VALUES (63, '渝味火锅', '🍲', '火锅', 4.7, '1.8km', 0, 0);
INSERT INTO `admin_recommend` VALUES (64, '锅气火锅', '🍲', '火锅', 4.8, '1.2km', 0, 0);
INSERT INTO `admin_recommend` VALUES (65, '辣府火锅', '🍲', '火锅', 4.5, '3.1km', 0, 0);
INSERT INTO `admin_recommend` VALUES (66, '红汤火锅', '🍲', '火锅', 4.7, '760m', 0, 0);
INSERT INTO `admin_recommend` VALUES (67, '沸腾火锅', '🍲', '火锅', 4.6, '2.9km', 0, 0);
INSERT INTO `admin_recommend` VALUES (68, '渝记火锅', '🍲', '火锅', 4.9, '610m', 0, 0);
INSERT INTO `admin_recommend` VALUES (69, '椒香火锅', '🍲', '火锅', 4.8, '1.3km', 0, 0);
INSERT INTO `admin_recommend` VALUES (70, '蜀大火锅', '🍲', '火锅', 4.7, '320m', 0, 0);

-- ----------------------------
-- Table structure for admin_search
-- ----------------------------
DROP TABLE IF EXISTS `admin_search`;
CREATE TABLE `admin_search`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `cfg_key` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'search' COMMENT '配置键',
  `placeholder` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '搜索框占位文案',
  `hotwords` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '热门搜索词(逗号分隔)',
  `hotword_count` int NULL DEFAULT 0 COMMENT '热词数量',
  `synced_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '同步时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台搜索管理-数据快照(非实时数据源,重跑sync脚本刷新)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_search
-- ----------------------------
INSERT INTO `admin_search` VALUES (1, 'search', '搜美食、搜好店，回车进入美食页…', '牛肉面，火锅，轻食，奶茶，沙拉，炸鸡', 6, '2026-11-18 09:35:04');

-- ----------------------------
-- Table structure for admin_user
-- ----------------------------
DROP TABLE IF EXISTS `admin_user`;
CREATE TABLE `admin_user`  (
  `id` bigint NOT NULL COMMENT '用户id(源自user)',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '登录账号',
  `nickname` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '昵称',
  `avatar` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '头像 emoji',
  `gender` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '性别',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '手机号',
  `bio` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '个性签名',
  `account_type` tinyint NULL DEFAULT 0 COMMENT '账号类型 0-用户名 1-手机 2-邮箱',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态 1-正常 0-禁用',
  `created_at` datetime NULL DEFAULT NULL COMMENT '注册时间',
  `address_count` int NULL DEFAULT 0 COMMENT '收货地址数量',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后台用户管理-数据快照(不含密码,非实时数据源,重跑sync脚本刷新)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_user
-- ----------------------------
INSERT INTO `admin_user` VALUES (1, 'demo', '演示用户', '🦊', '女', '13800001234', '热爱生活，热爱美食 🍜', 0, 1, '2026-10-23 16:31:59', 1);
INSERT INTO `admin_user` VALUES (2, 'www', '美食家', '', '', '', '', 0, 1, '2026-10-26 11:42:42', 1);
INSERT INTO `admin_user` VALUES (5, 'user001', '小美', '', '', '', '', 0, 1, '2026-10-23 17:04:24', 0);
INSERT INTO `admin_user` VALUES (6, 'user002', '阿强', '', '', '', '', 0, 1, '2026-10-24 18:41:10', 0);
INSERT INTO `admin_user` VALUES (7, 'user003', '食客王', '', '', '', '', 0, 1, '2026-10-25 09:26:02', 0);
INSERT INTO `admin_user` VALUES (8, 'user004', '馋猫', '', '', '', '', 0, 1, '2026-10-26 20:53:41', 0);
INSERT INTO `admin_user` VALUES (9, 'user005', '甜甜', '', '', '', '', 0, 1, '2026-10-27 11:49:59', 0);
INSERT INTO `admin_user` VALUES (10, 'user006', '老饕', '', '', '', '', 0, 1, '2026-10-28 14:33:39', 0);
INSERT INTO `admin_user` VALUES (11, 'user007', '小鹿', '', '', '', '', 0, 1, '2026-10-29 15:12:50', 0);
INSERT INTO `admin_user` VALUES (12, 'user008', '大胃王', '', '', '', '', 0, 1, '2026-10-30 22:38:11', 0);
INSERT INTO `admin_user` VALUES (13, 'user009', '阿杰', '', '', '', '', 0, 1, '2026-10-31 19:35:26', 0);
INSERT INTO `admin_user` VALUES (14, 'user010', '丸子', '', '', '', '', 0, 1, '2026-10-31 17:51:28', 0);
INSERT INTO `admin_user` VALUES (15, 'user011', '果果', '', '', '', '', 0, 1, '2026-10-31 17:20:51', 0);
INSERT INTO `admin_user` VALUES (17, 'Z123', '嘤嘤嘤', '', '', '', '', 0, 1, '2026-11-11 09:34:40', 0);
INSERT INTO `admin_user` VALUES (18, 'Zxc', 'xx', '', '', '', '', 0, 1, '2026-11-16 11:30:11', 0);

-- ----------------------------
-- Table structure for category
-- ----------------------------
DROP TABLE IF EXISTS `category`;
CREATE TABLE `category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类名称',
  `parent_id` bigint NOT NULL DEFAULT 0 COMMENT '父分类id；0=顶级',
  `sort_order` int NOT NULL DEFAULT 0 COMMENT '排序权重',
  `level` tinyint NOT NULL DEFAULT 1 COMMENT '层级：1=一级 2=二级 3=三级',
  `path` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '物化路径，形如 /1/2/8/，子树查询走 idx_path',
  `code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '业务编码，供前后端硬编码引用',
  `icon` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '分类图标 emoji',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '是否启用：1=启用 0=停用',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_cat_parent_name`(`parent_id` ASC, `name` ASC) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE,
  INDEX `idx_path`(`path` ASC) USING BTREE,
  INDEX `idx_level`(`level` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 38 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '分类表（三级分类 + 物化路径，支撑分级分类搜索）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of category
-- ----------------------------
INSERT INTO `category` VALUES (1, '美食', 0, 0, 1, '/1/', 'food', '🍽️', 1);
INSERT INTO `category` VALUES (2, '面食', 1, 1, 2, '/1/2/', 'noodle', '🍜', 1);
INSERT INTO `category` VALUES (3, '快餐', 1, 2, 2, '/1/3/', 'fastfood', '🍔', 1);
INSERT INTO `category` VALUES (4, '甜点', 1, 3, 2, '/1/4/', 'dessert', '🍰', 1);
INSERT INTO `category` VALUES (5, '饮品', 1, 4, 2, '/1/5/', 'drink', '🥤', 1);
INSERT INTO `category` VALUES (6, '轻食', 1, 5, 2, '/1/6/', 'light', '🥗', 1);
INSERT INTO `category` VALUES (7, '火锅', 1, 6, 2, '/1/7/', 'hotpot', '🍲', 1);
INSERT INTO `category` VALUES (8, '汤面', 2, 1, 3, '/1/2/8/', 'noodle-soup', '🍜', 1);
INSERT INTO `category` VALUES (9, '拌面', 2, 2, 3, '/1/2/9/', 'noodle-mix', '🥢', 1);
INSERT INTO `category` VALUES (10, '馄饨抄手', 2, 3, 3, '/1/2/10/', 'wonton', '🥟', 1);
INSERT INTO `category` VALUES (11, '粥粉小食', 2, 4, 3, '/1/2/11/', 'porridge', '🥣', 1);
INSERT INTO `category` VALUES (12, '汉堡披萨', 3, 1, 3, '/1/3/12/', 'burger', '🍔', 1);
INSERT INTO `category` VALUES (13, '炸鸡烤翅', 3, 2, 3, '/1/3/13/', 'fried-chicken', '🍗', 1);
INSERT INTO `category` VALUES (14, '卷饭塔可', 3, 3, 3, '/1/3/14/', 'wrap', '🌯', 1);
INSERT INTO `category` VALUES (15, '薯条小食', 3, 4, 3, '/1/3/15/', 'snack', '🍟', 1);
INSERT INTO `category` VALUES (16, '蛋糕千层', 4, 1, 3, '/1/4/16/', 'cake', '🍰', 1);
INSERT INTO `category` VALUES (17, '布丁芋泥', 4, 2, 3, '/1/4/17/', 'pudding', '🍮', 1);
INSERT INTO `category` VALUES (18, '咖啡', 5, 1, 3, '/1/5/18/', 'coffee', '☕', 1);
INSERT INTO `category` VALUES (19, '奶茶果茶', 5, 2, 3, '/1/5/19/', 'tea', '🧋', 1);
INSERT INTO `category` VALUES (20, '沙拉', 6, 1, 3, '/1/6/20/', 'salad', '🥗', 1);
INSERT INTO `category` VALUES (21, '碗卷三明治', 6, 2, 3, '/1/6/21/', 'bowl', '🥙', 1);
INSERT INTO `category` VALUES (22, '浓汤饮品', 6, 3, 3, '/1/6/22/', 'soup', '🥣', 1);
INSERT INTO `category` VALUES (23, '锅底', 7, 1, 3, '/1/7/23/', 'hotpot-base', '🍲', 1);
INSERT INTO `category` VALUES (24, '涮菜', 7, 2, 3, '/1/7/24/', 'hotpot-dish', '🥩', 1);
INSERT INTO `category` VALUES (25, '火锅小食', 7, 3, 3, '/1/7/25/', 'hotpot-snack', '🍡', 1);

-- ----------------------------
-- Table structure for chat_conversation
-- ----------------------------
DROP TABLE IF EXISTS `chat_conversation`;
CREATE TABLE `chat_conversation`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_id` bigint NOT NULL COMMENT '订单id（一单一会话）',
  `order_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '订单号快照',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '用户账号',
  `restaurant_id` bigint NULL DEFAULT NULL COMMENT '店铺id',
  `restaurant_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '店铺名称快照',
  `user_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '用户昵称快照',
  `last_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '最后一条消息',
  `last_message_at` datetime NULL DEFAULT NULL COMMENT '最后消息时间',
  `user_unread` int NOT NULL DEFAULT 0 COMMENT '用户未读数',
  `merchant_unread` int NOT NULL DEFAULT 0 COMMENT '商家未读数',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_order`(`order_id` ASC) USING BTREE,
  INDEX `idx_account`(`account` ASC) USING BTREE,
  INDEX `idx_rest`(`restaurant_id` ASC) USING BTREE,
  INDEX `idx_last`(`last_message_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '订单聊天会话（用户↔商家，一单一会话）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of chat_conversation
-- ----------------------------
INSERT INTO `chat_conversation` VALUES (1, 53, '17951601406265162', 'www', 12, '煮意面馆', '美食家', '我的订单到哪了？', '2026-11-20 16:16:01', 0, 0, '2026-11-20 16:15:57', '2026-11-20 16:15:57');
INSERT INTO `chat_conversation` VALUES (2, 60, '17951625768741097', 'www', 1, '巷子口牛肉面', '美食家', '可以帮我加一双筷子吗？', '2026-11-20 16:16:25', 0, 0, '2026-11-20 16:16:20', '2026-11-20 16:16:20');
INSERT INTO `chat_conversation` VALUES (6, 59, '17951611455275368', 'www', 12, '煮意面馆', '美食家', '亲亲，正常是不可能有老鼠的', '2026-11-23 10:35:34', 1, 0, '2026-11-23 10:34:41', '2026-11-23 10:34:40');
INSERT INTO `chat_conversation` VALUES (7, 66, '17954048207382294', 'demo', 1, '巷子口牛肉面', '演示用户', '接口自测：马上就好～', '2026-11-23 11:33:41', 0, 0, '2026-11-23 11:33:41', '2026-11-23 11:33:41');
INSERT INTO `chat_conversation` VALUES (8, 70, '17954048902659705', 'demo', 1, '巷子口牛肉面', '演示用户', '接口自测：马上就好～', '2026-11-23 11:34:51', 0, 0, '2026-11-23 11:34:51', '2026-11-23 11:34:50');
INSERT INTO `chat_conversation` VALUES (9, 65, '17954015450851483', 'www', 3, '糖潮甜品铺', '美食家', '您好，消息已收到，我先帮您核实一下，稍后在这里回复您。', '2026-12-04 15:36:40', 0, 0, '2026-12-02 09:39:59', '2026-12-02 09:39:58');

-- ----------------------------
-- Table structure for chat_message
-- ----------------------------
DROP TABLE IF EXISTS `chat_message`;
CREATE TABLE `chat_message`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `conversation_id` bigint NOT NULL COMMENT '会话id',
  `sender_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'user' COMMENT '发送方：user=用户 merchant=商家',
  `sender_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '发送方展示名（快照）',
  `content` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '消息内容',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_conv`(`conversation_id` ASC, `id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '订单聊天消息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of chat_message
-- ----------------------------
INSERT INTO `chat_message` VALUES (1, 1, 'merchant', '煮意面馆', '您好，我是「煮意面馆」的店家，关于订单 17951601406265162 有什么可以帮您？', '2026-11-20 16:15:57');
INSERT INTO `chat_message` VALUES (2, 1, 'user', '美食家', '我的订单到哪了？', '2026-11-20 16:16:01');
INSERT INTO `chat_message` VALUES (3, 2, 'merchant', '巷子口牛肉面', '您好，我是「巷子口牛肉面」的店家，关于订单 17951625768741097 有什么可以帮您？', '2026-11-20 16:16:20');
INSERT INTO `chat_message` VALUES (4, 2, 'user', '美食家', '可以帮我加一双筷子吗？', '2026-11-20 16:16:25');
INSERT INTO `chat_message` VALUES (12, 6, 'merchant', '煮意面馆', '您好，我是「煮意面馆」的店家，关于订单 17951611455275368 有什么可以帮您？', '2026-11-23 10:34:41');
INSERT INTO `chat_message` VALUES (13, 6, 'user', '美食家', '你家菜里面有老鼠', '2026-11-23 10:35:03');
INSERT INTO `chat_message` VALUES (14, 6, 'merchant', '煮意面馆', '亲亲，正常是不可能有老鼠的', '2026-11-23 10:35:34');
INSERT INTO `chat_message` VALUES (15, 7, 'merchant', '巷子口牛肉面', '您好，我是「巷子口牛肉面」的店家，关于订单 17954048207382294 有什么可以帮您？', '2026-11-23 11:33:41');
INSERT INTO `chat_message` VALUES (16, 7, 'user', '演示用户', '接口自测：请问多久出餐？', '2026-11-23 11:33:41');
INSERT INTO `chat_message` VALUES (17, 7, 'merchant', '巷子口牛肉面', '接口自测：马上就好～', '2026-11-23 11:33:41');
INSERT INTO `chat_message` VALUES (18, 8, 'merchant', '巷子口牛肉面', '您好，我是「巷子口牛肉面」的店家，关于订单 17954048902659705 有什么可以帮您？', '2026-11-23 11:34:51');
INSERT INTO `chat_message` VALUES (19, 8, 'user', '演示用户', '接口自测：请问多久出餐？', '2026-11-23 11:34:51');
INSERT INTO `chat_message` VALUES (20, 8, 'merchant', '巷子口牛肉面', '接口自测：马上就好～', '2026-11-23 11:34:51');
INSERT INTO `chat_message` VALUES (21, 9, 'merchant', '糖潮甜品铺', '您好，我是「糖潮甜品铺」的店家，关于订单 17954015450851483 有什么可以帮您？', '2026-12-02 09:39:59');
INSERT INTO `chat_message` VALUES (22, 9, 'user', '美食家', '我的订单到哪了？', '2026-12-02 09:40:01');
INSERT INTO `chat_message` VALUES (23, 9, 'merchant', '糖潮甜品铺', '您好，消息已收到，我先帮您核实一下，稍后在这里回复您。', '2026-12-02 09:40:02');
INSERT INTO `chat_message` VALUES (24, 9, 'user', '美食家', '麻烦少放辣，谢谢～', '2026-12-02 09:40:12');
INSERT INTO `chat_message` VALUES (25, 9, 'merchant', '糖潮甜品铺', '不客气，有其他需要随时找我～', '2026-12-02 09:40:13');
INSERT INTO `chat_message` VALUES (26, 9, 'user', '美食家', '可以帮我加一双筷子吗？', '2026-12-02 09:40:14');
INSERT INTO `chat_message` VALUES (27, 9, 'merchant', '糖潮甜品铺', '您好，消息已收到，我先帮您核实一下，稍后在这里回复您。', '2026-12-02 09:40:15');
INSERT INTO `chat_message` VALUES (28, 9, 'user', '美食家', '我的订单到哪了？', '2026-12-04 15:36:39');
INSERT INTO `chat_message` VALUES (29, 9, 'merchant', '糖潮甜品铺', '您好，消息已收到，我先帮您核实一下，稍后在这里回复您。', '2026-12-04 15:36:40');

-- ----------------------------
-- Table structure for dish
-- ----------------------------
DROP TABLE IF EXISTS `dish`;
CREATE TABLE `dish`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `restaurant_id` bigint NOT NULL COMMENT '所属店铺',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '菜品名称',
  `price` decimal(8, 2) NOT NULL COMMENT '价格',
  `emoji` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '图标',
  `image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '鑿滃搧鍥剧墖鍦板潃锛堝悓婧愶級',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '描述',
  `sort` int NULL DEFAULT 0 COMMENT '排序权重',
  `specs` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '规格 JSON',
  `category_id` bigint NULL DEFAULT NULL COMMENT '所属三级分类 id（分级分类搜索用）',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '上架状态：1=上架（前台可见）0=下架',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_rest`(`restaurant_id` ASC) USING BTREE,
  INDEX `idx_dish_category`(`category_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 356 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '菜品表（店内美食）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of dish
-- ----------------------------
INSERT INTO `dish` VALUES (1, 1, '招牌牛肉面', 15.00, '🍜', '', '牛骨熬汤 8 小时，手工现拉，一勺辣油封神。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (2, 1, '红油抄手', 15.00, '🥟', '', '皮薄馅大，麻辣鲜香直冲天灵盖。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (3, 1, '酸辣肥肠面', 10.00, '🍜', '', '肥肠处理干净无异味，酸辣开胃。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (4, 1, '卤香豆干', 3.00, '🍢', '', '老卤慢浸，越嚼越香的下饭小菜。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 11, 1);
INSERT INTO `dish` VALUES (5, 1, '冰镇酸梅汤', 1.00, '🥤', '', '古法熬煮，解辣神器。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 11, 1);
INSERT INTO `dish` VALUES (6, 2, '鸡胸蔬菜沙拉', 26.00, '🥗', '', '高蛋白低脂，油醋汁现拌。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (7, 2, '牛油果鸡蛋三明治', 24.00, '🥪', '', '全麦面包夹现切牛油果，给得慷慨。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (8, 2, '藜麦时蔬碗', 30.00, '🍚', '', '藜麦配当季时蔬，饱腹无负担。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (9, 2, '烤时蔬卷', 22.00, '🥙', '', '彩椒西葫芦现烤，清爽不油腻。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (10, 2, '鲜榨羽衣甘蓝汁', 16.00, '🥤', '', '当季果蔬冷压，微苦回甘。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (11, 3, '现烤舒芙蕾', 32.00, '🍮', '', '出炉即食，端上来还在抖，入口即化。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (12, 3, '海盐提拉米苏', 28.00, '🍰', '', '马斯卡彭配海盐，酒香恰到好处不齁。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (13, 3, '莓果千层', 30.00, '🍓', '', '层层奶油夹鲜莓，酸得清醒。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (14, 3, '焦糖布丁', 20.00, '🍮', '', '丝滑布丁淋焦糖脆壳。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (15, 3, '芋泥啵啵杯', 24.00, '🧋', '', '手捣芋泥配 Q 弹啵啵，料足。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (16, 4, '深烘手冲单品', 28.00, '☕', '', '埃塞俄比亚豆，风味干净带果酸。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (17, 4, '生椰拿铁', 22.00, '🥥', '', '椰香浓郁顺滑，每天续命。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (18, 4, '桂花乌龙拿铁', 26.00, '🍵', '', '桂花清香配乌龙尾韵，悠长。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (19, 4, '气泡美式', 20.00, '🥤', '', '清爽气泡配醇厚咖啡。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (20, 4, '脏脏可可', 24.00, '🍫', '', '可可碎配奶盖，罪恶但满足。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (21, 5, '麻辣牛油锅', 58.00, '🍲', '', '牛油锅底，越煮越香。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 23, 1);
INSERT INTO `dish` VALUES (22, 5, '鲜切黄喉', 42.00, '🥩', '', '脆嫩弹牙，七上八下。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (23, 5, '手打虾滑', 32.00, '🦐', '', '现打虾滑，弹到弹牙。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (24, 5, '现炸酥肉', 28.00, '🍗', '', '外酥里嫩，直接吃或下锅都香。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (25, 5, '红糖糍粑', 16.00, '🍡', '', '现炸糍粑裹黄豆粉，软糯。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (26, 6, '韩式雪花炸鸡', 36.00, '🍗', '', '外皮酥到掉渣，裹韩式甜辣酱。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (27, 6, '安格斯牛肉堡', 28.00, '🍔', '', '现煎牛肉饼多汁，一口爆汁。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (28, 6, '黄金薯条', 12.00, '🍟', '', '现炸金黄，外脆内软。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (29, 6, '芝士薯泥', 14.00, '🧀', '', '拉丝芝士，绵密。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (30, 6, '蜂蜜芥末鸡块', 20.00, '🍗', '', '蘸酱解腻，一口一个。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (31, 7, '鲜虾云吞面', 24.00, '🍜', '', '手工云吞，整只鲜虾弹牙。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (32, 7, '老北京炸酱面', 20.00, '🍜', '', '老味道还原，咸香浓郁。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (33, 7, '鲜虾仁肠粉', 18.00, '🍥', '', '米皮滑嫩，酱油鲜甜。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 11, 1);
INSERT INTO `dish` VALUES (34, 7, '艇仔粥', 16.00, '🥣', '', '料足绵滑，暖到心里。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 11, 1);
INSERT INTO `dish` VALUES (35, 7, '萝卜牛杂', 22.00, '🍲', '', '慢炖入味，软烂鲜香。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 11, 1);
INSERT INTO `dish` VALUES (36, 8, '草莓啵啵鲜奶茶', 22.00, '🧋', '', '当季鲜草莓现打，料足。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (37, 8, '多肉葡萄', 24.00, '🍇', '', '整颗去皮葡萄，清爽不涩。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (38, 8, '茉莉奶绿', 18.00, '🍵', '', '茉莉清香配奶绿。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (39, 8, '杨枝甘露', 26.00, '🥭', '', '芒果西柚椰浆，港式地道。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (40, 8, '柠檬冷萃', 20.00, '🍋', '', '冷萃茶配鲜柠檬，夏天续命水。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (41, 9, '老街口招牌牛肉面', 28.00, '🍜', '', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (42, 9, '老街口番茄鸡蛋面', 22.00, '🍜', '', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (43, 9, '老街口红油拌面', 20.00, '🍜', '', '芝麻酱配辣油，拌匀每一根面。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (44, 9, '老街口酸菜肉丝面', 24.00, '🍜', '', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (45, 9, '老街口葱油拌面', 18.00, '🍜', '', '小葱熬油，香气扑鼻，简单却上瘾。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (46, 10, '小满红烧排骨面', 30.00, '🍜', '', '排骨炖到脱骨，汤浓肉香。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (47, 10, '小满三鲜馄饨', 16.00, '🥟', '', '皮薄馅大，整只鲜虾弹牙。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (48, 10, '小满炸酱面', 20.00, '🍜', '', '老北京风味，咸香浓郁。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (49, 10, '小满担担面', 22.00, '🍜', '', '麻麻辣辣，芽菜肉臊铺满碗。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (50, 10, '小满阳春面', 14.00, '🍜', '', '清汤挂面，猪油葱花，朴素暖心。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (51, 11, '见一面油泼面', 24.00, '🍜', '', '滚油一泼，辣香四起。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (52, 11, '见一面雪菜肉丝面', 21.00, '🍜', '', '雪菜提鲜，肉丝爽滑。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (53, 11, '见一面小笼汤包', 18.00, '🥟', '', '皮薄汁多，轻轻一咬爆汤。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (54, 11, '见一面招牌牛肉面', 28.00, '🍜', '', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (55, 11, '见一面番茄鸡蛋面', 22.00, '🍜', '', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (56, 12, '煮意红油拌面', 20.00, '🍜', '', '芝麻酱配辣油，拌匀每一根面。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (57, 12, '煮意酸菜肉丝面', 24.00, '🍜', '', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (58, 12, '煮意葱油拌面', 18.00, '🍜', '', '小葱熬油，香气扑鼻，简单却上瘾。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (59, 12, '煮意红烧排骨面', 30.00, '🍜', '', '排骨炖到脱骨，汤浓肉香。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (60, 12, '煮意三鲜馄饨', 16.00, '🥟', '', '皮薄馅大，整只鲜虾弹牙。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (61, 13, '汤先生炸酱面', 20.00, '🍜', '', '老北京风味，咸香浓郁。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (62, 13, '汤先生担担面', 22.00, '🍜', '', '麻麻辣辣，芽菜肉臊铺满碗。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (63, 13, '汤先生阳春面', 14.00, '🍜', '', '清汤挂面，猪油葱花，朴素暖心。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (64, 13, '汤先生油泼面', 24.00, '🍜', '', '滚油一泼，辣香四起。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (65, 13, '汤先生雪菜肉丝面', 21.00, '🍜', '', '雪菜提鲜，肉丝爽滑。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (66, 14, '暖食小笼汤包', 18.00, '🥟', '', '皮薄汁多，轻轻一咬爆汤。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (67, 14, '暖食招牌牛肉面', 28.00, '🍜', '', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (68, 14, '暖食番茄鸡蛋面', 22.00, '🍜', '', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (69, 14, '暖食红油拌面', 20.00, '🍜', '', '芝麻酱配辣油，拌匀每一根面。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (70, 14, '暖食酸菜肉丝面', 24.00, '🍜', '', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (71, 15, '晨光葱油拌面', 18.00, '🍜', '', '小葱熬油，香气扑鼻，简单却上瘾。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (72, 15, '晨光红烧排骨面', 30.00, '🍜', '', '排骨炖到脱骨，汤浓肉香。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (73, 15, '晨光三鲜馄饨', 16.00, '🥟', '', '皮薄馅大，整只鲜虾弹牙。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (74, 15, '晨光炸酱面', 20.00, '🍜', '', '老北京风味，咸香浓郁。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (75, 15, '晨光担担面', 22.00, '🍜', '', '麻麻辣辣，芽菜肉臊铺满碗。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (76, 16, '巷尾阳春面', 14.00, '🍜', '', '清汤挂面，猪油葱花，朴素暖心。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (77, 16, '巷尾油泼面', 24.00, '🍜', '', '滚油一泼，辣香四起。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (78, 16, '巷尾雪菜肉丝面', 21.00, '🍜', '', '雪菜提鲜，肉丝爽滑。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (79, 16, '巷尾小笼汤包', 18.00, '🥟', '', '皮薄汁多，轻轻一咬爆汤。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (80, 16, '巷尾招牌牛肉面', 28.00, '🍜', '', '牛骨熬汤数小时，手工现拉，一勺辣油封神。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (81, 17, '面香居番茄鸡蛋面', 22.00, '🍜', '', '现炒番茄熬出沙，蛋花滑嫩，酸甜开胃。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (82, 17, '面香居红油拌面', 20.00, '🍜', '', '芝麻酱配辣油，拌匀每一根面。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (83, 17, '面香居酸菜肉丝面', 24.00, '🍜', '', '酸菜爽口，肉丝滑嫩，汤底鲜香。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (84, 17, '面香居葱油拌面', 18.00, '🍜', '', '小葱熬油，香气扑鼻，简单却上瘾。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (85, 17, '面香居红烧排骨面', 30.00, '🍜', '', '排骨炖到脱骨，汤浓肉香。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (86, 18, '北方味三鲜馄饨', 16.00, '🥟', '', '皮薄馅大，整只鲜虾弹牙。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 10, 1);
INSERT INTO `dish` VALUES (87, 18, '北方味炸酱面', 20.00, '🍜', '', '老北京风味，咸香浓郁。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (88, 18, '北方味担担面', 22.00, '🍜', '', '麻麻辣辣，芽菜肉臊铺满碗。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (89, 18, '北方味阳春面', 14.00, '🍜', '', '清汤挂面，猪油葱花，朴素暖心。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 8, 1);
INSERT INTO `dish` VALUES (90, 18, '北方味油泼面', 24.00, '🍜', '', '滚油一泼，辣香四起。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":5}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加蛋\",\"price\":2},{\"label\":\"加牛肉\",\"price\":8},{\"label\":\"加青菜\",\"price\":3}]}]', 9, 1);
INSERT INTO `dish` VALUES (91, 19, '饱饱韩式雪花炸鸡', 36.00, '🍗', '', '外皮酥到掉渣，裹韩式甜辣酱。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (92, 19, '饱饱安格斯牛肉堡', 28.00, '🍔', '', '现煎牛肉饼多汁，一口爆汁。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (93, 19, '饱饱黄金薯条', 12.00, '🍟', '', '现炸金黄，外脆内软。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (94, 19, '饱饱芝士薯泥', 14.00, '🧀', '', '拉丝芝士，绵密。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (95, 19, '饱饱蜂蜜芥末鸡块', 20.00, '🍗', '', '蘸酱解腻，一口一个。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (96, 20, '大口夏威夷披萨', 20.00, '🍕', '', '菠萝配培根，咸甜交织。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (97, 20, '大口鸡肉卷', 20.00, '🥙', '', '现烤饼皮裹嫩鸡，清爽不腻。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (98, 20, '大口香辣鸡翅', 20.00, '🍗', '', '外皮焦香，咬开汁水四溢。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (99, 20, '大口照烧鸡腿饭', 20.00, '🍚', '', '鸡腿煎香淋照烧，配米饭绝了。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (100, 20, '大口冰镇可乐', 20.00, '🥤', '', '气足冰爽，炸鸡最佳拍档。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (101, 21, '急急双层芝士堡', 24.00, '🍔', '', '两片牛肉饼夹芝士，罪恶满足。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (102, 21, '急急墨西哥塔可', 15.00, '🌮', '', '脆壳裹牛肉丁，酸辣开胃。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (103, 21, '急急盐酥鸡', 19.00, '🍗', '', '九层塔加持，越嚼越香。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (104, 21, '急急韩式雪花炸鸡', 36.00, '🍗', '', '外皮酥到掉渣，裹韩式甜辣酱。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (105, 21, '急急安格斯牛肉堡', 28.00, '🍔', '', '现煎牛肉饼多汁，一口爆汁。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (106, 22, '饱嗝黄金薯条', 12.00, '🍟', '', '现炸金黄，外脆内软。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (107, 22, '饱嗝芝士薯泥', 14.00, '🧀', '', '拉丝芝士，绵密。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (108, 22, '饱嗝蜂蜜芥末鸡块', 20.00, '🍗', '', '蘸酱解腻，一口一个。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (109, 22, '饱嗝夏威夷披萨', 32.00, '🍕', '', '菠萝配培根，咸甜交织。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (110, 22, '饱嗝鸡肉卷', 26.00, '🥙', '', '现烤饼皮裹嫩鸡，清爽不腻。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (111, 23, '快乐香辣鸡翅', 18.00, '🍗', '', '外皮焦香，咬开汁水四溢。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (112, 23, '快乐照烧鸡腿饭', 22.00, '🍚', '', '鸡腿煎香淋照烧，配米饭绝了。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (113, 23, '快乐冰镇可乐', 16.00, '🥤', '', '气足冰爽，炸鸡最佳拍档。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (114, 23, '快乐双层芝士堡', 24.00, '🍔', '', '两片牛肉饼夹芝士，罪恶满足。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (115, 23, '快乐墨西哥塔可', 15.00, '🌮', '', '脆壳裹牛肉丁，酸辣开胃。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (116, 24, '薯叔盐酥鸡', 19.00, '🍗', '', '九层塔加持，越嚼越香。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (117, 24, '薯叔韩式雪花炸鸡', 36.00, '🍗', '', '外皮酥到掉渣，裹韩式甜辣酱。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (118, 24, '薯叔安格斯牛肉堡', 28.00, '🍔', '', '现煎牛肉饼多汁，一口爆汁。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (119, 24, '薯叔黄金薯条', 12.00, '🍟', '', '现炸金黄，外脆内软。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (120, 24, '薯叔芝士薯泥', 14.00, '🧀', '', '拉丝芝士，绵密。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (121, 25, '炸物蜂蜜芥末鸡块', 20.00, '🍗', '', '蘸酱解腻，一口一个。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (122, 25, '炸物夏威夷披萨', 32.00, '🍕', '', '菠萝配培根，咸甜交织。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (123, 25, '炸物鸡肉卷', 26.00, '🥙', '', '现烤饼皮裹嫩鸡，清爽不腻。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (124, 25, '炸物香辣鸡翅', 18.00, '🍗', '', '外皮焦香，咬开汁水四溢。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (125, 25, '炸物照烧鸡腿饭', 22.00, '🍚', '', '鸡腿煎香淋照烧，配米饭绝了。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (126, 26, '饱了冰镇可乐', 16.00, '🥤', '', '气足冰爽，炸鸡最佳拍档。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (127, 26, '饱了双层芝士堡', 24.00, '🍔', '', '两片牛肉饼夹芝士，罪恶满足。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (128, 26, '饱了墨西哥塔可', 15.00, '🌮', '', '脆壳裹牛肉丁，酸辣开胃。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (129, 26, '饱了盐酥鸡', 19.00, '🍗', '', '九层塔加持，越嚼越香。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (130, 26, '饱了韩式雪花炸鸡', 36.00, '🍗', '', '外皮酥到掉渣，裹韩式甜辣酱。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (131, 27, '嗨吃安格斯牛肉堡', 28.00, '🍔', '', '现煎牛肉饼多汁，一口爆汁。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (132, 27, '嗨吃黄金薯条', 12.00, '🍟', '', '现炸金黄，外脆内软。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (133, 27, '嗨吃芝士薯泥', 14.00, '🧀', '', '拉丝芝士，绵密。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (134, 27, '嗨吃蜂蜜芥末鸡块', 20.00, '🍗', '', '蘸酱解腻，一口一个。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (135, 27, '嗨吃夏威夷披萨', 32.00, '🍕', '', '菠萝配培根，咸甜交织。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (136, 28, '速达鸡肉卷', 26.00, '🥙', '', '现烤饼皮裹嫩鸡，清爽不腻。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (137, 28, '速达香辣鸡翅', 18.00, '🍗', '', '外皮焦香，咬开汁水四溢。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 13, 1);
INSERT INTO `dish` VALUES (138, 28, '速达照烧鸡腿饭', 22.00, '🍚', '', '鸡腿煎香淋照烧，配米饭绝了。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 14, 1);
INSERT INTO `dish` VALUES (139, 28, '速达冰镇可乐', 16.00, '🥤', '', '气足冰爽，炸鸡最佳拍档。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 15, 1);
INSERT INTO `dish` VALUES (140, 28, '速达双层芝士堡', 24.00, '🍔', '', '两片牛肉饼夹芝士，罪恶满足。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (141, 29, '汉堡侠墨西哥塔可', 15.00, '🌮', '', '脆壳裹牛肉丁，酸辣开胃。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (142, 29, '汉堡侠盐酥鸡', 19.00, '🍗', '', '九层塔加持，越嚼越香。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (143, 29, '汉堡侠韩式雪花炸鸡', 36.00, '🍗', '', '外皮酥到掉渣，裹韩式甜辣酱。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (144, 29, '汉堡侠安格斯牛肉堡', 28.00, '🍔', '', '现煎牛肉饼多汁，一口爆汁。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (145, 29, '汉堡侠黄金薯条', 12.00, '🍟', '', '现炸金黄，外脆内软。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":6}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"不辣\",\"price\":0},{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":1}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加芝士\",\"price\":3},{\"label\":\"加薯条\",\"price\":5},{\"label\":\"加鸡块\",\"price\":6}]}]', 12, 1);
INSERT INTO `dish` VALUES (146, 30, '甜心现烤舒芙蕾', 32.00, '🍮', '', '出炉即食，端上来还在抖，入口即化。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (147, 30, '甜心海盐提拉米苏', 28.00, '🍰', '', '马斯卡彭配海盐，酒香恰到好处不齁。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (148, 30, '甜心莓果千层', 30.00, '🍓', '', '层层奶油夹鲜莓，酸得清醒。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (149, 30, '甜心焦糖布丁', 20.00, '🍮', '', '丝滑布丁淋焦糖脆壳。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (150, 30, '甜心芋泥啵啵杯', 24.00, '🧋', '', '手捣芋泥配 Q 弹啵啵，料足。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (151, 31, '奶油香草纸杯蛋糕', 26.00, '🧁', '', '绵软蛋糕配香草奶油，童年的味道。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (152, 31, '奶油爆浆甜甜圈', 22.00, '🍩', '', '咬开流心，甜度刚刚好。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (153, 31, '奶油黄油曲奇', 18.00, '🍪', '', '现烤酥香，奶味十足。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (154, 31, '奶油巧克力熔岩', 28.00, '🍫', '', '切开爆浆，热吃最佳。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (155, 31, '奶油苹果派', 20.00, '🥧', '', '肉桂苹果馅，外皮酥脆。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (156, 32, '莓好大福团子', 16.00, '🍡', '', '软糯麻薯裹豆沙，一口一个。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (157, 32, '莓好现烤舒芙蕾', 32.00, '🍮', '', '出炉即食，端上来还在抖，入口即化。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (158, 32, '莓好海盐提拉米苏', 28.00, '🍰', '', '马斯卡彭配海盐，酒香恰到好处不齁。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (159, 32, '莓好莓果千层', 30.00, '🍓', '', '层层奶油夹鲜莓，酸得清醒。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (160, 32, '莓好焦糖布丁', 20.00, '🍮', '', '丝滑布丁淋焦糖脆壳。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (161, 33, '半糖芋泥啵啵杯', 24.00, '🧋', '', '手捣芋泥配 Q 弹啵啵，料足。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (162, 33, '半糖香草纸杯蛋糕', 26.00, '🧁', '', '绵软蛋糕配香草奶油，童年的味道。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (163, 33, '半糖爆浆甜甜圈', 22.00, '🍩', '', '咬开流心，甜度刚刚好。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (164, 33, '半糖黄油曲奇', 18.00, '🍪', '', '现烤酥香，奶味十足。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (165, 33, '半糖巧克力熔岩', 28.00, '🍫', '', '切开爆浆，热吃最佳。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (166, 34, '糯糯苹果派', 20.00, '🥧', '', '肉桂苹果馅，外皮酥脆。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (167, 34, '糯糯大福团子', 16.00, '🍡', '', '软糯麻薯裹豆沙，一口一个。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (168, 34, '糯糯现烤舒芙蕾', 32.00, '🍮', '', '出炉即食，端上来还在抖，入口即化。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (169, 34, '糯糯海盐提拉米苏', 28.00, '🍰', '', '马斯卡彭配海盐，酒香恰到好处不齁。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (170, 34, '糯糯莓果千层', 30.00, '🍓', '', '层层奶油夹鲜莓，酸得清醒。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (171, 35, '焙焙焦糖布丁', 20.00, '🍮', '', '丝滑布丁淋焦糖脆壳。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (172, 35, '焙焙芋泥啵啵杯', 24.00, '🧋', '', '手捣芋泥配 Q 弹啵啵，料足。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (173, 35, '焙焙香草纸杯蛋糕', 26.00, '🧁', '', '绵软蛋糕配香草奶油，童年的味道。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (174, 35, '焙焙爆浆甜甜圈', 22.00, '🍩', '', '咬开流心，甜度刚刚好。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (175, 35, '焙焙黄油曲奇', 18.00, '🍪', '', '现烤酥香，奶味十足。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (176, 36, '小甜巧克力熔岩', 28.00, '🍫', '', '切开爆浆，热吃最佳。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (177, 36, '小甜苹果派', 20.00, '🥧', '', '肉桂苹果馅，外皮酥脆。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (178, 36, '小甜大福团子', 16.00, '🍡', '', '软糯麻薯裹豆沙，一口一个。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (179, 36, '小甜现烤舒芙蕾', 32.00, '🍮', '', '出炉即食，端上来还在抖，入口即化。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (180, 36, '小甜海盐提拉米苏', 28.00, '🍰', '', '马斯卡彭配海盐，酒香恰到好处不齁。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (181, 37, '糖罐莓果千层', 30.00, '🍓', '', '层层奶油夹鲜莓，酸得清醒。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (182, 37, '糖罐焦糖布丁', 20.00, '🍮', '', '丝滑布丁淋焦糖脆壳。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (183, 37, '糖罐芋泥啵啵杯', 24.00, '🧋', '', '手捣芋泥配 Q 弹啵啵，料足。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (184, 37, '糖罐香草纸杯蛋糕', 26.00, '🧁', '', '绵软蛋糕配香草奶油，童年的味道。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (185, 37, '糖罐爆浆甜甜圈', 22.00, '🍩', '', '咬开流心，甜度刚刚好。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (186, 38, '芋见黄油曲奇', 18.00, '🍪', '', '现烤酥香，奶味十足。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (187, 38, '芋见巧克力熔岩', 28.00, '🍫', '', '切开爆浆，热吃最佳。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (188, 38, '芋见苹果派', 20.00, '🥧', '', '肉桂苹果馅，外皮酥脆。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (189, 38, '芋见大福团子', 16.00, '🍡', '', '软糯麻薯裹豆沙，一口一个。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (190, 38, '芋见现烤舒芙蕾', 32.00, '🍮', '', '出炉即食，端上来还在抖，入口即化。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (191, 39, '暖糖海盐提拉米苏', 28.00, '🍰', '', '马斯卡彭配海盐，酒香恰到好处不齁。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (192, 39, '暖糖莓果千层', 30.00, '🍓', '', '层层奶油夹鲜莓，酸得清醒。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (193, 39, '暖糖焦糖布丁', 20.00, '🍮', '', '丝滑布丁淋焦糖脆壳。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (194, 39, '暖糖芋泥啵啵杯', 24.00, '🧋', '', '手捣芋泥配 Q 弹啵啵，料足。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 17, 1);
INSERT INTO `dish` VALUES (195, 39, '暖糖香草纸杯蛋糕', 26.00, '🧁', '', '绵软蛋糕配香草奶油，童年的味道。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"少甜\",\"price\":0},{\"label\":\"半甜\",\"price\":0},{\"label\":\"无糖\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"加奶油\",\"price\":4},{\"label\":\"加水果\",\"price\":5},{\"label\":\"加坚果\",\"price\":3}]}]', 16, 1);
INSERT INTO `dish` VALUES (196, 40, '半杯珍珠奶茶', 22.00, '🧋', '', 'Q 弹珍珠配醇香奶茶，经典不败。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (197, 40, '半杯生椰拿铁', 22.00, '🥥', '', '椰香浓郁顺滑，每天续命。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (198, 40, '半杯气泡美式', 20.00, '🥤', '', '清爽气泡配醇厚咖啡。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (199, 40, '半杯茉莉奶绿', 18.00, '🍵', '', '茉莉清香配奶绿。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (200, 40, '半杯杨枝甘露', 26.00, '🥭', '', '芒果西柚椰浆，港式地道。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (201, 41, '柠夏多肉葡萄', 24.00, '🍇', '', '整颗去皮葡萄，清爽不涩。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (202, 41, '柠夏柠檬冷萃', 20.00, '🍋', '', '冷萃茶配鲜柠檬，夏天续命水。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (203, 41, '柠夏鲜榨橙汁', 16.00, '🥤', '', '整颗鲜橙现榨，维 C 满满。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (204, 41, '柠夏桂花乌龙', 24.00, '🍵', '', '桂花清香配乌龙尾韵，悠长。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (205, 41, '柠夏椰子水', 18.00, '🥥', '', '天然清甜，解渴神器。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (206, 42, '椰岛黑糖波波', 22.00, '🧋', '', '黑糖挂壁，奶香浓郁。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (207, 42, '椰岛白桃乌龙', 20.00, '🍑', '', '白桃清甜配乌龙，温柔好喝。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (208, 42, '椰岛珍珠奶茶', 22.00, '🧋', '', 'Q 弹珍珠配醇香奶茶，经典不败。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (209, 42, '椰岛生椰拿铁', 22.00, '🥥', '', '椰香浓郁顺滑，每天续命。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (210, 42, '椰岛气泡美式', 20.00, '🥤', '', '清爽气泡配醇厚咖啡。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (211, 43, '煮茶茉莉奶绿', 18.00, '🍵', '', '茉莉清香配奶绿。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (212, 43, '煮茶杨枝甘露', 26.00, '🥭', '', '芒果西柚椰浆，港式地道。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (213, 43, '煮茶多肉葡萄', 24.00, '🍇', '', '整颗去皮葡萄，清爽不涩。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (214, 43, '煮茶柠檬冷萃', 20.00, '🍋', '', '冷萃茶配鲜柠檬，夏天续命水。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (215, 43, '煮茶鲜榨橙汁', 16.00, '🥤', '', '整颗鲜橙现榨，维 C 满满。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (216, 44, '鲜果桂花乌龙', 24.00, '🍵', '', '桂花清香配乌龙尾韵，悠长。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (217, 44, '鲜果椰子水', 18.00, '🥥', '', '天然清甜，解渴神器。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (218, 44, '鲜果黑糖波波', 22.00, '🧋', '', '黑糖挂壁，奶香浓郁。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (219, 44, '鲜果白桃乌龙', 20.00, '🍑', '', '白桃清甜配乌龙，温柔好喝。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (220, 44, '鲜果珍珠奶茶', 22.00, '🧋', '', 'Q 弹珍珠配醇香奶茶，经典不败。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (221, 45, '慢茶生椰拿铁', 22.00, '🥥', '', '椰香浓郁顺滑，每天续命。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (222, 45, '慢茶气泡美式', 20.00, '🥤', '', '清爽气泡配醇厚咖啡。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (223, 45, '慢茶茉莉奶绿', 18.00, '🍵', '', '茉莉清香配奶绿。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (224, 45, '慢茶杨枝甘露', 26.00, '🥭', '', '芒果西柚椰浆，港式地道。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (225, 45, '慢茶多肉葡萄', 24.00, '🍇', '', '整颗去皮葡萄，清爽不涩。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (226, 46, '青柚柠檬冷萃', 20.00, '🍋', '', '冷萃茶配鲜柠檬，夏天续命水。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (227, 46, '青柚鲜榨橙汁', 16.00, '🥤', '', '整颗鲜橙现榨，维 C 满满。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (228, 46, '青柚桂花乌龙', 24.00, '🍵', '', '桂花清香配乌龙尾韵，悠长。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (229, 46, '青柚椰子水', 18.00, '🥥', '', '天然清甜，解渴神器。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (230, 46, '青柚黑糖波波', 22.00, '🧋', '', '黑糖挂壁，奶香浓郁。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (231, 47, '茶叔白桃乌龙', 20.00, '🍑', '', '白桃清甜配乌龙，温柔好喝。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (232, 47, '茶叔珍珠奶茶', 22.00, '🧋', '', 'Q 弹珍珠配醇香奶茶，经典不败。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (233, 47, '茶叔生椰拿铁', 22.00, '🥥', '', '椰香浓郁顺滑，每天续命。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (234, 47, '茶叔气泡美式', 20.00, '🥤', '', '清爽气泡配醇厚咖啡。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (235, 47, '茶叔茉莉奶绿', 18.00, '🍵', '', '茉莉清香配奶绿。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (236, 48, '一杯杨枝甘露', 26.00, '🥭', '', '芒果西柚椰浆，港式地道。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (237, 48, '一杯多肉葡萄', 24.00, '🍇', '', '整颗去皮葡萄，清爽不涩。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (238, 48, '一杯柠檬冷萃', 20.00, '🍋', '', '冷萃茶配鲜柠檬，夏天续命水。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (239, 48, '一杯鲜榨橙汁', 16.00, '🥤', '', '整颗鲜橙现榨，维 C 满满。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (240, 48, '一杯桂花乌龙', 24.00, '🍵', '', '桂花清香配乌龙尾韵，悠长。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (241, 49, '柚见椰子水', 18.00, '🥥', '', '天然清甜，解渴神器。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (242, 49, '柚见黑糖波波', 22.00, '🧋', '', '黑糖挂壁，奶香浓郁。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (243, 49, '柚见白桃乌龙', 20.00, '🍑', '', '白桃清甜配乌龙，温柔好喝。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (244, 49, '柚见珍珠奶茶', 22.00, '🧋', '', 'Q 弹珍珠配醇香奶茶，经典不败。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (245, 49, '柚见生椰拿铁', 22.00, '🥥', '', '椰香浓郁顺滑，每天续命。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (246, 50, '甘露气泡美式', 20.00, '🥤', '', '清爽气泡配醇厚咖啡。', 1, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 18, 1);
INSERT INTO `dish` VALUES (247, 50, '甘露茉莉奶绿', 18.00, '🍵', '', '茉莉清香配奶绿。', 2, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (248, 50, '甘露杨枝甘露', 26.00, '🥭', '', '芒果西柚椰浆，港式地道。', 3, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (249, 50, '甘露多肉葡萄', 24.00, '🍇', '', '整颗去皮葡萄，清爽不涩。', 4, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (250, 50, '甘露柠檬冷萃', 20.00, '🍋', '', '冷萃茶配鲜柠檬，夏天续命水。', 5, '[{\"name\":\"甜度\",\"type\":\"single\",\"options\":[{\"label\":\"正常\",\"price\":0},{\"label\":\"七分甜\",\"price\":0},{\"label\":\"半糖\",\"price\":0},{\"label\":\"三分糖\",\"price\":0}]},{\"name\":\"冰量\",\"type\":\"single\",\"options\":[{\"label\":\"正常冰\",\"price\":0},{\"label\":\"少冰\",\"price\":0},{\"label\":\"去冰\",\"price\":0}]},{\"name\":\"加料\",\"type\":\"multi\",\"options\":[{\"label\":\"珍珠\",\"price\":3},{\"label\":\"椰果\",\"price\":2},{\"label\":\"芋圆\",\"price\":4}]}]', 19, 1);
INSERT INTO `dish` VALUES (251, 51, '绿野鸡胸蔬菜沙拉', 26.00, '🥗', '', '高蛋白低脂，油醋汁现拌。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (252, 51, '绿野牛油果鸡蛋三明治', 24.00, '🥪', '', '全麦面包夹现切牛油果，给得慷慨。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (253, 51, '绿野藜麦时蔬碗', 30.00, '🍚', '', '藜麦配当季时蔬，饱腹无负担。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (254, 51, '绿野烤时蔬卷', 22.00, '🥙', '', '彩椒西葫芦现烤，清爽不油腻。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (255, 51, '绿野鲜榨羽衣甘蓝汁', 16.00, '🥤', '', '当季果蔬冷压，微苦回甘。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (256, 52, '轻氧三文鱼牛油果沙拉', 28.00, '🥗', '', '深海鱼配牛油果，优质脂肪。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (257, 52, '轻氧全麦照烧卷', 20.00, '🥪', '', '照烧鸡配全麦，低负担也满足。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (258, 52, '轻氧南瓜浓汤', 18.00, '🥣', '', '现熬南瓜，丝滑暖胃。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (259, 52, '轻氧鹰嘴豆沙拉', 22.00, '🥗', '', '饱腹高纤，越嚼越香。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (260, 52, '轻氧希腊酸奶杯', 14.00, '🥛', '', '浓稠酸奶配坚果莓果。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (261, 53, '纤纤能量碗', 24.00, '🍱', '', '碳水蛋白蔬菜一锅端，均衡。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (262, 53, '纤纤鸡胸蔬菜沙拉', 26.00, '🥗', '', '高蛋白低脂，油醋汁现拌。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (263, 53, '纤纤牛油果鸡蛋三明治', 24.00, '🥪', '', '全麦面包夹现切牛油果，给得慷慨。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (264, 53, '纤纤藜麦时蔬碗', 30.00, '🍚', '', '藜麦配当季时蔬，饱腹无负担。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (265, 53, '纤纤烤时蔬卷', 22.00, '🥙', '', '彩椒西葫芦现烤，清爽不油腻。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (266, 54, '每日鲜榨羽衣甘蓝汁', 16.00, '🥤', '', '当季果蔬冷压，微苦回甘。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (267, 54, '每日三文鱼牛油果沙拉', 28.00, '🥗', '', '深海鱼配牛油果，优质脂肪。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (268, 54, '每日全麦照烧卷', 20.00, '🥪', '', '照烧鸡配全麦，低负担也满足。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (269, 54, '每日南瓜浓汤', 18.00, '🥣', '', '现熬南瓜，丝滑暖胃。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (270, 54, '每日鹰嘴豆沙拉', 22.00, '🥗', '', '饱腹高纤，越嚼越香。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (271, 55, '鲜野希腊酸奶杯', 14.00, '🥛', '', '浓稠酸奶配坚果莓果。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (272, 55, '鲜野能量碗', 24.00, '🍱', '', '碳水蛋白蔬菜一锅端，均衡。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (273, 55, '鲜野鸡胸蔬菜沙拉', 26.00, '🥗', '', '高蛋白低脂，油醋汁现拌。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (274, 55, '鲜野牛油果鸡蛋三明治', 24.00, '🥪', '', '全麦面包夹现切牛油果，给得慷慨。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (275, 55, '鲜野藜麦时蔬碗', 30.00, '🍚', '', '藜麦配当季时蔬，饱腹无负担。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (276, 56, '素拾烤时蔬卷', 22.00, '🥙', '', '彩椒西葫芦现烤，清爽不油腻。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (277, 56, '素拾鲜榨羽衣甘蓝汁', 16.00, '🥤', '', '当季果蔬冷压，微苦回甘。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (278, 56, '素拾三文鱼牛油果沙拉', 28.00, '🥗', '', '深海鱼配牛油果，优质脂肪。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (279, 56, '素拾全麦照烧卷', 20.00, '🥪', '', '照烧鸡配全麦，低负担也满足。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (280, 56, '素拾南瓜浓汤', 18.00, '🥣', '', '现熬南瓜，丝滑暖胃。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (281, 57, '轻拌鹰嘴豆沙拉', 22.00, '🥗', '', '饱腹高纤，越嚼越香。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (282, 57, '轻拌希腊酸奶杯', 14.00, '🥛', '', '浓稠酸奶配坚果莓果。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (283, 57, '轻拌能量碗', 24.00, '🍱', '', '碳水蛋白蔬菜一锅端，均衡。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (284, 57, '轻拌鸡胸蔬菜沙拉', 26.00, '🥗', '', '高蛋白低脂，油醋汁现拌。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (285, 57, '轻拌牛油果鸡蛋三明治', 24.00, '🥪', '', '全麦面包夹现切牛油果，给得慷慨。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (286, 58, '藜麦藜麦时蔬碗', 30.00, '🍚', '', '藜麦配当季时蔬，饱腹无负担。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (287, 58, '藜麦烤时蔬卷', 22.00, '🥙', '', '彩椒西葫芦现烤，清爽不油腻。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (288, 58, '藜麦鲜榨羽衣甘蓝汁', 16.00, '🥤', '', '当季果蔬冷压，微苦回甘。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (289, 58, '藜麦三文鱼牛油果沙拉', 28.00, '🥗', '', '深海鱼配牛油果，优质脂肪。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (290, 58, '藜麦全麦照烧卷', 20.00, '🥪', '', '照烧鸡配全麦，低负担也满足。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (291, 59, '元气南瓜浓汤', 18.00, '🥣', '', '现熬南瓜，丝滑暖胃。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (292, 59, '元气鹰嘴豆沙拉', 22.00, '🥗', '', '饱腹高纤，越嚼越香。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (293, 59, '元气希腊酸奶杯', 14.00, '🥛', '', '浓稠酸奶配坚果莓果。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (294, 59, '元气能量碗', 24.00, '🍱', '', '碳水蛋白蔬菜一锅端，均衡。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (295, 59, '元气鸡胸蔬菜沙拉', 26.00, '🥗', '', '高蛋白低脂，油醋汁现拌。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (296, 60, '青蔬牛油果鸡蛋三明治', 24.00, '🥪', '', '全麦面包夹现切牛油果，给得慷慨。', 1, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (297, 60, '青蔬藜麦时蔬碗', 30.00, '🍚', '', '藜麦配当季时蔬，饱腹无负担。', 2, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (298, 60, '青蔬烤时蔬卷', 22.00, '🥙', '', '彩椒西葫芦现烤，清爽不油腻。', 3, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 21, 1);
INSERT INTO `dish` VALUES (299, 60, '青蔬鲜榨羽衣甘蓝汁', 16.00, '🥤', '', '当季果蔬冷压，微苦回甘。', 4, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 22, 1);
INSERT INTO `dish` VALUES (300, 60, '青蔬三文鱼牛油果沙拉', 28.00, '🥗', '', '深海鱼配牛油果，优质脂肪。', 5, '[{\"name\":\"分量\",\"type\":\"single\",\"options\":[{\"label\":\"标准\",\"price\":0},{\"label\":\"大份\",\"price\":8}]},{\"name\":\"酱汁\",\"type\":\"single\",\"options\":[{\"label\":\"油醋汁\",\"price\":0},{\"label\":\"凯撒酱\",\"price\":2},{\"label\":\"蜂蜜芥末\",\"price\":2},{\"label\":\"芝麻酱\",\"price\":2}]}]', 20, 1);
INSERT INTO `dish` VALUES (301, 61, '巴蜀麻辣牛油锅', 58.00, '🍲', '', '牛油锅底，越煮越香。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 23, 1);
INSERT INTO `dish` VALUES (302, 61, '巴蜀鲜切黄喉', 42.00, '🥩', '', '脆嫩弹牙，七上八下。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (303, 61, '巴蜀手打虾滑', 32.00, '🦐', '', '现打虾滑，弹到弹牙。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (304, 61, '巴蜀现炸酥肉', 28.00, '🍗', '', '外酥里嫩，直接吃或下锅都香。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (305, 61, '巴蜀红糖糍粑', 16.00, '🍡', '', '现炸糍粑裹黄豆粉，软糯。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (306, 62, '椒麻鲜切牛肉', 38.00, '🥩', '', '当天现切，涮几秒就嫩。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (307, 62, '椒麻鸭肠', 30.00, '🍲', '', '脆爽弹牙，涮烫即食。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (308, 62, '椒麻蔬菜拼盘', 26.00, '🥬', '', '当季时蔬，解腻清口。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (309, 62, '椒麻手工豆皮', 22.00, '🍢', '', '吸饱汤汁，一口爆汁。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (310, 62, '椒麻鱼丸拼盘', 36.00, '🐟', '', '手打鱼丸，弹嫩鲜香。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (311, 63, '渝味宽粉', 20.00, '🍡', '', '软糯入味，嗦一口满足。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (312, 63, '渝味麻辣牛油锅', 58.00, '🍲', '', '牛油锅底，越煮越香。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 23, 1);
INSERT INTO `dish` VALUES (313, 63, '渝味鲜切黄喉', 42.00, '🥩', '', '脆嫩弹牙，七上八下。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (314, 63, '渝味手打虾滑', 32.00, '🦐', '', '现打虾滑，弹到弹牙。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (315, 63, '渝味现炸酥肉', 28.00, '🍗', '', '外酥里嫩，直接吃或下锅都香。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (316, 64, '锅气红糖糍粑', 16.00, '🍡', '', '现炸糍粑裹黄豆粉，软糯。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (317, 64, '锅气鲜切牛肉', 38.00, '🥩', '', '当天现切，涮几秒就嫩。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (318, 64, '锅气鸭肠', 30.00, '🍲', '', '脆爽弹牙，涮烫即食。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (319, 64, '锅气蔬菜拼盘', 26.00, '🥬', '', '当季时蔬，解腻清口。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (320, 64, '锅气手工豆皮', 22.00, '🍢', '', '吸饱汤汁，一口爆汁。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (321, 65, '辣府鱼丸拼盘', 36.00, '🐟', '', '手打鱼丸，弹嫩鲜香。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (322, 65, '辣府宽粉', 20.00, '🍡', '', '软糯入味，嗦一口满足。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (323, 65, '辣府麻辣牛油锅', 58.00, '🍲', '', '牛油锅底，越煮越香。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 23, 1);
INSERT INTO `dish` VALUES (324, 65, '辣府鲜切黄喉', 42.00, '🥩', '', '脆嫩弹牙，七上八下。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (325, 65, '辣府手打虾滑', 32.00, '🦐', '', '现打虾滑，弹到弹牙。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (326, 66, '红汤现炸酥肉', 28.00, '🍗', '', '外酥里嫩，直接吃或下锅都香。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (327, 66, '红汤红糖糍粑', 16.00, '🍡', '', '现炸糍粑裹黄豆粉，软糯。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (328, 66, '红汤鲜切牛肉', 38.00, '🥩', '', '当天现切，涮几秒就嫩。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (329, 66, '红汤鸭肠', 30.00, '🍲', '', '脆爽弹牙，涮烫即食。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (330, 66, '红汤蔬菜拼盘', 26.00, '🥬', '', '当季时蔬，解腻清口。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (331, 67, '沸腾手工豆皮', 22.00, '🍢', '', '吸饱汤汁，一口爆汁。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (332, 67, '沸腾鱼丸拼盘', 36.00, '🐟', '', '手打鱼丸，弹嫩鲜香。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (333, 67, '沸腾宽粉', 20.00, '🍡', '', '软糯入味，嗦一口满足。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (334, 67, '沸腾麻辣牛油锅', 58.00, '🍲', '', '牛油锅底，越煮越香。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 23, 1);
INSERT INTO `dish` VALUES (335, 67, '沸腾鲜切黄喉', 42.00, '🥩', '', '脆嫩弹牙，七上八下。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (336, 68, '渝记手打虾滑', 32.00, '🦐', '', '现打虾滑，弹到弹牙。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (337, 68, '渝记现炸酥肉', 28.00, '🍗', '', '外酥里嫩，直接吃或下锅都香。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (338, 68, '渝记红糖糍粑', 16.00, '🍡', '', '现炸糍粑裹黄豆粉，软糯。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (339, 68, '渝记鲜切牛肉', 38.00, '🥩', '', '当天现切，涮几秒就嫩。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (340, 68, '渝记鸭肠', 30.00, '🍲', '', '脆爽弹牙，涮烫即食。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (341, 69, '椒香蔬菜拼盘', 26.00, '🥬', '', '当季时蔬，解腻清口。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (342, 69, '椒香手工豆皮', 22.00, '🍢', '', '吸饱汤汁，一口爆汁。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (343, 69, '椒香鱼丸拼盘', 36.00, '🐟', '', '手打鱼丸，弹嫩鲜香。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (344, 69, '椒香宽粉', 20.00, '🍡', '', '软糯入味，嗦一口满足。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (345, 69, '椒香麻辣牛油锅', 58.00, '🍲', '', '牛油锅底，越煮越香。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 23, 1);
INSERT INTO `dish` VALUES (346, 70, '蜀大鲜切黄喉', 42.00, '🥩', '', '脆嫩弹牙，七上八下。', 1, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (347, 70, '蜀大手打虾滑', 32.00, '🦐', '', '现打虾滑，弹到弹牙。', 2, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);
INSERT INTO `dish` VALUES (348, 70, '蜀大现炸酥肉', 28.00, '🍗', '', '外酥里嫩，直接吃或下锅都香。', 3, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (349, 70, '蜀大红糖糍粑', 16.00, '🍡', '', '现炸糍粑裹黄豆粉，软糯。', 4, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 25, 1);
INSERT INTO `dish` VALUES (350, 70, '蜀大鲜切牛肉', 38.00, '🥩', '', '当天现切，涮几秒就嫩。', 5, '[{\"name\":\"锅底\",\"type\":\"single\",\"options\":[{\"label\":\"牛油锅\",\"price\":0},{\"label\":\"番茄锅\",\"price\":0},{\"label\":\"菌汤锅\",\"price\":0}]},{\"name\":\"辣度\",\"type\":\"single\",\"options\":[{\"label\":\"微辣\",\"price\":0},{\"label\":\"中辣\",\"price\":0},{\"label\":\"特辣\",\"price\":2}]},{\"name\":\"加菜\",\"type\":\"multi\",\"options\":[{\"label\":\"毛肚\",\"price\":20},{\"label\":\"黄喉\",\"price\":18},{\"label\":\"虾滑\",\"price\":16}]}]', 24, 1);

-- ----------------------------
-- Table structure for order_item
-- ----------------------------
DROP TABLE IF EXISTS `order_item`;
CREATE TABLE `order_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_id` bigint NOT NULL COMMENT '订单id',
  `dish_id` bigint NULL DEFAULT NULL COMMENT '菜品id（快照，可空）',
  `dish_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '菜品名称（快照）',
  `price` decimal(8, 2) NOT NULL DEFAULT 0.00 COMMENT '单价（快照）',
  `qty` int NOT NULL DEFAULT 1 COMMENT '数量',
  `subtotal` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '小计 = price * qty',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 119 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '订单明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of order_item
-- ----------------------------
INSERT INTO `order_item` VALUES (1, 1, 346, '蜀大鲜切黄喉', 42.00, 1, 42.00, '2026-10-26 11:43:23');
INSERT INTO `order_item` VALUES (2, 1, 347, '蜀大手打虾滑', 32.00, 1, 32.00, '2026-10-26 11:43:23');
INSERT INTO `order_item` VALUES (3, 2, 11, '现烤舒芙蕾', 32.00, 2, 64.00, '2026-10-26 11:45:29');
INSERT INTO `order_item` VALUES (4, 2, 12, '海盐提拉米苏', 28.00, 2, 56.00, '2026-10-26 11:45:29');
INSERT INTO `order_item` VALUES (5, 2, 13, '莓果千层', 30.00, 2, 60.00, '2026-10-26 11:45:29');
INSERT INTO `order_item` VALUES (6, 3, 191, '暖糖海盐提拉米苏', 28.00, 2, 56.00, '2026-10-30 16:07:10');
INSERT INTO `order_item` VALUES (7, 4, 2, '红油抄手', 22.00, 3, 66.00, '2026-10-25 09:40:05');
INSERT INTO `order_item` VALUES (8, 5, 10, '藜麦时蔬碗', 30.00, 3, 90.00, '2026-10-28 18:34:04');
INSERT INTO `order_item` VALUES (9, 5, 2, '红油抄手', 22.00, 3, 66.00, '2026-10-28 18:34:04');
INSERT INTO `order_item` VALUES (10, 6, 5, '现烤舒芙蕾', 32.00, 3, 96.00, '2026-10-24 17:34:27');
INSERT INTO `order_item` VALUES (11, 7, 3, '韩式雪花炸鸡', 36.00, 2, 72.00, '2026-10-26 20:56:01');
INSERT INTO `order_item` VALUES (12, 7, 6, '深烘手冲单品', 28.00, 1, 28.00, '2026-10-26 20:56:01');
INSERT INTO `order_item` VALUES (13, 8, 3, '韩式雪花炸鸡', 36.00, 2, 72.00, '2026-10-29 09:17:19');
INSERT INTO `order_item` VALUES (14, 9, 2, '红油抄手', 22.00, 3, 66.00, '2026-10-25 16:04:49');
INSERT INTO `order_item` VALUES (15, 10, 8, '麻辣牛油锅', 58.00, 2, 116.00, '2026-10-21 21:45:11');
INSERT INTO `order_item` VALUES (16, 11, 8, '麻辣牛油锅', 58.00, 2, 116.00, '2026-10-25 20:26:33');
INSERT INTO `order_item` VALUES (17, 11, 7, '生椰拿铁', 22.00, 3, 66.00, '2026-10-25 20:26:33');
INSERT INTO `order_item` VALUES (18, 12, 10, '藜麦时蔬碗', 30.00, 1, 30.00, '2026-10-29 15:56:04');
INSERT INTO `order_item` VALUES (19, 13, 7, '生椰拿铁', 22.00, 1, 22.00, '2026-10-24 19:24:07');
INSERT INTO `order_item` VALUES (20, 13, 4, '安格斯牛肉堡', 28.00, 1, 28.00, '2026-10-24 19:24:07');
INSERT INTO `order_item` VALUES (21, 14, 6, '深烘手冲单品', 28.00, 2, 56.00, '2026-10-28 13:24:32');
INSERT INTO `order_item` VALUES (22, 15, 5, '现烤舒芙蕾', 32.00, 2, 64.00, '2026-10-30 18:44:25');
INSERT INTO `order_item` VALUES (23, 15, 6, '深烘手冲单品', 28.00, 2, 56.00, '2026-10-30 18:44:25');
INSERT INTO `order_item` VALUES (24, 15, 10, '藜麦时蔬碗', 30.00, 3, 90.00, '2026-10-30 18:44:25');
INSERT INTO `order_item` VALUES (25, 16, 6, '深烘手冲单品', 28.00, 2, 56.00, '2026-11-01 16:11:03');
INSERT INTO `order_item` VALUES (26, 16, 1, '招牌牛肉面', 28.00, 2, 56.00, '2026-11-01 16:11:03');
INSERT INTO `order_item` VALUES (27, 17, 5, '现烤舒芙蕾', 32.00, 1, 32.00, '2026-11-02 10:52:00');
INSERT INTO `order_item` VALUES (28, 17, 3, '韩式雪花炸鸡', 36.00, 2, 72.00, '2026-11-02 10:52:00');
INSERT INTO `order_item` VALUES (29, 17, 9, '鸡胸蔬菜沙拉', 26.00, 1, 26.00, '2026-11-02 10:52:00');
INSERT INTO `order_item` VALUES (30, 18, 7, '生椰拿铁', 22.00, 3, 66.00, '2026-10-24 12:25:25');
INSERT INTO `order_item` VALUES (31, 18, 10, '藜麦时蔬碗', 30.00, 1, 30.00, '2026-10-24 12:25:25');
INSERT INTO `order_item` VALUES (32, 18, 2, '红油抄手', 22.00, 1, 22.00, '2026-10-24 12:25:25');
INSERT INTO `order_item` VALUES (33, 19, 6, '深烘手冲单品', 28.00, 3, 84.00, '2026-10-31 11:02:26');
INSERT INTO `order_item` VALUES (34, 19, 3, '韩式雪花炸鸡', 36.00, 3, 108.00, '2026-10-31 11:02:26');
INSERT INTO `order_item` VALUES (35, 19, 1, '招牌牛肉面', 28.00, 2, 56.00, '2026-10-31 11:02:26');
INSERT INTO `order_item` VALUES (36, 20, 4, '安格斯牛肉堡', 28.00, 3, 84.00, '2026-10-28 13:45:59');
INSERT INTO `order_item` VALUES (37, 20, 10, '藜麦时蔬碗', 30.00, 3, 90.00, '2026-10-28 13:45:59');
INSERT INTO `order_item` VALUES (38, 20, 6, '深烘手冲单品', 28.00, 1, 28.00, '2026-10-28 13:45:59');
INSERT INTO `order_item` VALUES (39, 21, 10, '藜麦时蔬碗', 30.00, 3, 90.00, '2026-10-26 19:42:14');
INSERT INTO `order_item` VALUES (40, 21, 6, '深烘手冲单品', 28.00, 3, 84.00, '2026-10-26 19:42:14');
INSERT INTO `order_item` VALUES (41, 22, 4, '安格斯牛肉堡', 28.00, 1, 28.00, '2026-10-27 09:09:33');
INSERT INTO `order_item` VALUES (42, 23, 8, '麻辣牛油锅', 58.00, 1, 58.00, '2026-10-22 20:15:31');
INSERT INTO `order_item` VALUES (43, 23, 1, '招牌牛肉面', 28.00, 2, 56.00, '2026-10-22 20:15:31');
INSERT INTO `order_item` VALUES (44, 23, 3, '韩式雪花炸鸡', 36.00, 1, 36.00, '2026-10-22 20:15:31');
INSERT INTO `order_item` VALUES (45, 24, 8, '麻辣牛油锅', 58.00, 3, 174.00, '2026-10-21 19:02:05');
INSERT INTO `order_item` VALUES (46, 25, 10, '藜麦时蔬碗', 30.00, 1, 30.00, '2026-11-01 13:50:13');
INSERT INTO `order_item` VALUES (47, 25, 7, '生椰拿铁', 22.00, 1, 22.00, '2026-11-01 13:50:13');
INSERT INTO `order_item` VALUES (48, 25, 9, '鸡胸蔬菜沙拉', 26.00, 3, 78.00, '2026-11-01 13:50:13');
INSERT INTO `order_item` VALUES (49, 26, 1, '招牌牛肉面', 28.00, 2, 56.00, '2026-11-04 09:56:27');
INSERT INTO `order_item` VALUES (50, 27, 1, '招牌牛肉面', 28.00, 1, 28.00, '2026-11-04 09:57:26');
INSERT INTO `order_item` VALUES (51, 28, 191, '暖糖海盐提拉米苏', 28.00, 2, 56.00, '2026-11-06 15:41:40');
INSERT INTO `order_item` VALUES (64, 41, 14, '焦糖布丁（正常）', 20.00, 1, 20.00, '2026-11-09 11:21:05');
INSERT INTO `order_item` VALUES (65, 41, 15, '芋泥啵啵杯（正常）', 24.00, 1, 24.00, '2026-11-09 11:21:05');
INSERT INTO `order_item` VALUES (66, 42, 11, '现烤舒芙蕾（正常 / 加水果）', 37.00, 1, 37.00, '2026-11-11 09:29:34');
INSERT INTO `order_item` VALUES (67, 42, 13, '莓果千层（正常）', 30.00, 1, 30.00, '2026-11-11 09:29:34');
INSERT INTO `order_item` VALUES (71, 43, 11, '现烤舒芙蕾（无糖 / 加水果）', 37.00, 1, 37.00, '2026-11-16 10:37:05');
INSERT INTO `order_item` VALUES (74, 46, 189, '芋见大福团子（正常）', 16.00, 2, 32.00, '2026-11-16 11:03:59');
INSERT INTO `order_item` VALUES (75, 47, 336, '渝记手打虾滑（牛油锅 / 微辣 / 虾滑）', 48.00, 1, 48.00, '2026-11-18 08:37:20');
INSERT INTO `order_item` VALUES (76, 47, 337, '渝记现炸酥肉（牛油锅 / 微辣 / 虾滑）', 44.00, 1, 44.00, '2026-11-18 08:37:20');
INSERT INTO `order_item` VALUES (77, 48, 160, '莓好焦糖布丁（正常）', 20.00, 1, 20.00, '2026-11-18 08:37:52');
INSERT INTO `order_item` VALUES (78, 48, 156, '莓好大福团子（正常）', 16.00, 1, 16.00, '2026-11-18 08:37:52');
INSERT INTO `order_item` VALUES (79, 49, 235, '茶叔茉莉奶绿（正常 / 正常冰）', 18.00, 1, 18.00, '2026-11-18 08:38:00');
INSERT INTO `order_item` VALUES (80, 49, 231, '茶叔白桃乌龙（正常 / 正常冰）', 20.00, 1, 20.00, '2026-11-18 08:38:00');
INSERT INTO `order_item` VALUES (81, 50, 11, '现烤舒芙蕾（正常）', 32.00, 1, 32.00, '2026-11-18 09:18:39');
INSERT INTO `order_item` VALUES (82, 50, 12, '海盐提拉米苏（正常）', 28.00, 1, 28.00, '2026-11-18 09:18:39');
INSERT INTO `order_item` VALUES (83, 51, 15, '芋泥啵啵杯（正常）', 24.00, 1, 24.00, '2026-11-20 15:34:48');
INSERT INTO `order_item` VALUES (84, 51, 12, '海盐提拉米苏（正常）', 28.00, 1, 28.00, '2026-11-20 15:34:48');
INSERT INTO `order_item` VALUES (85, 52, 82, '面香居红油拌面（标准 / 不辣）', 20.00, 1, 20.00, '2026-11-20 15:34:48');
INSERT INTO `order_item` VALUES (86, 52, 81, '面香居番茄鸡蛋面（标准 / 不辣）', 22.00, 1, 22.00, '2026-11-20 15:34:48');
INSERT INTO `order_item` VALUES (87, 53, 57, '煮意酸菜肉丝面（标准 / 不辣）', 24.00, 1, 24.00, '2026-11-20 15:35:40');
INSERT INTO `order_item` VALUES (88, 53, 60, '煮意三鲜馄饨（标准 / 不辣）', 16.00, 1, 16.00, '2026-11-20 15:35:40');
INSERT INTO `order_item` VALUES (89, 54, 11, '现烤舒芙蕾（正常）', 32.00, 1, 32.00, '2026-11-20 15:36:09');
INSERT INTO `order_item` VALUES (93, 58, 56, '煮意红油拌面（标准 / 不辣）', 20.00, 2, 40.00, '2026-11-20 15:51:49');
INSERT INTO `order_item` VALUES (94, 59, 57, '煮意酸菜肉丝面（标准 / 不辣）', 24.00, 1, 24.00, '2026-11-20 15:52:25');
INSERT INTO `order_item` VALUES (95, 59, 58, '煮意葱油拌面（标准 / 不辣）', 18.00, 1, 18.00, '2026-11-20 15:52:25');
INSERT INTO `order_item` VALUES (96, 60, 1, '招牌牛肉面（标准 / 特辣）', 16.00, 1, 16.00, '2026-11-20 16:16:16');
INSERT INTO `order_item` VALUES (97, 60, 2, '红油抄手（标准 / 不辣）', 15.00, 1, 15.00, '2026-11-20 16:16:16');
INSERT INTO `order_item` VALUES (101, 64, 4, '卤香豆干（标准 / 不辣）', 3.00, 1, 3.00, '2026-11-23 10:39:05');
INSERT INTO `order_item` VALUES (102, 64, 5, '冰镇酸梅汤（标准 / 不辣）', 1.00, 1, 1.00, '2026-11-23 10:39:05');
INSERT INTO `order_item` VALUES (103, 64, 2, '红油抄手（标准 / 不辣）', 15.00, 1, 15.00, '2026-11-23 10:39:05');
INSERT INTO `order_item` VALUES (104, 65, 12, '海盐提拉米苏（正常）', 28.00, 1, 28.00, '2026-11-23 10:39:05');
INSERT INTO `order_item` VALUES (105, 65, 15, '芋泥啵啵杯（正常）', 24.00, 1, 24.00, '2026-11-23 10:39:05');
INSERT INTO `order_item` VALUES (106, 66, NULL, '自测菜品A', 12.50, 2, 25.00, '2026-11-23 11:33:40');
INSERT INTO `order_item` VALUES (107, 67, NULL, '自测菜品B', 15.00, 2, 30.00, '2026-11-23 11:33:40');
INSERT INTO `order_item` VALUES (108, 68, NULL, '自测菜品A', 12.50, 2, 25.00, '2026-11-23 11:33:40');
INSERT INTO `order_item` VALUES (109, 69, NULL, '代理链路测试', 30.00, 1, 30.00, '2026-11-23 11:34:15');
INSERT INTO `order_item` VALUES (110, 70, NULL, '自测菜品A', 12.50, 2, 25.00, '2026-11-23 11:34:50');
INSERT INTO `order_item` VALUES (111, 71, NULL, '自测菜品B', 15.00, 2, 30.00, '2026-11-23 11:34:50');
INSERT INTO `order_item` VALUES (112, 72, NULL, '自测菜品A', 12.50, 2, 25.00, '2026-11-23 11:34:50');
INSERT INTO `order_item` VALUES (113, 73, NULL, '代理链路测试', 30.00, 1, 30.00, '2026-11-23 11:35:24');
INSERT INTO `order_item` VALUES (114, 74, 1, '招牌牛肉面（大份 / 中辣 / 加青菜、加牛肉、加蛋）', 33.00, 1, 33.00, '2026-12-11 16:27:27');
INSERT INTO `order_item` VALUES (115, 74, 5, '冰镇酸梅汤（大份 / 不辣）', 6.00, 1, 6.00, '2026-12-11 16:27:27');
INSERT INTO `order_item` VALUES (118, 77, 5, '冰镇酸梅汤（大份 / 不辣）', 25.00, 1, 25.00, '2026-12-14 11:53:16');

-- ----------------------------
-- Table structure for orders
-- ----------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '订单编号（业务可读，唯一）',
  `user_id` bigint NULL DEFAULT NULL COMMENT '下单用户id（游客可为空）',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '下单账号（展示用，冗余）',
  `restaurant_id` bigint NOT NULL COMMENT '店铺id',
  `restaurant_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '店铺名称（快照）',
  `total_amount` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '订单总额',
  `item_count` int NOT NULL DEFAULT 0 COMMENT '商品总件数',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '状态0待支付1已支付2已完成3已取消',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `receiver_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '收货人姓名（下单快照）',
  `receiver_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '收货电话（下单快照）',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '收货地址全文（下单快照）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_account`(`account` ASC) USING BTREE,
  INDEX `idx_rest`(`restaurant_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 78 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '订单主表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of orders
-- ----------------------------
INSERT INTO `orders` VALUES (1, '17929862034082201', 2, 'www', 70, '蜀大火锅', 74.00, 2, 3, '2026-10-26 11:43:23', '2026-11-18 08:57:35', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (2, '17929863292598620', 2, 'www', 3, '糖潮甜品铺', 180.00, 6, 2, '2026-10-26 11:45:29', '2026-11-18 08:57:35', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (3, '17933476306833235', 2, 'www', 39, '暖糖甜品', 56.00, 2, 3, '2026-10-30 16:07:10', '2026-11-18 08:57:35', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (4, 'SG20261025001', 5, 'user001', 7, '阿婆云吞面', 66.00, 3, 2, '2026-10-25 09:40:05', '2026-10-25 09:40:05', '', '', '');
INSERT INTO `orders` VALUES (5, 'SG20261028002', 6, 'user010', 2, '麦奇轻食沙拉', 156.00, 6, 3, '2026-10-28 18:34:04', '2026-10-28 18:34:04', '', '', '');
INSERT INTO `orders` VALUES (6, 'SG20261024003', 10, 'user005', 3, '糖潮甜品铺', 96.00, 3, 3, '2026-10-24 17:34:27', '2026-10-24 17:34:27', '', '', '');
INSERT INTO `orders` VALUES (7, 'SG20261026004', 11, 'user008', 6, '脆脆炸鸡铺', 100.00, 3, 1, '2026-10-26 20:56:01', '2026-10-26 20:56:01', '', '', '');
INSERT INTO `orders` VALUES (8, 'SG20261029005', 12, 'user005', 6, '脆脆炸鸡铺', 72.00, 2, 2, '2026-10-29 09:17:19', '2026-10-29 09:17:19', '', '', '');
INSERT INTO `orders` VALUES (9, 'SG20261025006', 7, 'user003', 7, '阿婆云吞面', 66.00, 3, 3, '2026-10-25 16:04:49', '2026-10-25 16:04:49', '', '', '');
INSERT INTO `orders` VALUES (10, 'SG20261021007', 7, 'user011', 5, '老成都火锅', 116.00, 2, 1, '2026-10-21 21:45:11', '2026-10-21 21:45:11', '', '', '');
INSERT INTO `orders` VALUES (11, 'SG20261025008', 16, 'user001', 5, '老成都火锅', 182.00, 5, 2, '2026-10-25 20:26:33', '2026-10-25 20:26:33', '', '', '');
INSERT INTO `orders` VALUES (12, 'SG20261029009', 9, 'user004', 2, '麦奇轻食沙拉', 30.00, 1, 2, '2026-10-29 15:56:04', '2026-10-29 15:56:04', '', '', '');
INSERT INTO `orders` VALUES (13, 'SG20261024010', 10, 'user010', 8, '莓日茶研', 50.00, 2, 2, '2026-10-24 19:24:07', '2026-10-24 19:24:07', '', '', '');
INSERT INTO `orders` VALUES (14, 'SG20261028011', 9, 'user009', 4, '拾光咖啡', 56.00, 2, 2, '2026-10-28 13:24:32', '2026-10-28 13:24:32', '', '', '');
INSERT INTO `orders` VALUES (15, 'SG20261030012', 15, 'user012', 3, '糖潮甜品铺', 210.00, 7, 2, '2026-10-30 18:44:25', '2026-10-30 18:44:25', '', '', '');
INSERT INTO `orders` VALUES (16, 'SG20261101013', 12, 'user006', 8, '莓日茶研', 112.00, 4, 2, '2026-11-01 16:11:03', '2026-11-01 16:11:03', '', '', '');
INSERT INTO `orders` VALUES (17, 'SG20261102014', 16, 'user008', 3, '糖潮甜品铺', 130.00, 4, 3, '2026-11-02 10:52:00', '2026-11-02 10:52:00', '', '', '');
INSERT INTO `orders` VALUES (18, 'SG20261024015', 6, 'user012', 8, '莓日茶研', 118.00, 5, 2, '2026-10-24 12:25:25', '2026-10-24 12:25:25', '', '', '');
INSERT INTO `orders` VALUES (19, 'SG20261031016', 16, 'user012', 4, '拾光咖啡', 248.00, 8, 1, '2026-10-31 11:02:26', '2026-10-31 11:02:26', '', '', '');
INSERT INTO `orders` VALUES (20, 'SG20261028017', 8, 'user002', 6, '脆脆炸鸡铺', 202.00, 7, 2, '2026-10-28 13:45:59', '2026-10-28 13:45:59', '', '', '');
INSERT INTO `orders` VALUES (21, 'SG20261026018', 12, 'user001', 2, '麦奇轻食沙拉', 174.00, 6, 3, '2026-10-26 19:42:14', '2026-10-26 19:42:14', '', '', '');
INSERT INTO `orders` VALUES (22, 'SG20261027019', 11, 'user002', 6, '脆脆炸鸡铺', 28.00, 1, 1, '2026-10-27 09:09:33', '2026-10-27 09:09:33', '', '', '');
INSERT INTO `orders` VALUES (23, 'SG20261022020', 8, 'user003', 5, '老成都火锅', 150.00, 4, 3, '2026-10-22 20:15:31', '2026-10-22 20:15:31', '', '', '');
INSERT INTO `orders` VALUES (24, 'SG20261021021', 15, 'user003', 5, '老成都火锅', 174.00, 3, 3, '2026-10-21 19:02:05', '2026-10-21 19:02:05', '', '', '');
INSERT INTO `orders` VALUES (25, 'SG20261101022', 13, 'user006', 2, '麦奇轻食沙拉', 130.00, 5, 2, '2026-11-01 13:50:13', '2026-11-01 13:50:13', '', '', '');
INSERT INTO `orders` VALUES (26, '17937573875403050', 1, 'demo', 1, '巷子口牛肉面', 56.00, 2, 1, '2026-11-04 09:56:27', '2026-11-11 09:34:32', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (27, '17937574461047919', 1, 'demo', 1, '巷子口牛肉面', 28.00, 1, 1, '2026-11-04 09:57:26', '2026-11-11 09:34:32', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (41, '17941944651139942', 2, 'www', 3, '糖潮甜品铺', 44.00, 2, 3, '2026-11-09 11:21:05', '2026-11-18 08:57:35', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (42, '17943605744754076', 2, 'www', 3, '糖潮甜品铺', 67.00, 2, 3, '2026-11-11 09:29:34', '2026-11-18 08:57:35', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (43, '17947966255342507', 2, 'www', 3, '糖潮甜品铺', 37.00, 1, 3, '2026-11-16 10:37:06', '2026-11-18 09:39:50', 'www', '12345678901', 'jxs www 00');
INSERT INTO `orders` VALUES (46, '17947982398008404', 2, 'www', 38, '芋见甜品', 32.00, 2, 2, '2026-11-16 11:04:00', '2026-11-18 08:37:08', 'www', '12345678901', 'jxs www 00');
INSERT INTO `orders` VALUES (47, '17949622405753793', 2, 'www', 68, '渝记火锅', 92.00, 2, 3, '2026-11-18 08:37:21', '2026-11-18 08:37:24', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (48, '17949622727992878', 2, 'www', 32, '莓好甜品', 36.00, 2, 3, '2026-11-18 08:37:53', '2026-11-18 09:39:48', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (49, '17949622803023566', 2, 'www', 47, '茶叔茶饮', 38.00, 2, 3, '2026-11-18 08:38:00', '2026-11-18 09:39:46', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (50, '17949647199191684', 2, 'www', 3, '糖潮甜品铺', 60.00, 2, 3, '2026-11-18 09:18:40', '2026-11-18 09:18:43', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (51, '17951600888926703', 2, 'www', 3, '糖潮甜品铺', 52.00, 2, 3, '2026-11-20 15:34:49', '2026-11-20 15:34:55', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (52, '17951600889263472', 2, 'www', 17, '面香居面馆', 42.00, 2, 3, '2026-11-20 15:34:49', '2026-11-20 15:34:59', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (53, '17951601406265162', 2, 'www', 12, '煮意面馆', 40.00, 2, 3, '2026-11-20 15:35:41', '2026-11-20 15:36:58', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (54, '17951601695716113', 2, 'www', 3, '糖潮甜品铺', 32.00, 1, 3, '2026-11-20 15:36:10', '2026-11-20 15:37:00', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (58, '17951611092268660', 2, 'www', 12, '煮意面馆', 40.00, 2, 2, '2026-11-20 15:51:49', '2026-11-20 15:52:32', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (59, '17951611455275368', 2, 'www', 12, '煮意面馆', 42.00, 2, 2, '2026-11-20 15:52:26', '2026-11-20 15:52:33', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (60, '17951625768741097', 2, 'www', 1, '巷子口牛肉面', 31.00, 2, 3, '2026-11-20 16:16:17', '2026-11-20 16:17:41', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (64, '17954015450645470', 2, 'www', 1, '巷子口牛肉面', 19.00, 3, 2, '2026-11-23 10:39:05', '2026-12-04 16:01:50', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (65, '17954015450851483', 2, 'www', 3, '糖潮甜品铺', 52.00, 2, 3, '2026-11-23 10:39:05', '2026-11-23 10:39:10', 'wwwwww', '123456789092', 'js sr 是哪个不知道什么村');
INSERT INTO `orders` VALUES (66, '17954048207382294', 1, 'demo', 1, '巷子口牛肉面', 25.00, 2, 2, '2026-11-23 11:33:41', '2026-11-23 11:33:41', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (67, '17954048207885492', 1, 'demo', 2, '麦奇轻食沙拉', 30.00, 2, 3, '2026-11-23 11:33:41', '2026-11-23 11:33:41', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (68, '17954048209401534', 1, 'demo', 1, '巷子口牛肉面', 25.00, 2, 1, '2026-11-23 11:33:41', '2026-11-23 11:33:40', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (69, '17954048550096407', 1, 'demo', 3, '糖潮甜品铺', 30.00, 1, 1, '2026-11-23 11:34:15', '2026-11-23 11:34:15', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (70, '17954048902659705', 1, 'demo', 1, '巷子口牛肉面', 25.00, 2, 2, '2026-11-23 11:34:50', '2026-11-23 11:34:50', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (71, '17954048903393801', 1, 'demo', 2, '麦奇轻食沙拉', 30.00, 2, 3, '2026-11-23 11:34:50', '2026-11-23 11:34:50', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (72, '17954048904496406', 1, 'demo', 1, '巷子口牛肉面', 25.00, 2, 1, '2026-11-23 11:34:50', '2026-11-23 11:34:50', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (73, '17954049245991630', 1, 'demo', 3, '糖潮甜品铺', 30.00, 1, 1, '2026-11-23 11:35:25', '2026-11-23 11:35:24', '演示用户', '13800000000', '广东省 深圳市 科技园南路 8 号 3 栋 501');
INSERT INTO `orders` VALUES (74, '17969776479418552', 2, 'www', 1, '巷子口牛肉面', 39.00, 2, 3, '2026-12-11 16:27:28', '2026-12-11 16:27:37', '....', '13888888888', 'bzd aaaa bbbbb');
INSERT INTO `orders` VALUES (77, '17972203967121780', 2, 'www', 1, '巷子口牛肉面', 25.00, 1, 2, '2026-12-14 11:53:17', '2026-12-14 11:53:35', '....', '13888888888', 'bzd aaaa bbbbb');

-- ----------------------------
-- Table structure for restaurant
-- ----------------------------
DROP TABLE IF EXISTS `restaurant`;
CREATE TABLE `restaurant`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '店铺名称',
  `emoji` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '图标',
  `image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '搴楅摵闂ㄥご鍥惧湴鍧?紙鍚屾簮锛',
  `rating` decimal(2, 1) NULL DEFAULT 0.0 COMMENT '评分',
  `distance` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '距离文案',
  `cat` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '叶子分类名称',
  `category_id` bigint NULL DEFAULT 0 COMMENT '所属分类id（分级搜索用）',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '简介（前端字段 desc）',
  `tags` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '标签，逗号分隔',
  `sort` int NULL DEFAULT 0 COMMENT '排序权重',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `min_order` decimal(8, 2) NULL DEFAULT 20.00 COMMENT '起送价',
  `delivery_fee` decimal(8, 2) NULL DEFAULT 0.00 COMMENT '配送费',
  `eta` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '预估送达时间',
  `open_status` tinyint NULL DEFAULT 1 COMMENT '营业状态：1=营业中 0=已打烊',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_cat`(`cat` ASC) USING BTREE,
  INDEX `idx_rest_category`(`category_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 72 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '店铺表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of restaurant
-- ----------------------------
INSERT INTO `restaurant` VALUES (1, '巷子口牛肉面', '🍜', '', 4.8, '320m', '面食', 2, '老字号手作牛肉面，一勺辣油封神。', '汤头浓郁,现拉面', 1, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (2, '麦奇轻食沙拉', '🥗', '', 4.6, '680m', '轻食', 6, '当季蔬果现拌，健身人士首选。', '低卡,新鲜', 2, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (3, '糖潮甜品铺', '🍰', '', 4.9, '1.1km', '甜点', 4, '舒芙蕾现烤，入口即化。', '手作,不甜腻', 3, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (4, '拾光咖啡', '☕', '', 4.7, '450m', '饮品', 5, '深烘豆子配落地窗，午后发呆好去处。', '手冲,安静', 4, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (5, '老成都火锅', '🍲', '', 4.8, '2.3km', '火锅', 7, '地道牛油锅底，毛肚七上八下。', '麻辣,牛油锅', 5, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 55.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (6, '脆脆炸鸡铺', '🍔', '', 4.5, '900m', '快餐', 3, '韩式炸鸡配啤酒，追剧标配。', '外脆里嫩,出餐快', 6, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 1.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (7, '阿婆云吞面', '🍜', '', 4.7, '1.5km', '面食', 2, '几十年老味道，一碗暖到心里。', '手工云吞,鲜美', 7, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 2.00, '35分钟', 0);
INSERT INTO `restaurant` VALUES (8, '莓日茶研', '🧋', '', 4.6, '700m', '饮品', 5, '当季鲜果现打，清爽不齁。', '鲜果,少糖', 8, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (9, '老街口面馆', '🍜', '', 4.8, '1.3km', '面食', 2, '老街口面馆，一碗热汤面，治愈所有疲惫。', '汤头浓郁,暖胃', 9, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (10, '小满面馆', '🍜', '', 4.7, '320m', '面食', 2, '小满面馆，一碗热汤面，治愈所有疲惫。', '现拉面,实惠', 10, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (11, '见一面面馆', '🍜', '', 4.6, '450m', '面食', 2, '见一面面馆，一碗热汤面，治愈所有疲惫。', '手工,老味道', 11, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (12, '煮意面馆', '🍜', '', 4.9, '1.5km', '面食', 2, '煮意面馆，一碗热汤面，治愈所有疲惫。', '暖胃,分量足', 12, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (13, '汤先生面馆', '🍜', '', 4.5, '1.8km', '面食', 2, '汤先生面馆，一碗热汤面，治愈所有疲惫。', '实惠,出餐快', 13, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 3.00, '40分钟', 1);
INSERT INTO `restaurant` VALUES (14, '暖食面馆', '🍜', '', 4.8, '1.2km', '面食', 2, '暖食面馆，一碗热汤面，治愈所有疲惫。', '老味道,筋道', 14, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 2.00, '35分钟', 0);
INSERT INTO `restaurant` VALUES (15, '晨光面馆', '🍜', '', 4.7, '3.1km', '面食', 2, '晨光面馆，一碗热汤面，治愈所有疲惫。', '分量足,鲜香', 15, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (16, '巷尾面馆', '🍜', '', 4.6, '760m', '面食', 2, '巷尾面馆，一碗热汤面，治愈所有疲惫。', '出餐快,汤头浓郁', 16, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (17, '面香居面馆', '🍜', '', 4.9, '2.9km', '面食', 2, '面香居面馆，一碗热汤面，治愈所有疲惫。', '筋道,现拉面', 17, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (18, '北方味面馆', '🍜', '', 4.8, '610m', '面食', 2, '北方味面馆，一碗热汤面，治愈所有疲惫。', '鲜香,手工', 18, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (19, '饱饱快餐', '🍔', '', 4.7, '1.3km', '快餐', 3, '饱饱快餐，快手好味道，赶时间也好好吃饭。', '外脆里嫩,现炸', 19, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (20, '大口快餐', '🍔', '', 4.6, '320m', '快餐', 3, '大口快餐，快手好味道，赶时间也好好吃饭。', '出餐快,性价比', 20, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (21, '急急快餐', '🍔', '', 4.9, '450m', '快餐', 3, '急急快餐，快手好味道，赶时间也好好吃饭。', '分量足,追剧', 21, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 1.00, '30分钟', 0);
INSERT INTO `restaurant` VALUES (22, '饱嗝快餐', '🍔', '', 4.7, '1.5km', '快餐', 3, '饱嗝快餐，快手好味道，赶时间也好好吃饭。', '现炸,管饱', 22, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (23, '快乐快餐', '🍔', '', 4.8, '1.8km', '快餐', 3, '快乐快餐，快手好味道，赶时间也好好吃饭。', '性价比,香辣', 23, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 3.00, '40分钟', 1);
INSERT INTO `restaurant` VALUES (24, '薯叔快餐', '🍔', '', 4.5, '1.2km', '快餐', 3, '薯叔快餐，快手好味道，赶时间也好好吃饭。', '追剧,多汁', 24, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (25, '炸物快餐', '🍔', '', 4.9, '3.1km', '快餐', 3, '炸物快餐，快手好味道，赶时间也好好吃饭。', '管饱,热乎', 25, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (26, '饱了快餐', '🍔', '', 4.6, '760m', '快餐', 3, '饱了快餐，快手好味道，赶时间也好好吃饭。', '香辣,外脆里嫩', 26, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (27, '嗨吃快餐', '🍔', '', 4.7, '2.9km', '快餐', 3, '嗨吃快餐，快手好味道，赶时间也好好吃饭。', '多汁,出餐快', 27, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (28, '速达快餐', '🍔', '', 4.8, '610m', '快餐', 3, '速达快餐，快手好味道，赶时间也好好吃饭。', '热乎,分量足', 28, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 1.00, '30分钟', 0);
INSERT INTO `restaurant` VALUES (29, '汉堡侠快餐', '🍔', '', 4.6, '1.3km', '快餐', 3, '汉堡侠快餐，快手好味道，赶时间也好好吃饭。', '外脆里嫩,现炸', 29, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (30, '甜心甜品', '🍰', '', 4.8, '320m', '甜点', 4, '甜心甜品，今天也要甜甜地收尾呀。', '手作,治愈', 30, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (31, '奶油甜品', '🍰', '', 4.6, '450m', '甜点', 4, '奶油甜品，今天也要甜甜地收尾呀。', '不甜腻,料足', 31, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (32, '莓好甜品', '🍰', '', 4.9, '1.5km', '甜点', 4, '莓好甜品，今天也要甜甜地收尾呀。', '现烤,入口即化', 32, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (33, '半糖甜品', '🍰', '', 4.7, '1.8km', '甜点', 4, '半糖甜品，今天也要甜甜地收尾呀。', '治愈,奶香', 33, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 3.00, '40分钟', 1);
INSERT INTO `restaurant` VALUES (34, '糯糯甜品', '🍰', '', 4.8, '1.2km', '甜点', 4, '糯糯甜品，今天也要甜甜地收尾呀。', '料足,清爽', 34, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (35, '焙焙甜品', '🍰', '', 4.5, '3.1km', '甜点', 4, '焙焙甜品，今天也要甜甜地收尾呀。', '入口即化,颜值高', 35, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 5.00, '50分钟', 0);
INSERT INTO `restaurant` VALUES (36, '小甜甜品', '🍰', '', 4.7, '760m', '甜点', 4, '小甜甜品，今天也要甜甜地收尾呀。', '奶香,新鲜', 36, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (37, '糖罐甜品', '🍰', '', 4.6, '2.9km', '甜点', 4, '糖罐甜品，今天也要甜甜地收尾呀。', '清爽,手作', 37, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (38, '芋见甜品', '🍰', '', 4.9, '610m', '甜点', 4, '芋见甜品，今天也要甜甜地收尾呀。', '颜值高,不甜腻', 38, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 25.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (39, '暖糖甜品', '🍰', '', 4.8, '1.3km', '甜点', 4, '暖糖甜品，今天也要甜甜地收尾呀。', '新鲜,现烤', 39, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (40, '半杯茶饮', '🧋', '', 4.7, '320m', '饮品', 5, '半杯茶饮，一杯好喝的，续上今天的快乐。', '鲜果,清爽', 40, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (41, '柠夏茶饮', '🧋', '', 4.6, '450m', '饮品', 5, '柠夏茶饮，一杯好喝的，续上今天的快乐。', '少糖,现打', 41, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (42, '椰岛茶饮', '🧋', '', 4.9, '1.5km', '饮品', 5, '椰岛茶饮，一杯好喝的，续上今天的快乐。', '手冲,奶香', 42, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 2.00, '35分钟', 0);
INSERT INTO `restaurant` VALUES (43, '煮茶茶饮', '🧋', '', 4.5, '1.8km', '饮品', 5, '煮茶茶饮，一杯好喝的，续上今天的快乐。', '清爽,解腻', 43, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 3.00, '40分钟', 1);
INSERT INTO `restaurant` VALUES (44, '鲜果茶饮', '🧋', '', 4.8, '1.2km', '饮品', 5, '鲜果茶饮，一杯好喝的，续上今天的快乐。', '现打,冰爽', 44, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (45, '慢茶茶饮', '🧋', '', 4.7, '3.1km', '饮品', 5, '慢茶茶饮，一杯好喝的，续上今天的快乐。', '奶香,醇厚', 45, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (46, '青柚茶饮', '🧋', '', 4.6, '760m', '饮品', 5, '青柚茶饮，一杯好喝的，续上今天的快乐。', '解腻,安静', 46, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (47, '茶叔茶饮', '🧋', '', 4.9, '2.9km', '饮品', 5, '茶叔茶饮，一杯好喝的，续上今天的快乐。', '冰爽,鲜果', 47, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (48, '一杯茶饮', '🧋', '', 4.8, '610m', '饮品', 5, '一杯茶饮，一杯好喝的，续上今天的快乐。', '醇厚,少糖', 48, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (49, '柚见茶饮', '🧋', '', 4.7, '1.3km', '饮品', 5, '柚见茶饮，一杯好喝的，续上今天的快乐。', '安静,手冲', 49, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 20.00, 2.00, '35分钟', 0);
INSERT INTO `restaurant` VALUES (50, '甘露茶饮', '🧋', '', 4.6, '320m', '饮品', 5, '甘露茶饮，一杯好喝的，续上今天的快乐。', '鲜果,清爽', 50, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 15.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (51, '绿野轻食', '🥗', '', 4.9, '450m', '轻食', 6, '绿野轻食，好好吃饭，也能轻盈无负担。', '低卡,高蛋白', 51, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 35.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (52, '轻氧轻食', '🥗', '', 4.7, '1.5km', '轻食', 6, '轻氧轻食，好好吃饭，也能轻盈无负担。', '新鲜,油醋汁', 52, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (53, '纤纤轻食', '🥗', '', 4.8, '1.8km', '轻食', 6, '纤纤轻食，好好吃饭，也能轻盈无负担。', '饱腹,现拌', 53, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 35.00, 3.00, '40分钟', 1);
INSERT INTO `restaurant` VALUES (54, '每日轻食', '🥗', '', 4.5, '1.2km', '轻食', 6, '每日轻食，好好吃饭，也能轻盈无负担。', '高蛋白,减脂', 54, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (55, '鲜野轻食', '🥗', '', 4.9, '3.1km', '轻食', 6, '鲜野轻食，好好吃饭，也能轻盈无负担。', '油醋汁,清爽', 55, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 35.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (56, '素拾轻食', '🥗', '', 4.6, '760m', '轻食', 6, '素拾轻食，好好吃饭，也能轻盈无负担。', '现拌,时蔬', 56, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 1.00, '30分钟', 0);
INSERT INTO `restaurant` VALUES (57, '轻拌轻食', '🥗', '', 4.7, '2.9km', '轻食', 6, '轻拌轻食，好好吃饭，也能轻盈无负担。', '减脂,无负担', 57, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 35.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (58, '藜麦轻食', '🥗', '', 4.8, '610m', '轻食', 6, '藜麦轻食，好好吃饭，也能轻盈无负担。', '清爽,低卡', 58, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (59, '元气轻食', '🥗', '', 4.6, '1.3km', '轻食', 6, '元气轻食，好好吃饭，也能轻盈无负担。', '时蔬,新鲜', 59, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 35.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (60, '青蔬轻食', '🥗', '', 4.8, '320m', '轻食', 6, '青蔬轻食，好好吃饭，也能轻盈无负担。', '无负担,饱腹', 60, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 30.00, 0.00, '25分钟', 1);
INSERT INTO `restaurant` VALUES (61, '巴蜀火锅', '🍲', '', 4.6, '450m', '火锅', 7, '巴蜀火锅，咕嘟咕嘟，是最治愈的烟火气。', '麻辣,毛肚', 61, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 55.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (62, '椒麻火锅', '🍲', '', 4.9, '1.5km', '火锅', 7, '椒麻火锅，咕嘟咕嘟，是最治愈的烟火气。', '牛油锅,七上八下', 62, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 50.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (63, '渝味火锅', '🍲', '', 4.7, '1.8km', '火锅', 7, '渝味火锅，咕嘟咕嘟，是最治愈的烟火气。', '鲜切,热气腾腾', 63, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 55.00, 3.00, '40分钟', 0);
INSERT INTO `restaurant` VALUES (64, '锅气火锅', '🍲', '', 4.8, '1.2km', '火锅', 7, '锅气火锅，咕嘟咕嘟，是最治愈的烟火气。', '毛肚,入味', 64, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 50.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (65, '辣府火锅', '🍲', '', 4.5, '3.1km', '火锅', 7, '辣府火锅，咕嘟咕嘟，是最治愈的烟火气。', '七上八下,分量足', 65, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 55.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (66, '红汤火锅', '🍲', '', 4.7, '760m', '火锅', 7, '红汤火锅，咕嘟咕嘟，是最治愈的烟火气。', '热气腾腾,重口', 66, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 50.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (67, '沸腾火锅', '🍲', '', 4.6, '2.9km', '火锅', 7, '沸腾火锅，咕嘟咕嘟，是最治愈的烟火气。', '入味,过瘾', 67, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 55.00, 5.00, '50分钟', 1);
INSERT INTO `restaurant` VALUES (68, '渝记火锅', '🍲', '', 4.9, '610m', '火锅', 7, '渝记火锅，咕嘟咕嘟，是最治愈的烟火气。', '分量足,麻辣', 68, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 50.00, 1.00, '30分钟', 1);
INSERT INTO `restaurant` VALUES (69, '椒香火锅', '🍲', '', 4.8, '1.3km', '火锅', 7, '椒香火锅，咕嘟咕嘟，是最治愈的烟火气。', '重口,牛油锅', 69, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 55.00, 2.00, '35分钟', 1);
INSERT INTO `restaurant` VALUES (70, '蜀大火锅', '🍲', '', 4.7, '320m', '火锅', 7, '蜀大火锅，咕嘟咕嘟，是最治愈的烟火气。', '过瘾,鲜切', 70, '2026-10-23 16:31:59', '2026-11-06 16:21:55', 50.00, 0.00, '25分钟', 0);

-- ----------------------------
-- Table structure for restaurant_min_order_log
-- ----------------------------
DROP TABLE IF EXISTS `restaurant_min_order_log`;
CREATE TABLE `restaurant_min_order_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `restaurant_id` bigint NOT NULL COMMENT '店铺id',
  `restaurant_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '店铺名称快照',
  `old_min_order` decimal(8, 2) NULL DEFAULT NULL COMMENT '调整前起送价',
  `new_min_order` decimal(8, 2) NULL DEFAULT NULL COMMENT '调整后起送价',
  `old_delivery_fee` decimal(8, 2) NULL DEFAULT NULL COMMENT '调整前配送费',
  `new_delivery_fee` decimal(8, 2) NULL DEFAULT NULL COMMENT '调整后配送费',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '操作人（后台账号）',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_log_restaurant`(`restaurant_id` ASC) USING BTREE,
  INDEX `idx_log_created`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '店铺起送价/配送费调整记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of restaurant_min_order_log
-- ----------------------------

-- ----------------------------
-- Table structure for review
-- ----------------------------
DROP TABLE IF EXISTS `review`;
CREATE TABLE `review`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `restaurant_id` bigint NOT NULL COMMENT '所属店铺',
  `user_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '评论人',
  `rating` tinyint NOT NULL DEFAULT 5 COMMENT '评分1-5',
  `content` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '评论内容',
  `date_label` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '时间文案',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_rest`(`restaurant_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 351 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '评价表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of review
-- ----------------------------
INSERT INTO `review` VALUES (1, 1, '爱吃的小鹿', 5, '招牌牛肉面汤头绝了，手工面筋道，辣油香而不燥，会回购！', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (2, 1, '深夜食堂老板', 4, '红油抄手皮薄馅大，就是上菜稍慢，胜在新鲜。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (3, 1, '减肥失败者阿强', 5, '酸辣肥肠面分量足又实惠，肥肠处理得干净，强烈推荐。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (4, 1, '吃货老张', 3, '卤香豆干中规中矩，可能我没点招牌面才是正解。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (5, 1, '甜筒少女', 5, '冰镇酸梅汤解辣一绝，店员还送了小菜，态度超好～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (6, 2, '随便点点', 4, '鸡胸蔬菜沙拉酱是油醋汁，吃着没负担，朋友聚餐也合适。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (7, 2, '干饭不积极', 5, '牛油果鸡蛋三明治给得慷慨，全麦面包夹现切牛油果，满足。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (8, 2, '麻辣星人', 5, '藜麦时蔬碗饱腹感强，减脂期也能吃得开心。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (9, 2, '元气满满酱', 5, '烤时蔬卷清爽不油腻，配鲜榨羽衣甘蓝汁刚刚好。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (10, 2, '一勺辣油', 4, '鲜榨羽衣甘蓝汁微苦回甘，健身人士会喜欢。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (11, 3, '佛系吃客', 5, '现烤舒芙蕾端上来还在抖，入口即化太治愈了。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (12, 3, '深夜放毒王', 5, '海盐提拉米苏酒香恰到好处，甜而不齁。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (13, 3, '碳水教父', 4, '莓果千层奶油不腻，夹着鲜莓酸得清醒。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (14, 3, '露营美食家', 4, '焦糖布丁壳脆心滑，甜度拿捏得刚好。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (15, 3, '减脂期的小美', 5, '芋泥啵啵杯料足，手捣芋泥配Q弹啵啵，罪恶感清零～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (16, 4, '隔壁王叔叔', 5, '深烘手冲单品风味干净带果酸，配落地窗发呆绝配。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (17, 4, '奶盖收集者', 5, '生椰拿铁椰味浓又顺滑，每天续命就靠它。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (18, 4, '炸鸡品鉴师', 4, '桂花乌龙拿铁尾韵悠长，没想到咖啡还能这么清新。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (19, 4, '慢生活阿May', 5, '气泡美式清爽，醇厚咖啡配气泡刚刚好。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (20, 4, '重口味小李', 5, '脏脏可可可可碎配奶盖，罪恶但满足，值。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (21, 5, '甜品研究员', 4, '麻辣牛油锅底越煮越香，毛肚黄喉必点。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (22, 5, '早起一杯咖', 4, '鲜切黄喉脆嫩弹牙，七上八下刚刚好。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (23, 5, '火锅涮一切', 5, '手打虾滑现打就是不一样，弹到弹牙。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (24, 5, '水逆退散君', 5, '现炸酥肉外酥里嫩，直接吃也香，强推。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (25, 5, '光盘行动派', 5, '红糖糍粑软糯裹黄豆粉，甜口收尾太满足了。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (26, 6, '吃面不吐面', 4, '韩式雪花炸鸡外皮酥到掉渣，甜辣酱腌得入味。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (27, 6, '三杯不过岗', 5, '安格斯牛肉堡肉饼多汁，一口爆汁超满足。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (28, 6, '轻食猎人', 5, '黄金薯条现炸金黄外脆内软，停不下来。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (29, 6, '云吞星人', 5, '芝士薯泥拉丝绵密，配炸鸡绝了。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (30, 6, '布丁控本控', 5, '蜂蜜芥末鸡块蘸酱解腻，一口一个停不下。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (31, 7, '嗦粉专业户', 4, '鲜虾云吞面手工云吞整只鲜虾，弹牙又鲜美。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (32, 7, '拿铁依赖症', 4, '老北京炸酱面咸香浓郁，老味道还原得好。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (33, 7, '草莓味的风', 5, '鲜虾仁肠粉米皮滑嫩，酱油鲜甜。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (34, 7, '老饕本饕', 4, '艇仔粥料足绵滑，暖到心里。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (35, 7, '一个人的火锅', 4, '萝卜牛杂慢炖软烂，萝卜吸饱汤汁，绝。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (36, 8, '深夜emo食', 4, '草莓啵啵鲜奶茶当季草莓现打，料足好喝。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (37, 8, '鲜榨水果茶', 4, '多肉葡萄整颗去皮，清爽不涩，夏天最爱。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (38, 8, '嘴硬心软哥', 4, '茉莉奶绿茉莉清香，配奶绿很顺。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (39, 8, '下午茶预定', 4, '杨枝甘露芒果西柚椰浆，港式地道又解腻。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (40, 8, '撸猫配炸鸡', 5, '柠檬冷萃清爽，配炸鸡绝配，夏天续命水。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (41, 9, '碳水教父', 5, '在老街口面馆点的老街口招牌牛肉面，排队也值得，名不虚传。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (42, 9, '露营美食家', 4, '在老街口面馆点的老街口招牌牛肉面，颜值与味道都在线。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (43, 9, '减脂期的小美', 5, '在老街口面馆点的老街口招牌牛肉面，吃完心情都变好了。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (44, 9, '隔壁王叔叔', 5, '在老街口面馆点的老街口招牌牛肉面，真的绝了，会回购！', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (45, 9, '奶盖收集者', 4, '在老街口面馆点的老街口招牌牛肉面，分量足又实惠，强烈推荐。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (46, 10, '重口味小李', 5, '在小满面馆点的小满红烧排骨面，颜值与味道都在线。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (47, 10, '甜品研究员', 4, '在小满面馆点的小满红烧排骨面，吃完心情都变好了。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (48, 10, '早起一杯咖', 5, '在小满面馆点的小满红烧排骨面，真的绝了，会回购！', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (49, 10, '火锅涮一切', 5, '在小满面馆点的小满红烧排骨面，分量足又实惠，强烈推荐。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (50, 10, '水逆退散君', 4, '在小满面馆点的小满红烧排骨面，味道超出预期，环境也舒服。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (51, 11, '三杯不过岗', 5, '在见一面面馆点的见一面油泼面，吃完心情都变好了。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (52, 11, '轻食猎人', 4, '在见一面面馆点的见一面油泼面，真的绝了，会回购！', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (53, 11, '云吞星人', 5, '在见一面面馆点的见一面油泼面，分量足又实惠，强烈推荐。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (54, 11, '布丁控本控', 5, '在见一面面馆点的见一面油泼面，味道超出预期，环境也舒服。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (55, 11, '嗦粉专业户', 4, '在见一面面馆点的见一面油泼面，上菜快，服务态度好～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (56, 12, '老饕本饕', 5, '在煮意面馆点的煮意红油拌面，真的绝了，会回购！', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (57, 12, '一个人的火锅', 4, '在煮意面馆点的煮意红油拌面，分量足又实惠，强烈推荐。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (58, 12, '深夜emo食', 5, '在煮意面馆点的煮意红油拌面，味道超出预期，环境也舒服。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (59, 12, '鲜榨水果茶', 5, '在煮意面馆点的煮意红油拌面，上菜快，服务态度好～', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (60, 12, '嘴硬心软哥', 4, '在煮意面馆点的煮意红油拌面，朋友都说好吃，下次还来。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (61, 13, '干饭人小张', 5, '在汤先生面馆点的汤先生炸酱面，分量足又实惠，强烈推荐。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (62, 13, '探店小王', 4, '在汤先生面馆点的汤先生炸酱面，味道超出预期，环境也舒服。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (63, 13, '美食博主莉', 5, '在汤先生面馆点的汤先生炸酱面，上菜快，服务态度好～', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (64, 13, '吃不胖的橘', 5, '在汤先生面馆点的汤先生炸酱面，朋友都说好吃，下次还来。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (65, 13, '夜宵护卫队', 4, '在汤先生面馆点的汤先生炸酱面，咸淡刚好，吃着没负担。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (66, 14, '麻辣不许', 5, '在暖食面馆点的暖食小笼汤包，味道超出预期，环境也舒服。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (67, 14, '清汤寡水的鱼', 4, '在暖食面馆点的暖食小笼汤包，上菜快，服务态度好～', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (68, 14, '碳水快乐屋', 5, '在暖食面馆点的暖食小笼汤包，朋友都说好吃，下次还来。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (69, 14, '鲜味研究所', 5, '在暖食面馆点的暖食小笼汤包，咸淡刚好，吃着没负担。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (70, 14, '爱吃的小鹿', 4, '在暖食面馆点的暖食小笼汤包，料给得慷慨，性价比高。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (71, 15, '吃货老张', 5, '在晨光面馆点的晨光葱油拌面，上菜快，服务态度好～', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (72, 15, '甜筒少女', 4, '在晨光面馆点的晨光葱油拌面，朋友都说好吃，下次还来。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (73, 15, '随便点点', 5, '在晨光面馆点的晨光葱油拌面，咸淡刚好，吃着没负担。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (74, 15, '干饭不积极', 5, '在晨光面馆点的晨光葱油拌面，料给得慷慨，性价比高。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (75, 15, '麻辣星人', 4, '在晨光面馆点的晨光葱油拌面，一口下去满足感拉满。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (76, 16, '佛系吃客', 5, '在巷尾面馆点的巷尾阳春面，朋友都说好吃，下次还来。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (77, 16, '深夜放毒王', 4, '在巷尾面馆点的巷尾阳春面，咸淡刚好，吃着没负担。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (78, 16, '碳水教父', 5, '在巷尾面馆点的巷尾阳春面，料给得慷慨，性价比高。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (79, 16, '露营美食家', 5, '在巷尾面馆点的巷尾阳春面，一口下去满足感拉满。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (80, 16, '减脂期的小美', 4, '在巷尾面馆点的巷尾阳春面，干净卫生，吃得放心。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (81, 17, '炸鸡品鉴师', 5, '在面香居面馆点的面香居番茄鸡蛋面，咸淡刚好，吃着没负担。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (82, 17, '慢生活阿May', 4, '在面香居面馆点的面香居番茄鸡蛋面，料给得慷慨，性价比高。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (83, 17, '重口味小李', 5, '在面香居面馆点的面香居番茄鸡蛋面，一口下去满足感拉满。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (84, 17, '甜品研究员', 5, '在面香居面馆点的面香居番茄鸡蛋面，干净卫生，吃得放心。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (85, 17, '早起一杯咖', 4, '在面香居面馆点的面香居番茄鸡蛋面，排队也值得，名不虚传。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (86, 18, '光盘行动派', 5, '在北方味面馆点的北方味三鲜馄饨，料给得慷慨，性价比高。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (87, 18, '吃面不吐面', 4, '在北方味面馆点的北方味三鲜馄饨，一口下去满足感拉满。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (88, 18, '三杯不过岗', 5, '在北方味面馆点的北方味三鲜馄饨，干净卫生，吃得放心。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (89, 18, '轻食猎人', 5, '在北方味面馆点的北方味三鲜馄饨，排队也值得，名不虚传。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (90, 18, '云吞星人', 4, '在北方味面馆点的北方味三鲜馄饨，颜值与味道都在线。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (91, 19, '拿铁依赖症', 5, '在饱饱快餐点的饱饱韩式雪花炸鸡，一口下去满足感拉满。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (92, 19, '草莓味的风', 4, '在饱饱快餐点的饱饱韩式雪花炸鸡，干净卫生，吃得放心。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (93, 19, '老饕本饕', 5, '在饱饱快餐点的饱饱韩式雪花炸鸡，排队也值得，名不虚传。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (94, 19, '一个人的火锅', 5, '在饱饱快餐点的饱饱韩式雪花炸鸡，颜值与味道都在线。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (95, 19, '深夜emo食', 4, '在饱饱快餐点的饱饱韩式雪花炸鸡，吃完心情都变好了。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (96, 20, '下午茶预定', 5, '在大口快餐点的大口夏威夷披萨，干净卫生，吃得放心。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (97, 20, '撸猫配炸鸡', 4, '在大口快餐点的大口夏威夷披萨，排队也值得，名不虚传。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (98, 20, '干饭人小张', 5, '在大口快餐点的大口夏威夷披萨，颜值与味道都在线。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (99, 20, '探店小王', 5, '在大口快餐点的大口夏威夷披萨，吃完心情都变好了。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (100, 20, '美食博主莉', 4, '在大口快餐点的大口夏威夷披萨，真的绝了，会回购！', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (101, 21, '柠檬不萌', 5, '在急急快餐点的急急双层芝士堡，排队也值得，名不虚传。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (102, 21, '奶油脑袋', 4, '在急急快餐点的急急双层芝士堡，颜值与味道都在线。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (103, 21, '麻辣不许', 5, '在急急快餐点的急急双层芝士堡，吃完心情都变好了。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (104, 21, '清汤寡水的鱼', 5, '在急急快餐点的急急双层芝士堡，真的绝了，会回购！', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (105, 21, '碳水快乐屋', 4, '在急急快餐点的急急双层芝士堡，分量足又实惠，强烈推荐。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (106, 22, '深夜食堂老板', 5, '在饱嗝快餐点的饱嗝黄金薯条，颜值与味道都在线。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (107, 22, '减肥失败者阿强', 4, '在饱嗝快餐点的饱嗝黄金薯条，吃完心情都变好了。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (108, 22, '吃货老张', 5, '在饱嗝快餐点的饱嗝黄金薯条，真的绝了，会回购！', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (109, 22, '甜筒少女', 5, '在饱嗝快餐点的饱嗝黄金薯条，分量足又实惠，强烈推荐。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (110, 22, '随便点点', 4, '在饱嗝快餐点的饱嗝黄金薯条，味道超出预期，环境也舒服。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (111, 23, '元气满满酱', 5, '在快乐快餐点的快乐香辣鸡翅，吃完心情都变好了。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (112, 23, '一勺辣油', 4, '在快乐快餐点的快乐香辣鸡翅，真的绝了，会回购！', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (113, 23, '佛系吃客', 5, '在快乐快餐点的快乐香辣鸡翅，分量足又实惠，强烈推荐。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (114, 23, '深夜放毒王', 5, '在快乐快餐点的快乐香辣鸡翅，味道超出预期，环境也舒服。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (115, 23, '碳水教父', 4, '在快乐快餐点的快乐香辣鸡翅，上菜快，服务态度好～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (116, 24, '隔壁王叔叔', 5, '在薯叔快餐点的薯叔盐酥鸡，真的绝了，会回购！', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (117, 24, '奶盖收集者', 4, '在薯叔快餐点的薯叔盐酥鸡，分量足又实惠，强烈推荐。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (118, 24, '炸鸡品鉴师', 5, '在薯叔快餐点的薯叔盐酥鸡，味道超出预期，环境也舒服。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (119, 24, '慢生活阿May', 5, '在薯叔快餐点的薯叔盐酥鸡，上菜快，服务态度好～', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (120, 24, '重口味小李', 4, '在薯叔快餐点的薯叔盐酥鸡，朋友都说好吃，下次还来。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (121, 25, '火锅涮一切', 5, '在炸物快餐点的炸物蜂蜜芥末鸡块，分量足又实惠，强烈推荐。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (122, 25, '水逆退散君', 4, '在炸物快餐点的炸物蜂蜜芥末鸡块，味道超出预期，环境也舒服。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (123, 25, '光盘行动派', 5, '在炸物快餐点的炸物蜂蜜芥末鸡块，上菜快，服务态度好～', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (124, 25, '吃面不吐面', 5, '在炸物快餐点的炸物蜂蜜芥末鸡块，朋友都说好吃，下次还来。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (125, 25, '三杯不过岗', 4, '在炸物快餐点的炸物蜂蜜芥末鸡块，咸淡刚好，吃着没负担。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (126, 26, '布丁控本控', 5, '在饱了快餐点的饱了冰镇可乐，味道超出预期，环境也舒服。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (127, 26, '嗦粉专业户', 4, '在饱了快餐点的饱了冰镇可乐，上菜快，服务态度好～', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (128, 26, '拿铁依赖症', 5, '在饱了快餐点的饱了冰镇可乐，朋友都说好吃，下次还来。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (129, 26, '草莓味的风', 5, '在饱了快餐点的饱了冰镇可乐，咸淡刚好，吃着没负担。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (130, 26, '老饕本饕', 4, '在饱了快餐点的饱了冰镇可乐，料给得慷慨，性价比高。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (131, 27, '鲜榨水果茶', 5, '在嗨吃快餐点的嗨吃安格斯牛肉堡，上菜快，服务态度好～', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (132, 27, '嘴硬心软哥', 4, '在嗨吃快餐点的嗨吃安格斯牛肉堡，朋友都说好吃，下次还来。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (133, 27, '下午茶预定', 5, '在嗨吃快餐点的嗨吃安格斯牛肉堡，咸淡刚好，吃着没负担。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (134, 27, '撸猫配炸鸡', 5, '在嗨吃快餐点的嗨吃安格斯牛肉堡，料给得慷慨，性价比高。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (135, 27, '干饭人小张', 4, '在嗨吃快餐点的嗨吃安格斯牛肉堡，一口下去满足感拉满。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (136, 28, '吃不胖的橘', 5, '在速达快餐点的速达鸡肉卷，朋友都说好吃，下次还来。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (137, 28, '夜宵护卫队', 4, '在速达快餐点的速达鸡肉卷，咸淡刚好，吃着没负担。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (138, 28, '柠檬不萌', 5, '在速达快餐点的速达鸡肉卷，料给得慷慨，性价比高。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (139, 28, '奶油脑袋', 5, '在速达快餐点的速达鸡肉卷，一口下去满足感拉满。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (140, 28, '麻辣不许', 4, '在速达快餐点的速达鸡肉卷，干净卫生，吃得放心。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (141, 29, '鲜味研究所', 5, '在汉堡侠快餐点的汉堡侠墨西哥塔可，咸淡刚好，吃着没负担。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (142, 29, '爱吃的小鹿', 4, '在汉堡侠快餐点的汉堡侠墨西哥塔可，料给得慷慨，性价比高。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (143, 29, '深夜食堂老板', 5, '在汉堡侠快餐点的汉堡侠墨西哥塔可，一口下去满足感拉满。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (144, 29, '减肥失败者阿强', 5, '在汉堡侠快餐点的汉堡侠墨西哥塔可，干净卫生，吃得放心。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (145, 29, '吃货老张', 4, '在汉堡侠快餐点的汉堡侠墨西哥塔可，排队也值得，名不虚传。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (146, 30, '干饭不积极', 5, '在甜心甜品点的甜心现烤舒芙蕾，料给得慷慨，性价比高。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (147, 30, '麻辣星人', 4, '在甜心甜品点的甜心现烤舒芙蕾，一口下去满足感拉满。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (148, 30, '元气满满酱', 5, '在甜心甜品点的甜心现烤舒芙蕾，干净卫生，吃得放心。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (149, 30, '一勺辣油', 5, '在甜心甜品点的甜心现烤舒芙蕾，排队也值得，名不虚传。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (150, 30, '佛系吃客', 4, '在甜心甜品点的甜心现烤舒芙蕾，颜值与味道都在线。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (151, 31, '露营美食家', 5, '在奶油甜品点的奶油香草纸杯蛋糕，一口下去满足感拉满。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (152, 31, '减脂期的小美', 4, '在奶油甜品点的奶油香草纸杯蛋糕，干净卫生，吃得放心。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (153, 31, '隔壁王叔叔', 5, '在奶油甜品点的奶油香草纸杯蛋糕，排队也值得，名不虚传。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (154, 31, '奶盖收集者', 5, '在奶油甜品点的奶油香草纸杯蛋糕，颜值与味道都在线。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (155, 31, '炸鸡品鉴师', 4, '在奶油甜品点的奶油香草纸杯蛋糕，吃完心情都变好了。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (156, 32, '甜品研究员', 5, '在莓好甜品点的莓好大福团子，干净卫生，吃得放心。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (157, 32, '早起一杯咖', 4, '在莓好甜品点的莓好大福团子，排队也值得，名不虚传。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (158, 32, '火锅涮一切', 5, '在莓好甜品点的莓好大福团子，颜值与味道都在线。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (159, 32, '水逆退散君', 5, '在莓好甜品点的莓好大福团子，吃完心情都变好了。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (160, 32, '光盘行动派', 4, '在莓好甜品点的莓好大福团子，真的绝了，会回购！', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (161, 33, '轻食猎人', 5, '在半糖甜品点的半糖芋泥啵啵杯，排队也值得，名不虚传。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (162, 33, '云吞星人', 4, '在半糖甜品点的半糖芋泥啵啵杯，颜值与味道都在线。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (163, 33, '布丁控本控', 5, '在半糖甜品点的半糖芋泥啵啵杯，吃完心情都变好了。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (164, 33, '嗦粉专业户', 5, '在半糖甜品点的半糖芋泥啵啵杯，真的绝了，会回购！', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (165, 33, '拿铁依赖症', 4, '在半糖甜品点的半糖芋泥啵啵杯，分量足又实惠，强烈推荐。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (166, 34, '一个人的火锅', 5, '在糯糯甜品点的糯糯苹果派，颜值与味道都在线。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (167, 34, '深夜emo食', 4, '在糯糯甜品点的糯糯苹果派，吃完心情都变好了。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (168, 34, '鲜榨水果茶', 5, '在糯糯甜品点的糯糯苹果派，真的绝了，会回购！', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (169, 34, '嘴硬心软哥', 5, '在糯糯甜品点的糯糯苹果派，分量足又实惠，强烈推荐。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (170, 34, '下午茶预定', 4, '在糯糯甜品点的糯糯苹果派，味道超出预期，环境也舒服。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (171, 35, '探店小王', 5, '在焙焙甜品点的焙焙焦糖布丁，吃完心情都变好了。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (172, 35, '美食博主莉', 4, '在焙焙甜品点的焙焙焦糖布丁，真的绝了，会回购！', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (173, 35, '吃不胖的橘', 5, '在焙焙甜品点的焙焙焦糖布丁，分量足又实惠，强烈推荐。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (174, 35, '夜宵护卫队', 5, '在焙焙甜品点的焙焙焦糖布丁，味道超出预期，环境也舒服。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (175, 35, '柠檬不萌', 4, '在焙焙甜品点的焙焙焦糖布丁，上菜快，服务态度好～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (176, 36, '清汤寡水的鱼', 5, '在小甜甜品点的小甜巧克力熔岩，真的绝了，会回购！', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (177, 36, '碳水快乐屋', 4, '在小甜甜品点的小甜巧克力熔岩，分量足又实惠，强烈推荐。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (178, 36, '鲜味研究所', 5, '在小甜甜品点的小甜巧克力熔岩，味道超出预期，环境也舒服。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (179, 36, '爱吃的小鹿', 5, '在小甜甜品点的小甜巧克力熔岩，上菜快，服务态度好～', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (180, 36, '深夜食堂老板', 4, '在小甜甜品点的小甜巧克力熔岩，朋友都说好吃，下次还来。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (181, 37, '甜筒少女', 5, '在糖罐甜品点的糖罐莓果千层，分量足又实惠，强烈推荐。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (182, 37, '随便点点', 4, '在糖罐甜品点的糖罐莓果千层，味道超出预期，环境也舒服。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (183, 37, '干饭不积极', 5, '在糖罐甜品点的糖罐莓果千层，上菜快，服务态度好～', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (184, 37, '麻辣星人', 5, '在糖罐甜品点的糖罐莓果千层，朋友都说好吃，下次还来。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (185, 37, '元气满满酱', 4, '在糖罐甜品点的糖罐莓果千层，咸淡刚好，吃着没负担。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (186, 38, '深夜放毒王', 5, '在芋见甜品点的芋见黄油曲奇，味道超出预期，环境也舒服。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (187, 38, '碳水教父', 4, '在芋见甜品点的芋见黄油曲奇，上菜快，服务态度好～', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (188, 38, '露营美食家', 5, '在芋见甜品点的芋见黄油曲奇，朋友都说好吃，下次还来。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (189, 38, '减脂期的小美', 5, '在芋见甜品点的芋见黄油曲奇，咸淡刚好，吃着没负担。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (190, 38, '隔壁王叔叔', 4, '在芋见甜品点的芋见黄油曲奇，料给得慷慨，性价比高。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (191, 39, '慢生活阿May', 5, '在暖糖甜品点的暖糖海盐提拉米苏，上菜快，服务态度好～', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (192, 39, '重口味小李', 4, '在暖糖甜品点的暖糖海盐提拉米苏，朋友都说好吃，下次还来。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (193, 39, '甜品研究员', 5, '在暖糖甜品点的暖糖海盐提拉米苏，咸淡刚好，吃着没负担。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (194, 39, '早起一杯咖', 5, '在暖糖甜品点的暖糖海盐提拉米苏，料给得慷慨，性价比高。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (195, 39, '火锅涮一切', 4, '在暖糖甜品点的暖糖海盐提拉米苏，一口下去满足感拉满。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (196, 40, '吃面不吐面', 5, '在半杯茶饮点的半杯珍珠奶茶，朋友都说好吃，下次还来。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (197, 40, '三杯不过岗', 4, '在半杯茶饮点的半杯珍珠奶茶，咸淡刚好，吃着没负担。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (198, 40, '轻食猎人', 5, '在半杯茶饮点的半杯珍珠奶茶，料给得慷慨，性价比高。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (199, 40, '云吞星人', 5, '在半杯茶饮点的半杯珍珠奶茶，一口下去满足感拉满。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (200, 40, '布丁控本控', 4, '在半杯茶饮点的半杯珍珠奶茶，干净卫生，吃得放心。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (201, 41, '草莓味的风', 5, '在柠夏茶饮点的柠夏多肉葡萄，咸淡刚好，吃着没负担。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (202, 41, '老饕本饕', 4, '在柠夏茶饮点的柠夏多肉葡萄，料给得慷慨，性价比高。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (203, 41, '一个人的火锅', 5, '在柠夏茶饮点的柠夏多肉葡萄，一口下去满足感拉满。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (204, 41, '深夜emo食', 5, '在柠夏茶饮点的柠夏多肉葡萄，干净卫生，吃得放心。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (205, 41, '鲜榨水果茶', 4, '在柠夏茶饮点的柠夏多肉葡萄，排队也值得，名不虚传。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (206, 42, '撸猫配炸鸡', 5, '在椰岛茶饮点的椰岛黑糖波波，料给得慷慨，性价比高。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (207, 42, '干饭人小张', 4, '在椰岛茶饮点的椰岛黑糖波波，一口下去满足感拉满。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (208, 42, '探店小王', 5, '在椰岛茶饮点的椰岛黑糖波波，干净卫生，吃得放心。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (209, 42, '美食博主莉', 5, '在椰岛茶饮点的椰岛黑糖波波，排队也值得，名不虚传。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (210, 42, '吃不胖的橘', 4, '在椰岛茶饮点的椰岛黑糖波波，颜值与味道都在线。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (211, 43, '奶油脑袋', 5, '在煮茶茶饮点的煮茶茉莉奶绿，一口下去满足感拉满。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (212, 43, '麻辣不许', 4, '在煮茶茶饮点的煮茶茉莉奶绿，干净卫生，吃得放心。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (213, 43, '清汤寡水的鱼', 5, '在煮茶茶饮点的煮茶茉莉奶绿，排队也值得，名不虚传。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (214, 43, '碳水快乐屋', 5, '在煮茶茶饮点的煮茶茉莉奶绿，颜值与味道都在线。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (215, 43, '鲜味研究所', 4, '在煮茶茶饮点的煮茶茉莉奶绿，吃完心情都变好了。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (216, 44, '减肥失败者阿强', 5, '在鲜果茶饮点的鲜果桂花乌龙，干净卫生，吃得放心。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (217, 44, '吃货老张', 4, '在鲜果茶饮点的鲜果桂花乌龙，排队也值得，名不虚传。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (218, 44, '甜筒少女', 5, '在鲜果茶饮点的鲜果桂花乌龙，颜值与味道都在线。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (219, 44, '随便点点', 5, '在鲜果茶饮点的鲜果桂花乌龙，吃完心情都变好了。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (220, 44, '干饭不积极', 4, '在鲜果茶饮点的鲜果桂花乌龙，真的绝了，会回购！', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (221, 45, '一勺辣油', 5, '在慢茶茶饮点的慢茶生椰拿铁，排队也值得，名不虚传。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (222, 45, '佛系吃客', 4, '在慢茶茶饮点的慢茶生椰拿铁，颜值与味道都在线。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (223, 45, '深夜放毒王', 5, '在慢茶茶饮点的慢茶生椰拿铁，吃完心情都变好了。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (224, 45, '碳水教父', 5, '在慢茶茶饮点的慢茶生椰拿铁，真的绝了，会回购！', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (225, 45, '露营美食家', 4, '在慢茶茶饮点的慢茶生椰拿铁，分量足又实惠，强烈推荐。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (226, 46, '奶盖收集者', 5, '在青柚茶饮点的青柚柠檬冷萃，颜值与味道都在线。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (227, 46, '炸鸡品鉴师', 4, '在青柚茶饮点的青柚柠檬冷萃，吃完心情都变好了。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (228, 46, '慢生活阿May', 5, '在青柚茶饮点的青柚柠檬冷萃，真的绝了，会回购！', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (229, 46, '重口味小李', 5, '在青柚茶饮点的青柚柠檬冷萃，分量足又实惠，强烈推荐。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (230, 46, '甜品研究员', 4, '在青柚茶饮点的青柚柠檬冷萃，味道超出预期，环境也舒服。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (231, 47, '水逆退散君', 5, '在茶叔茶饮点的茶叔白桃乌龙，吃完心情都变好了。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (232, 47, '光盘行动派', 4, '在茶叔茶饮点的茶叔白桃乌龙，真的绝了，会回购！', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (233, 47, '吃面不吐面', 5, '在茶叔茶饮点的茶叔白桃乌龙，分量足又实惠，强烈推荐。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (234, 47, '三杯不过岗', 5, '在茶叔茶饮点的茶叔白桃乌龙，味道超出预期，环境也舒服。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (235, 47, '轻食猎人', 4, '在茶叔茶饮点的茶叔白桃乌龙，上菜快，服务态度好～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (236, 48, '嗦粉专业户', 5, '在一杯茶饮点的一杯杨枝甘露，真的绝了，会回购！', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (237, 48, '拿铁依赖症', 4, '在一杯茶饮点的一杯杨枝甘露，分量足又实惠，强烈推荐。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (238, 48, '草莓味的风', 5, '在一杯茶饮点的一杯杨枝甘露，味道超出预期，环境也舒服。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (239, 48, '老饕本饕', 5, '在一杯茶饮点的一杯杨枝甘露，上菜快，服务态度好～', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (240, 48, '一个人的火锅', 4, '在一杯茶饮点的一杯杨枝甘露，朋友都说好吃，下次还来。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (241, 49, '嘴硬心软哥', 5, '在柚见茶饮点的柚见椰子水，分量足又实惠，强烈推荐。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (242, 49, '下午茶预定', 4, '在柚见茶饮点的柚见椰子水，味道超出预期，环境也舒服。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (243, 49, '撸猫配炸鸡', 5, '在柚见茶饮点的柚见椰子水，上菜快，服务态度好～', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (244, 49, '干饭人小张', 5, '在柚见茶饮点的柚见椰子水，朋友都说好吃，下次还来。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (245, 49, '探店小王', 4, '在柚见茶饮点的柚见椰子水，咸淡刚好，吃着没负担。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (246, 50, '夜宵护卫队', 5, '在甘露茶饮点的甘露气泡美式，味道超出预期，环境也舒服。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (247, 50, '柠檬不萌', 4, '在甘露茶饮点的甘露气泡美式，上菜快，服务态度好～', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (248, 50, '奶油脑袋', 5, '在甘露茶饮点的甘露气泡美式，朋友都说好吃，下次还来。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (249, 50, '麻辣不许', 5, '在甘露茶饮点的甘露气泡美式，咸淡刚好，吃着没负担。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (250, 50, '清汤寡水的鱼', 4, '在甘露茶饮点的甘露气泡美式，料给得慷慨，性价比高。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (251, 51, '爱吃的小鹿', 5, '在绿野轻食点的绿野鸡胸蔬菜沙拉，上菜快，服务态度好～', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (252, 51, '深夜食堂老板', 4, '在绿野轻食点的绿野鸡胸蔬菜沙拉，朋友都说好吃，下次还来。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (253, 51, '减肥失败者阿强', 5, '在绿野轻食点的绿野鸡胸蔬菜沙拉，咸淡刚好，吃着没负担。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (254, 51, '吃货老张', 5, '在绿野轻食点的绿野鸡胸蔬菜沙拉，料给得慷慨，性价比高。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (255, 51, '甜筒少女', 4, '在绿野轻食点的绿野鸡胸蔬菜沙拉，一口下去满足感拉满。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (256, 52, '麻辣星人', 5, '在轻氧轻食点的轻氧三文鱼牛油果沙拉，朋友都说好吃，下次还来。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (257, 52, '元气满满酱', 4, '在轻氧轻食点的轻氧三文鱼牛油果沙拉，咸淡刚好，吃着没负担。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (258, 52, '一勺辣油', 5, '在轻氧轻食点的轻氧三文鱼牛油果沙拉，料给得慷慨，性价比高。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (259, 52, '佛系吃客', 5, '在轻氧轻食点的轻氧三文鱼牛油果沙拉，一口下去满足感拉满。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (260, 52, '深夜放毒王', 4, '在轻氧轻食点的轻氧三文鱼牛油果沙拉，干净卫生，吃得放心。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (261, 53, '减脂期的小美', 5, '在纤纤轻食点的纤纤能量碗，咸淡刚好，吃着没负担。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (262, 53, '隔壁王叔叔', 4, '在纤纤轻食点的纤纤能量碗，料给得慷慨，性价比高。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (263, 53, '奶盖收集者', 5, '在纤纤轻食点的纤纤能量碗，一口下去满足感拉满。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (264, 53, '炸鸡品鉴师', 5, '在纤纤轻食点的纤纤能量碗，干净卫生，吃得放心。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (265, 53, '慢生活阿May', 4, '在纤纤轻食点的纤纤能量碗，排队也值得，名不虚传。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (266, 54, '早起一杯咖', 5, '在每日轻食点的每日鲜榨羽衣甘蓝汁，料给得慷慨，性价比高。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (267, 54, '火锅涮一切', 4, '在每日轻食点的每日鲜榨羽衣甘蓝汁，一口下去满足感拉满。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (268, 54, '水逆退散君', 5, '在每日轻食点的每日鲜榨羽衣甘蓝汁，干净卫生，吃得放心。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (269, 54, '光盘行动派', 5, '在每日轻食点的每日鲜榨羽衣甘蓝汁，排队也值得，名不虚传。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (270, 54, '吃面不吐面', 4, '在每日轻食点的每日鲜榨羽衣甘蓝汁，颜值与味道都在线。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (271, 55, '云吞星人', 5, '在鲜野轻食点的鲜野希腊酸奶杯，一口下去满足感拉满。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (272, 55, '布丁控本控', 4, '在鲜野轻食点的鲜野希腊酸奶杯，干净卫生，吃得放心。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (273, 55, '嗦粉专业户', 5, '在鲜野轻食点的鲜野希腊酸奶杯，排队也值得，名不虚传。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (274, 55, '拿铁依赖症', 5, '在鲜野轻食点的鲜野希腊酸奶杯，颜值与味道都在线。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (275, 55, '草莓味的风', 4, '在鲜野轻食点的鲜野希腊酸奶杯，吃完心情都变好了。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (276, 56, '深夜emo食', 5, '在素拾轻食点的素拾烤时蔬卷，干净卫生，吃得放心。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (277, 56, '鲜榨水果茶', 4, '在素拾轻食点的素拾烤时蔬卷，排队也值得，名不虚传。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (278, 56, '嘴硬心软哥', 5, '在素拾轻食点的素拾烤时蔬卷，颜值与味道都在线。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (279, 56, '下午茶预定', 5, '在素拾轻食点的素拾烤时蔬卷，吃完心情都变好了。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (280, 56, '撸猫配炸鸡', 4, '在素拾轻食点的素拾烤时蔬卷，真的绝了，会回购！', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (281, 57, '美食博主莉', 5, '在轻拌轻食点的轻拌鹰嘴豆沙拉，排队也值得，名不虚传。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (282, 57, '吃不胖的橘', 4, '在轻拌轻食点的轻拌鹰嘴豆沙拉，颜值与味道都在线。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (283, 57, '夜宵护卫队', 5, '在轻拌轻食点的轻拌鹰嘴豆沙拉，吃完心情都变好了。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (284, 57, '柠檬不萌', 5, '在轻拌轻食点的轻拌鹰嘴豆沙拉，真的绝了，会回购！', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (285, 57, '奶油脑袋', 4, '在轻拌轻食点的轻拌鹰嘴豆沙拉，分量足又实惠，强烈推荐。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (286, 58, '碳水快乐屋', 5, '在藜麦轻食点的藜麦藜麦时蔬碗，颜值与味道都在线。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (287, 58, '鲜味研究所', 4, '在藜麦轻食点的藜麦藜麦时蔬碗，吃完心情都变好了。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (288, 58, '爱吃的小鹿', 5, '在藜麦轻食点的藜麦藜麦时蔬碗，真的绝了，会回购！', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (289, 58, '深夜食堂老板', 5, '在藜麦轻食点的藜麦藜麦时蔬碗，分量足又实惠，强烈推荐。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (290, 58, '减肥失败者阿强', 4, '在藜麦轻食点的藜麦藜麦时蔬碗，味道超出预期，环境也舒服。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (291, 59, '随便点点', 5, '在元气轻食点的元气南瓜浓汤，吃完心情都变好了。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (292, 59, '干饭不积极', 4, '在元气轻食点的元气南瓜浓汤，真的绝了，会回购！', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (293, 59, '麻辣星人', 5, '在元气轻食点的元气南瓜浓汤，分量足又实惠，强烈推荐。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (294, 59, '元气满满酱', 5, '在元气轻食点的元气南瓜浓汤，味道超出预期，环境也舒服。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (295, 59, '一勺辣油', 4, '在元气轻食点的元气南瓜浓汤，上菜快，服务态度好～', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (296, 60, '碳水教父', 5, '在青蔬轻食点的青蔬牛油果鸡蛋三明治，真的绝了，会回购！', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (297, 60, '露营美食家', 4, '在青蔬轻食点的青蔬牛油果鸡蛋三明治，分量足又实惠，强烈推荐。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (298, 60, '减脂期的小美', 5, '在青蔬轻食点的青蔬牛油果鸡蛋三明治，味道超出预期，环境也舒服。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (299, 60, '隔壁王叔叔', 5, '在青蔬轻食点的青蔬牛油果鸡蛋三明治，上菜快，服务态度好～', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (300, 60, '奶盖收集者', 4, '在青蔬轻食点的青蔬牛油果鸡蛋三明治，朋友都说好吃，下次还来。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (301, 61, '重口味小李', 5, '在巴蜀火锅点的巴蜀麻辣牛油锅，分量足又实惠，强烈推荐。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (302, 61, '甜品研究员', 4, '在巴蜀火锅点的巴蜀麻辣牛油锅，味道超出预期，环境也舒服。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (303, 61, '早起一杯咖', 5, '在巴蜀火锅点的巴蜀麻辣牛油锅，上菜快，服务态度好～', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (304, 61, '火锅涮一切', 5, '在巴蜀火锅点的巴蜀麻辣牛油锅，朋友都说好吃，下次还来。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (305, 61, '水逆退散君', 4, '在巴蜀火锅点的巴蜀麻辣牛油锅，咸淡刚好，吃着没负担。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (306, 62, '三杯不过岗', 5, '在椒麻火锅点的椒麻鲜切牛肉，味道超出预期，环境也舒服。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (307, 62, '轻食猎人', 4, '在椒麻火锅点的椒麻鲜切牛肉，上菜快，服务态度好～', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (308, 62, '云吞星人', 5, '在椒麻火锅点的椒麻鲜切牛肉，朋友都说好吃，下次还来。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (309, 62, '布丁控本控', 5, '在椒麻火锅点的椒麻鲜切牛肉，咸淡刚好，吃着没负担。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (310, 62, '嗦粉专业户', 4, '在椒麻火锅点的椒麻鲜切牛肉，料给得慷慨，性价比高。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (311, 63, '老饕本饕', 5, '在渝味火锅点的渝味宽粉，上菜快，服务态度好～', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (312, 63, '一个人的火锅', 4, '在渝味火锅点的渝味宽粉，朋友都说好吃，下次还来。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (313, 63, '深夜emo食', 5, '在渝味火锅点的渝味宽粉，咸淡刚好，吃着没负担。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (314, 63, '鲜榨水果茶', 5, '在渝味火锅点的渝味宽粉，料给得慷慨，性价比高。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (315, 63, '嘴硬心软哥', 4, '在渝味火锅点的渝味宽粉，一口下去满足感拉满。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (316, 64, '干饭人小张', 5, '在锅气火锅点的锅气红糖糍粑，朋友都说好吃，下次还来。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (317, 64, '探店小王', 4, '在锅气火锅点的锅气红糖糍粑，咸淡刚好，吃着没负担。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (318, 64, '美食博主莉', 5, '在锅气火锅点的锅气红糖糍粑，料给得慷慨，性价比高。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (319, 64, '吃不胖的橘', 5, '在锅气火锅点的锅气红糖糍粑，一口下去满足感拉满。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (320, 64, '夜宵护卫队', 4, '在锅气火锅点的锅气红糖糍粑，干净卫生，吃得放心。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (321, 65, '麻辣不许', 5, '在辣府火锅点的辣府鱼丸拼盘，咸淡刚好，吃着没负担。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (322, 65, '清汤寡水的鱼', 4, '在辣府火锅点的辣府鱼丸拼盘，料给得慷慨，性价比高。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (323, 65, '碳水快乐屋', 5, '在辣府火锅点的辣府鱼丸拼盘，一口下去满足感拉满。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (324, 65, '鲜味研究所', 5, '在辣府火锅点的辣府鱼丸拼盘，干净卫生，吃得放心。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (325, 65, '爱吃的小鹿', 4, '在辣府火锅点的辣府鱼丸拼盘，排队也值得，名不虚传。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (326, 66, '吃货老张', 5, '在红汤火锅点的红汤现炸酥肉，料给得慷慨，性价比高。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (327, 66, '甜筒少女', 4, '在红汤火锅点的红汤现炸酥肉，一口下去满足感拉满。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (328, 66, '随便点点', 5, '在红汤火锅点的红汤现炸酥肉，干净卫生，吃得放心。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (329, 66, '干饭不积极', 5, '在红汤火锅点的红汤现炸酥肉，排队也值得，名不虚传。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (330, 66, '麻辣星人', 4, '在红汤火锅点的红汤现炸酥肉，颜值与味道都在线。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (331, 67, '佛系吃客', 5, '在沸腾火锅点的沸腾手工豆皮，一口下去满足感拉满。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (332, 67, '深夜放毒王', 4, '在沸腾火锅点的沸腾手工豆皮，干净卫生，吃得放心。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (333, 67, '碳水教父', 5, '在沸腾火锅点的沸腾手工豆皮，排队也值得，名不虚传。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (334, 67, '露营美食家', 5, '在沸腾火锅点的沸腾手工豆皮，颜值与味道都在线。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (335, 67, '减脂期的小美', 4, '在沸腾火锅点的沸腾手工豆皮，吃完心情都变好了。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (336, 68, '炸鸡品鉴师', 5, '在渝记火锅点的渝记手打虾滑，干净卫生，吃得放心。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (337, 68, '慢生活阿May', 4, '在渝记火锅点的渝记手打虾滑，排队也值得，名不虚传。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (338, 68, '重口味小李', 5, '在渝记火锅点的渝记手打虾滑，颜值与味道都在线。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (339, 68, '甜品研究员', 5, '在渝记火锅点的渝记手打虾滑，吃完心情都变好了。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (340, 68, '早起一杯咖', 4, '在渝记火锅点的渝记手打虾滑，真的绝了，会回购！', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (341, 69, '光盘行动派', 5, '在椒香火锅点的椒香蔬菜拼盘，排队也值得，名不虚传。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (342, 69, '吃面不吐面', 4, '在椒香火锅点的椒香蔬菜拼盘，颜值与味道都在线。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (343, 69, '三杯不过岗', 5, '在椒香火锅点的椒香蔬菜拼盘，吃完心情都变好了。', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (344, 69, '轻食猎人', 5, '在椒香火锅点的椒香蔬菜拼盘，真的绝了，会回购！', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (345, 69, '云吞星人', 4, '在椒香火锅点的椒香蔬菜拼盘，分量足又实惠，强烈推荐。', '昨天', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (346, 70, '拿铁依赖症', 5, '在蜀大火锅点的蜀大鲜切黄喉，颜值与味道都在线。', '刚刚', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (347, 70, '草莓味的风', 4, '在蜀大火锅点的蜀大鲜切黄喉，吃完心情都变好了。', '3天前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (348, 70, '老饕本饕', 5, '在蜀大火锅点的蜀大鲜切黄喉，真的绝了，会回购！', '1周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (349, 70, '一个人的火锅', 5, '在蜀大火锅点的蜀大鲜切黄喉，分量足又实惠，强烈推荐。', '2周前', '2026-10-23 16:31:59');
INSERT INTO `review` VALUES (350, 70, '深夜emo食', 4, '在蜀大火锅点的蜀大鲜切黄喉，味道超出预期，环境也舒服。', '昨天', '2026-10-23 16:31:59');

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录账号：用户名（3-20 位字母、数字或下划线）',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'BCrypt 加密后的密码',
  `nickname` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '美食家' COMMENT '昵称',
  `avatar` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '头像（emoji 或 data:image base64 图片；空串=用昵称首字作文字头像）',
  `gender` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '鎬у埆锛氱敺/濂?绌',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '鎵嬫満鍙',
  `bio` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '涓??绛惧悕',
  `account_type` tinyint NOT NULL DEFAULT 0 COMMENT '账号类型：0=用户名 1=手机 2=邮箱',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1=正常 0=禁用',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_account`(`account` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 19 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'demo', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '演示用户', '🐼', '女', '13800001234', '热爱生活，热爱美食 🍜', 0, 1, '2026-10-23 16:31:59', '2026-11-23 11:34:51');
INSERT INTO `user` VALUES (2, 'www', '$2a$10$iaomvtyTAIhWXZA6nSN7FO.vvbfM5uRG.8GOP15SBJ/J6lbJAPfB2', '美食家', 'data:image/jpeg;base64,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', '', '', '', 0, 1, '2026-10-26 11:42:42', '2026-12-11 16:21:28');
INSERT INTO `user` VALUES (5, 'user001', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '小美', '', '', '', '', 0, 1, '2026-10-23 17:04:24', '2026-10-23 17:04:24');
INSERT INTO `user` VALUES (6, 'user002', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '阿强', '', '', '', '', 0, 1, '2026-10-24 18:41:10', '2026-10-24 18:41:10');
INSERT INTO `user` VALUES (7, 'user003', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '食客王', '', '', '', '', 0, 1, '2026-10-25 09:26:02', '2026-10-25 09:26:02');
INSERT INTO `user` VALUES (8, 'user004', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '馋猫', '', '', '', '', 0, 1, '2026-10-26 20:53:41', '2026-10-26 20:53:41');
INSERT INTO `user` VALUES (9, 'user005', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '甜甜', '', '', '', '', 0, 1, '2026-10-27 11:49:59', '2026-10-27 11:49:59');
INSERT INTO `user` VALUES (10, 'user006', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '老饕', '', '', '', '', 0, 1, '2026-10-28 14:33:39', '2026-10-28 14:33:39');
INSERT INTO `user` VALUES (11, 'user007', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '小鹿', '', '', '', '', 0, 1, '2026-10-29 15:12:50', '2026-10-29 15:12:50');
INSERT INTO `user` VALUES (12, 'user008', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '大胃王', '', '', '', '', 0, 1, '2026-10-30 22:38:11', '2026-10-30 22:38:11');
INSERT INTO `user` VALUES (14, 'user010', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '丸子', '', '', '', '', 0, 1, '2026-10-31 17:51:28', '2026-10-31 17:51:28');
INSERT INTO `user` VALUES (15, 'user011', '$2a$10$z3AJZVEowSWv/f0EA5LSkOOe0JMvdjwJZgpO60ObfiAvvvbslm9ey', '果果', '', '', '', '', 0, 1, '2026-10-31 17:20:51', '2026-10-31 17:20:51');
INSERT INTO `user` VALUES (17, 'Z123', '$2a$10$oiH4qgqx1vv1LNc2OVUbqezzik6u8QEV3LjTjeVa/D4G8XsJzteRy', '嘤嘤嘤', '🥗', '', '111111122222222', '', 0, 1, '2026-11-11 09:34:40', '2026-12-14 11:52:24');
INSERT INTO `user` VALUES (18, 'Zxc', '$2a$10$QDzRZFvDf5aXeLoxMOfGvesw8oiOXblnFQG2We6jg8LRi/wFMj9ym', 'xx', 'data:image/jpeg;base64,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', '', '222222222', '', 0, 1, '2026-11-16 11:30:11', '2026-12-14 11:45:04');

-- ----------------------------
-- Table structure for user_address
-- ----------------------------
DROP TABLE IF EXISTS `user_address`;
CREATE TABLE `user_address`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '所属用户账号',
  `name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '联系人',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '联系电话',
  `tag` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '家' COMMENT '标签：家/公司/学校/其他',
  `province` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '省',
  `city` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '市',
  `detail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '详细地址',
  `is_default` tinyint NOT NULL DEFAULT 0 COMMENT '是否默认：1=是 0=否',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_account`(`account` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户收货地址' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_address
-- ----------------------------
INSERT INTO `user_address` VALUES (1, 'demo', '演示用户', '13800000000', '家', '广东省', '深圳市', '科技园南路 8 号 3 栋 501', 0, '2026-11-04 09:52:48', '2026-11-23 11:33:41');
INSERT INTO `user_address` VALUES (13, 'www', '....', '13888888888', '家', 'bzd', 'aaaa', 'bbbbb', 0, '2026-11-23 11:41:40', '2026-11-23 11:41:40');

SET FOREIGN_KEY_CHECKS = 1;
