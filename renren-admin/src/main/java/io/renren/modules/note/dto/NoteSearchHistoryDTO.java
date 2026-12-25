package io.renren.modules.note.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import io.renren.common.utils.DateUtils;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * 用户搜索历史
 */
@Data
@Schema(title = "搜索历史")
public class NoteSearchHistoryDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    private Long id;
    private String keyword;
    private Long searchCount;
    @JsonFormat(pattern = DateUtils.DATE_TIME_PATTERN)
    private Date lastSearchDate;
}
