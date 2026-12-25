package io.renren.modules.appversion.service;

import io.renren.common.service.CrudService;
import io.renren.modules.appversion.dto.AppVersionDTO;
import io.renren.modules.appversion.entity.AppVersionEntity;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

/**
 * APP 版本控制
 */
public interface AppVersionService extends CrudService<AppVersionEntity, AppVersionDTO> {

    /**
     * 获取当前唯一已发布的最新版本；没有时返回 null
     */
    AppVersionDTO latest();

    /**
     * 上传 APK 到云存储并返回下载地址
     */
    Map<String, Object> uploadApk(MultipartFile file);

    /**
     * 发布指定版本（同一时间只保留一个已发布版本）
     */
    void publish(Long id);

    /**
     * 下架指定版本
     */
    void unpublish(Long id);
}
