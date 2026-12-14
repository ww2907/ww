# AI-CONTINUE.md — 机器接续卡

> 只给 AI 读：纯事实、命令、契约、约束，不含叙事。人看的版本见 `HANDOFF.md`，项目门面见 `README.md`。
> **全项目只保留这三份 md**（2026-11-16 已把原 `AI-启动必读.md`、`沙箱联调手册.md` 合并进本文件，
> 不要再新建平行文档，否则同一份命令会被抄成四份、然后各自过期）。
> 最近更新：2026-12-09（店铺图片按店名 70 家一一对应，从免费图库挑图，每店独立 slug；无贴切图时按名字生成覆盖同名文件）。

## 0. 开工前 3 步

1. 读本文件 → 2. `cd D:\workSpace\ww\java-main2` 并 `ls` 核实（项目挪过家、用户名变过，别信绝对路径）→ 3. 按第 3 节编译启动，失败先查第 7 节。

## 1. 定位

| 项 | 值 |
|---|---|
| 项目根 | `D:\workSpace\ww\java-main2`（git 仓库根在 `D:\workSpace\ww`） |
| 前端 | `shiguang-food-login`（Vue 3.4 + Vite 5.4 + vue-router 4，依赖仅 axios/vue/vue-router） |
| 图片资源 | `shiguang-food-login/public/images/*.webp`：免费图库美食照（Wikimedia Commons / Unsplash CC 授权，720×720，已提亮增艳，明亮外卖菜单风）。`src/utils/images.js` 两张精确表：`DISH_EXACT` 85 种基础菜（2026-12-07）、`SHOP_EXACT` 70 家店（2026-12-09）。店铺每家独立 `shop-<拼音>.webp`，**先在图库里挑最贴切的图复制成独立 slug**，图库没有贴切图时再按店名生成、直接覆盖同名 slug 即可（`make_shop_images.py` 的映射表是清单）。精确表优先于关键词规则 `SHOP_RULES`/`DISH_RULES`，最后哈希兜底；外链仍被白名单拒绝。不要改回 AI 生成的暗调写实照片——用户明确要明亮鲜艳的外卖菜单风 |
| 后端 | `springBootTest`（Spring Boot 3.4.5 + MyBatis-Plus 3.5.9 + MySQL 8，Java 17） |
| 后端包名 | `com.fenglin.springboottest`，启动类 `SpringBootTestApplication` |
| 数据库 | `shiguang_food` @ `127.0.0.1:3306`，root / 123456，profile=`dev`；20 张表（13 业务 + 7 `admin_*`，其中 7 张 admin_* 是 Navicat 可见快照表，见 §6 末；新增 `chat_conversation` / `chat_message` / `restaurant_min_order_log`） |
| 端口 | 后端 **8081**；前端 dev **5173**（`vite.config.js` 把 `/api` 代理到 8081） |
| **访问地址** | 默认绑 `127.0.0.1`（前端 5173 / 后端 8081）。需要局域网访问时用 `VITE_LAN_HOST` / `VITE_BACKEND_HOST` 与 `SERVER_ADDRESS=0.0.0.0` 注入，**源码与 .env 不再写死内网 IP** |
| 测试账号 | 用户 `demo` / `123456`；管理员 `admin` / `admin123`（bcrypt 哈希与 SQL 一致）；后台白名单账号 `www` |
| 一键脚本 | `start-all.bat`（起）/ `stop-all.bat`（停），**GBK + CRLF**，别重存成 UTF-8 |
| 健康检查 | `POST /api/auth/captcha` 空 body → `code:0` |
| 前端模式 | `.env` 必须 `VITE_USE_MOCK=false` + `VITE_ADMIN_USE_MOCK=false`，**缺 `.env` 自动退回 MOCK**（见 §7） |

## 2. 目录约定

```
frontend: src/api/{food,restaurant,order,chat,profile,admin,auth}.js # 契约层
          src/store/{cart,profile,admin}.js                          # reactive + localStorage
          src/components/{DishPopup,OrderDetailModal,AddressManageModal,LocationBar,ToastHost,...}.vue
          src/components/layout/{AppHeader,CartEntry,...}.vue
          src/views/*.vue   src/views/admin/*.vue                    # ChatView.vue / admin/ChatManageView.vue
          verify-cart-unified.mjs                                    # 下单链路无头浏览器验收（Mock 模式，26 项）
backend:  controller/{Auth,Restaurant,Order,Chat,UserProfile,Admin,AdminChat}Controller.java
          service/**ServiceImpl.java   entity/ mapper/ vo/ controller/dto/
          sql/          增量迁移（2026-11-04 / 11-06 / 11-11 分类 / 11-11 地址）
          scripts/      一次性数据迁移脚本（migrate_*.py、gen_incremental.py）——平时不用跑
          restart_backend.py / verify_features.py / verify_via_vite.py / test_auth_api.py
sql:      java-main2/shiguang_food.sql                               # 全量，含 DROP TABLE
          java-main2/shiguang_food.sql.bak_20261111_093451           # 唯一保留的历史备份
docs:     README.md（门面）/ HANDOFF.md（人读）/ AI-CONTINUE.md（AI 读）
```

## 3. 命令（本机已验证）

```bash
# 0) 一键启动（人用）：双击 java-main2/start-all.bat
#    清端口劫持变量 → 定位 JDK/npm/mysql → 建库(缺才建) → mvnw 编译起后端
#    → npm install(缺才装) → 起前端。停止用 stop-all.bat。

# 1) 后端编译（mvnw 的 bash 版在本机坏掉，必须用 classworlds 直接起 maven）
M="C:/Users/Administrator/.m2/wrapper/dists/apache-maven-3.9.16-bin/5grr65jo27hi51sujmtcldfovl/apache-maven-3.9.16"
cd "D:/workSpace/ww/java-main2/springBootTest"
java -classpath "$M/boot/plexus-classworlds-2.11.0.jar" -Dclassworlds.conf="$M/bin/m2.conf" \
  -Dmaven.home="$M" -Dmaven.multiModuleProjectDirectory="$PWD" \
  org.codehaus.plexus.classworlds.launcher.Launcher -o -DskipTests compile
#    报「缺 mybatis-plus / mysql-connector」说明 ~/.m2 被重置，去掉 -o 走镜像自动补

# 2) 后端启动（PowerShell 用 mvn.cmd；Git Bash 把上一条的 compile 换成 spring-boot:run）
#    Remove-Item Env:SERVER__PORT, Env:SERVER__ADDRESS -ErrorAction SilentlyContinue   # 关键，见 §7
$mvn = (Get-ChildItem "$env:USERPROFILE\.m2\wrapper\dists\apache-maven-*\*\bin\mvn.cmd" | Select-Object -First 1).FullName
& $mvn spring-boot:run "-Dspring-boot.run.profiles=dev" "-Dspring-boot.run.arguments=--server.port=8081"

# 3) 前端（PowerShell 禁止 npm.ps1，要写 npm.cmd；cmd/bat 不受影响）
cd "D:/workSpace/ww/java-main2/shiguang-food-login" && npm install && npm run dev   # 构建用 npm run build

# 4) 数据库（全量导入会清数据：20 张表都带 DROP TABLE，先问用户）
#    shiguang_food.sql **不含 CREATE DATABASE / USE**，必须先建库并在命令行指定库名，
#    否则 mysql 直接报 "No database selected"
mysql -uroot -p123456 -e "CREATE DATABASE IF NOT EXISTS shiguang_food DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
mysql -uroot -p123456 --default-character-set=utf8mb4 shiguang_food < java-main2/shiguang_food.sql
```

## 4. 接口契约（前端调用 → 后端实现，均已实测）

