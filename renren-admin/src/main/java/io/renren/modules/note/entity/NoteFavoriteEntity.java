package io.renren.modules.note.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.renren.common.entity.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 笔记收藏（按用户隔离）
 */
@Data
@EqualsAndHashCode(callSuper = false)
@TableName("note_favorite")
public class NoteFavoriteEntity extends BaseEntity {
    private static final long serialVersionUID = 1L;

    private Long userId;
    private Long noteId;
}
