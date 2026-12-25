package io.renren.modules.appversion.dao;

import io.renren.common.dao.BaseDao;
import io.renren.modules.appversion.entity.AppVersionEntity;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface AppVersionDao extends BaseDao<AppVersionEntity> {
}
