package io.renren.modules.note.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import io.renren.common.validator.group.AddGroup;
import io.renren.common.validator.group.UpdateGroup;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Null;
import lombok.Data;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

/**
 * 笔记内容
 */
@Data
@Schema(title = "笔记内容")
public class NoteDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    @Null(message = "{id.null}", groups = AddGroup.class)
    @NotNull(message = "{id.require}", groups = UpdateGroup.class)
    private Long id;

    @NotBlank(message = "标题不能为空", groups = {AddGroup.class, UpdateGroup.class})
    private String title;

    @NotBlank(message = "科目不能为空", groups = {AddGroup.class, UpdateGroup.class})
    private String subject;

    /** 内部类型：图文 / 图片 / 视频 */
    private String type;
    /** 状态：已发布 / 草稿 */
    private String status;
    private String cover;
    private String summary;
    private String content;
    private List<NoteMediaDTO> media;

    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private String creatorName;

    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private Long creatorNameID;

    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private Date createDate;

    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private Date updateDate;

    /** 当前登录用户是否已收藏 */
    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private Boolean favorited;

    /** 全部用户收藏次数 */
    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private Integer favoriteCount;

    /** 当前登录用户最近一次收藏该笔记的时间 */
    @JsonProperty(access = JsonProperty.Access.READ_ONLY)
    private Date favoriteTime;
}