| 前端 | 方法 + 路径 | 后端 |
|---|---|---|
| `food.js` | GET `/api/restaurants/search` `/recommended` `/food` `/categories` `/category-tree` | RestaurantController |
| `food.js` | 上述 search/food 支持 `sort=default\|price\|distance` + `order=asc\|desc` + `categoryId` | 同文件 |
| `food.js` | search/food 的 `keyword` **同时匹配店名/简介/标签 + 菜品名**（命中在售菜 `dish.name` 即反查其店铺返回，2026-11-18 加） | RestaurantServiceImpl `restaurantIdsByDishName` |
| `restaurant.js` | GET `/api/restaurants/search/suggest?keyword=&limit=8` | 同文件，**声明在 `/{id}` 之前** |
| `restaurant.js` | GET `/api/restaurants/{id}` → `{menu,reviews,avgRating,reviewCount}` | 同文件 |
| `order.js` | POST `/api/orders` `{restaurantId,restaurantName,account,addressId,items:[{dishId,name,price,qty}]}` → **提交即支付，返回 status=1** | OrderController |
| `order.js` | POST `/api/orders/direct` → 后端仍开放（服务端按 dish 核价），**前端已不再调用**（2026-11-23 统一下单口径）；`api/order.js` 的 `createDirectOrder` 仅留作兼容 | 同文件（2026-11-16 新增） |
| `order.js` | GET `/api/orders?account=&status=`、GET `/api/orders/{id}`、GET `/api/orders/stats?account=`、POST `/api/orders/{id}/status?status=` | 同文件 |
| `chat.js` | POST `/api/chat/conversations` `{orderId,account}` → 打开/创建订单会话（首条为商家欢迎语） | ChatController（2026-11-20 新增） |
| `chat.js` | GET `/api/chat/conversations?account=`、GET `/api/chat/conversations/{id}/messages?account=`、POST `/api/chat/conversations/{id}/messages` `{account,content}` | 同文件 |
| `profile.js` | GET/PUT `/api/users/profile`、CRUD `/api/users/addresses`、POST `/api/users/addresses/{id}/default` | UserProfileController |
| `admin.js` | `/api/admin/{login,nav,search,recommend,category,dish,stats,user,order}` + `/api/admin/dish/{id}/price`、`/api/admin/dish/price/batch`、`/api/admin/order/{id}/status` | AdminController |
| `admin.js` | GET `/api/admin/restaurant`、PUT `/api/admin/restaurant/{id}/delivery` `{minOrder,deliveryFee,eta?,openStatus?,operator?}`、GET `/api/admin/restaurant/min-order-logs?limit=20` | 同文件（2026-11-23 新增，起送价管理） |
| `admin.js` | **2026-12-14 新增**：POST `/api/admin/restaurant`、PUT `/api/admin/restaurant`（店铺新增/编辑：name 必填，image/desc/cat/rating/minOrder/openStatus 等缺省保持原值）、DELETE `/api/admin/restaurant/{id}`（**连带删除店内菜品**） | AdminController → `AdminService.saveRestaurant / removeRestaurant` |
| `admin.js` | **2026-12-14 新增**：POST `/api/admin/upload`（multipart `file` + `kind=dish\|shop`）→ `{url:"/api/uploads/xxx.webp"}`；图片静态访问 GET `/api/uploads/**`（**AuthInterceptor 单独放行 GET**，因为 `<img>` 带不上令牌） | AdminUploadController + WebConfig `addResourceHandlers` |
| `admin.js` | GET `/api/admin/user/{id}/address`、DELETE `/api/admin/user/{id}/address/{addressId}` | 同文件 |
| `admin.js` | GET `/api/admin/chat/conversations`、GET/POST `/api/admin/chat/conversations/{id}/messages` | AdminChatController（客服消息） |
| `auth.js` | POST `/api/auth/logout`（Bearer token，服务端令牌立即失效）、GET `/api/auth/config`（后台登录是否需要验证码） | AuthController（2026-12-04 新增） |
| `admin.js` | POST `/api/admin/login` 在**生产 profile** 需带 `captchaId + captchaCode`（dev 免验证码，供自动化脚本使用） | AdminService / AdminController |

返回统一 `{code,message,data}`，`code===0` 成功。异常走 `BusinessException` + `GlobalExceptionHandler`。

## 5. 不变量（改了会连锁炸）

1. `Result<T>` 结构不能变；前端所有 `http*` 都判 `res.data.code !== 0` 抛错。
2. `/search/suggest` 必须排在 `/{id}` 之前，否则 Spring 把 `suggest` 当 id 解析。
3. `OrderVO` 必须带 `restaurantId`、`OrderItemVO` 必须带 `dishId`（**列表和详情两条路径都要设**，曾漏过列表）→ 「再来一单」按这两字段还原。
4. 下单时显式 `order.setCreatedAt(LocalDateTime.now())`，MySQL 默认值不会回填实体。
5. `user_address` 的默认地址唯一：写 `is_default=1` 前先 `clearDefault(account)`。
6. 购物车按 `restaurantId` 分组，下单后只清该店铺；**下单入口只有一个**（2026-11-23）：任何「下单 / 加入购物车 / 立即结算」
   都写 `store/cart.js` 这一份车，未点「提交并支付」就一直留车里；`store/buyNow.js` 与 `/buy/:id` 已删除
   （老链接 `redirect` 到 `/order/:id`），**不要再引入第二份草稿/第二种结算口径**。
7. UI 数据源是 `store/*.js` 的 reactive 对象；写操作"先改本地再提交后端"，不能改成"等后端返回再渲染"（会破坏离线演示）。
8. 排序口径三处必须一致：后端 `RestaurantServiceImpl.applySort`、前端 `food.js` 的 `sortRestaurants`、`FoodView` 的 `sorted`。
   `default` = 评分降序 → 距离升序 → id；`price`/`distance` = 该字段升序 → 评分降序 → id。改一处必须同步另两处。
9. `suggest` 的店铺占位上限 = `ceil(limit*0.6)`：店铺不限流会把菜品全部挤掉（搜「面」只看得到面馆）。
10. 经营字段派生口径（2026-11-06）三处一致：SQL 种子、后端 `RestaurantServiceImpl` 读库、前端 `food.js` 的
    `withSortFields` 兜底。规则：起送价=分类基准(面20/快餐20/甜点25/饮品15/轻食30/火锅50)+`(id%2)*5`；
    配送费/送达时间按距离分档；打烊=`id%7==0`。真实模式以后端库为准，mock 才用兜底。
11. 菜品规格 `dish.specs` 是 JSON 文本 `[{name,type,options:[{label,price}]}]`，`type` 为 `single`(单选)/`multi`(多选)。
    后端 `RestaurantServiceImpl.parseSpecs` 解析成 `List<DishSpecVO>`；前端购物车按 `id#specText` 区分不同规格条目。
12. 前端宽壳页面清单在 `App.vue` 的 `WIDE_SHELL_PAGES`：自带 `AppHeader` 的页面**必须**登记进去，
    否则会被当窄壳（460px）渲染、并叠一层品牌头。当前含 `home/food/orders/profile/restaurant/order/checkout-all/chat`。
13. **提交订单即支付（2026-11-20）**：`saveOrder` 落库固定 `status=1 / 已支付`，购物车结算、
    再来一单、多店合并结算全部走这一入口；结算按钮显示「提交并支付」，新订单详情时间线从「已支付」起。
    `status=0` 只保留给库里的历史订单，`/status` 接口仍允许 0→1 / 0→3 收尾，前端「待支付」筛选和
    「去支付」按钮也只为兼容老单而保留——**不要再把新单写成 0，也不要删掉老单的收尾路径**。
