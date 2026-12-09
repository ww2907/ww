# HANDOFF.md · 食光美食（外卖点单）项目交接说明

> 用途：换机器 / 重装系统 / 隔一段时间再回来继续做时，让新会话（或新同学）5 分钟内接上上下文。
> 最后更新：2026-12-09（店铺图片按店名一一对应：70 家店各有独立配图，从免费图库挑图，缺图才按名字生成）
> 姊妹文件：`AI-CONTINUE.md`（给 AI 的命令/契约/坑，**技术细节以它为准**）、`README.md`（门面）。

---

## 1. 一句话说明

一个「美食外卖点单」全栈练习项目：Vue3 前端 + Spring Boot 3 后端 + MySQL，已完成多轮需求
（交互补齐 → UX 打磨 → 后端与后台管理落地 → 分级分类 → 下单收货地址 → 提交即支付 → 订单聊天 → 下单统一到购物车 → 后台起送价管理），
当前处于**收尾/可选优化**阶段。

## 2. 目录与技术栈

```
D:\workSpace\ww\java-main2\
├─ shiguang-food-login\        # 前端 Vue3 + Vite5 + vue-router（含 PC 后台管理）
│  ├─ src\api\                 # 接口层（food / restaurant / order / chat / profile / admin / auth）
│  ├─ src\store\               # 全局 store（cart / profile / admin，reactive + localStorage）
│  ├─ src\components\          # 通用组件（DishPopup / OrderDetailModal / EmptyState / ToastHost …）
│  ├─ src\views\               # 用户端页面 + views\admin\* 后台页面
│  └─ vite.config.js           # dev 代理 /api -> http://127.0.0.1:8081（host 同为 127.0.0.1；局域网靠环境变量注入）
├─ springBootTest\             # 后端 Spring Boot 3.4 + MyBatis-Plus 3.5 + MySQL
│  ├─ src\main\java\com\fenglin\springboottest\
│  │  ├─ controller\           # Auth / Restaurant / Order / Chat / UserProfile / Admin / AdminChat
│  │  ├─ service\ + service\impl\
│  │  ├─ entity\ mapper\ vo\ controller\dto\
│  ├─ sql\                     # 增量迁移（11-04 资料地址 / 11-06 经营字段 / 11-11 分类 / 11-11 地址）
│  ├─ scripts\                 # 一次性数据迁移脚本（migrate_*.py、gen_incremental.py），平时不用跑
│  └─ src\main\resources\application-dev.properties  # 端口 8081、MySQL 连接
├─ shiguang_food.sql           # 全量建库脚本（含 DROP TABLE，重跑会清数据）
├─ shiguang_food.sql.bak_20261111_093451   # 唯一保留的历史备份（其余 2026-11-16 已清理）
├─ start-all.bat / stop-all.bat            # 一键启停（GBK 编码，别重存 UTF-8）
├─ README.md                   # 门面：是什么、怎么起
├─ HANDOFF.md                  # 本文件：做过什么、还剩什么（人读）
└─ AI-CONTINUE.md              # 接续卡：命令/接口契约/已知坑/待办（AI 读，技术细节以它为准）
```

- 后端包名：`com.fenglin.springboottest`
- 数据库：MySQL `shiguang_food`，账号 `root / 123456`，端口 3306
- 后端端口：**8081**（`application-dev.properties`）
- 前端 dev：`npm run dev`（默认 5173，`/api` 代理到 8081）
- **前端当前模式**：`shiguang-food-login/.env` 里写的是 `VITE_USE_MOCK=false` + `VITE_ADMIN_USE_MOCK=false`，
  即**现在默认连真实后端**。想回到纯前端演示，把这两行注释掉或改 true 再重启 `npm run dev`。

## 3. 启动方式（重要坑）

> 最省事：双击 `start-all.bat`（起）/ `stop-all.bat`（停）。下面是手动方式，完整命令见 `AI-CONTINUE.md` §3。

