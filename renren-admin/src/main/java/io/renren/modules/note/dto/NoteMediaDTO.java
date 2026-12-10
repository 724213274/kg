package io.renren.modules.note.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.io.Serializable;

/**
 * 笔记素材
 */
@Data
@Schema(title = "笔记素材")
public class NoteMediaDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    /** image / video */
    private String type;
    private String name;
    private String url;
    private Long size;
}