14. **订单聊天（2026-11-20）**：`chat_conversation.order_id` 唯一，一单一会话；`chat_message.sender_type`
    只有 `user` / `merchant` 两种。用户只能开/读自己账号（`order.account`）的会话；后台接口不校验账号，
    入口由后台登录态控制。未读数用 `user_unread` / `merchant_unread` 两个计数器，**拉消息时清零**：
    用户 GET 清 user_unread，后台 GET 清 merchant_unread；发消息给对方 +1。前端 3~4 秒轮询，不用 WebSocket。
15. **鉴权（2026-12-04）**：公开路径只有 `auth/{captcha,login,register,forgot,config}`、`admin/login` 与 GET `/api/restaurants*`；
    其余接口必须带 `Authorization: Bearer <token>`，`/api/admin/**` 还需 ADMIN 角色。限流/登录 key 取 `getRemoteAddr()`，
    **禁止读取 X-Forwarded-For**（可伪造绕过）。`POST /api/auth/logout` 使服务端 token 失效；
    登录响应回传 `expiresIn`，前端本地 TTL 不得超过它。写接口（下单/资料/地址/后台）失败必须抛出，
    **不允许 mock 回退成假成功**；读接口的 fallback 只在显式 mock/开发环境保留。
    生产 profile `prob` 要求 `DB_URL/DB_USERNAME/DB_PASSWORD/CORS_ALLOWED_ORIGINS` 环境变量，后台登录验证码强制开启。
16. **起送价（2026-11-23）**：唯一数据源是 `restaurant.min_order`，后台「起送价管理」直接写这一列
    （`delivery_fee` / `eta` / `open_status` 同表同页可改），**不要另建起送价配置表/JSON**。
    拦截三处：`RestaurantView`（店铺页底部栏「还差 ¥x 起送」）、`OrderView`（结算页再拦一次，因为可能回结算页减菜）、
    `CheckoutAllView`（多店提交前逐店预检，避免半成功）。后端 `saveOrder` 也校验（等于起送价放行，`min_order` 为空或 0 不设门槛）。
    `restaurant_min_order_log` 只记流水、不参与判断。改后端校验口径时记得同步 `verify_features.py` 的下单金额。

## 5.1 验收与自测

```bash
cd springBootTest
python restart_backend.py 8081     # 分离进程启后端 + 轮询到就绪（解决"命令结束进程就被杀"）
python verify_features.py          # 五块功能 + 经营字段/规格 接口验收，脚本末尾给汇总，全 PASS 才算完
python verify_via_vite.py          # 经 Vite 代理(5173/5174→8081) 验证前端实际请求链路
# 鉴权上线后，上述两个脚本的受保护接口需要 token：先手动登录拿到 token，再
# AUTH_TOKEN=<token> python verify_features.py
# 不传 token 时公开店铺接口仍可跑，订单/资料/后台相关用例会返回 401。
```

前端（下单链路，Mock 模式即可，不碰库）：

```bash
cd shiguang-food-login
VITE_USE_MOCK=true VITE_ADMIN_USE_MOCK=true node_modules/.bin/vite --host 127.0.0.1 --port 5199 &
node verify-cart-unified.mjs       # 26 项：弹窗双按钮 / 立即结算入车 / 同店多菜一次结算 / 首页下单分支
```

后台起送价管理（A 段要真后端，B 段 Mock；两段都写在脚本里）：

```bash
# .env 已是 VITE_USE_MOCK=false，所以 5199 走真后端、5198 用 env 覆盖成 Mock
VITE_USE_MOCK=false VITE_ADMIN_USE_MOCK=false node_modules/.bin/vite --host 127.0.0.1 --port 5199 &
VITE_USE_MOCK=true  VITE_ADMIN_USE_MOCK=true  node_modules/.bin/vite --host 127.0.0.1 --port 5198 &
node verify-min-order.mjs          # 26 项：后台改起送价真落库 + 流水 + 结算页拦单 + 多店预检（A 段需真后端）
```
脚本会把「巷子口牛肉面」改成 33.5/2 再改回 25/0，但**流水会留两条**，需要干净就跑完删掉
`restaurant_min_order_log` 里 operator='www' 的那几行。

**沙箱三条硬约束（不遵守必失败）**

1. 每条 bash 命令结束时它拉起的子进程会被回收 → **启动后端与跑测试必须写进同一条命令**。
2. 系统挂了 SSL 代理 → Python 请求 127.0.0.1 返回 502，必须 `urllib.request.build_opener(ProxyHandler({}))`；
   Git Bash 的 curl 报 `os error 11001`，要加 `--noproxy '*'`。
3. `schtasks.exe` 在黑名单，别想着用计划任务托管进程。

**数据卫生（验收脚本会写库，跑完必须清）**

```sql
-- 1) 先查出验收订单 id（不要按 created_at 一刀切，会删掉用户当天真实订单）
SELECT DISTINCT order_id FROM order_item
WHERE dish_name LIKE '%自测%' OR dish_name LIKE '%代理链路%';

-- 2) 把上面查到的 id 填进 IN (...)：
--    聊天先删消息再删会话（后台删订单不级联删会话）
DELETE FROM chat_message WHERE conversation_id IN
  (SELECT id FROM chat_conversation WHERE order_id IN (/* 验收订单 id */));
DELETE FROM chat_conversation WHERE order_id IN (/* 验收订单 id */);
DELETE FROM order_item WHERE order_id IN (/* 验收订单 id */);
DELETE FROM orders WHERE id IN (/* 验收订单 id */);

DELETE FROM user_address WHERE name LIKE '接口自测%';
```

- 按 `created_at >= 今天` 删会**连带删掉用户当天真实下的单**，必须先 `SELECT` 再按 id 精确删。
- 测头像修改会把 `demo` 的 avatar 改成 🐼，**记得改回 🦊**；地址 CRUD 会把默认地址顶掉，
  跑完用 `POST /api/users/addresses/{id}/default?account=demo` 把 `demo` 的 id=1 恢复成默认。
- 聊天验收会建会话，**也要按上面的 order_id 清掉**，否则后台客服列表会留测试会话。

**真实浏览器验证（2026-11-16 已跑通，本机有 Chrome）**

```bash
CH="/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
"$CH" --headless=new --no-sandbox --disable-gpu --no-proxy-server \
      --virtual-time-budget=6000 --window-size=1280,1900 \
      --user-data-dir="C:\\Users\\Administrator\\AppData\\Local\\Temp\\ab_prof" \
      --screenshot="C:\\Users\\Administrator\\AppData\\Local\\Temp\\page.png" \
      "http://127.0.0.1:5173/#/order/1"
```

- **必须加 `--no-sandbox`**（不加会静默挂起）+ **`--no-proxy-server`**（否则走代理打不开局域网地址）。
- `--screenshot` 与 `--dump-dom` **不要在同一次调用里混用**，会挂住。
- 登录态存在 localStorage，无头验证前先写入 `session`（临时种子页），之后用同一个 `--user-data-dir` 打开目标页。

## 6. 数据库变更（已应用到本地库）

