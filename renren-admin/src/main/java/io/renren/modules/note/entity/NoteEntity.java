package io.renren.modules.note.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.renren.common.entity.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.Date;

/**
 * 笔记内容
 */
@Data
@EqualsAndHashCode(callSuper = false)
@TableName("note")
public class NoteEntity extends BaseEntity {
    private static final long serialVersionUID = 1L;

    /** 标题 */
    private String title;
    /** 科目：行测 / 申论 */
    private String subject;
    /** 类型：图文 / 图片 / 视频（内部字段） */
    private String type;
    /** 状态：已发布 / 草稿 */
    private String status;
    /** 封面地址 */
    private String cover;
    /** 摘要 */
    private String summary;
    /** 富文本内容 */
    private String content;
    /** 素材 JSON 数组 */
    private String media;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private Long updater;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private Date updateDate;
}
