package com.fenglin.springboottest.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.BusinessException;
import com.fenglin.springboottest.common.RateLimiter;
import com.fenglin.springboottest.common.TokenService;
import com.fenglin.springboottest.entity.*;
import com.fenglin.springboottest.mapper.*;
import com.fenglin.springboottest.vo.AdminDishVO;
import com.fenglin.springboottest.vo.UserAddressVO;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * 后台管理系统业务层：对接首页 6 大模块的真实数据（MySQL 库 shiguang_food）。
 *  - 导航 / 搜索 / 推荐三类配置以 JSON 存于 admin_config 表；
 *  - 分类 / 菜品 / 用户 / 订单为独立关系表；
 *  - 管理员账号存于 admin_account（BCrypt 加密），启动时空表则播种 admin/admin123；
 *  - 配置项为空时回退到与前端一致的默认值。
 */
@Service
public class AdminService implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminService.class);

    private final ObjectMapper objectMapper = new ObjectMapper();
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    private final AdminConfigMapper configMapper;
    private final DishMapper dishMapper;
    private final CategoryMapper bizCategoryMapper;
    private final RestaurantMapper restaurantMapper;
    private final AdminAccountMapper accountMapper;
    private final OrderMapper bizOrderMapper;
    private final OrderItemMapper orderItemMapper;
    private final UserMapper regUserMapper;
    private final UserAddressMapper addressMapper;
    private final UserProfileService profileService;
    /** 起送价调整流水（restaurant_min_order_log） */
    private final RestaurantMinOrderLogMapper minOrderLogMapper;
    private final TokenService tokenService;
    private final RateLimiter rateLimiter;
    private final CaptchaService captchaService;
    private final boolean loginCaptchaRequired;
    private final List<String> adminAllowedAccounts;
    private final String initAdminPassword;

    @Autowired
    public AdminService(AdminConfigMapper configMapper,
                        DishMapper dishMapper, CategoryMapper bizCategoryMapper, RestaurantMapper restaurantMapper,
                        AdminAccountMapper accountMapper,
                        OrderMapper bizOrderMapper, OrderItemMapper orderItemMapper, UserMapper regUserMapper,
                        UserAddressMapper addressMapper, UserProfileService profileService,
                        RestaurantMinOrderLogMapper minOrderLogMapper,
                        TokenService tokenService, RateLimiter rateLimiter, CaptchaService captchaService,
                        @Value("${admin.allowed-accounts:www}") String allowedAccounts,
                        @Value("${admin.init-password:}") String initAdminPassword,
                        @Value("${admin.login-captcha:true}") boolean loginCaptchaRequired) {
        this.configMapper = configMapper;
        this.dishMapper = dishMapper;
        this.bizCategoryMapper = bizCategoryMapper;
        this.restaurantMapper = restaurantMapper;
        this.accountMapper = accountMapper;
        this.bizOrderMapper = bizOrderMapper;
        this.orderItemMapper = orderItemMapper;
        this.regUserMapper = regUserMapper;
        this.addressMapper = addressMapper;
        this.profileService = profileService;
        this.minOrderLogMapper = minOrderLogMapper;
        this.tokenService = tokenService;
        this.rateLimiter = rateLimiter;
        this.captchaService = captchaService;
        this.loginCaptchaRequired = loginCaptchaRequired;
        this.adminAllowedAccounts = Arrays.stream(allowedAccounts.split(","))
                .map(String::trim).filter(s -> !s.isEmpty()).map(String::toLowerCase).toList();
        this.initAdminPassword = initAdminPassword == null ? "" : initAdminPassword.trim();
    }

    private static final String DEFAULT_PLACEHOLDER = "搜美食、搜好店，回车进入美食页…";
    private static final List<String> DEFAULT_HOTWORDS = Arrays.asList("牛肉面", "火锅", "轻食", "奶茶", "沙拉", "炸鸡");
    /** 后台表格统一使用的注册时间格式 */
    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    // ============ 登录（仅登录，无注册）============
    /**
     * 后台准入白名单由 admin.allowed-accounts 配置注入，不再硬编码在源码里。
     * 前端同名常量仅用于展示层体验，真正准入由服务端令牌角色决定。
     */
    private String adminAccount() {
        return adminAllowedAccounts.isEmpty() ? "" : adminAllowedAccounts.get(0);
    }

    /** 历史遗留的后台账号，启动时清理，避免绕过白名单 */
    private static final String LEGACY_ADMIN_ACCOUNT = "admin";

    /**
     * 后台登录：账号必须命中白名单，密码按以下顺序校验——
     *  1) 站点用户表 user 的密码（www 用自己的前台登录密码即可进后台）；
     *  2) 后台账号表 admin_account 的密码（默认 admin123）。
     * 任一命中即通过，避免白名单账号忘记前台密码时被彻底锁在后台之外。
     */
    public Map<String, Object> adminLogin(String account, String password, String captchaId, String captchaCode) {
        String acc = account == null ? "" : account.trim();
        if (!rateLimiter.tryAcquire("admin-login:" + AuthContext.clientIp() + ":" + acc, 10, 5 * 60 * 1000L)) {
            throw new BusinessException(429, "登录尝试过于频繁，请稍后再试");
        }
        if (!adminAllowedAccounts.contains(acc.toLowerCase())) {
            throw new BusinessException("该账号无后台管理权限");
        }
        if (password == null || password.isEmpty()) {
            throw new BusinessException("请输入密码");
        }
        // 生产环境后台登录同样要求一次性图片验证码，打断自动化爆破。
        if (loginCaptchaRequired) {
            captchaService.validate(captchaId, captchaCode);
        }

        boolean passed = false;

        // 1) 前台用户密码
        User user = regUserMapper.selectOne(new QueryWrapper<User>().eq("account", acc));
        if (user != null) {
            if (user.getStatus() != null && user.getStatus() == 0) {
                throw new BusinessException("该账号已被禁用");
            }
            if (user.getPassword() != null && encoder.matches(password, user.getPassword())) {
                passed = true;
            }
        }

        // 2) 后台账号密码
        if (!passed) {
            AdminAccount a = accountMapper.selectById(acc);
            if (a != null && a.getPassword() != null && encoder.matches(password, a.getPassword())) {
                passed = true;
            }
        }

        if (!passed) {
            throw new BusinessException("账号或密码错误");
        }

        Map<String, Object> r = new LinkedHashMap<>();
        r.put("account", acc);
        r.put("nickname", user == null || user.getNickname() == null ? acc : user.getNickname());
        r.put("token", tokenService.issue(acc, AuthContext.ROLE_ADMIN));
        r.put("expiresIn", tokenService.ttlSeconds());
        return r;
    }

    // ============ 配置读写（nav/search/recommend 以 JSON 存 admin_config）============
    private Map<String, Object> readJson(String key) {
        AdminConfig c = configMapper.selectById(key);
        if (c == null || c.getConfigValue() == null) return null;
        try {
            return objectMapper.readValue(c.getConfigValue(), new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            return new LinkedHashMap<>();
        }
    }

    private void writeJson(String key, Object obj) {
        try {
            String json = objectMapper.writeValueAsString(obj);
            AdminConfig existing = configMapper.selectById(key);
            AdminConfig c = new AdminConfig();
            c.setConfigKey(key);
            c.setConfigValue(json);
            if (existing == null) configMapper.insert(c);
            else configMapper.updateById(c);
        } catch (Exception e) {
            log.warn("配置序列化失败 key={}", key, e);
            throw new BusinessException("配置保存失败，请稍后重试");
        }
    }

    // ============ 1. 导航配置（顶部 + 底部）============
    public Map<String, Object> getNavConfig() {
        Map<String, Object> m = readJson("nav");
        return m != null ? m : defaultNav();
    }

    public void updateNavConfig(Map<String, Object> body) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("top", body.getOrDefault("top", new ArrayList<>()));
        m.put("bottom", body.getOrDefault("bottom", new ArrayList<>()));
        writeJson("nav", m);
    }

    // ============ 2. 搜索配置 ============
    public Map<String, Object> getSearchConfig() {
        Map<String, Object> m = readJson("search");
        if (m == null) {
            m = new LinkedHashMap<>();
            m.put("placeholder", DEFAULT_PLACEHOLDER);
            m.put("hotwords", DEFAULT_HOTWORDS);
        }
        return m;
    }

    public void updateSearchConfig(Map<String, Object> body) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("placeholder", body.get("placeholder"));
        m.put("hotwords", body.get("hotwords"));
        writeJson("search", m);
    }

    // ============ 3. 推荐配置 ============
    public Map<String, Object> getRecommend() {
        Map<String, Object> m = readJson("recommend");
        if (m == null) {
            m = new LinkedHashMap<>();
            m.put("ids", new ArrayList<>());
        }
        return m;
    }

    public void updateRecommend(List<?> ids) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("ids", ids);
        writeJson("recommend", m);
    }

    // ============ 4. 分类（真实 category 表：后台编辑即时影响前台搜索）============
    /**
     * 分类列表（扁平，含 level / path / icon / enabled）。
     * 2026-11-16 之前读写的是 admin_category 镜像表，而前台分类树与搜索读 category，
     * 后台改名/新增分类对顾客端完全无效；现在两边同一张表。
     */
    public List<Category> listCategories() {
        return bizCategoryMapper.selectList(new QueryWrapper<Category>()
                .orderByAsc("level").orderByAsc("parent_id").orderByAsc("sort_order").orderByAsc("id"));
    }

    /**
     * 新增 / 编辑分类。
     * level 与 path（物化路径 /1/2/8/）由后端维护，不接受前端传值——
     * 分级搜索靠 path LIKE 取子树，一旦写错整棵子树的筛选就全歪。
     */
    @Transactional(rollbackFor = Exception.class)
    public void saveCategory(Category cat) {
        if (cat == null) {
            throw new BusinessException("缺少分类信息");
        }
        String name = cat.getName() == null ? "" : cat.getName().trim();
        if (name.isEmpty()) {
            throw new BusinessException("分类名称不能为空");
        }
        if (name.length() > 32) {
            throw new BusinessException("分类名称不能超过 32 个字");
        }
        Long parentId = (cat.getParentId() == null || cat.getParentId() < 0) ? 0L : cat.getParentId();
        if (cat.getId() == null) {
            insertCategory(name, parentId, cat);
        } else {
            updateCategory(cat.getId(), name, parentId, cat);
        }
    }

    private void insertCategory(String name, Long parentId, Category form) {
        Category parent = parentId == 0 ? null : bizCategoryMapper.selectById(parentId);
        if (parentId != 0 && parent == null) {
            throw new BusinessException(404, "父分类不存在");
        }
        if (parent != null && parent.getLevel() != null && parent.getLevel() >= 3) {
            throw new BusinessException("最多支持三级分类，不能在三级分类下再建子分类");
        }
        Category c = new Category();
        c.setName(uniqueCategoryName(parentId, name, null));
        c.setParentId(parentId);
        c.setSortOrder(form.getSortOrder() == null ? 0 : form.getSortOrder());
        c.setIcon(form.getIcon() == null ? "" : form.getIcon());
        c.setEnabled(1);
        c.setLevel(parent == null ? 1 : parent.getLevel() + 1);
        c.setPath("/");   // 占位，自增 id 拿到后再写真实路径
        bizCategoryMapper.insert(c);
        c.setPath(categoryPath(parent, c.getId()));
        bizCategoryMapper.updateById(c);
    }

    private void updateCategory(Long id, String name, Long parentId, Category form) {
        Category exist = bizCategoryMapper.selectById(id);
        if (exist == null) {
            throw new BusinessException(404, "分类不存在");
        }
        if (id.equals(parentId)) {
            throw new BusinessException("不能把分类挂到自己下面");
        }
        Category parent = parentId == 0 ? null : bizCategoryMapper.selectById(parentId);
        if (parentId != 0 && parent == null) {
            throw new BusinessException(404, "父分类不存在");
        }
        String oldPath = exist.getPath() == null ? "" : exist.getPath();
        // 不能挂到自己的子孙下面（否则父子成环、path 自包含）
        if (parent != null && !oldPath.isEmpty() && parent.getPath() != null
                && parent.getPath().startsWith(oldPath)) {
            throw new BusinessException("不能把分类挂到它自己的子分类下面");
        }
        int oldLevel = exist.getLevel() == null ? 1 : exist.getLevel();
        int newLevel = parent == null ? 1 : (parent.getLevel() == null ? 1 : parent.getLevel()) + 1;
        // 移动时整棵子树都会跟着降/升层，最深的那个子孙也不能超过三级
        int childDepth = maxChildDepth(oldPath, oldLevel);
        if (newLevel + childDepth > 3) {
            throw new BusinessException("移动后子分类会超过三级，请先整理它的子分类");
        }

        String newPath = categoryPath(parent, id);
        exist.setName(uniqueCategoryName(parentId, name, id));
        exist.setParentId(parentId);
        exist.setLevel(newLevel);
        exist.setPath(newPath);
        if (form.getSortOrder() != null) {
            exist.setSortOrder(form.getSortOrder());
        }
        if (form.getIcon() != null) {
            exist.setIcon(form.getIcon());
        }
        if (form.getEnabled() != null) {
            exist.setEnabled(form.getEnabled() == 0 ? 0 : 1);
        }
        bizCategoryMapper.updateById(exist);

        // 换了父节点：子孙的 path 前缀与 level 要一起挪
        if (!oldPath.isEmpty() && !newPath.equals(oldPath)) {
            List<Category> descendants = bizCategoryMapper.selectList(
                    new QueryWrapper<Category>().likeRight("path", oldPath).ne("id", id));
            int delta = newLevel - oldLevel;
            for (Category d : descendants) {
                String p = d.getPath() == null ? "" : d.getPath();
                if (!p.startsWith(oldPath)) {
                    continue;
                }
                d.setPath(newPath + p.substring(oldPath.length()));
                if (d.getLevel() != null) {
                    d.setLevel(d.getLevel() + delta);
                }
                bizCategoryMapper.updateById(d);
            }
        }
    }

    /**
     * 删除分类：子分类 / 菜品 / 店铺还挂着就不让删。
     * 以前是无条件 deleteById，删掉一个二级分类会让子树和菜品变成孤儿，前台筛选直接空掉。
     */
    @Transactional(rollbackFor = Exception.class)
    public void removeCategory(Long id) {
        if (id == null) {
            throw new BusinessException("缺少分类 id");
        }
        Category c = bizCategoryMapper.selectById(id);
        if (c == null) {
            throw new BusinessException(404, "分类不存在");
        }
        long children = bizCategoryMapper.selectCount(new QueryWrapper<Category>().eq("parent_id", id));
        if (children > 0) {
            throw new BusinessException("该分类下还有 " + children + " 个子分类，请先删除子分类");
        }
        long dishes = dishMapper.selectCount(new QueryWrapper<Dish>().eq("category_id", id));
        if (dishes > 0) {
            throw new BusinessException("该分类下还有 " + dishes + " 道菜品，请先把菜品移到别的分类");
        }
        long stores = restaurantMapper.selectCount(new QueryWrapper<Restaurant>().eq("category_id", id));
        if (stores > 0) {
            throw new BusinessException("该分类下还有 " + stores + " 家店铺，不能删除");
        }
        bizCategoryMapper.deleteById(id);
    }

    /** 物化路径：父路径 + 自身 id + '/'；顶级为 /id/ */
    private String categoryPath(Category parent, Long id) {
        String base = (parent == null || parent.getPath() == null) ? "/" : parent.getPath();
        return base + id + "/";
    }

    /** 同层级下重名会自动加序号（category 表有 uk_cat_parent_name 唯一键，重名会直接报 SQL 错） */
    private String uniqueCategoryName(Long parentId, String name, Long excludeId) {
        String candidate = name;
        int n = 2;
        while (true) {
            QueryWrapper<Category> qw = new QueryWrapper<Category>()
                    .eq("parent_id", parentId).eq("name", candidate);
            if (excludeId != null) {
                qw.ne("id", excludeId);
            }
            if (bizCategoryMapper.selectCount(qw) == 0) {
                return candidate;
            }
            // category.name 是 varchar(32)，自动编号后缀不能把候选名撑爆
            String suffix = " " + n;
            String base = name.length() + suffix.length() > 32
                    ? name.substring(0, 32 - suffix.length()) : name;
            candidate = base + suffix;
            if (++n > 99) {
                throw new BusinessException("同名分类太多了，换个名字吧");
            }
        }
    }

    /** 子树最深比自身低几级（自身=0，只有子=1，有孙=2） */
    private int maxChildDepth(String selfPath, int selfLevel) {
        if (selfPath == null || selfPath.isEmpty()) {
            return 0;
        }
        List<Category> descendants = bizCategoryMapper.selectList(
                new QueryWrapper<Category>().select("id", "level").likeRight("path", selfPath));
        int max = selfLevel;
        for (Category d : descendants) {
            if (d.getLevel() != null && d.getLevel() > max) {
                max = d.getLevel();
            }
        }
        return max - selfLevel;
    }

    // ============ 5. 菜品（真实 dish 表，按店铺隔离）============
    /**
     * 店铺下拉：后台「菜品管理 / 价格管理」都先选一家店再看菜。
     * 只返回 id + name，70 条量级不需要分页。
     */
    public List<Map<String, Object>> listRestaurantOptions() {
        List<Restaurant> stores = restaurantMapper.selectList(
                new QueryWrapper<Restaurant>().select("id", "name").orderByAsc("id"));
        List<Map<String, Object>> out = new ArrayList<>();
        for (Restaurant r : stores) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", r.getId());
            m.put("name", r.getName());
            out.add(m);
        }
        return out;
    }

    // ============ 5.1 店铺起送价 / 配送费（后台「起送价管理」）============
    /**
     * 店铺起送价列表：后台「起送价管理」页面用。
     * 数据源就是 restaurant 表的 min_order / delivery_fee，改动会立刻影响前台店铺页的
     * 「还差 ¥x 起送」判断，不需要额外同步。
     */
    public List<Map<String, Object>> listRestaurantDeliveryRules() {
        List<Restaurant> stores = restaurantMapper.selectList(
                new QueryWrapper<Restaurant>().orderByAsc("id"));
        List<Map<String, Object>> out = new ArrayList<>();
        for (Restaurant r : stores) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", r.getId());
            m.put("name", r.getName());
            m.put("emoji", nvl(r.getEmoji()));
            // 图片与基础资料：后台「店铺管理」除了起送价，还要能改店名 / 门头图 / 简介 / 分类
            m.put("image", nvl(r.getImage()));
            m.put("cat", nvl(r.getCat()));
            m.put("categoryId", r.getCategoryId() == null ? 0 : r.getCategoryId());
            m.put("desc", nvl(r.getDescription()));
            m.put("tags", nvl(r.getTags()));
            m.put("sort", r.getSort() == null ? 0 : r.getSort());
            m.put("rating", r.getRating() == null ? BigDecimal.ZERO : r.getRating());
            m.put("distance", nvl(r.getDistance()));
            m.put("minOrder", r.getMinOrder() == null ? BigDecimal.ZERO : r.getMinOrder());
            m.put("deliveryFee", r.getDeliveryFee() == null ? BigDecimal.ZERO : r.getDeliveryFee());
            m.put("eta", nvl(r.getEta()));
            m.put("openStatus", r.getOpenStatus() == null ? 1 : r.getOpenStatus());
            out.add(m);
        }
        return out;
    }

    /**
     * 新增 / 编辑店铺（写 restaurant 表）。
     *
     * <p>后台「店铺管理」的完整增删改查入口：name 必填，image / 简介 / 分类 / 评分 / 起送价等
     * 缺省时保持原值（新增时用表默认值），因此同一个接口既能整体保存，也能只改一两个字段。</p>
     *
     * <p>店铺是前台首页、搜索、店铺页的唯一数据源，改完立刻生效，不需要额外同步。</p>
     */
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> saveRestaurant(Map<String, Object> body) {
        if (body == null) {
            throw new BusinessException("缺少店铺信息");
        }
        Object idRaw = body.get("id");
        Long id = null;
        if (idRaw != null && !String.valueOf(idRaw).trim().isEmpty()) {
            try {
                id = Long.valueOf(String.valueOf(idRaw).trim());
            } catch (NumberFormatException e) {
                throw new BusinessException("店铺 id 格式不正确");
            }
        }

        Restaurant r;
        boolean isNew = (id == null);
        if (isNew) {
            r = new Restaurant();
        } else {
            r = restaurantMapper.selectById(id);
            if (r == null) {
                throw new BusinessException(404, "店铺不存在（id=" + id + "）");
            }
        }

        String name = strOrNull(body.get("name"));
        if (name == null || name.isEmpty()) {
            throw new BusinessException("店铺名称不能为空");
        }
        if (name.length() > 32) {
            throw new BusinessException("店铺名称最多 32 个字");
        }
        r.setName(name);

        if (body.containsKey("image")) {
            String image = strOrNull(body.get("image"));
            if (image != null && image.length() > 255) {
                throw new BusinessException("图片地址过长（最多 255 字符）");
            }
            r.setImage(image == null ? "" : image);
        } else if (isNew) {
            r.setImage("");
        }

        if (body.containsKey("emoji")) {
            r.setEmoji(strOrNull(body.get("emoji")));
        }

        if (body.containsKey("cat")) {
            String cat = strOrNull(body.get("cat"));
            if (cat != null && cat.length() > 16) {
                throw new BusinessException("分类名称最多 16 个字");
            }
            r.setCat(cat);
        }

        if (body.containsKey("categoryId")) {
            String cid = strOrNull(body.get("categoryId"));
            r.setCategoryId(cid == null || cid.isEmpty() ? 0L : Long.valueOf(cid));
        }

        if (body.containsKey("desc") || body.containsKey("description")) {
            Object raw = body.containsKey("desc") ? body.get("desc") : body.get("description");
            String desc = strOrNull(raw);
            if (desc != null && desc.length() > 200) {
                throw new BusinessException("店铺简介最多 200 个字");
            }
            r.setDescription(desc == null ? "" : desc);
        }

        if (body.containsKey("tags")) {
            r.setTags(joinTags(body.get("tags")));
        }

        if (body.containsKey("sort")) {
            r.setSort(parseIntOrDefault(body.get("sort"), r.getSort() == null ? 0 : r.getSort(), "排序"));
        }

        if (body.containsKey("rating")) {
            String ratingText = strOrNull(body.get("rating"));
            if (ratingText != null) {
                BigDecimal rating;
                try {
                    rating = new BigDecimal(ratingText);
                } catch (NumberFormatException e) {
                    throw new BusinessException("评分格式不正确，请填 0 ~ 5 的数字");
                }
                if (rating.compareTo(BigDecimal.ZERO) < 0 || rating.compareTo(new BigDecimal("5")) > 0) {
                    throw new BusinessException("评分需在 0 ~ 5 之间");
                }
                r.setRating(rating.setScale(1, RoundingMode.HALF_UP));
            }
        }

        if (body.containsKey("distance")) {
            String distance = strOrNull(body.get("distance"));
            if (distance != null && distance.length() > 16) {
                throw new BusinessException("距离文案最多 16 个字");
            }
            r.setDistance(distance == null ? "" : distance);
        }

        if (body.containsKey("minOrder")) {
            r.setMinOrder(parseAdminMoney(body.get("minOrder"), "起送价", new BigDecimal("999"))
                    .setScale(2, RoundingMode.HALF_UP));
        } else if (isNew) {
            r.setMinOrder(new BigDecimal("20.00"));
        }

        if (body.containsKey("deliveryFee")) {
            r.setDeliveryFee(parseAdminMoney(body.get("deliveryFee"), "配送费", new BigDecimal("99"))
                    .setScale(2, RoundingMode.HALF_UP));
        } else if (isNew) {
            r.setDeliveryFee(BigDecimal.ZERO);
        }

        if (body.containsKey("eta")) {
            String eta = strOrNull(body.get("eta"));
            if (eta != null && eta.length() > 16) {
                throw new BusinessException("送达时间文案最多 16 个字");
            }
            r.setEta(eta == null ? "" : eta);
        } else if (isNew) {
            r.setEta("30分钟");
        }

        if (body.containsKey("openStatus")) {
            int v = parseIntOrDefault(body.get("openStatus"), 1, "营业状态");
            if (v != 0 && v != 1) {
                throw new BusinessException("营业状态只能是 1（营业中）或 0（已打烊）");
            }
            r.setOpenStatus(v);
        } else if (isNew) {
            r.setOpenStatus(1);
        }

        if (isNew) {
            restaurantMapper.insert(r);
        } else {
            restaurantMapper.updateById(r);
        }

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("id", r.getId());
        out.put("name", r.getName());
        out.put("image", nvl(r.getImage()));
        return out;
    }

    /**
     * 删除店铺：连带清掉店内菜品（dish.restaurant_id），避免留下孤儿菜。
     * 订单表里存的是 restaurant_name 快照、且无外键，历史订单不受影响。
     */
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> removeRestaurant(Long id) {
        if (id == null) {
            throw new BusinessException("缺少店铺 id");
        }
        Restaurant store = restaurantMapper.selectById(id);
        if (store == null) {
            throw new BusinessException(404, "店铺不存在");
        }
        int dishCount = dishMapper.delete(new QueryWrapper<Dish>().eq("restaurant_id", id));
        restaurantMapper.deleteById(id);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("id", id);
        out.put("name", store.getName());
        out.put("removedDishes", dishCount);
        return out;
    }

    /** 后台表单里的字符串字段：空白统一转 null，避免 " " 被当成有效值写库 */
    private String strOrNull(Object v) {
        if (v == null) {
            return null;
        }
        String s = String.valueOf(v).trim();
        return s.isEmpty() ? null : s;
    }

    /** 标签既接受 "a,b" 字符串，也接受 ["a","b"] 数组，统一存成逗号分隔 */
    private String joinTags(Object v) {
        if (v == null) {
            return "";
        }
        if (v instanceof Collection) {
            StringBuilder sb = new StringBuilder();
            for (Object o : (Collection<?>) v) {
                String s = strOrNull(o);
                if (s == null) {
                    continue;
                }
                if (sb.length() > 0) {
                    sb.append(',');
                }
                sb.append(s);
            }
            return sb.toString();
        }
        return String.valueOf(v).trim();
    }

    private int parseIntOrDefault(Object v, int fallback, String label) {
        if (v == null || String.valueOf(v).trim().isEmpty()) {
            return fallback;
        }
        try {
            return Integer.parseInt(String.valueOf(v).trim());
        } catch (NumberFormatException e) {
            throw new BusinessException(label + "必须是整数");
        }
    }

    /**
     * 改一家店的起送价 / 配送费（可选同时改营业状态、送达时间），并写一条调整流水。
     * 参数缺省表示「这一项不动」，所以前端只传起送价也能用。
     */
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> updateRestaurantDelivery(Long id, Map<String, Object> body) {
        if (id == null) {
            throw new BusinessException("缺少店铺 id");
        }
        Restaurant store = restaurantMapper.selectById(id);
        if (store == null) {
            throw new BusinessException(404, "店铺不存在");
        }
        if (body == null) {
            body = new HashMap<>();
        }

        BigDecimal oldMinOrder = store.getMinOrder();
        BigDecimal oldDeliveryFee = store.getDeliveryFee();

        BigDecimal newMinOrder = body.get("minOrder") == null
                ? oldMinOrder : parseAdminMoney(body.get("minOrder"), "起送价", new BigDecimal("999"));
        BigDecimal newDeliveryFee = body.get("deliveryFee") == null
                ? oldDeliveryFee : parseAdminMoney(body.get("deliveryFee"), "配送费", new BigDecimal("99"));

        Object openStatus = body.get("openStatus");
        Integer newOpenStatus = store.getOpenStatus();
        if (openStatus != null) {
            int v = Integer.parseInt(String.valueOf(openStatus).trim());
            if (v != 0 && v != 1) {
                throw new BusinessException("营业状态只能是 1（营业中）或 0（已打烊）");
            }
            newOpenStatus = v;
        }

        Object eta = body.get("eta");
        String newEta = store.getEta();
        if (eta != null) {
            newEta = String.valueOf(eta).trim();
            if (newEta.length() > 16) {
                throw new BusinessException("送达时间文案太长（最多 16 个字）");
            }
        }

        store.setMinOrder(newMinOrder);
        store.setDeliveryFee(newDeliveryFee);
        store.setOpenStatus(newOpenStatus);
        store.setEta(newEta);
        restaurantMapper.updateById(store);

        // 只有金额真变了才记流水，避免点一次「保存」就刷一条无意义的记录
        boolean changed = !moneyEquals(oldMinOrder, newMinOrder) || !moneyEquals(oldDeliveryFee, newDeliveryFee);
        if (changed) {
            RestaurantMinOrderLog log = new RestaurantMinOrderLog();
            log.setRestaurantId(store.getId());
            log.setRestaurantName(nvl(store.getName()));
            log.setOldMinOrder(oldMinOrder);
            log.setNewMinOrder(newMinOrder);
            log.setOldDeliveryFee(oldDeliveryFee);
            log.setNewDeliveryFee(newDeliveryFee);
            log.setOperator(nvl(String.valueOf(body.getOrDefault("operator", "admin"))).trim());
            log.setCreatedAt(LocalDateTime.now());
            minOrderLogMapper.insert(log);
        }

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("id", store.getId());
        out.put("name", store.getName());
        out.put("minOrder", newMinOrder);
        out.put("deliveryFee", newDeliveryFee);
        out.put("eta", nvl(newEta));
        out.put("openStatus", newOpenStatus);
        out.put("logged", changed);
        return out;
    }

    /** 最近 N 条起送价调整记录（默认 20，最多 100） */
    public List<Map<String, Object>> listMinOrderLogs(Integer limit) {
        int n = (limit == null || limit <= 0) ? 20 : Math.min(limit, 100);
        List<RestaurantMinOrderLog> logs = minOrderLogMapper.selectList(
                new QueryWrapper<RestaurantMinOrderLog>().orderByDesc("id").last("LIMIT " + n));
        List<Map<String, Object>> out = new ArrayList<>();
        for (RestaurantMinOrderLog l : logs) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", l.getId());
            m.put("restaurantId", l.getRestaurantId());
            m.put("restaurantName", nvl(l.getRestaurantName()));
            m.put("oldMinOrder", l.getOldMinOrder());
            m.put("newMinOrder", l.getNewMinOrder());
            m.put("oldDeliveryFee", l.getOldDeliveryFee());
            m.put("newDeliveryFee", l.getNewDeliveryFee());
            m.put("operator", nvl(l.getOperator()));
            m.put("createdAt", l.getCreatedAt() == null ? "" : TIME_FMT.format(l.getCreatedAt()));
            out.add(m);
        }
        return out;
    }

    /** 后台金额入参校验：允许 0（=不设起送门槛），两位小数，超出上限直接拒绝 */
    private BigDecimal parseAdminMoney(Object raw, String label, BigDecimal max) {
        if (raw == null || String.valueOf(raw).trim().isEmpty()) {
            throw new BusinessException("请填写" + label);
        }
        BigDecimal v;
        try {
            v = new BigDecimal(String.valueOf(raw).trim());
        } catch (NumberFormatException e) {
            throw new BusinessException(label + "格式不正确，请填数字");
        }
        if (v.compareTo(BigDecimal.ZERO) < 0) {
            throw new BusinessException(label + "不能是负数");
        }
        if (v.compareTo(max) > 0) {
            throw new BusinessException(label + "不能超过 " + max.stripTrailingZeros().toPlainString() + " 元");
        }
        return v.setScale(2, RoundingMode.HALF_UP);
    }

    private boolean moneyEquals(BigDecimal a, BigDecimal b) {
        BigDecimal x = a == null ? BigDecimal.ZERO : a;
        BigDecimal y = b == null ? BigDecimal.ZERO : b;
        return x.setScale(2, RoundingMode.HALF_UP).compareTo(y.setScale(2, RoundingMode.HALF_UP)) == 0;
    }

    /** 未指定店铺时默认落到 id 最小的那家，保证后台页面一打开就有数据 */
    public Long resolveRestaurantId(Long restaurantId) {        if (restaurantId != null && restaurantId > 0) {
            return restaurantId;
        }
        Restaurant first = restaurantMapper.selectOne(
                new QueryWrapper<Restaurant>().select("id").orderByAsc("id").last("LIMIT 1"));
        return first == null ? null : first.getId();
    }

    /**
     * 某家店的菜品列表（后台视图）。
     * 2026-11-16 之前这里读的是已删除的 admin_dish 表（10 条演示数据），
     * 与前台 dish 表（350 条）完全脱节，后台改价对前台无效；现在两边同一张表。
     */
    public List<AdminDishVO> listDishes(Long restaurantId) {
        Long rid = resolveRestaurantId(restaurantId);
        if (rid == null) {
            return new ArrayList<>();
        }
        List<Dish> dishes = dishMapper.selectList(new QueryWrapper<Dish>()
                .eq("restaurant_id", rid).orderByAsc("sort").orderByAsc("id"));
        if (dishes.isEmpty()) {
            return new ArrayList<>();
        }
        Restaurant store = restaurantMapper.selectById(rid);
        String storeName = store == null ? "" : nvl(store.getName());
        Map<Long, String> catNames = categoryNameMap();
        List<AdminDishVO> out = new ArrayList<>();
        for (Dish d : dishes) {
            AdminDishVO vo = new AdminDishVO();
            vo.setId(d.getId());
            vo.setRestaurantId(d.getRestaurantId());
            vo.setRestaurantName(storeName);
            vo.setName(d.getName());
            vo.setPrice(d.getPrice());
            vo.setEmoji(d.getEmoji());
            vo.setImage(d.getImage());
            vo.setCategoryId(d.getCategoryId());
            vo.setCategoryName(catNames.getOrDefault(d.getCategoryId(), "未分类"));
            vo.setDescription(d.getDescription());
            vo.setSort(d.getSort());
            vo.setEnabled(d.getEnabled() == null ? 1 : d.getEnabled());
            out.add(vo);
        }
        return out;
    }

    /** 三级分类 id → 名称（菜品表格里显示分类名用） */
    private Map<Long, String> categoryNameMap() {
        Map<Long, String> m = new HashMap<>();
        for (Category c : bizCategoryMapper.selectList(
                new QueryWrapper<Category>().select("id", "name"))) {
            m.put(c.getId(), c.getName());
        }
        return m;
    }

    /**
     * 新增 / 编辑菜品（写 dish 表）。
     * 新增必须带店铺（dish.restaurant_id 是 NOT NULL），编辑时店铺不允许改。
     */
    public void saveDish(AdminDishVO vo) {
        if (vo == null) {
            throw new BusinessException("缺少菜品信息");
        }
        if (vo.getName() == null || vo.getName().trim().isEmpty()) {
            throw new BusinessException("菜品名称不能为空");
        }
        Dish d = new Dish();
        d.setId(vo.getId());
        d.setName(vo.getName().trim());
        d.setPrice(vo.getPrice() == null ? BigDecimal.ZERO : vo.getPrice().setScale(2, RoundingMode.HALF_UP));
        d.setEmoji(vo.getEmoji());
        if (vo.getImage() != null) {
            String image = vo.getImage().trim();
            if (image.length() > 255) {
                throw new BusinessException("图片地址过长（最多 255 字符）");
            }
            // 传空串表示「清空自定义图，回到按菜名自动配图」
            d.setImage(image);
        }
        d.setCategoryId(vo.getCategoryId());
        d.setDescription(vo.getDescription());
        d.setSort(vo.getSort());
        if (vo.getEnabled() != null) {
            d.setEnabled(vo.getEnabled() == 0 ? 0 : 1);
        }

        if (vo.getId() == null) {
            Long rid = resolveRestaurantId(vo.getRestaurantId());
            if (rid == null) {
                throw new BusinessException("请先选择店铺，再新增菜品");
            }
            d.setRestaurantId(rid);
            dishMapper.insert(d);
        } else {
            if (dishMapper.selectById(vo.getId()) == null) {
                throw new BusinessException(404, "菜品不存在（id=" + vo.getId() + "）");
            }
            dishMapper.updateById(d);
        }
    }

    public void removeDish(Long id) {
        if (id == null) {
            throw new BusinessException("缺少菜品 id");
        }
        dishMapper.deleteById(id);
    }

    // ============ 8. 价格（数字管理）============
    /** 单条改价：价格四舍五入 2 位、不允许为负 */
    public void updateDishPrice(Long id, BigDecimal price) {
        Dish d = dishMapper.selectById(id);
        if (d == null) throw new BusinessException("菜品不存在（id=" + id + "）");
        if (price == null || price.compareTo(BigDecimal.ZERO) < 0) {
            throw new BusinessException("价格不能为负数");
        }
        d.setPrice(price.setScale(2, RoundingMode.HALF_UP));
        dishMapper.updateById(d);
    }

    /**
     * 批量改价：
     *  - mode = "rate"：现价 × value（系数须 > 0）
     *  - mode = "add" ：现价 + value（可负）
     *  - mode = "set" ：统一设为 value
     * 返回实际改动的菜品数。
     */
    public int batchUpdatePrice(String mode, BigDecimal value, List<Long> ids) {
        if (ids == null || ids.isEmpty()) throw new BusinessException("请至少选择一个菜品");
        if (value == null) throw new BusinessException("请输入调整数值");
        if (!List.of("rate", "add", "set").contains(mode)) {
            throw new BusinessException("未知的批量调整方式：" + mode);
        }
        if ("rate".equals(mode) && value.compareTo(BigDecimal.ZERO) <= 0) {
            throw new BusinessException("百分比系数必须大于 0");
        }
        List<Dish> dishes = dishMapper.selectBatchIds(ids);
        int n = 0;
        for (Dish d : dishes) {
            BigDecimal base = d.getPrice() == null ? BigDecimal.ZERO : d.getPrice();
            BigDecimal np;
            if ("rate".equals(mode)) np = base.multiply(value);
            else if ("add".equals(mode)) np = base.add(value);
            else np = value;
            np = np.setScale(2, RoundingMode.HALF_UP);
            if (np.compareTo(BigDecimal.ZERO) < 0) np = BigDecimal.ZERO;
            d.setPrice(np);
            dishMapper.updateById(d);
            n++;
        }
        return n;
    }

    // ============ 9. 数字管理 · 经营数据看板 ============
    /**
     * 聚合后台「数字管理」所需的全部经营指标，全部来自 MySQL 库 shiguang_food：
     *  - overview：累计订单、营业额(GMV)、注册用户、菜品总数、在售菜品、分类数、今日订单、今日营业额
     *  - categoryDist：各分类下的菜品数与价格合计
     *  - priceDist：价格区间分布（固定 0-15/15-25/25-35/35-50/50+ 五档，缺失补 0）
     *  - orderTrend：近 14 天（含今日）订单数与营业额，缺数据的日期补 0
     *  - topDishes：热销菜品 Top5（按累计点购数量）
     */
    public Map<String, Object> getDashboardStats() {
        Map<String, Object> overview = new LinkedHashMap<>();
        overview.put("orderTotal", bizOrderMapper.countOrders());
        overview.put("gmv", bizOrderMapper.sumGmv());
        overview.put("userTotal", regUserMapper.countUsers());
        overview.put("dishTotal", dishMapper.selectCount(null));
        overview.put("dishOnSale", dishMapper.countOnSale());
        overview.put("categoryTotal", bizCategoryMapper.selectCount(null));
        overview.put("todayOrder", bizOrderMapper.countTodayOrders());
        overview.put("todayGmv", bizOrderMapper.sumTodayGmv());

        // 分类分布
        List<Map<String, Object>> categoryDist = dishMapper.dishByCategory();

        // 价格区间分布：固定顺序，DB 缺档补 0
        List<Map<String, Object>> priceRaw = dishMapper.priceDistribution();
        Map<String, Integer> prMap = new LinkedHashMap<>();
        for (Map<String, Object> m : priceRaw) {
            prMap.put(String.valueOf(m.get("priceRange")), ((Number) m.get("dishCount")).intValue());
        }
        String[] ranges = {"0-15", "15-25", "25-35", "35-50", "50+"};
        List<Map<String, Object>> priceDist = new ArrayList<>();
        for (String r : ranges) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("priceRange", r);
            m.put("dishCount", prMap.getOrDefault(r, 0));
            priceDist.add(m);
        }

        // 近 14 天订单趋势：以今日为终点补齐每一天
        List<Map<String, Object>> trendRaw = bizOrderMapper.orderTrendRaw();
        Map<LocalDate, Map<String, Object>> trendMap = new LinkedHashMap<>();
        for (Map<String, Object> m : trendRaw) {
            Object d = m.get("orderDate");
            LocalDate ld = (d instanceof java.sql.Date) ? ((java.sql.Date) d).toLocalDate()
                    : LocalDate.parse(String.valueOf(d));
            Map<String, Object> e = new LinkedHashMap<>();
            e.put("count", ((Number) m.get("orderCount")).longValue());
            e.put("gmv", (BigDecimal) m.get("gmv"));
            trendMap.put(ld, e);
        }
        List<Map<String, Object>> orderTrend = new ArrayList<>();
        LocalDate today = LocalDate.now();
        for (int i = 13; i >= 0; i--) {
            LocalDate d = today.minusDays(i);
            Map<String, Object> src = trendMap.get(d);
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("date", d.toString());
            m.put("count", src == null ? 0L : ((Number) src.get("count")).longValue());
            m.put("gmv", src == null ? BigDecimal.ZERO : (BigDecimal) src.get("gmv"));
            orderTrend.add(m);
        }

        // 热销菜品 Top5
        List<Map<String, Object>> topDishes = bizOrderMapper.topDishesRaw();

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("overview", overview);
        result.put("categoryDist", categoryDist);
        result.put("priceDist", priceDist);
        result.put("orderTrend", orderTrend);
        result.put("topDishes", topDishes);
        return result;
    }

    // ============ 6. 用户（真实注册用户表 user）============
    /**
     * 用户列表：读真实 user 表（不再读 admin_user 种子表），并附带每位用户的收货地址数量，
     * 让后台「用户管理」与前台「我的」页面（头像 / 昵称 / 性别 / 手机 / 签名 / 地址）保持一致。
     */
    public List<AdminUser> listUsers() {
        List<User> users = regUserMapper.selectList(new QueryWrapper<User>().orderByAsc("id"));
        Map<String, Integer> addrCountMap = countAddressByAccount();
        List<AdminUser> result = new ArrayList<>();
        for (User u : users) {
            AdminUser vo = toAdminUser(u);
            vo.setAddressCount(addrCountMap.getOrDefault(u.getAccount(), 0));
            result.add(vo);
        }
        return result;
    }

    /**
     * 后台编辑用户资料：只接收前台「我的」页面可编辑的字段（昵称 / 头像 / 性别 / 手机 / 签名）
     * 以及账号状态；账号、密码、注册时间不可经由该接口修改。
     */
    public void updateUser(AdminUser u) {
        if (u == null || u.getId() == null) {
            throw new BusinessException("缺少用户信息");
        }
        User target = regUserMapper.selectById(u.getId());
        if (target == null) {
            throw new BusinessException(404, "用户不存在");
        }

        if (u.getNickname() != null) {
            String nickname = u.getNickname().trim();
            if (nickname.isEmpty()) nickname = target.getAccount();
            if (nickname.length() > 20) {
                throw new BusinessException("昵称不能超过 20 个字符");
            }
            target.setNickname(nickname);
        }
        if (u.getAvatar() != null) {
            // 头像支持 emoji 或自定义图片（data:image/...;base64），上限按压缩后体积放宽
            String avatar = u.getAvatar().trim();
            if (avatar.length() > 200000) {
                throw new BusinessException("头像图片过大，请重新上传");
            }
            target.setAvatar(avatar);
        }
        if (u.getGender() != null) {
            String gender = u.getGender().trim();
            if (!gender.isEmpty() && !"男".equals(gender) && !"女".equals(gender)) {
                throw new BusinessException("性别只能为 男 / 女 / 空");
            }
            target.setGender(gender);
        }
        if (u.getPhone() != null) {
            String phone = u.getPhone().trim();
            if (phone.length() > 20) {
                throw new BusinessException("手机号过长");
            }
            target.setPhone(phone);
        }
        if (u.getBio() != null) {
            String bio = u.getBio().trim();
            if (bio.length() > 128) {
                throw new BusinessException("个性签名不能超过 128 个字符");
            }
            target.setBio(bio);
        }
        if (u.getStatus() != null) {
            if (u.getStatus() != 0 && u.getStatus() != 1) {
                throw new BusinessException("状态只能为 1（正常）或 0（禁用）");
            }
            target.setStatus(u.getStatus());
        }

        target.setUpdatedAt(LocalDateTime.now());
        regUserMapper.updateById(target);
    }

    /** 删除用户：连带清理其收货地址，避免 user_address 留下孤儿数据 */
    @Transactional(rollbackFor = Exception.class)
    public void removeUser(Long id) {
        if (id == null) {
            throw new BusinessException("缺少用户信息");
        }
        User target = regUserMapper.selectById(id);
        if (target == null) {
            return;
        }
        regUserMapper.deleteById(id);
        addressMapper.delete(new QueryWrapper<UserAddress>().eq("account", target.getAccount()));
    }

    /** 后台查看某位用户的收货地址（复用前台「收货地址管理」的服务） */
    public List<UserAddressVO> listUserAddresses(Long id) {
        User target = regUserMapper.selectById(id);
        if (target == null) {
            throw new BusinessException(404, "用户不存在");
        }
        return profileService.listAddresses(target.getAccount());
    }

    /** 后台删除某位用户的收货地址（脏数据清理） */
    public void removeUserAddress(Long id, Long addressId) {
        User target = regUserMapper.selectById(id);
        if (target == null) {
            throw new BusinessException(404, "用户不存在");
        }
        UserAddress a = addressMapper.selectById(addressId);
        if (a == null) {
            return;
        }
        if (!target.getAccount().equals(a.getAccount())) {
            throw new BusinessException("该地址不属于此用户");
        }
        addressMapper.deleteById(addressId);
    }

    /** 按账号统计收货地址数量，一次 group by 取回，避免 N+1 查询 */
    private Map<String, Integer> countAddressByAccount() {
        Map<String, Integer> map = new HashMap<>();
        List<Map<String, Object>> rows = addressMapper.selectMaps(new QueryWrapper<UserAddress>()
                .select("account", "COUNT(*) AS cnt")
                .groupBy("account"));
        for (Map<String, Object> row : rows) {
            Object acc = row.get("account");
            Object cnt = row.get("cnt");
            if (acc == null || cnt == null) continue;
            map.put(String.valueOf(acc), ((Number) cnt).intValue());
        }
        return map;
    }

    private AdminUser toAdminUser(User u) {
        AdminUser vo = new AdminUser();
        vo.setId(u.getId());
        vo.setAccount(u.getAccount());
        vo.setNickname(u.getNickname());
        vo.setAvatar(u.getAvatar() == null ? "" : u.getAvatar());
        vo.setGender(u.getGender() == null ? "" : u.getGender());
        vo.setPhone(u.getPhone() == null ? "" : u.getPhone());
        vo.setBio(u.getBio() == null ? "" : u.getBio());
        vo.setAccountType(u.getAccountType());
        vo.setStatus(u.getStatus());
        vo.setCreatedAt(u.getCreatedAt() == null ? "" : u.getCreatedAt().format(TIME_FMT));
        vo.setAddressCount(0);
        return vo;
    }

    // ============ 7. 订单 ============
    // 说明：早期后台订单管理读的是 admin_order 表（4 条演示数据），与真实下单产生的 orders
    // 完全脱节。2026-11-11 起统一改为读真实订单，并顺带展示下单时的收货地址快照；
    // 2026-11-16 确认 admin_order 表已无任何读写，连同实体/Mapper 一起删除。
    public List<Map<String, Object>> listOrders() {
        List<Order> orders = bizOrderMapper.selectList(new QueryWrapper<Order>().orderByDesc("id"));
        List<Map<String, Object>> rows = new ArrayList<>();
        for (Order o : orders) {
            List<OrderItem> its = orderItemMapper.selectList(
                    new QueryWrapper<OrderItem>().eq("order_id", o.getId()));
            String items = its.stream()
                    .map(i -> nvl(i.getDishName()) + " x" + (i.getQty() == null ? 0 : i.getQty()))
                    .collect(java.util.stream.Collectors.joining(", "));
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", String.valueOf(o.getId()));
            m.put("orderNo", nvl(o.getOrderNo()));
            m.put("account", nvl(o.getAccount()));
            m.put("restaurant", nvl(o.getRestaurantName()));
            m.put("items", items);
            m.put("amount", o.getTotalAmount());
            m.put("status", orderStatusText(o.getStatus()));   // 中文文案，前端 select 直接绑定
            m.put("statusCode", o.getStatus());
            m.put("receiverName", nvl(o.getReceiverName()));
            m.put("receiverPhone", nvl(o.getReceiverPhone()));
            m.put("address", nvl(o.getAddress()));
            m.put("createdAt", o.getCreatedAt() == null ? "" : o.getCreatedAt().format(TIME_FMT));
            rows.add(m);
        }
        return rows;
    }

    public void updateOrderStatus(String id, String status) {
        Order o = bizOrderMapper.selectById(parseOrderId(id));
        if (o == null) throw new BusinessException("订单不存在");
        o.setStatus(parseOrderStatus(status));
        bizOrderMapper.updateById(o);
    }

    public void removeOrder(String id) {
        Long oid = parseOrderId(id);
        orderItemMapper.delete(new QueryWrapper<OrderItem>().eq("order_id", oid));
        bizOrderMapper.deleteById(oid);
    }

    /** 后台表格里的订单 id 是字符串，这里统一转数字主键（旧的 OD2026... 早已不存在） */
    private Long parseOrderId(String id) {
        try {
            return Long.valueOf(String.valueOf(id).trim());
        } catch (NumberFormatException e) {
            throw new BusinessException("订单不存在");
        }
    }

    /** 中文文案 / 数字 都能落成 0-3 状态码 */
    private Integer parseOrderStatus(String status) {
        String s = status == null ? "" : status.trim();
        switch (s) {
            case "待支付": case "0": return 0;
            case "已支付": case "1": return 1;
            case "已完成": case "2": return 2;
            case "已取消": case "3": return 3;
            default: throw new BusinessException("未知的订单状态：" + s);
        }
    }

    private String orderStatusText(Integer status) {
        if (status == null) return "待支付";
        switch (status) {
            case 1: return "已支付";
            case 2: return "已完成";
            case 3: return "已取消";
            default: return "待支付";
        }
    }

    private String nvl(String s) {
        return s == null ? "" : s;
    }

    // ============ 启动播种（MySQL 库，仅在缺失时补齐，确保可登录 / 有默认配置）============
    @Override
    public void run(String... args) {
        // 后台账号：仅当显式配置 admin.init-password 时才播种，源码不再内置默认口令。
        // 旧的 admin 账号始终清理，避免绕过白名单残留。
        if (accountMapper.selectById(LEGACY_ADMIN_ACCOUNT) != null) {
            accountMapper.deleteById(LEGACY_ADMIN_ACCOUNT);
        }
        String bootstrapAccount = adminAccount();
        if (!initAdminPassword.isEmpty() && !bootstrapAccount.isEmpty()
                && accountMapper.selectById(bootstrapAccount) == null) {
            AdminAccount a = new AdminAccount();
            a.setAccount(bootstrapAccount);
            a.setPassword(encoder.encode(initAdminPassword));
            accountMapper.insert(a);
        }
        if (configMapper.selectById("nav") == null) writeJson("nav", defaultNav());
        if (configMapper.selectById("search") == null) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("placeholder", DEFAULT_PLACEHOLDER);
            m.put("hotwords", DEFAULT_HOTWORDS);
            writeJson("search", m);
        }
        if (configMapper.selectById("recommend") == null) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("ids", new ArrayList<>());
            writeJson("recommend", m);
        }
    }

    private Map<String, Object> defaultNav() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("top", defaultNavItems());
        m.put("bottom", defaultNavItems());
        return m;
    }

    private List<Map<String, Object>> defaultNavItems() {
        String[][] defs = {
                {"home", "首页", "🏠", "1"},
                {"food", "美食", "🍽️", "2"},
                {"order", "订单", "🧾", "3"},
                {"mine", "我的", "👤", "4"}
        };
        List<Map<String, Object>> list = new ArrayList<>();
        for (String[] d : defs) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", d[0]);
            item.put("label", d[1]);
            item.put("icon", d[2]);
            item.put("sort", Integer.parseInt(d[3]));
            item.put("enabled", true);
            list.add(item);
        }
        return list;
    }
}