### 后端
`./mvnw`（bash 脚本）在本机 Git-Bash 下是坏的（`ClassNotFoundException: plexus.classworlds.launcher.Launcher`）；
`mvnw.cmd` 反而是好的（2026-11-16 实测 Maven 3.9.9 + Zulu JDK21，`-o compile` 通过），`start-all.bat` 用的就是它。
在 Bash 里需要编译时，直接用缓存的 Maven 发行版启动：

```bash
M="C:/Users/Administrator/.m2/wrapper/dists/apache-maven-3.9.16-bin/5grr65jo27hi51sujmtcldfovl/apache-maven-3.9.16"
cd "D:/workSpace/ww/java-main2/springBootTest"
java -classpath "$M/boot/plexus-classworlds-2.11.0.jar" \
     -Dclassworlds.conf="$M/bin/m2.conf" \
     -Dmaven.home="$M" \
     -Dmaven.multiModuleProjectDirectory="D:/workSpace/ww/java-main2/springBootTest" \
     org.codehaus.plexus.classworlds.launcher.Launcher -o -DskipTests compile
```
> 新机器上如果 `.m2` 里没有这个目录，先跑一次 `mvnw`（或装个全局 Maven）把依赖拉下来。
> 若启动时端口被环境改写（日志里出现奇怪端口），追加 `-Dspring-boot.run.arguments="--server.port=8081"`。
> 直接 IntelliJ 里跑 `SpringBootTestApplication` 最省事。

### 前端
```bash
cd D:/workSpace/ww/java-main2/shiguang-food-login
npm install
npm run dev      # 开发
npm run build    # 构建校验（已通过，158 modules）
```

### 数据库
```bash
# 注意：shiguang_food.sql 只有表结构+数据，**没有 CREATE DATABASE / USE**，必须先建库并指定库名
mysql -uroot -p123456 -e "CREATE DATABASE IF NOT EXISTS shiguang_food DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
# 全新导入（必须是 utf8mb4，否则中文默认值报 Invalid default value；20 张表都带 DROP，会清数据）
mysql -uroot -p123456 --default-character-set=utf8mb4 shiguang_food < shiguang_food.sql
# 已有库只补迁移
mysql -uroot -p123456 --default-character-set=utf8mb4 shiguang_food < springBootTest/sql/2026-11-04_profile_address.sql
```

## 4. 已完成（十一轮需求）

### 第一轮：五类交互/功能
1. 美食卡片：点击进店铺详情、菜品弹窗、加入购物车（`store/cart.js` 按店铺维度）
2. 筛选：分类筛选 + 人均价格/距离排序（`food.js` 的 `price` / `distanceM`）
3. 订单：详情弹窗、提交即支付、取消、再来一单（`OrderDetailModal.vue`）
4. 搜索：实时联想（`AppSearch.vue` + `/restaurants/search/suggest`）、无结果空态
5. 我的：头像修改、资料编辑、收货地址管理（`ProfileEditModal` / `AddressManageModal`）

### 第二轮：UX 打磨
空状态（`EmptyState.vue` 五种插画）、加载态（`.btn-spin`）、Toast（`useToast` + `ToastHost`）、
hover 质感、响应式（860/600/520/380 断点 + 安全区）。

### 第三轮：后端 + 后台管理落地
| 项 | 接口 | 状态 |
|---|---|---|
| 个人资料 | `GET/PUT /api/users/profile` | ✅ 实测通过 |
| 收货地址 | `GET/POST /api/users/addresses`、`PUT/DELETE /{id}`、`POST /{id}/default` | ✅ 实测通过 |
| 搜索联想 | `GET /api/restaurants/search/suggest` | ✅ 实测通过 |
| 排序字段 | `RestaurantVO.price / distanceM` | ✅ 实测通过 |
| 再来一单 | `OrderVO.restaurantId`、`OrderItemVO.dishId` | ✅ 实测通过 |
| 后台用户管理 | `GET/PUT/DELETE /api/admin/user`（读真实 `user` 表） | ✅ 实测通过 |
| 后台用户地址 | `GET /api/admin/user/{id}/address`、`DELETE …/{addressId}` | ✅ 实测通过 |
| 店铺详情/菜单/评价 | `GET /api/restaurants/{id}`（70 店各 5 菜 5 评价） | ✅ 实测通过 |
| 下单全链路 | `POST /api/orders` → 列表 → 详情 → 改状态 → 统计 | ✅ 实测通过 |

