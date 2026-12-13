/**
 * Copyright (c) 2018 人人开源 All rights reserved.
 *
 * https://www.renren.io
 *
 * 版权所有，侵权必究！
 */

package io.renren.modules.oss.cloud;

import cn.hutool.core.util.StrUtil;
import io.renren.common.constant.Constant;
import io.renren.common.exception.RenException;
import io.renren.common.utils.SpringContextUtils;
import io.renren.modules.sys.service.SysParamsService;
import org.springframework.core.env.Environment;

/**
 * 文件上传Factory
 * @author Mark sunlightcs@gmail.com
 */
public final class OSSFactory {
    private static SysParamsService sysParamsService;
    private static Environment environment;

    static {
        OSSFactory.sysParamsService = SpringContextUtils.getBean(SysParamsService.class);
        OSSFactory.environment = SpringContextUtils.getBean(Environment.class);
    }

    public static AbstractCloudStorageService build(){
        //获取云存储配置信息
        CloudStorageConfig config = sysParamsService.getValueObject(Constant.CLOUD_STORAGE_CONFIG_KEY, CloudStorageConfig.class);

        String storageType = environment.getProperty("renren.oss.type", "");
        if (StrUtil.isNotBlank(storageType)) {
            if ("qcloud".equalsIgnoreCase(storageType)) {
                return buildQcloudFromEnvironment();
            }
            throw new RenException("不支持的存储类型：" + storageType);
        }

        // 兼容管理后台已保存的云存储配置
        if (config != null && Integer.valueOf(Constant.CloudService.QCLOUD.getValue()).equals(config.getType())) {
            return new QcloudCloudStorageService(config);
        }
        throw new RenException("未配置腾讯云 COS 存储");
    }

    private static AbstractCloudStorageService buildQcloudFromEnvironment() {
        CloudStorageConfig config = new CloudStorageConfig();
        config.setType(Constant.CloudService.QCLOUD.getValue());
        config.setQcloudDomain(requiredProperty("renren.oss.qcloud.domain"));
        config.setQcloudPrefix(environment.getProperty("renren.oss.qcloud.prefix", ""));
        config.setQcloudBucketName(requiredProperty("renren.oss.qcloud.bucket-name"));
        config.setQcloudRegion(requiredProperty("renren.oss.qcloud.region"));
        config.setQcloudSecretId(requiredProperty("renren.oss.qcloud.secret-id"));
        config.setQcloudSecretKey(requiredProperty("renren.oss.qcloud.secret-key"));

        String appId = requiredProperty("renren.oss.qcloud.app-id");
        try {
            config.setQcloudAppId(Integer.valueOf(appId));
        } catch (NumberFormatException e) {
            throw new RenException("腾讯云 COS AppID 格式错误", e);
        }
        return new QcloudCloudStorageService(config);
    }

    private static String requiredProperty(String key) {
        String value = environment.getProperty(key);
        if (StrUtil.isBlank(value)) {
            throw new RenException("缺少腾讯云 COS 配置：" + key);
        }
        return value.trim();
    }

}
