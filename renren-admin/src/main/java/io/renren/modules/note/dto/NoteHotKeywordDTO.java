package io.renren.modules.note.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import io.renren.common.utils.DateUtils;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * 热门搜索词
 */
@Data
@Schema(title = "热门搜索词")
public class NoteHotKeywordDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    private Long id;
    private String keyword;
    private Integer sort;
    private Integer enabled;
    @JsonFormat(pattern = DateUtils.DATE_TIME_PATTERN)
    private Date createDate;
    @JsonFormat(pattern = DateUtils.DATE_TIME_PATTERN)
    private Date updateDate;
}