**本轮顺带修掉的 3 个真实 bug**
1. 订单**列表**接口漏回传 `dishId`（详情有、列表没有）→ 真实模式下「再来一单」加购失败。
2. `POST /api/orders` 返回的 `createdAt` 是空串（MySQL 默认值不回填实体）→ 已在下单时显式写入。
3. 前端 `food.js` 的 `getCategories` 少了 `await`，导致后端异常时回退逻辑失效。

### 第四轮：数据库分级分类（2026-11-11）

分类从「平铺 7 个」变成三级树，**数据库 + 后端接口 + 前端级联筛选都已落地**：

- 分类树：美食(1) → 面食/快餐/甜点/饮品/轻食/火锅(2~7) → 18 个品类(8~25)，带 `level` 和物化路径 `path`
- 归属：`restaurant.category_id` 挂二级业态，`dish.category_id` 挂三级品类（350 道菜全部归类）
- 接口：`GET /api/restaurants/category-tree`（三级树 + 含子孙的店铺/菜品计数）；
  `/search`、`/food` 支持 `categoryId`（子树 + 菜品反查，优先级高于旧的 `category` 名称）
- 前端：`FoodView.vue` 消费 `/category-tree`，渲染「二级业态 tab + 三级品类 chip」；
  `api/food.js` 新增 `getCategoryTree()`，`getFoodList/getRestaurants` 支持 `categoryId`
  （mock 模式下用 `catNameById` 反查名称过滤）。支持深链 `/food?categoryId=8`
- 全量脚本 `shiguang_food.sql` 已同步改造（重新导入即为分级分类结构），增量迁移见
  `springBootTest/sql/2026-11-11_category_hierarchy_v2.sql`
- 验证：重新导入全量脚本后，category/dish/restaurant/admin_category/admin_dish 五表数据校验和与线上库一致；
  浏览器 CDP 实测点击链路（全部 58 → 快餐 10 → 炸鸡烤翅 9 → 本类全部 10 → 饮品 11 → 全部 58）
  （`admin_dish` 已在第八轮删除，当时的校验和记录仅作历史参考）

### 第五轮：下单收货地址（2026-11-11）

需求：**没填收货地址就不允许提交订单**。原状是整条链路压根没有地址这回事
（`orders` 无地址字段、`createOrder` 不校验），所以「校验」和「记录」都得新建。

- 数据库：`orders` 加 `receiver_name / receiver_phone / address` 三个**快照**列
  （`sql/2026-11-11_order_address.sql`，幂等；有地址的老订单按默认地址回填，其余留空）
- 后端：`OrderCreateRequest.addressId` → `OrderServiceImpl.resolveAddress()` 按
  「显式 id → 账号默认地址 → 最早一条」顺序解析；校验归属（不许拿别人地址下单）；
  一条都没有 → `请先填写收货地址，再提交订单`。地址写进订单快照，`OrderVO` 一并返回
- 前端：`OrderView.vue` 顶部新增收货地址卡（可切换/新增，复用 `AddressManageModal`）；
  无地址时「提交订单」置灰 + 橙框提示 + 一键去添加；`api/order.js` 下传 `addressId`，
  且**地址类错误不再回退 mock**（否则会假装下单成功）
- 全量脚本：`migrate_order_address_dump.py` 同步建表与 28 条 INSERT（demo 两单回填了地址）
- 后台联动：订单管理原先读的是 `admin_order` 假数据（4 条），现改为读真实 `orders`
  （多表拼装：订单 + 明细摘要 + 收货快照），并新增「收货信息」列；状态改用中文文案，
  后台 select 改状态会真实写回前台订单。`admin_order` 表就此废弃

### 第六轮：立即下单（2026-11-16）

> **已被第十一轮推翻**：这套「直购草稿 + /buy/:id」已经删除，下单只剩购物车一条路。本节仅作历史记录。

需求：点「下单」不要跳购物车，直接进下单页。

