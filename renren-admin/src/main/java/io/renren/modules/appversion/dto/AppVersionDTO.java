package io.renren.modules.appversion.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import io.renren.common.utils.DateUtils;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * APP 版本
 */
@Data
@Schema(title = "APP版本")
public class AppVersionDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    private Long id;
    /** 版本号，如 8.1.2 */
    private String versionName;
    /** APK 下载地址 */
    private String downloadUrl;
    private String fileName;
    private Long fileSize;
    private String releaseNotes;
    /** 是否强制更新：0否 1是 */
    private Integer forceUpdate;
    /** 状态：0草稿 1已发布 */
    private Integer status;

    @JsonFormat(pattern = DateUtils.DATE_TIME_PATTERN)
    private Date createDate;
    @JsonFormat(pattern = DateUtils.DATE_TIME_PATTERN)
    private Date updateDate;
}
