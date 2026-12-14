package com.fenglin.springboottest.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.nio.file.Path;
import java.nio.file.Paths;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    private final AuthInterceptor authInterceptor;

    /** 后台图片上传目录（与 AdminUploadController 共用同一份配置） */
    @Value("${app.upload.dir:uploads}")
    private String uploadDir;

    public WebConfig(AuthInterceptor authInterceptor) {
        this.authInterceptor = authInterceptor;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(authInterceptor).addPathPatterns("/**");
    }

    /**
     * 把上传目录暴露成静态资源：{@code /api/uploads/xxx.webp} → {@code <uploadDir>/xxx.webp}。
     *
     * <p>挂在 /api 下是为了复用前端 vite 的 /api 代理（开发期无需再配一条规则），
     * 同时 AuthInterceptor 里单独放行这些 GET 请求——图片是 {@code <img src>} 直接加载的，
     * 带不上 Authorization 头。</p>
     */
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        Path dir = Paths.get(uploadDir).toAbsolutePath().normalize();
        registry.addResourceHandler("/api/uploads/**")
                .addResourceLocations(dir.toUri().toString());
    }
}