```sql
-- 2026-12-14 后台店铺/菜品支持图片（可空新增列，历史数据为空时前端仍按名字自动配图）
-- 迁移脚本：springBootTest/sql/2026-12-14_add_image_and_restaurant_crud.sql
ALTER TABLE `dish`       ADD `image` varchar(255) DEFAULT '' COMMENT '菜品图片地址（同源）' AFTER `emoji`;
ALTER TABLE `restaurant` ADD `image` varchar(255) DEFAULT '' COMMENT '店铺门头图地址（同源）' AFTER `emoji`;

ALTER TABLE `user` ADD `avatar` varchar(16) DEFAULT '' AFTER `nickname`,
                   ADD `gender` varchar(8)  DEFAULT '' AFTER `avatar`,
                   ADD `phone`  varchar(20) DEFAULT '' AFTER `gender`,
                   ADD `bio`    varchar(128) DEFAULT '' AFTER `phone`;
CREATE TABLE `user_address`(id, account, name, phone, tag, province, city, detail,
                            is_default tinyint, created_at, updated_at, KEY idx_account(account));

-- 2026-11-06 经营字段 + 菜品规格（已写入 shiguang_food.sql 主文件，并生成增量迁移）
ALTER TABLE `restaurant`
  ADD `min_order` decimal(8,2) NULL DEFAULT 20.00 COMMENT '起送价' AFTER `updated_at`,
  ADD `delivery_fee` decimal(8,2) NULL DEFAULT 0.00 COMMENT '配送费' AFTER `min_order`,
  ADD `eta` varchar(16) NULL DEFAULT '' COMMENT '预估送达时间' AFTER `delivery_fee`,
  ADD `open_status` tinyint NULL DEFAULT 1 COMMENT '营业状态：1=营业中 0=已打烊' AFTER `eta`;
ALTER TABLE `dish` ADD `specs` text NULL COMMENT '规格 JSON' AFTER `sort`;
-- 增量迁移文件：springBootTest/sql/2026-11-06_business_fields.sql（含 70 店 + 350 菜 UPDATE）
```
`admin_user` 表已于 2026-11-16 删除（后台用户管理一直读 `user` 表；`AdminUser` 类保留，它是 VO 不是实体）。

```sql
-- 2026-11-23 后台起送价管理：起送价本身就在 restaurant.min_order（2026-11-06 已有，无需再加列），
-- 这里只补一张调整流水表；已写入 shiguang_food.sql 的 CREATE TABLE 段。
CREATE TABLE `restaurant_min_order_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `restaurant_id` bigint NOT NULL,
  `restaurant_name` varchar(64) DEFAULT '',
  `old_min_order` decimal(8,2) DEFAULT NULL,
  `new_min_order` decimal(8,2) DEFAULT NULL,
  `old_delivery_fee` decimal(8,2) DEFAULT NULL,
  `new_delivery_fee` decimal(8,2) DEFAULT NULL,
  `operator` varchar(64) DEFAULT '',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_log_restaurant` (`restaurant_id`),
  KEY `idx_log_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='店铺起送价/配送费调整记录';
```

> `shiguang_food.sql` 是全量文件（含 DROP TABLE），经营字段/规格已写入其 CREATE TABLE 与 INSERT。
> 生成脚本：`springBootTest/scripts/migrate_specs.py`（改写全量 SQL）、`scripts/gen_incremental.py`（生成增量 SQL）。

### 2026-11-11 分级分类搜索（三级分类 + 物化路径）

数据库从「平铺 7 个分类」改成 category 三级树：1 美食 → 6 个业态（面食/快餐/甜点/饮品/轻食/火锅）→
18 个品类（汤面/拌面/馄饨抄手/…/火锅小食）。**restaurant 挂二级业态，dish 挂三级品类**。

```sql
-- 结构变更（线上库已应用，全量脚本也已同步）
category  : +level +path +code +icon +enabled；唯一键 uk_cat_name → uk_cat_parent_name(parent_id,name)
            +idx_parent +idx_path +idx_level
dish      : +category_id（三级品类）+idx_dish_category；350 条全部已归类
admin_category : +level +path +icon，25 条与前台同口径
admin_dish : category_id 由二级业态细化为三级品类
restaurant : +idx_rest_category（category_id 列 2026-11-06 已有）
```

- 增量迁移：`sql/2026-11-11_category_hierarchy_v2.sql`（幂等）
- **全量脚本改造**：`scripts/migrate_category_v3_dump.py`（读线上 `dish.category_id` 回写 350 条 INSERT，幂等；
  只改 `shiguang_food.sql`，线上库不用重跑）
- 接口：`GET /api/restaurants/category-tree` → 三级树，`restaurantCount/dishCount` 是**含子孙汇总**
- 搜索：`/search` 与 `/food` 支持 `categoryId`（**优先于旧的 `category` 名称**），
  实现是 `path LIKE '/1/2/%'` 取子树 → `restaurant.category_id IN 子树 OR EXISTS(dish.category_id IN 子树)`
- 口径：`level=2` 命中该业态下所有品类；`level=3` 精确到品类；店铺计数 = 直接挂该业态的店 ∪ 卖该品类菜的店
- 前端：`FoodView.vue` 用 `/category-tree` 渲染「二级业态 tab + 三级品类 chip」，筛选传 `categoryId`；
  `api/food.js` 有 `getCategoryTree()`，`getFoodList/getRestaurants` 带 `categoryId`（mock 用 `catNameById` 反查）。
  深链 `/food?categoryId=8` 可直达「汤面」，窄屏（≤560px）业态 tab 自动换行
- 校验基线：分类 25 条（1/6/18 层）、350 菜 0 空分类、70 店 0 空分类；
  重新导入后 category/dish/restaurant/admin_category/admin_dish 五表 CHECKSUM 与线上库一致

### 2026-11-11 下单收货地址（没地址不允许下单）

```sql
-- 迁移：sql/2026-11-11_order_address.sql（幂等，线上已执行）
orders : +receiver_name varchar(20)  NOT NULL DEFAULT ''   -- 收货人（快照）
         +receiver_phone varchar(20) NOT NULL DEFAULT ''   -- 电话（快照）
         +address varchar(255)       NOT NULL DEFAULT ''   -- 地址全文（快照）
```

- **为什么是快照不是外键**：用户事后改/删地址，历史订单的配送信息不该跟着变。
  `address` 由 `province + city + detail` 拼成一行，空段自动跳过。
- **解析顺序**（`OrderServiceImpl.resolveAddress`）：`req.addressId` → 该账号 `is_default=1`
  → 该账号最早一条；都没有 → `BusinessException("请先填写收货地址，再提交订单")`。
  显式传了 `addressId` 还会校验 `user_address.account` 等于下单账号（防越权）。
- **前端**：`OrderView.vue` 顶部地址卡（切换/新增，复用 `AddressManageModal`），无地址时提交按钮 `disabled`；
  `api/order.js` 的 `createOrder` 多一个 `addressId`，且**地址类错误（message 含"地址"）不走 mock 回退**。
- **全量脚本**：`scripts/migrate_order_address_dump.py`（建表 + 28 条 INSERT 补 3 个值，幂等）。
- 验证：无地址账号 `www` → `code=1 请先填写收货地址，再提交订单`；不存在/别人的 `addressId` → 拒绝。
- **后台联动**：`GET /api/admin/order` 读真实 `orders`，返回 `id/orderNo/account/restaurant/items/amount/
  status(中文)/statusCode/receiverName/receiverPhone/address/createdAt`；`PUT /admin/order/{id}/status`
  收中文文案并映射成 0-3 写回；订单管理表格有「收货信息」列，支持关键字搜索 + 状态胶囊 + 前端分页（每页 10 条）。

### 2026-11-16 立即下单（点「下单」直接进下单页，不经过购物车）

> **2026-11-23 已被推翻：前端不再有「立即下单 / 直购草稿」，下单统一走购物车，见下一节。**
> 本节只作历史记录：`BuyNowView.vue`、`store/buyNow.js`、路由 `buy` 均已删除；后端 `/api/orders/direct` 保留未动。

原状：首页卡片「下单」跳到 `/order/:id`，而该页就是「购物车 · 结算」——空车时只显示「购物车还是空的」。

- **新页面** `/#/buy/:id`（`BuyNowView.vue`，路由名 `buy`，已加入 `PROTECTED` 与 `WIDE_SHELL_PAGES`）：
  一页内完成「选该店菜品 + 收货地址 + 提交订单」，底部固定栏显示合计与起送差额。
- **直购草稿独立于购物车**：`store/buyNow.js`（localStorage 键 `shiguang_buy_now`，按店铺隔离），
  提交成功只清该店铺草稿；从首页/美食页点「下单」会先 `clearDraft(id)`，保证每次都是新的一单。
