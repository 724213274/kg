package io.renren.modules.note.dao;

import io.renren.common.dao.BaseDao;
import io.renren.modules.note.entity.NoteEntity;
import org.apache.ibatis.annotations.Mapper;

/**
 * 笔记内容
 */
@Mapper
public interface NoteDao extends BaseDao<NoteEntity> {
}
