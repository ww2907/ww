## [09:45] - [图片]: 店铺图片按店名 70 家一一对应

- **需求**: 用户要求「店铺图片也根据店铺名字更改，先在图片库里面找，没有的再根据名字生成」（沿用 12-07 菜品按名字精确配图的做法）
- **文件**: `public/images/shop-*.webp` 新增 70 张独立文件（每张按店名从现有图库挑最贴切的图复制，slug=拼音+品类，便于后续逐张替换）；`src/utils/images.js` 新增 `SHOP_EXACT`（70 条）与 `exactShopPhoto()`，`photoFor()` 店铺优先走精确表，`imageSrc()` 对象形态先用 `restaurantName/shopName/name` 精确命中再拼接文本；`AI-CONTINUE.md`/`HANDOFF.md`/`README.md` 同步描述
- **决策**: 先在现有图库（84 张 dish-* + 46 张基础图 + 6 张通用 shop-*）里挑，70 家店全部找到贴切图，因此本轮**没有调用图片生成**（不产生额外积分，也避免用户明确反对的「AI 暗调写实照片」风格）；以后某家店图库确实没有贴切图时，按店名生成后直接覆盖同名 `shop-*.webp` 即可，无需改代码
- **验证**: 70 店名 → 70 唯一 slug → 70 个文件存在；Node 运行时 `shopImage()` 70/70 命中且 `suggestionImage` 店铺分支正确；70 个图片 URL 经 Vite dev 全部 200 image/*；`vite build` 通过；Chrome CDP 实测美食页 58 张卡片 58 张不同图、滚动加载后 0 破图 0 报错
- **映射清单**: 见项目根 `make_shop_images.py`（含 id/店名/来源图/新 slug 四列；重跑幂等，只是复制覆盖）
