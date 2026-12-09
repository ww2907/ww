"""Create one dedicated image file per shop, sourced from the existing image library."""
import os
import shutil

IMG_DIR = r"D:/workSpace/ww/java-main2/shiguang-food-login/public/images"

# (restaurant id, chinese name, source image in library, new shop slug)
MAPPING = [
    (1, '巷子口牛肉面', 'dish-beef-noodle', 'shop-xiangzikou-beef-noodle'),
    (2, '麦奇轻食沙拉', 'dish-chicken-salad', 'shop-maiqi-salad'),
    (3, '糖潮甜品铺', 'dish-souffle', 'shop-tangchao-dessert'),
    (4, '拾光咖啡', 'dish-pour-over', 'shop-shiguang-coffee'),
    (5, '老成都火锅', 'dish-hotpot', 'shop-laochengdu-hotpot'),
    (6, '脆脆炸鸡铺', 'dish-fried-chicken', 'shop-cuicui-fried-chicken'),
    (7, '阿婆云吞面', 'dish-wonton-soup', 'shop-apo-wonton'),
    (8, '莓日茶研', 'dish-strawberry-milk-tea', 'shop-meiri-tea'),
    (9, '老街口面馆', 'dish-dandan-noodle', 'shop-laojiekou-noodle'),
    (10, '小满面馆', 'dish-yangchun-noodle', 'shop-xiaoman-noodle'),
    (11, '见一面面馆', 'dish-pickled-noodle', 'shop-jian-yimian-noodle'),
    (12, '煮意面馆', 'dish-tomato-egg-noodle', 'shop-zhuyi-noodle'),
    (13, '汤先生面馆', 'dish-snow-veg-noodle', 'shop-tangxiansheng-noodle'),
    (14, '暖食面馆', 'dish-rib-noodle', 'shop-nuanshi-noodle'),
    (15, '晨光面馆', 'dish-scallion-noodle', 'shop-chenguang-noodle'),
    (16, '巷尾面馆', 'dish-oil-splashed-noodle', 'shop-xiangwei-noodle'),
    (17, '面香居面馆', 'dish-zhajiang-noodle', 'shop-mianxiangju-noodle'),
    (18, '北方味面馆', 'dish-beef-offal-noodle', 'shop-beifangwei-noodle'),
    (19, '饱饱快餐', 'dish-chicken-wrap', 'shop-baobao-fastfood'),
    (20, '大口快餐', 'dish-burger', 'shop-dakou-fastfood'),
    (21, '急急快餐', 'dish-mashed-potato', 'shop-jiji-fastfood'),
    (22, '饱嗝快餐', 'dish-chicken-rice', 'shop-baoge-fastfood'),
    (23, '快乐快餐', 'dish-chicken-nugget', 'shop-kuaile-fastfood'),
    (24, '薯叔快餐', 'dish-fries', 'shop-shushu-fastfood'),
    (25, '炸物快餐', 'dish-salt-crispy-chicken', 'shop-zhawu-fastfood'),
    (26, '饱了快餐', 'dish-chicken-wings', 'shop-baole-fastfood'),
    (27, '嗨吃快餐', 'dish-pizza', 'shop-haichi-fastfood'),
    (28, '速达快餐', 'dish-taco', 'shop-suda-fastfood'),
    (29, '汉堡侠快餐', 'dish-double-burger', 'shop-hanbaoxia-fastfood'),
    (30, '甜心甜品', 'dish-cupcake', 'shop-tianxin-dessert'),
    (31, '奶油甜品', 'dish-tiramisu', 'shop-naiyou-dessert'),
    (32, '莓好甜品', 'dish-mille-crepe', 'shop-meihao-dessert'),
    (33, '半糖甜品', 'dish-caramel-pudding', 'shop-bantang-dessert'),
    (34, '糯糯甜品', 'dish-daifuku', 'shop-nuonuo-dessert'),
    (35, '焙焙甜品', 'dish-apple-pie', 'shop-beibei-dessert'),
    (36, '小甜甜品', 'dish-donut', 'shop-xiaotian-dessert'),
    (37, '糖罐甜品', 'dish-butter-cookie', 'shop-tangguan-dessert'),
    (38, '芋见甜品', 'dish-taro-boba', 'shop-yujian-dessert'),
    (39, '暖糖甜品', 'dish-choco-lava', 'shop-nuantang-dessert'),
    (40, '半杯茶饮', 'dish-milk-tea', 'shop-banbei-tea'),
    (41, '柠夏茶饮', 'dish-lemon-cold-brew', 'shop-ningxia-tea'),
    (42, '椰岛茶饮', 'dish-coconut-water', 'shop-yedao-tea'),
    (43, '煮茶茶饮', 'dish-osmanthus-tea', 'shop-zhucha-tea'),
    (44, '鲜果茶饮', 'dish-grape-drink', 'shop-xianguo-tea'),
    (45, '慢茶茶饮', 'dish-jasmine-milk-tea', 'shop-mancha-tea'),
    (46, '青柚茶饮', 'dish-peach-oolong', 'shop-qingyou-tea'),
    (47, '茶叔茶饮', 'dish-osmanthus-latte', 'shop-chashu-tea'),
    (48, '一杯茶饮', 'dish-brown-sugar-boba', 'shop-yibei-tea'),
    (49, '柚见茶饮', 'dish-mango-pomelo', 'shop-youjian-tea'),
    (50, '甘露茶饮', 'mango-pomelo', 'shop-ganlu-tea'),
    (51, '绿野轻食', 'dish-kale-juice', 'shop-lvye-light'),
    (52, '轻氧轻食', 'dish-avocado-sandwich', 'shop-qingyang-light'),
    (53, '纤纤轻食', 'dish-greek-yogurt', 'shop-xianxian-light'),
    (54, '每日轻食', 'dish-pumpkin-soup', 'shop-meiri-light'),
    (55, '鲜野轻食', 'dish-salmon-salad', 'shop-xianye-light'),
    (56, '素拾轻食', 'dish-chickpea-salad', 'shop-sushi-light'),
    (57, '轻拌轻食', 'dish-veggie-wrap', 'shop-qingban-light'),
    (58, '藜麦轻食', 'dish-quinoa-bowl', 'shop-limai-light'),
    (59, '元气轻食', 'dish-energy-bowl', 'shop-yuanqi-light'),
    (60, '青蔬轻食', 'dish-teriyaki-wrap', 'shop-qingshu-light'),
    (61, '巴蜀火锅', 'dish-beef-slices', 'shop-bashu-hotpot'),
    (62, '椒麻火锅', 'dish-beef-aorta', 'shop-jiaoma-hotpot'),
    (63, '渝味火锅', 'dish-shrimp-paste', 'shop-yuwei-hotpot'),
    (64, '锅气火锅', 'dish-fried-pork', 'shop-guoqi-hotpot'),
    (65, '辣府火锅', 'dish-duck-intestine', 'shop-lafu-hotpot'),
    (66, '红汤火锅', 'dish-tofu-skin', 'shop-hongtang-hotpot'),
    (67, '沸腾火锅', 'dish-fishball-platter', 'shop-feiteng-hotpot'),
    (68, '渝记火锅', 'dish-veggie-platter', 'shop-yuji-hotpot'),
    (69, '椒香火锅', 'dish-wide-vermicelli', 'shop-jiaoxiang-hotpot'),
    (70, '蜀大火锅', 'dish-rice-cake', 'shop-shuda-hotpot'),
]

missing = [x for x in MAPPING if not os.path.isfile(os.path.join(IMG_DIR, x[2] + '.webp'))]
if missing:
    raise SystemExit('Missing source images: ' + str(missing))

slugs = [x[3] for x in MAPPING]
assert len(slugs) == len(set(slugs)) == 70, 'shop slugs must be 70 unique values'

for rid, name, src, slug in MAPPING:
    shutil.copyfile(os.path.join(IMG_DIR, src + '.webp'), os.path.join(IMG_DIR, slug + '.webp'))

print(f'Created {len(MAPPING)} shop images in {IMG_DIR}')