- 新增 `/#/buy/:id`（`BuyNowView.vue`）：选该店菜品 + 收货地址 + 提交订单在同一页完成；
  首页/美食页卡片「下单」直接进这里，店铺页菜品弹窗新增「立即下单」（带规格与数量进本单）
- 直购草稿独立于购物车（`store/buyNow.js`，localStorage `shiguang_buy_now`，按店铺隔离），
  提交成功只清本单，购物车不受影响
- 后端新增 `POST /api/orders/direct`：明细只收 `dishId/qty/specText`，**金额由服务端核价**
  （`dish.price` + 规格加价），校验菜品归属店铺与营业状态；写库与购物车下单共用 `saveOrder()`
- 原 `/#/order/:id`（购物车 · 结算）保持不变，仅作为购物车结算页使用

### 第七轮：仓库清理（2026-11-16）

不是新功能，是把攒下来的死文件和重复文档一次性收掉（详见 `AI-CONTINUE.md` §6 末节）：

- 删 3 个 SQL 备份（其中两个内容完全相同）+ `_legacy_backup_2026-10-30/`（H2 时代遗物），只留 `bak_20261111_093451`
- 删 `OrderDetailView.vue` 与 `/order-detail/:id` 路由（早被 `OrderDetailModal` 弹窗替代）、`__seed.html`
- 迁移脚本从 `springBootTest/` 根目录归档到 `scripts/`
- 文档从 5 份收敛为 3 份：`AI-启动必读.md`、`沙箱联调手册.md` 已并入 `AI-CONTINUE.md` 后删除；
  `README.md` 修正了不存在的 `start-backend.bat / start-frontend.bat` 引用
- 顺手修：`App.vue` 的 `WIDE_SHELL_PAGES` 补上 `buy`（立即下单页此前被当窄壳渲染，还叠了一层品牌头）

### 第八轮：删废弃表 + 后台菜品统一到 dish（2026-11-16）

数据层收尾，让「库里每一张表都能一眼看出干什么的」，并修掉一个真 bug：

- 删 4 张零读写的历史表：`admin_order`（后台订单管理 11-11 已改读 `orders`，只剩一个没人用的 Mapper 注入）、
  `admin_user`（后台用户管理早改读 `user`）、`verify_code`（旧数字验证码方案遗留）、
  `admin_dish`（见下一条）。删前都用 `mysqldump` 备份过
- 代码同步：删 `AdminOrder.java` / `AdminOrderMapper.java` / `AdminDish.java` / `AdminDishMapper.java`
- **修 bug**：后台「菜品管理 / 价格管理」原先读写 `admin_dish`（10 条演示数据），前台菜单读 `dish`（350 条），
  两张表互不相干 —— 后台改价、上下架、新增菜品对顾客端**完全无效**。现在后台直接操作 `dish`，
  并给 `dish` 补了 `enabled`（上架）字段，前台菜单/搜索/联想/人均价共 6 处过滤下架菜
- 后台菜品改为**按店铺筛选**：每家约 5 道菜，一屏放得下；新增菜品自动落在当前店铺
- 11 张存活表全部带 `COMMENT`
- `shiguang_food.sql` 同步，临时库导入比对：11 张表、`dish` 10 列、数据 CHECKSUM 与线上库完全一致

### 第九轮：提交订单即支付（2026-11-20）

需求：「订单提交就是支付」，不再单独点「去支付」。

- 后端 `OrderServiceImpl.saveOrder` 新单一落库就是 `status=1 / 已支付`，购物车结算、立即下单、再来一单、
  多店合并结算共用；`status=0` 只保留给历史订单，仍可 0→1 / 0→3 收尾
- 前端结算按钮改「提交并支付」，订单详情时间线从「已支付」起；mock 新单同步为已支付；
  「待支付」筛选 / 「去支付」按钮只为兼容老单保留
- `verify_features.py` 改为校验新单 status=1、已支付→已完成、不可重复支付、已支付→取消，60 项全 PASS

### 第十轮：订单聊天（2026-11-20）

需求：点击订单可以选择「去对话」，用户和商家围绕这一单沟通。

