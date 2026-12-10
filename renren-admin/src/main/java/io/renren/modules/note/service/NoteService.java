package io.renren.modules.note.service;

import io.renren.common.service.CrudService;
import io.renren.modules.note.dto.NoteDTO;
import io.renren.modules.note.entity.NoteEntity;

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
}
