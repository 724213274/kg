/**
 * Copyright (c) 2018 人人开源 All rights reserved.
 *
 * https://www.renren.io
 *
 * 版权所有，侵权必究！
 */

package io.renren.modules.oss.cloud;

import cn.hutool.core.util.StrUtil;
import io.renren.common.exception.ErrorCode;
import io.renren.common.exception.RenException;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * 本地磁盘文件存储
 *
 * 当前项目默认把上传文件保存到 D:/localfile 目录，文件访问地址映射为：
 * http://host:port/renren-admin/localfile/yyyyMMdd/uuid.后缀
 *
 * 可通过 application.yml 调整：
 * renren.oss.local-path: D:/localfile
 * renren.oss.local-domain: http://localhost:8080/renren-admin
 *
 * 说明：
 * 1. 文件按“日期/uuid.后缀”的规则存放，避免同名覆盖；
 * 2. /localfile/** 由 LocalFileConfig 映射为静态资源；
 * 3. /localfile/** 在 ShiroConfig 中已放行，浏览器 <img> 可直接访问。
 */
public class LocalCloudStorageService extends AbstractCloudStorageService {
    /** 本地文件存储根目录 */
    private final Path rootDir;
    /** 文件访问域名（不含结尾斜杠） */
    private final String domain;

    public LocalCloudStorageService(CloudStorageConfig config, String rootPath, String domain) {
        this.config = config;
        this.rootDir = Paths.get(rootPath).toAbsolutePath().normalize();
        this.domain = StrUtil.isBlank(domain) ? resolveRequestDomain() : StrUtil.removeSuffix(domain, "/");
    }

    @Override
    public String upload(byte[] data, String path) {
        Path target = rootDir.resolve(path).normalize();
        // 防止 ../ 路径穿越，确保文件只能写入本地存储根目录
        if (!target.startsWith(rootDir)) {
            throw new RenException(ErrorCode.OSS_UPLOAD_FILE_ERROR, "非法的文件路径：" + path);
        }

        try {
            Files.createDirectories(target.getParent());
            Files.write(target, data);
        } catch (IOException e) {
            throw new RenException(ErrorCode.OSS_UPLOAD_FILE_ERROR, e, "");
        }

        return domain + "/localfile/" + path.replace("\\", "/");
    }

    @Override
    public String upload(InputStream inputStream, String path) {
        try {
            return upload(inputStream.readAllBytes(), path);
        } catch (IOException e) {
            throw new RenException(ErrorCode.OSS_UPLOAD_FILE_ERROR, e, "");
        }
    }

    @Override
    public String uploadSuffix(byte[] data, String suffix) {
        return upload(data, getPath(null, normalizeSuffix(suffix)));
    }

    @Override
    public String uploadSuffix(InputStream inputStream, String suffix) {
        return upload(inputStream, getPath(null, normalizeSuffix(suffix)));
    }

    private String normalizeSuffix(String suffix) {
        return StrUtil.isBlank(suffix) ? "bin" : suffix.replace(".", "");
    }

    /**
     * 未显式配置域名时，按当前请求自动生成访问前缀。
     */
    private String resolveRequestDomain() {
        try {
            return ServletUriComponentsBuilder.fromCurrentContextPath().toUriString();
        } catch (Exception e) {
            return "http://localhost:8080/renren-admin";
        }
    }
}
