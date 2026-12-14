package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.BusinessException;
import com.fenglin.springboottest.common.Result;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * 后台图片上传（菜品图 / 店铺门头图）。
 *
 * <p>设计要点：</p>
 * <ul>
 *   <li>文件落到 {@code app.upload.dir}（默认项目下的 uploads/），返回同源地址
 *       {@code /api/uploads/xxx.webp}，前端直接塞进 {@code image} 字段即可；</li>
 *   <li>只收图片，先按扩展名白名单过滤，再校验文件头（magic number），
 *       避免把 html/svg 之类可执行内容伪装成图片传上来；</li>
 *   <li>文件名用 UUID 重新生成，不使用客户端原始文件名，规避路径穿越；</li>
 *   <li>访问走 {@code /api/uploads/**} 静态映射，由 AuthInterceptor 单独放行 GET。</li>
 * </ul>
 */
@RestController
@RequestMapping("/api/admin/upload")
public class AdminUploadController {

    private static final Logger log = LoggerFactory.getLogger(AdminUploadController.class);

    /** 允许的扩展名（统一小写比较） */
    private static final Set<String> ALLOWED_EXT =
            new HashSet<>(Arrays.asList("jpg", "jpeg", "png", "webp", "gif"));

    /** 单张图片上限 5MB，够后台传菜单图，也避免 localStorage / 磁盘被撑爆 */
    private static final long MAX_BYTES = 5L * 1024 * 1024;

    @Value("${app.upload.dir:uploads}")
    private String uploadDir;

    @PostMapping
    public Result<?> upload(@RequestParam("file") MultipartFile file,
                            @RequestParam(value = "kind", defaultValue = "dish") String kind) {
        if (file == null || file.isEmpty()) {
            throw new BusinessException("请选择要上传的图片");
        }
        if (file.getSize() > MAX_BYTES) {
            throw new BusinessException("图片不能超过 5MB，请压缩后再传");
        }

        String original = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String ext = extensionOf(original);
        if (!ALLOWED_EXT.contains(ext)) {
            throw new BusinessException("只支持 jpg / png / webp / gif 格式的图片");
        }
        if (!looksLikeImage(file, ext)) {
            throw new BusinessException("文件内容不是有效图片（仅校验扩展名不够）");
        }

        // 只允许两类业务，文件名前缀便于运维识别；其余值一律归为 dish
        String prefix = "shop".equalsIgnoreCase(kind) ? "shop" : "dish";
        String fileName = prefix + "-" + System.currentTimeMillis()
                + "-" + UUID.randomUUID().toString().replace("-", "").substring(0, 8) + "." + ext;

        Path dir = Paths.get(uploadDir).toAbsolutePath().normalize();
        try {
            Files.createDirectories(dir);
            Path target = dir.resolve(fileName);
            try (InputStream in = file.getInputStream()) {
                Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
            }
        } catch (IOException e) {
            log.warn("[upload] 保存图片失败：{}", e.getMessage());
            throw new BusinessException("图片保存失败，请检查后端目录权限");
        }

        String url = "/api/uploads/" + fileName;
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("url", url);
        data.put("fileName", fileName);
        data.put("size", file.getSize());
        return Result.success(data);
    }

    private String extensionOf(String name) {
        int dot = name.lastIndexOf('.');
        if (dot < 0 || dot == name.length() - 1) {
            return "";
        }
        return name.substring(dot + 1).toLowerCase(Locale.ROOT);
    }

    /** 读文件头判断真实类型，避免把改名后的脚本当图片存下来 */
    private boolean looksLikeImage(MultipartFile file, String ext) {
        byte[] head = new byte[12];
        int read;
        try (InputStream in = file.getInputStream()) {
            read = in.read(head);
        } catch (IOException e) {
            return false;
        }
        if (read < 4) {
            return false;
        }
        switch (ext) {
            case "jpg":
            case "jpeg":
                return (head[0] & 0xFF) == 0xFF && (head[1] & 0xFF) == 0xD8 && (head[2] & 0xFF) == 0xFF;
            case "png":
                return (head[0] & 0xFF) == 0x89 && head[1] == 'P' && head[2] == 'N' && head[3] == 'G';
            case "gif":
                return head[0] == 'G' && head[1] == 'I' && head[2] == 'F';
            case "webp":
                // RIFF....WEBP
                return read >= 12 && head[0] == 'R' && head[1] == 'I' && head[2] == 'F' && head[3] == 'F'
                        && head[8] == 'W' && head[9] == 'E' && head[10] == 'B' && head[11] == 'P';
            default:
                return false;
        }
    }
}
