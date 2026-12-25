package io.renren.modules.note.service;

import io.renren.common.service.CrudService;
import io.renren.modules.note.dto.NoteDTO;
import io.renren.modules.note.dto.NoteHotKeywordDTO;
import io.renren.modules.note.dto.NoteProfileDTO;
import io.renren.modules.note.dto.NoteSearchHistoryDTO;
import io.renren.modules.note.entity.NoteEntity;

import java.util.List;
import java.util.Map;

/**
 * 笔记内容
 */
public interface NoteService extends CrudService<NoteEntity, NoteDTO> {

    /**
     * 统计总数、已发布、草稿数量
     */
    Map<String, Object> overview();

    /**
     * 批量发布
     */
    void publish(Long[] ids);

    /**
     * 保存笔记并返回主键（草稿自动保存需要）
     */
    Long saveAndGetId(NoteDTO dto);

    /**
     * 当前用户资料与学习统计
     */
    NoteProfileDTO profile();

    /**
     * 修改当前用户昵称/头像
     */
    NoteProfileDTO updateProfile(NoteProfileDTO dto);

    /**
     * 切换当前用户对笔记的收藏状态
     */
    Map<String, Object> toggleFavorite(Long noteId);

    /**
     * 取消当前用户对笔记的收藏
     */
    Map<String, Object> removeFavorite(Long noteId);

    /**
     * 搜索建议：当前用户最近搜索 + 热门词
     */
    Map<String, Object> searchSuggestions();

    /**
     * 记录当前用户的一条搜索历史
     */
    void recordSearchHistory(String keyword);

    /**
     * 当前用户的搜索历史（PC 运营查看）
     */
    List<NoteSearchHistoryDTO> searchHistory();

    /**
     * 热门搜索词列表
     */
    List<NoteHotKeywordDTO> hotKeywordList();

    /**
     * 新增/修改热门搜索词
     */
    NoteHotKeywordDTO saveHotKeyword(NoteHotKeywordDTO dto);

    /**
     * 删除热门搜索词
     */
    void deleteHotKeywords(Long[] ids);
}
