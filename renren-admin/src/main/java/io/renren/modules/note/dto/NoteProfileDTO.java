package io.renren.modules.note.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.io.Serializable;
import java.util.List;

/**
 * 当前登录用户的笔记主页资料与学习统计
 */
@Data
@Schema(title = "笔记个人资料与统计")
public class NoteProfileDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    private Long userId;
    private String username;
    private String nickname;
    private String headUrl;
    private Long joinedDays;
    private Long total;
    private Long published;
    private Long draft;
    private Long favoriteCount;
    private Long streakDays;
    private Long weeklyActiveDays;
    /** 周一至周日，每天是否学习过 */
    private List<Boolean> weeklyCheckins;
}