- 数据库新增 `chat_conversation`（一单一会话，`order_id` 唯一）和 `chat_message`（`user`/`merchant` 两类发送方），
  共 19 张表；已重新 dump 覆盖 `shiguang_food.sql`，临时库 19 表 CHECKSUM 全等
- 后端 `ChatController`（`/api/chat`）+ `AdminChatController`（`/api/admin/chat`）：
  用户开会话/拉消息/发消息，后台列会话/拉消息/回复；首次打开自动写商家欢迎语；
  用户侧校验订单与账号归属，消息 1~500 字；未读数按 `user_unread` / `merchant_unread` 双向计数，拉取清零
- 前端用户端 `/chat/:orderId`（`ChatView.vue`）：订单卡片和详情弹窗都有「💬 去对话」，3 秒轮询、
  快捷话术、Enter 发送；后台侧栏新增「💬 客服消息」（`/admin/chat`，`ChatManageView.vue`）：
  左侧会话 + 未读角标，右侧回复，4 秒轮询，窄屏上下堆叠
- 验证：接口链路 12 项全 PASS（开会话/欢迎语/双端收发/未读/越权/空消息），无头 Chrome 两端页面无控制台报错

### 第十一轮：下单统一到购物车（2026-11-23）

需求原话：「下单时，只要没有立马点结算就一律放入购物车，不分两个结算方式」。

原来同一件事有两套口径：购物车（`store/cart.js` + `/order/:id`）和直购（`store/buyNow.js` + `/buy/:id`），
首页/美食页卡片「下单」、菜品弹窗「立即下单」走后者，选中的菜不进购物车，用户挑着挑着就散了。

- 现在的规则：**所有菜先进购物车；点了「提交并支付」才算结算，没点就一直留在车里。**
- 删掉 `BuyNowView.vue`、`store/buyNow.js`、路由 `buy`（`/buy/:id` 老链接重定向到 `/order/:id`，不会 404）
- 菜品弹窗：只剩「加入购物车」+「立即结算」，后者也是先入购物车再跳结算页，不再有「本单」概念
- 首页/美食页卡片「下单」：该店车里有菜 → 直接进结算页；没菜 → 进店铺页挑菜（不再清空用户没结算的菜）
- 结算页「已选美食」旁加「＋ 加点菜」，回店铺页继续往同一份车加；多店仍可 `/checkout-all` 一次性付清
- **同店多菜一次结算**：一家店连续加多道菜（不同规格独立成行），底部栏实时汇总，点一次「提交并支付」
  只生成 1 张带全部明细的订单，金额等于结算页合计，提交后只清该店的车
- 后端 `POST /api/orders/direct` 与 `api/order.js` 的 `createDirectOrder` 保留未动，前端零调用（标了「历史接口」）
- 验收：新增 `shiguang-food-login/verify-cart-unified.mjs`（无头 Chrome + CDP，Mock 模式不碰库）26 项全 PASS，
  覆盖弹窗双按钮、立即结算落购物车、无 buyNow 草稿、首页两条下单分支、3 行 4 份一次结算 ¥105 只出 1 单；`vite build` 通过

### 第十二轮：后台店铺起送价管理（2026-11-23）

需求原话：「后台管理还要加一个店铺起送价管理，并建立数据库」。

- 起送价字段本来就有（`restaurant.min_order`，2026-11-06 与配送费/送达时间/营业状态一起加的，70 家店都有值），
  这次**没有重复加列**，而是把后台接上它；数据库只新增一张调整流水表 `restaurant_min_order_log`
  （记 旧值→新值、操作人、时间），已写进 `shiguang_food.sql` 并 CREATE 到本地库
- 后端三个接口：`GET /api/admin/restaurant`（70 家店带起送价/配送费/营业状态）、
  `PUT /api/admin/restaurant/{id}/delivery`（0≤起送≤999、0≤配送≤99，金额真变了才写流水，`@Transactional`）、
  `GET /api/admin/restaurant/min-order-logs?limit=20`
- 后台新页面「🛵 起送价管理」（`/admin/restaurant`）：一行一店，可直接改起送价 / 配送费 / 送达文案 / 营业状态，
  未保存的行黄底 + 出「保存」，底部展示最近 20 条调整记录；支持按店名/分类搜索、按营业状态筛选
