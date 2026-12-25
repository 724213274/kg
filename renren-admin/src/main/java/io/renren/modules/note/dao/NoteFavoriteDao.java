package io.renren.modules.note.dao;

import io.renren.common.dao.BaseDao;
import io.renren.modules.note.entity.NoteFavoriteEntity;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface NoteFavoriteDao extends BaseDao<NoteFavoriteEntity> {
}