- **入口**：首页推荐卡片「下单」、美食页卡片「下单」→ `/buy/:id`；店铺页菜品弹窗新增「立即下单」
  （`DishPopup` 的 `showBuyNow` + `buy` 事件），弹窗另有 `mode="direct"`，在直购页里加的是「本单」而非购物车。
- **后端 `POST /api/orders/direct`**（`DirectOrderRequest` / `DirectOrderItemDTO`）：明细只收
  `dishId + qty + specText`，**不信任前端金额**——单价 = `dish.price` + 规格加价（按 label 命中累加），
  并校验菜品存在且 `dish.restaurant_id == restaurantId`；打烊店铺拒绝。写库抽成 `saveOrder(...)`，两种下单共用。
- 验证：传「招牌牛肉面 大份/微辣」→ `totalAmount=33.00`（28+5+0）；错店菜品/不存在菜品/空明细/无地址
  各返回对应中文提示；无头 Chrome 走通「首页下单 → 选规格 → 提交 → 落库 32.00」及购物车回归链路。

### 2026-11-23 取消「立即下单」，下单统一到购物车（用户明确要求）

原状：同一件事有两套口径 —— 购物车（`store/cart.js` + `/order/:id`）和直购（`store/buyNow.js` + `/buy/:id`），
首页/美食页卡片「下单」和菜品弹窗「立即下单」走后者，选中的菜不进购物车。

现在的规则（一句话）：**下单只有一个入口——所有菜先进购物车；只有点了「提交并支付」才算结算，没点就一直留在车里。**

- 删：`views/BuyNowView.vue`、`store/buyNow.js`、路由 `buy`（`PROTECTED`、`WIDE_SHELL_PAGES` 里的 `buy` 同步去掉）。
  老链接 `/#/buy/:id` 由 `router` 的 `redirect` 转到 `/#/order/:id`，不会 404。
- `DishPopup`：只剩「加入购物车」+（可选）「立即结算」。后者**也是先 `cart.addItem`**，再 `emit('buy')` 让父级跳
  `/order/:id`；组件不再有 `mode="direct"` / `showAddToCart` / `cart-added` 事件，`inBag` 只读购物车。
- `RestaurantView.onDishBuy`：不再自己往草稿里塞菜（弹窗已入车），只负责 `router.push('/order/:id')`。
- `HomeView` / `FoodView` 的卡片「下单」：该店购物车里有菜 → 直接进 `/order/:id` 结算；没菜 → 进 `/restaurant/:id` 挑菜。
  不再 `clearDraft`（那会把用户没结算的菜清掉，正是这次要修掉的坑）。
- `OrderView`：`已选美食` 标题旁加「＋ 加点菜」（回店铺页继续往同一份车加），仍是唯一结算页；
  多店仍走 `/checkout-all`（同一份购物车的批量提交，不是第二套结算口径）。
- 后端与 `api/order.js`：`POST /api/orders/direct`、`createDirectOrder` 原地保留（脚本/联调还在用），
  前端零调用，注释已标「历史接口，不要再接」。
- **同店多菜一次结算**（用户补充要求）：一家店可以连续加多道菜（不同规格算独立行），底部购物车栏实时汇总，
  点一次「提交并支付」只生成 **1 张订单**、带全部明细、金额等于结算页合计，提交后只清该店的车。
- 验收：`shiguang-food-login/verify-cart-unified.mjs`（无头 Chrome + CDP，Mock 模式不碰数据库），26 项全 PASS：
  弹窗双按钮 / 立即结算落购物车 / 无 buyNow 草稿 / 结算页标题与「＋ 加点菜」/ 无地址置灰 /
  首页两条分支 / 3 行 4 份一次结算 ¥105 / 只生成 1 张 3 明细订单 / 提交后清车 / 控制台无报错。
  跑法：`VITE_USE_MOCK=true npx vite --host 127.0.0.1 --port 5199 &` 后 `node verify-cart-unified.mjs`
  （**服务与脚本要写进同一条命令**，否则进程被沙箱回收）。`vite build` 也通过；`grep -rn "buyNow" src` 应为空。

### 2026-11-23 后台店铺起送价管理（新增 `restaurant_min_order_log`）

需求：后台要能改店铺起送价，并把数据库结构写进 `shiguang_food.sql`。

- **起送价字段本来就有**：`restaurant.min_order`（2026-11-06 与 delivery_fee/eta/open_status 一起加的），
  70 家店都有值，全量 SQL 里也带着。所以这次**没有加列**，只把后台接上这个字段。
- 新增表 `restaurant_min_order_log`（流水，只记金额变动；`operator` 存后台账号），已 CREATE 到本地库并写进全量 SQL。
- 后端（`AdminService` / `AdminController`）：
  - `GET /api/admin/restaurant` → 70 家店 `{id,name,emoji,cat,minOrder,deliveryFee,eta,openStatus}`
  - `PUT /api/admin/restaurant/{id}/delivery` → 校验 0≤起送≤999、0≤配送≤99（两位小数），
    只传 `minOrder` 也能用；金额真的变了才写一条流水；`@Transactional`
  - `GET /api/admin/restaurant/min-order-logs?limit=20`（上限 100）
  - 注意 `/restaurant/options`（菜品页下拉）保持原样，别动；新接口与它同级不冲突。
- 前端：`views/admin/RestaurantManageView.vue`（菜单「🛵 起送价管理」、路由 `/admin/restaurant`）
  一行一店，可改起送价/配送费/送达文案/营业状态，未保存的行有黄色底色 + 保存按钮；底部是最近 20 条流水。
  `api/admin.js` 加 `listAdminRestaurants / updateRestaurantDelivery / listMinOrderLogs`。
  Mock 模式把改动写进 localStorage `shiguang_shop_delivery`，`api/food.js` 的 `withSortFields` 读同一份，
  所以演示时后台改完，首页「起送 ¥x」也会跟着变。
- 前台生效点：`OrderView` 补了与店铺页一致的起送门槛（合计不足 → 按钮禁用、文案「还差 ¥x 起送」、
  点击给 toast）；`CheckoutAllView` 提交前逐店预检（一店一单循环提交，不先检查就会出现「前几单成功、后面失败」）。
- 后端兜底：`OrderServiceImpl.saveOrder` 统一校验 `total >= restaurant.min_order`（`min_order` 为空或 0 视为不设门槛，
  等于起送价放行），报错形如「「麦奇轻食沙拉」还差 ¥29.99 才到起送价 ¥30.00，再加点菜吧」。
  两个下单入口（`/api/orders`、历史 `/api/orders/direct`）都走这里，直接调接口也绕不过。
  为此把 `verify_features.py` 的用例金额抬到起送价以上，并加了「低于起送价被拒」的断言；`verify_via_vite.py` 的下单金额
  从 9.9 改成 30（糖潮甜品铺 min_order=30），顺手修了它把首页 HTML 当 JSON 解析的老 bug。
- 验收：`verify-min-order.mjs` 26 项全 PASS（后台登录 → 改值 → 接口回读 → 流水 → 改回；结算页拦截 → 起送降到 10 后放行；
  多店合并结算预检拦住不足起送的店，且不生成任何订单、不清空购物车）。接口侧 `verify_features.py` 72/72、
  `verify_via_vite.py` 9/9。`vite build` 与后端 `-o compile` 均通过。

### 2026-11-16 删废弃表 + 补全表注释

现在库里有 **11 张表**，每张都带 `COMMENT`（客户端侧边可见作用）：