- 前台生效：结算页 `OrderView` 补了起送门槛（合计不足 → 按钮禁用「还差 ¥x 起送」），与店铺页底部栏口径一致；
  多店合并结算 `CheckoutAllView` 提交前逐店预检（避免「前几单成功、后面失败」的半成功状态）
- 后端兜底：`saveOrder` 统一校验 `total >= min_order`（等于放行、0 视为不设门槛），报错带店名与差额，
  直接调接口也绕不过；为此把 `verify_features.py` / `verify_via_vite.py` 的下单金额抬到起送价以上、
  新增「低于起送价被拒」断言（顺带修了 `verify_via_vite.py` 把首页 HTML 当 JSON 解析的老 bug）
- 验收：新增 `shiguang-food-login/verify-min-order.mjs`，26 项全 PASS —— 后台真登录 → 改「巷子口牛肉面」
  25/0 → 33.5/2 → 接口回读确认落库 → 流水出现 → 改回；结算页 ¥12 低于起送 ¥25 被拦、起送降到 ¥10 后放行；
  多店 ¥12+¥60 提交被整体拦下且不生成订单、不清车；接口侧 `verify_features.py` 72/72、`verify_via_vite.py` 9/9；
  跑完已把库里的测试流水清掉、店铺值还原

## 5. 关键约定（改代码前务必看）

- **契约优先**：所有 `src/api/*.js` 的 `ENDPOINTS` 就是前后端契约，后端路径不要单方面改。
- **mock-first（代码层）**：`VITE_USE_MOCK !== 'false'` 时代码内部走本地 mock；`.env` 目前把它设成了 `false` 所以实际连真实后端。真实模式下后端失败会自动回退 mock（`*_FALLBACK_MOCK`），所以「后端挂了页面也不会白屏」。
- **Spring 路由顺序**：`/search/suggest` 必须声明在 `/{id}` **之前**，否则被路径变量吃掉。
- **统一返回**：`Result<T>{code,message,data}`，`code === 0` 成功；异常走 `BusinessException` + `GlobalExceptionHandler`。
- **购物车按店铺隔离**：同一店铺加购合并，下单后只清该店铺。
- **提交订单即支付（2026-11-20）**：所有结算（单店购物车 / 多店合并 / 再来一单）共用 `saveOrder()`，新单一落库就是
  `status=1 / 已支付`，结算按钮是「提交并支付」，详情时间线从「已支付」开始。`status=0` 只存在于历史订单，
  「待支付」筛选 / 「去支付」按钮仅为兼容老单保留（老单仍可 0→1 或 0→3）。验收脚本已按新口径更新。
- **下单只有一条路（2026-11-23）**：任何「下单 / 加入购物车 / 立即结算」都只写 `store/cart.js` 这一份车，
  没点结算就留在车里；**不要再加第二份草稿或第二种结算口径**（原来的 `store/buyNow.js` 就是这么被删掉的）。
- **起送价只有一个源（2026-11-23）**：`restaurant.min_order`，后台「起送价管理」直接改它，
  前台店铺页 + 结算页都按它拦单；`restaurant_min_order_log` 只是流水。别再建第二份起送价配置。
- **订单聊天**：一单一会话（`chat_conversation.order_id` 唯一），用户只能操作自己账号的会话；
  未读用 `user_unread` / `merchant_unread` 双向计数，拉消息即清零。前端 3~4 秒轮询，不用 WebSocket；
  后台删订单不级联删会话（保留沟通记录）。
- **下单必须有收货地址**：`orders.address / receiver_name / receiver_phone` 是**快照**（不是外键），
  用户改/删地址不影响历史订单；`resolveAddress()` 找不到地址就抛业务异常，前端据此提示。
  新增下单入口时记得带 `addressId`，或确认该账号有地址（后端会自动取默认地址）。
