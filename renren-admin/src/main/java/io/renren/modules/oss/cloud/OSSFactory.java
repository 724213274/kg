/**
 * Copyright (c) 2018 人人开源 All rights reserved.
 *
 * https://www.renren.io
 *
 * 版权所有，侵权必究！
 */

package io.renren.modules.oss.cloud;

import io.renren.common.constant.Constant;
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

        /*
         * ==================== 本地磁盘存储（当前使用） ====================
         * 文件保存到 renren.oss.local-path 指定的目录（默认 D:/localfile）。
         * 访问地址格式：http://host:port/renren-admin/localfile/yyyyMMdd/uuid.后缀
         *
         * 注意：
         * 1. /localfile/** 由 LocalFileConfig 映射为静态资源；
         * 2. /localfile/** 在 ShiroConfig 中已放行，方便浏览器直接访问图片；
         * 3. 云存储配置（sys_params 中的 CLOUD_STORAGE_CONFIG_KEY）当前不再参与上传，
         *    但仍保留在页面上，便于以后恢复云存储时直接使用。
         */
        String localPath = environment.getProperty("renren.oss.local-path", "D:/localfile");
        String localDomain = environment.getProperty("renren.oss.local-domain", "");
        return new LocalCloudStorageService(config, localPath, localDomain);

        /*
         * ==================== 原云存储实现（暂时注释） ====================
         * 如需恢复七牛/阿里云/腾讯云，请先注释上面的本地存储 return，
         * 再取消下面代码的注释。
         *
         * if(config.getType() == Constant.CloudService.QINIU.getValue()){
         *     return new QiniuCloudStorageService(config);
         * }else if(config.getType() == Constant.CloudService.ALIYUN.getValue()){
         *     return new AliyunCloudStorageService(config);
         * }else if(config.getType() == Constant.CloudService.QCLOUD.getValue()){
         *     return new QcloudCloudStorageService(config);
         * }
         *
         * return null;
         */
    }

}
