package io.renren.modules.note.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.renren.common.entity.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.Date;

/**
 * 笔记热门搜索词
 */
@Data
@EqualsAndHashCode(callSuper = false)
@TableName("note_hot_keyword")
public class NoteHotKeywordEntity extends BaseEntity {
    private static final long serialVersionUID = 1L;

    private String keyword;
    private Integer sort;
    private Integer enabled;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private Long updater;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private Date updateDate;
}
