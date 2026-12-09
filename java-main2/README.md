# 食光美食（外卖点单）

Spring Boot + Vue3 的外卖点单练习项目：注册登录、店铺与菜品、购物车（选中的菜先进车，再统一结算）、起送价门槛、收货地址、我的订单、订单聊天（用户 ↔ 商家）、后台管理（导航 / 搜索 / 推荐 / 菜品 / 店铺起送价 / 经营数据 / 用户 / 订单 / 客服）。提交订单即支付（新单直接是「已支付」）。店铺与菜品图片按名称一一对应（本地图库配图，无外链）。

## 项目结构

```
java-main2\
├─ springBootTest\          后端：Spring Boot 3.4.5 + MyBatis-Plus 3.5.9 + MySQL 8.0，端口 8081
├─ shiguang-food-login\     前端：Vue3 + Vite，端口 5173（/api 代理到 8081）
├─ shiguang_food.sql        数据库内容唯一文件（线上库原样 dump，20 张表 + 种子数据；
│                           含 DROP TABLE，重跑会清数据；不含 CREATE DATABASE，首次导入见 AI-CONTINUE.md §3。
│                           库有变更就重新 dump 覆盖本文件，不另建备份/迁移 SQL；
│                           其中 7 张 admin_* 表是 Navicat 可见快照表，见 HANDOFF.md §5）
├─ start-all.bat            一键启动（GBK 编码：检查数据库 → 起后端 → 起前端）
├─ stop-all.bat             一键停止前后端（MySQL 保持运行）
├─ HANDOFF.md               项目交接说明：做过什么、还剩什么（人读）
└─ AI-CONTINUE.md           接续卡：命令、接口契约、已知坑、待办（AI 助手先读这个）
```

## 快速开始

双击 `start-all.bat`，等待两个服务窗口就绪后访问（前后端默认只监听本机 `127.0.0.1`）：

- 前端页面：http://127.0.0.1:5173/#/login
- 后端接口：http://127.0.0.1:8081
- 需要局域网访问时不要改源码，用环境变量注入：前端 `VITE_LAN_HOST` / `VITE_BACKEND_HOST`，后端 `SERVER_ADDRESS=0.0.0.0`（详见 `AI-CONTINUE.md` §1）；首次放行 Windows 防火墙
- 测试账号：`demo` / `123456`（管理员 `admin` / `admin123`；数据库 root / 123456，库 `shiguang_food`）

首次启动会自动补齐前端依赖和后端编译产物，需要联网，耐心等几分钟。
脚本内部用 `mvnw.cmd` 起后端（已实测可用）；若一键启动失败，改用 `AI-CONTINUE.md` §3 的命令手动起。

## 鉴权接口（/api/auth）

| 接口 | 说明 |
|---|---|
| `POST /captcha` | 获取图片验证码 `{captchaId, image(base64)}` |
| `POST /register` | 注册，需带 `captchaId + captchaCode` |
| `POST /login` | 登录，同上 |
| `POST /forgot` | 找回密码（直接重置），同上 |

统一返回 `{code, message, data}`，`code === 0` 成功。账号 3-20 位字母/数字/下划线，密码 6-12 位。

> 鉴权：除验证码/登录/注册/改密和公开店铺浏览外，接口需带 `Authorization: Bearer <token>`；后台接口还需管理员令牌。
> dev 为方便演示保留 `www / admin123` 且后台免验证码；生产启动须设置 `DB_URL`、`DB_USERNAME`、`DB_PASSWORD`、
> `CORS_ALLOWED_ORIGINS`、`ADMIN_INIT_PASSWORD`（`--spring.profiles.active=prob`），后台登录强制图片验证码。

## 冒烟测试

```
python springBootTest\test_auth_api.py          # 自动用例（无需人工输入验证码）
python springBootTest\test_auth_api.py --login  # 追加真实登录（人工看图输验证码）
python springBootTest\verify_features.py        # 业务功能接口验收（脚本末尾给汇总）
```