- **鉴权（2026-12-04 安全加固）**：除 `captcha/login/register/forgot/config`、`admin/login` 和 GET `/api/restaurants*`
  外全部接口要求 `Authorization: Bearer <token>`；`/api/admin/**` 额外要求 `ADMIN` 角色。
  限流 key 只用 `request.getRemoteAddr()`，**不读 X-Forwarded-For**（可伪造）。
  dev 保留 `admin123` 演示口令且后台免验证码；生产 profile 必须注入 DB/CORS 环境变量，后台登录强制图片验证码。
  退出调用 `POST /api/auth/logout` 让服务端 token 立即失效，前端本地有效期不得超过服务端 TTL。
  下单/资料写入等写操作失败一律抛出，**禁止回退 mock 假装成功**（读接口回退仍保留）。
- **唯一数据库文件**：`java-main2/shiguang_food.sql` 是数据库内容的唯一落点，内容为线上库原样 dump
  （不加工、不增删数据）。以后所有库结构/数据变更都直接改库并重新 dump 覆盖这个文件，**不另建备份或迁移 SQL**。
- **7 张 `admin_*` 快照表（Navicat 可见，仅此用途）**：`admin_nav` / `admin_search` / `admin_recommend` /
  `admin_dish` / `admin_dashboard_stat` / `admin_user` / `admin_order`，共 20 张表（真实业务 13 + 快照 7）。它们是为满足「后台各模块
  在 Navicat 里能看到数据表和数据」而建的**静态快照**，**不是后台实时数据源**——后台 CRUD 仍读写真实业务表
  （`category`/`dish`/`user`/`orders`/`admin_config`），切勿让后台去读写这些快照表，否则重蹈「改了前台无效」。
  真实表变化后重跑 `python sync_admin_snapshot_tables.py`（在 `java-main2/`）刷新快照，再重新 dump 覆盖 SQL 文件。
- **`user` 表新增字段**：`avatar / gender / phone / bio`；地址在 `user_address` 表（`is_default` 唯一默认）。

## 6. 剩余待办

**唯一清单在 `AI-CONTINUE.md` §8**（两份待办各自维护只会互相过期，2026-11-16 已合并）。

人看的一句话版本：功能已齐，剩下的都是"可选优化"——Toast 统一、
后台店铺公告、地址省市区级联、头像上传（接口鉴权已于 2026-12-04 完成安全加固，见 `AI-CONTINUE.md` §5/§8）。后台分类已在 2026-11-18 统一到真实 `category`
（level/path 由后端维护、有引用时拒绝删除，`verify_category_crud.py` 14 项全 PASS；
遗留表 `admin_category` 也已删除，现为 20 张表，含 7 张 `admin_*` 快照表、2 张聊天表与 1 张起送价流水表）。另外 `start-all.bat` 用的 `mvnw.cmd` 在本机有问题，
需要实测一次，不行就改成调 `restart_backend.py`。

## 7. 备份清单（重置系统前务必做）

| 要备份 | 内容 |
|---|---|
| 代码 | 整个 `D:\workSpace\ww\java-main2`（或 git commit + push） |
| 本文件 | `HANDOFF.md`（跟着项目走，别单独放桌面） |
| 数据库 | `mysqldump -uroot -p123456 --default-character-set=utf8mb4 shiguang_food > shiguang_food_backup.sql` |
| 前端环境变量 | `shiguang-food-login/.env`（**未入库**，`.gitignore` 里，清机前单独拷） |
| 不用备份 | `node_modules`、`target`、`dist`、`.m2` 缓存 |

> 历史 SQL 备份只保留 `shiguang_food.sql.bak_20261111_093451` 一份（其余 2026-11-16 已删，
> 需要旧版可从 git 历史 `git show <commit>:java-main2/xxx.sql` 取）。

## 8. 回来继续时，这样开口

```
接续任务：食光美食（外卖点单）全栈项目，代码在 D:\workSpace\ww\java-main2。
先读 D:\workSpace\ww\java-main2\HANDOFF.md 了解已完成内容和剩余待办，再开始做。
这次我想做：<第 6 节里挑一条，或你的新需求>
```

如果项目路径变了，把上面路径换成新路径即可。**记得先让我读 HANDOFF.md**，比口头复述快得多，也不会漏。
