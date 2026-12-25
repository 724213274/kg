/**
 * Copyright (c) 2018 人人开源 All rights reserved.
 * <p>
 * https://www.renren.io
 * <p>
 * 版权所有，侵权必究！
 */

package io.renren.modules.oss.controller;

import cn.hutool.core.io.file.FileNameUtil;
import io.renren.common.annotation.LogOperation;
import io.renren.common.constant.Constant;
import io.renren.common.exception.ErrorCode;
import io.renren.common.exception.RenException;
import io.renren.common.page.PageData;
import io.renren.common.utils.JsonUtils;
import io.renren.common.utils.Result;
import io.renren.common.validator.ValidatorUtils;
import io.renren.common.validator.group.AliyunGroup;
import io.renren.common.validator.group.QcloudGroup;
import io.renren.common.validator.group.QiniuGroup;
import io.renren.modules.oss.cloud.CloudStorageConfig;
import io.renren.modules.oss.cloud.OSSFactory;
import io.renren.modules.oss.entity.SysOssEntity;
import io.renren.modules.oss.service.SysOssService;
import io.renren.modules.oss.service.VideoCompatibilityService;
import io.renren.modules.sys.service.SysParamsService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.apache.shiro.authz.annotation.RequiresPermissions;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Arrays;
import java.util.Date;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * 文件上传
 *
 * @author Mark sunlightcs@gmail.com
 */
@RestController
@RequestMapping("sys/oss")
@Tag(name = "文件上传")
@AllArgsConstructor
public class SysOssController {
    private static final Set<String> VIDEO_SUFFIXES =
            Set.of("mp4", "mov", "m4v", "webm", "3gp", "avi", "mkv");
    private static final Set<String> IMAGE_SUFFIXES =
            Set.of("jpg", "jpeg", "png", "gif", "webp", "bmp");
    private static final long MAX_UPLOAD_SIZE = 100L * 1024 * 1024;

    private final SysOssService sysOssService;
    private final SysParamsService sysParamsService;
    private final VideoCompatibilityService videoCompatibilityService;

    private final static String KEY = Constant.CLOUD_STORAGE_CONFIG_KEY;

    @GetMapping("page")
    @Operation(summary = "分页")
    @RequiresPermissions("sys:oss:all")
    public Result<PageData<SysOssEntity>> page(@Parameter(hidden = true) @RequestParam Map<String, Object> params) {
        PageData<SysOssEntity> page = sysOssService.page(params);

        return new Result<PageData<SysOssEntity>>().ok(page);
    }

    @GetMapping("info")
    @Operation(summary = "云存储配置信息")
    @RequiresPermissions("sys:oss:all")
    public Result<CloudStorageConfig> info() {
        CloudStorageConfig config = sysParamsService.getValueObject(KEY, CloudStorageConfig.class);

        return new Result<CloudStorageConfig>().ok(config);
    }

    @PostMapping
    @Operation(summary = "保存云存储配置信息")
    @LogOperation("保存云存储配置信息")
    @RequiresPermissions("sys:oss:all")
    public Result saveConfig(@RequestBody CloudStorageConfig config) {
        //校验类型
        ValidatorUtils.validateEntity(config);

        if (config.getType() == Constant.CloudService.QINIU.getValue()) {
            //校验七牛数据
            ValidatorUtils.validateEntity(config, QiniuGroup.class);
        } else if (config.getType() == Constant.CloudService.ALIYUN.getValue()) {
            //校验阿里云数据
            ValidatorUtils.validateEntity(config, AliyunGroup.class);
        } else if (config.getType() == Constant.CloudService.QCLOUD.getValue()) {
            //校验腾讯云数据
            ValidatorUtils.validateEntity(config, QcloudGroup.class);
        }

        sysParamsService.updateValueByCode(KEY, JsonUtils.toJsonString(config));

        return new Result();
    }

    @PostMapping("upload")
    @Operation(summary = "上传文件")
    // 普通登录用户也需要上传笔记图片/视频和头像；仅允许图片/视频且限制 100MB。
    // 文件列表、云存储配置、删除等管理能力仍由 sys:oss:all 控制。
    public Result<Map<String, Object>> upload(@RequestParam("file") MultipartFile file) throws Exception {
        if (file.isEmpty()) {
            return new Result<Map<String, Object>>().error(ErrorCode.UPLOAD_FILE_EMPTY);
        }
        if (file.getSize() > MAX_UPLOAD_SIZE) {
            throw new RenException("单个文件不能超过 100MB");
        }

        //上传文件
        String originalName = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String suffix = FileNameUtil.getSuffix(originalName);
        String normalizedSuffix = suffix == null ? "" : suffix.toLowerCase(Locale.ROOT);
        boolean isVideo = VIDEO_SUFFIXES.contains(normalizedSuffix);
        boolean isImage = IMAGE_SUFFIXES.contains(normalizedSuffix);
        if (!isVideo && !isImage) {
            throw new RenException("仅支持图片或视频文件");
        }
        byte[] uploadData = videoCompatibilityService.ensureBrowserCompatible(file.getBytes(), suffix);
        String url = OSSFactory.build().uploadSuffix(uploadData, suffix);

        //保存文件信息
        SysOssEntity ossEntity = new SysOssEntity();
        ossEntity.setUrl(url);
        ossEntity.setCreateDate(new Date());
        sysOssService.insert(ossEntity);

        Map<String, Object> data = new HashMap<>(6);
        data.put("src", url);
        data.put("name", originalName);
        data.put("type", isVideo ? "video" : "image");
        data.put("size", uploadData.length);

        if (isVideo) {
            VideoCompatibilityService.VideoMetadata metadata =
                    videoCompatibilityService.extractMetadata(uploadData);
            if (metadata.getDuration() != null) {
                data.put("duration", metadata.getDuration());
            }
            if (metadata.getPosterBytes() != null && metadata.getPosterBytes().length > 0) {
                String posterUrl = OSSFactory.build().uploadSuffix(metadata.getPosterBytes(), "jpg");
                data.put("poster", posterUrl);

                SysOssEntity posterEntity = new SysOssEntity();
                posterEntity.setUrl(posterUrl);
                posterEntity.setCreateDate(new Date());
                sysOssService.insert(posterEntity);
            }
        }

        return new Result<Map<String, Object>>().ok(data);
    }

    @DeleteMapping
    @Operation(summary = "删除")
    @LogOperation("删除")
    @RequiresPermissions("sys:oss:all")
    public Result delete(@RequestBody Long[] ids) {
        sysOssService.deleteBatchIds(Arrays.asList(ids));

        return new Result();
    }

}
