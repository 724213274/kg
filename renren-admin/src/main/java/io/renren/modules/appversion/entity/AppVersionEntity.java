package io.renren.modules.appversion.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.renren.common.entity.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.Date;

/**
 * APP 版本控制（Android APK）
 */
@Data
@EqualsAndHashCode(callSuper = false)
@TableName("app_version")
public class AppVersionEntity extends BaseEntity {
    private static final long serialVersionUID = 1L;

    private String versionName;
    private String downloadUrl;
    private String fileName;
    private Long fileSize;
    private String releaseNotes;
    private Integer forceUpdate;
    private Integer status;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private Long updater;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private Date updateDate;
}
