## [15:46] - [安全加固]: 前后端鉴权与假成功漏洞修复

- **文件**: AuthInterceptor / AuthContext / AuthController / AdminService / AdminLoginRequest / application*.properties / AuthSecurityTest.java；前端 api/{auth,httpClient,order,profile,admin,food,restaurant}.js、store{,.admin}.js、views/AdminLoginView.vue、utils/images.js 等共 32 个文件
- **决策**: 范围限定安全加固；dev 保留 admin123 + 免验证码（自动化脚本需要），prod profile 强制 DB/CORS 环境变量与后台验证码；写操作禁止 mock 回退，读操作保留 fallback
- **验证**: Maven -o compile BUILD SUCCESS；AuthSecurityTest 3/3 PASS；vite build 通过；verify-cart-unified.mjs 26/26 PASS；py_compile 通过；DB 端到端未跑（本机无 MySQL CLI，后端未启动）

## [16:05] - [图片]: 店铺与菜品改为写实照片

- **文件**: public/images/*.webp（16 张，720×720，共 1.4MB）；utils/images.js；views/{HomeView,FoodView,RestaurantView}.vue；components/DishPopup.vue；AI-CONTINUE.md / HANDOFF.md
- **决策**: 用户选 16 张精简版（10 菜品 + 6 店铺），按名称/cat 关键词映射，哈希兜底；外链白名单不变；后台/购物车小图维持原尺寸以免破坏信息密度
- **验证**: 350 菜→10 图、70 店→6 图全覆盖；vite build 通过；Chrome CDP 实测 home 12/12、food 58/58、restaurant 7/7 图片加载，0 控制台错误；截图 outputs/food-images-{home,food,restaurant}.png

## [16:35] - [改版]: 图片换免费图库 + 按菜名精确匹配

- **用户反馈**: 上一轮 AI 生成的写实照片"太写实"，要免费图库里明亮鲜艳、看着有食欲的外卖菜单风，且图片要符合店铺/食品名字
- **决策**: 改用 Wikimedia Commons（含大量 Unsplash CC 授权图）按中文菜名取图，统一提亮 10%/增艳 28%/对比 6%/轻微暖调；按菜名精确匹配（约 40-60 张），删掉搜错的古籍/建筑图和旧 AI 图，拿不到的用同品类好图映射而非牛肉面硬兜底
- **文件**: public/images/*.webp（51 张，4.5MB）；src/utils/images.js 规则重写；AI-CONTINUE.md
- **验证**: 420 个映射 0 缺图、0 外链；vite build 通过；Chrome CDP 实测 home 12/12、food 58/58、restaurant 7/7 与甜品店 7/7 加载，0 报错；截图 outputs/gallery-{home,food,restaurant,dessert}.png
- **收尾**: 补芋泥图；把 13 张闲置图（盐酥鸡/鸡翅/鸡块/鲜切牛肉/糍粑/排骨面/阳春面/葱油面/酸奶/杨枝甘露/橙汁/塔可等）按菜名归位；发现 mille-cake 与 greek-yogurt 内容是补图时复制的牛肉面，重取真千层蛋糕与酸奶图。最终 52 张图全部被规则使用、420 映射 0 缺图，vite build 与 Chrome 实测通过。教训：兜底复制图内容会错配，必须核对图片实际内容而不只看文件名。
