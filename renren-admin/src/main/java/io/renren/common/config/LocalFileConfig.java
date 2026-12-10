package io.renren.common.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.nio.file.Paths;

/**
 * 本地文件访问配置
 *
 * 把 renren.oss.local-path（默认 D:/localfile）映射到 /localfile/**，
 * 这样上传后的文件可以通过浏览器直接访问：
 * http://host:port/renren-admin/localfile/yyyyMMdd/uuid.后缀
 */
@Configuration
public class LocalFileConfig implements WebMvcConfigurer {
    @Value("${renren.oss.local-path:D:/localfile}")
    private String localPath;

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        String location = Paths.get(localPath).toAbsolutePath().normalize().toUri().toString();
        if (!location.endsWith("/")) {
            location += "/";
        }
        registry.addResourceHandler("/localfile/**").addResourceLocations(location);
    }
}