```sql
-- 删（代码零读写的历史表，删前 mysqldump 备份过）
DROP TABLE `admin_order`;   -- 后台订单管理 2026-11-11 已改读 orders，只剩注入未删
DROP TABLE `admin_user`;    -- 后台用户管理改读 user，表早就不再引用
DROP TABLE `verify_code`;   -- 旧数字验证码方案遗留，现用图片验证码，零读写
DROP TABLE `admin_dish`;    -- 后台菜品统一到 dish 后删除（见下一节）

-- 补注释（原来 COMMENT 为空的两张）
ALTER TABLE `admin_account` COMMENT = '后台管理员账号（BCrypt 密码，仅白名单账号可登录）';
ALTER TABLE `admin_config`  COMMENT = '后台首页配置（导航 / 搜索 / 推荐，JSON 文本）';
```

- 代码同步：删 `entity/AdminOrder.java`、`mapper/AdminOrderMapper.java`，`AdminService` 去掉 `AdminOrderMapper` 注入。
- `shiguang_food.sql` 已同步，临时库导入实测 11 张表 / 注释逐条一致。
- 表清单：admin_account, admin_category, admin_config, category, dish,
  order_item, orders, restaurant, review, user, user_address。

### 2026-11-16 后台菜品统一到 dish（修「后台改价对前台无效」）

原来后台「菜品管理 / 价格管理」读写 `admin_dish`（10 条演示数据），前台菜单读 `dish`（350 条），
**两张表毫无关系**：后台改价、上下架、新增菜品对顾客端完全无效。现在后台直接操作 `dish`。

```sql
ALTER TABLE `dish` ADD `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '上架状态：1=上架（前台可见）0=下架';
-- 列序：… sort, specs, category_id, enabled（建库脚本里也是最后一列，350 条 INSERT 末尾补了值 1）
```

- 接口（契约有变，前端已同步）：
  - `GET /api/admin/restaurant/options` → `[{id,name}]`，70 家；菜品按店铺隔离，后台必须先选店（每店约 5 道菜）
  - `GET /api/admin/dish?restaurantId=1` → 该店菜品；不传则后端取第一家店
  - `POST/PUT /api/admin/dish` 收 `AdminDishVO`；新增必须带 `restaurantId`（`dish.restaurant_id` 是 NOT NULL）
- 代码：删 `entity/AdminDish.java`、`mapper/AdminDishMapper.java`，新增 `vo/AdminDishVO.java`（摊平店铺名/分类名）；
  统计用的 3 条 `@Select`（`countOnSale` / `dishByCategory` / `priceDistribution`）搬到 `DishMapper`，JOIN 从 `admin_category` 改为 `category`。
- 前台过滤「下架」共 6 处：店铺菜单、分类树菜品计数、三级品类反查店铺、搜索 EXISTS、搜索联想、人均价。
  （当前 350 条 `enabled` 全 = 1，所以线上行为无变化）
- 前端：`DishManageView` / `PriceManageView` 各加店铺下拉，切店重载；新增/编辑自动带 `restaurantId`；
  上架开关用 `:true-value="1" :false-value="0"`（后端收 Integer，布尔会 400）。
- 验证 12 项全 PASS：改价 28 → 29.11 前台菜单同步；下架后菜单 5 → 4 道且后台仍可见；恢复后回到 28；
  新增落库 id=351 后删除；仪表盘 `dishTotal=350 / dishOnSale=350 / categoryTotal=25`；两页实机截图正常。


### 2026-11-16 仓库清理（一次性，勿重复劳动）

- 删：`shiguang_food.sql.bak_20261106`、`.bak_20261111_090001`、`.bak_20261111_090047`
  （后两个内容完全相同）；只保留 `.bak_20261111_093451` 一份历史备份。
- 删：`_legacy_backup_2026-10-30/`（H2 时代的 properties/schema/data/pom 备份，H2 已彻底移除）。
- 删：`shiguang-food-login/src/views/OrderDetailView.vue` + `/order-detail/:id` 路由（详情早已改成 `OrderDetailModal` 弹窗）；
  `shiguang-food-login/__seed.html`（临时登录种子页，零引用）。
- 挪：`springBootTest/{gen_incremental,migrate_specs,migrate_category_v3_dump,migrate_order_address_dump}.py` → `scripts/`。
- 并：`AI-启动必读.md`、`沙箱联调手册.md` 合并进本文件后删除；`README.md` 修正了不存在的
  `start-backend.bat` / `start-frontend.bat` 引用。
- 顺手修：`App.vue` 的 `WIDE_SHELL_PAGES` 加了 `buy`（此前立即下单页被当窄壳渲染，还叠了一层品牌头）。

### 2026-11-18 后台分类统一到 category（修「后台分类改动对前台无效」）

原状：后台分类 CRUD 读写 `admin_category` 镜像表，前台分类树与 `/search`、`/food` 的子树筛选读 `category`，
后台改名/新增/移动对顾客端完全无效（与第八轮 `admin_dish` 同一个病根）。现在后台直接操作 `category`，
接口路径不变（仍为 `/api/admin/category`），前端 `api/admin.js` 无需改契约。

- `AdminService`：`listCategories/saveCategory/removeCategory` 全部走 `CategoryMapper`（字段 `bizCategoryMapper`），
  `AdminCategory` 实体/Mapper 已删；`Category` 实体补 `level/path/code/icon/enabled`。
- **path 维护**（分级搜索依赖 `path LIKE '/1/2/%'`，绝不能让前端传）：新增时先插占位 `/` 拿到自增 id，
  再写 `/父path/{id}/`；编辑时若换父节点，按 `path LIKE '{旧path}%'` 捞整棵子树，
  前缀替换 + `level` 按 `newLevel-oldLevel` 平移，并用 `maxChildDepth` 拦截「移动后超过三级」；
  禁止挂到自身子孙（`parent.path.startsWith(oldPath)`）与自环。写操作加 `@Transactional`。
- **删除保护**：有子分类 / 挂有菜品（`dish.category_id`）/ 挂有店铺（`restaurant.category_id`）一律拒绝，
  返回中文提示，避免删二级业态后子树和菜品变孤儿。
- `uk_cat_parent_name(parent_id,name)` 唯一键：同名自动加 ` 2/3…` 后缀，后缀长度按 `varchar(32)` 截断。
- 验收脚本 `python verify_category_crud.py`（在 `springBootTest/`，需后端已在 127.0.0.1:8081 跑着；
  脚本默认探测 `127.0.0.1`，要测局域网地址可在脚本 `HOSTS` 里追加）：14 项全 PASS，覆盖新增/移动/子树 path 级联/非法移动/
  删除保护/重名/清理，临时分类按 id 精确删除。跑完 `SELECT COUNT(*) FROM category` 应回到 25。
- 遗留表清理（同日收尾）：`admin_category`（25 条）与误留在全量 SQL 里的 `admin_dish`（0 条）均已从
  `shiguang_food.sql` 与线上库删除，代码零引用。旧表数据可从 git 历史
  `git show 3268af3:java-main2/shiguang_food.sql` 找回，**不再单独存备份/迁移 SQL**。
  当时库里 17 张表；2026-11-20 新增 `chat_conversation` / `chat_message` 后为 **19 张**：
  admin_account, admin_config, category, chat_conversation, chat_message, dish, order_item, orders,
  restaurant, review, user, user_address，以及 7 张 admin_* 快照表（见本节末）。
  `springBootTest/sql/2026-11-11_category_hierarchy_v2.sql`
  与 `scripts/migrate_category_v3_dump.py` 是历史一次性迁移脚本，仍会提到/重建旧表，**别再重跑**。
- **唯一数据库文件约定（2026-11-18 用户明确要求）**：`java-main2/shiguang_food.sql` 是数据库内容的
  唯一落点，必须是线上库 `shiguang_food` 的**原样 mysqldump**（`--default-character-set=utf8mb4`，
  不含 `CREATE DATABASE/USE`，20 张表带 `DROP TABLE`）。任何库结构/数据变更直接改库后重新 dump 覆盖该文件，
  **不要再创建备份、增量迁移或其它 SQL 文件**。校验口径：临时库导入后 20 张表 `CHECKSUM TABLE` 与线上逐一相等。
  （坑：2026-11-18 收尾校验曾发现 dump 比线上多一条 user id=13「user009」，是 dump 之后线上删了该用户；
  按「文件严格镜像线上库」直接用当前线上库重新 dump 覆盖即可，别手动编辑 SQL。）
- 2026-11-18 数据补全（用户截图指订单红字「未填写地址」）：导航/搜索/数字/用户四模块种子数据本就齐全，未动。
  实际只改三处：① `orders` 中 www 的 5 条空地址按地址簿回填 `wwwwww/123456789092/js sr 是哪个不知道什么村`
  （其余 22 条其它用户订单按用户要求保留空地址）；② `admin_config.recommend` = `{"ids":[3,12,17,21,25,32]}`
  （评分 top6）；③ 删 dish id=353 验收残留，菜品回 350 条。改完已重新 dump 覆盖 shiguang_food.sql。
  注意 www 老订单 id=43/46 的地址是旧格式 `jxs www 00`，新补 5 条按现行地址簿，格式不统一属历史遗留，别据此判定数据错。

### 2026-11-18 7 张 admin_* 快照表（Navicat 可见，勿当实时数据源）

用户要求「后台 7 个模块在 Navicat 里能看到数据表和数据」而建：**admin_nav / admin_search /
admin_recommend / admin_dish / admin_dashboard_stat / admin_user / admin_order**。由 `java-main2/sync_admin_snapshot_tables.py`
从真实业务表 SELECT 同步（脚本可重复跑，先删后建再填充）。要点：

- **仅快照、非数据源**：后台实时 CRUD 仍走 `category`/`dish`/`user`/`orders`/`admin_config` 真实表，
  千万别让后台读写这些快照表，否则又是「后台改了前台无效」的病根。
- **刷新链路**：真实表变化 → `python sync_admin_snapshot_tables.py` → mysqldump 原样覆盖 `shiguang_food.sql`
  → 临时库导入 + 全表 `CHECKSUM TABLE` 对比。
- **导航顺序唯一源头是 `admin_config` 表 `config_key='nav'` 行的 `config_value` JSON**（不是名为 nav 的列，
  也没有 nav 列）；`admin_nav` 只是它的快照。当前 top 顺序 home/food/order/mine/cart
  （购物车在「我的」后，cart sort=5，是浮层入口非路由）。改顺序要同时更新该 JSON + 前端 `store/admin.js`
  的 `DEFAULT_NAV_TOP` 兜底 + 重跑 sync 刷新快照 + 重新 dump。

### 2026-11-20 订单聊天（用户 ↔ 商家）

需求：在订单上点「去对话」，用户能和商家围绕这一单沟通。

```sql
-- 已应用到线上库，并已重新 dump 进 shiguang_food.sql（19 张表）
chat_conversation : id, order_id(唯一), order_no, account, restaurant_id, restaurant_name,
                    user_name, last_message, last_message_at, user_unread, merchant_unread,
                    created_at, updated_at
