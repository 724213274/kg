package io.renren.modules.note.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.renren.common.entity.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.Date;

/**
 * 用户笔记搜索历史
 */
@Data
@EqualsAndHashCode(callSuper = false)
@TableName("note_search_history")
public class NoteSearchHistoryEntity extends BaseEntity {
    private static final long serialVersionUID = 1L;

    private Long userId;
    private String keyword;
    private Long searchCount;
    private Date lastSearchDate;
}