chat_message      : id, conversation_id, sender_type('user'/'merchant'), sender_name,
                    content, created_at
```

- **一单一会话**：`chat_conversation.order_id` 唯一键；`ChatServiceImpl.openConversation` 首次打开时建会话，
  并写入一条商家欢迎语（`sender_type=merchant`，`user_unread=1`）。重复打开直接返回原会话。
- **权限**：用户侧所有接口都校验 `conversation.account == 入参 account`，且开会话时校验
  `order.account == account`；后台接口不校验账号（入口由后台登录态控制）。
- **未读**：用户发消息 `merchant_unread+1`，商家回复 `user_unread+1`；拉消息即清零对应未读。
  消息内容 trim 后 1~500 字，空消息/超长直接业务异常。
- **接口**：用户 `POST /api/chat/conversations`、`GET /api/chat/conversations?account=`、
  `GET/POST /api/chat/conversations/{id}/messages`；后台 `GET /api/admin/chat/conversations`、
  `GET/POST /api/admin/chat/conversations/{id}/messages`。
- **前端入口**：`OrdersView` 卡片和 `OrderDetailModal` 都有「💬 去对话」（任何订单状态都有），
  跳 `/chat/:orderId`（`ChatView.vue`）：3 秒轮询、快捷话术、Enter 发送、Shift+Enter 换行。
  后台侧栏新增「💬 客服消息」（`/admin/chat`，`ChatManageView.vue`）：左侧会话列表 + 商家未读角标，
  右侧聊天与回复，4 秒轮询；窄屏上下堆叠。
- **注意**：不建 WebSocket，轮询即可；后台删除订单不会级联删会话（保留历史沟通记录）。
  验收可用 `verify_features.py` 之外的一次性脚本走「开会话 → 用户发 → 后台回 → 用户收」链路。

## 7. 已知坑

| 现象 | 原因 / 解法 |
|---|---|
| `ClassNotFoundException: plexus.classworlds.launcher.Launcher` | **只有 Git Bash 的 `./mvnw` 坏**；`mvnw.cmd` 是好的（2026-11-16 实测：Maven 3.9.9 + Zulu JDK21，`-o compile` 通过），`start-all.bat` 用的就是它。在 bash 里编译仍用 §3 第 1 条的 classworlds 方式 |
| `-Dmaven.multiModuleProjectDirectory system property is not set` | 启动命令里缺这个 `-D`，补上 |
| 编译报缺 `mybatis-plus-spring-boot3-starter` / `mysql-connector-j` | `~/.m2` 被重置 + 加了 `-o` 离线标志，去掉 `-o` 走镜像 |
| 启动端口不是 8081，或 `Port already in use` | 环境变量劫持：IDE 注入 `SERVER__PORT`/`SERVER__ADDRESS`，Spring 松散绑定覆盖配置。启动前 `Remove-Item Env:SERVER__PORT, Env:SERVER__ADDRESS` |
| `mvnw`/`npm` 报 UnauthorizedAccess（.ps1 被策略禁止） | PowerShell 里显式写 `mvn.cmd` / `npm.cmd`，或改用 cmd/bat |
| `Invalid default value for 'tag'` | 导入 SQL 未指定字符集，加 `--default-character-set=utf8mb4`（脚本已含 `SET NAMES utf8mb4`） |
| 导入 SQL 报 `No database selected` / 表建到别的库 | `shiguang_food.sql` 里没有 `CREATE DATABASE` 和 `USE`，必须 `mysql ... shiguang_food < xxx.sql`（见 §3 第 4 条） |
| 注册一直失败 | 90% 是库没建：跑 `shiguang_food.sql`。注意 user 表账号字段叫 **`account`** 不是 username |
| 前端页面有数据但后端日志无请求 | `.env` 缺失或 `VITE_USE_MOCK` 非 `false` → 走 MOCK 在浏览器内存里空转，登录必"账号或密码错误"。判据：访问 `/src/api/auth.js` 看内联 `import.meta.env.VITE_USE_MOCK` 是否 `"false"`；改完**必须重启 Vite** |
| 改了后端源码但新路由 404/500（如 `category-tree` 被当 id） | `target/classes` 是旧的，必须重新 `compile` + 重启后端，别怀疑数据库 |
| 后台登录 403 `Invalid CORS request` | 后端 `app.cors.allowed-origins` 只放行 5173。**dev server 必须跑在 5173**（`npm run dev` 默认就是），另开 5180 等端口会被 CORS 拒掉，看起来像"密码错" |
| 上传图片 404 / 重启后图片丢失 | 图片落盘在 `app.upload.dir`（默认后端运行目录下 `uploads/`，`start-all.bat` 启动即 `java-main2/uploads`）。换启动目录会让老图 404，但地址仍指向 `/api/uploads/xxx`，把文件搬过去即可 |
| `/api/uploads/**` 401 | 该路径必须在 `AuthInterceptor.isPublic` 放行 **GET**（`<img src>` 带不上 Bearer）；上传本身 `POST /api/admin/upload` 仍要管理员令牌 |
| 后台用户列表只有 4 行假数据 | 跑的是旧代码/旧 jar。`admin_user` 表已于 2026-11-16 删除，用户列表固定读 `user` 表；仍有 4 行说明后端没重启 |
| 页面白屏、只剩背景 emoji、`#app` 为空 | 某模块**求值阶段**就抛错（不是接口问题），见下方「白屏排查」 |
| 接口测试全部 `10061 目标计算机积极拒绝` | 后端进程已被沙箱回收，用 `restart_backend.py` 且在**同一条命令**内跑测试 |
| Python 请求 127.0.0.1 返回 502 / curl 报 `os error 11001` | 系统代理拦截：Python 用 `ProxyHandler({})`，curl 加 `--noproxy '*'` |
| 无头 Chrome 截图/抓 DOM 挂住不返回 | 缺 `--no-sandbox`；且 `--screenshot` 与 `--dump-dom` 不能混用 |
| Navicat 里 `category` 只有 7 行、像没迁移 | **Navicat 对象树缓存**（行数取自 `information_schema.TABLE_ROWS` 估算）。一律用 `SELECT level, COUNT(*) FROM category GROUP BY level;` 判定 → 应为 1/6/18。按 F5 刷新 |
| 下单返回「请先填写收货地址，再提交订单」 | 不是接口坏：该账号 `user_address` 没记录。换 `demo` 或先 POST `/api/users/addresses` |
| 会话结束后 8081/5173 打不开 | 沙箱回收后台进程，重跑 `start-all.bat` 或 §3 命令，别指望旧进程还活着 |

**白屏排查（2026-11-11 实例）**：`api/food.js` 的 `MOCK_CATEGORY_TREE` 立即执行函数引用了定义在其后的
`MOCK_RESTAURANTS`，抛 `ReferenceError: Cannot access 'MOCK_RESTAURANTS' before initialization`（TDZ），
整个模块加载失败 → `#app` 永远空着，看起来像"登录不了"，其实表单都没渲染。修法：把被依赖的常量挪到前面。
抓首条报错：

```bash
"/c/Program Files (x86)/Google/Chrome/Application/chrome.exe" --headless=new --no-sandbox --disable-gpu \
  --no-proxy-server --enable-logging=stderr --log-level=0 --virtual-time-budget=8000 \
  --dump-dom "http://127.0.0.1:5173/#/login" 2>&1 | grep -i "CONSOLE.*\(error\|uncaught\)"
```

`--dump-dom` 输出 `id="app"></div>`（空）即 JS 没跑起来，与后端/数据库无关。

**其它约定**：GBK 的 bat 改中文内容要用 Python `encode("gbk")` 重写，别让编辑器重存 UTF-8；
`shiguang_food.sql` 含 `DROP TABLE`，执行前必须问用户；项目会被移动/用户名会变，任何绝对路径先 `ls` 核实。

## 8. 待办（做完一条删一条）

- [x] 2026-11-06 五块功能后端补齐：分类+排序、联想菜品占位（`verify_features.py` 全 PASS）
- [x] 2026-11-06 四项功能：收货地址定位条、商家卡片/店铺头部经营信息、底部购物车起送差额、菜品规格弹窗
- [x] 2026-11-16 真实浏览器端到端走查：首页下单 → 选规格 → 提交落库；店铺弹窗立即下单；购物车回归
- [x] 2026-11-16 删 `OrderDetailView.vue` 与 `/order-detail/:id` 路由
- [x] 2026-11-16 仓库清理：SQL 备份留一份、legacy 备份目录、迁移脚本归档 `scripts/`、文档合并为三份
- [x] 2026-11-16 验证 `start-all.bat`：`mvnw.cmd` 可用（Maven 3.9.9/JDK21，`-o compile` 通过），
      脚本第 18/20 行已清 `SERVER__PORT`/`SERVER__ADDRESS`，建库逻辑（`CREATE DATABASE IF NOT EXISTS` +
      有表才导入）正确。**注意：`shiguang_food.sql` 本身不含建库语句，靠脚本这一句建库**
- [x] 2026-11-16 删数据库废弃表 `admin_user`、`admin_order`、`verify_code`（已去掉 `AdminOrderMapper` 注入），
      并给所有表补 `COMMENT`；`shiguang_food.sql` 同步、临时库导入验证
- [x] 2026-11-16 后台菜品统一到 `dish`（原先读 `admin_dish` 导致后台改价对前台无效），
      补 `dish.enabled` 上架字段、后台按店铺筛选、前台 6 处过滤下架菜
- [ ] `HomeView` / auth / admin 页的本地 `showToast` 统一到 `composables/useToast.js`
- [x] 2026-11-18 后台分类统一到真实 `category`（原 `admin_category` 镜像表读写对前台无效）。
      `AdminService` 的 list/save/remove 全走 `CategoryMapper`；`level/path` 由后端生成与级联维护
      （新增写 `/1/{id}/`，换父节点整棵子树改 path 前缀并平移 level，禁止挂到自身子孙/超三级）；
      `uk_cat_parent_name` 重名自动加序号；删除前检查子分类/菜品/店铺引用；加 `@Transactional` 保证原子性。
      验收 `python verify_category_crud.py` 14 项全 PASS，临时数据自动清理。
- [ ] 可选：后台「店铺管理」（公告/图标/简介）——起送价/配送费/营业状态已在 `/admin/restaurant` 支持（2026-11-23）
- [ ] 可选：地址表单换省市区级联
- [ ] 可选：头像改文件上传
- [x] 2026-12-04 接口鉴权安全加固：白名单收窄（原 `/api/auth/**` 整段放行已修）、限流 IP 不再信任 XFF、
      后台登录生产强制验证码（dev 免验证码供脚本）、`POST /api/auth/logout` 主动失效 token、
      前端统一 mock 开关且写操作失败不再假成功、401/403 自动跳登录、图片地址白名单。
      新增回归测试 `springBootTest/src/test/java/.../common/AuthSecurityTest.java`（3 项全 PASS）。
- [x] 2026-11-20 提交订单即支付：新单落库 status=1，前端按钮/时间线/mock 同步，历史待支付单保留收尾能力
- [x] 2026-11-20 订单聊天：`chat_conversation` / `chat_message` + 用户 `/chat/:orderId` + 后台 `/admin/chat`；
      订单卡片/详情「去对话」，一单一会话、未读角标、3~4 秒轮询，接口链路与无头浏览器均验证通过
- [x] 2026-11-23 下单统一到购物车：删 `BuyNowView` / `store/buyNow.js` / `buy` 路由（`/buy/:id` 重定向到 `/order/:id`），
      弹窗「立即结算」= 加车 + 跳结算页；首页/美食页「下单」按车里有菜与否决定去结算页还是店铺页
- [x] 2026-11-23 后台店铺起送价管理：`restaurant_min_order_log` 流水表 + `/api/admin/restaurant*` 三个接口 +
      `/admin/restaurant` 页面；起送价复用 `restaurant.min_order`；结算页补起送门槛，`verify-min-order.mjs` 21 项 PASS

## 9. 备份（机器重置前）

`D:\workSpace\ww\java-main2` 整目录 + `mysqldump --default-character-set=utf8mb4 shiguang_food` + `.env`。
`node_modules`/`target`/`dist`/`.m2` 不必备（可用 `npm install` 与 maven 重新生成）。
注意 `.env` **未入库**（在 `.gitignore` 里），清机前单独拷一份。
