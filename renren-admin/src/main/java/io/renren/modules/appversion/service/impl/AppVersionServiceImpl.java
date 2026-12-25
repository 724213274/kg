package io.renren.modules.appversion.service.impl;

import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import io.renren.common.exception.RenException;
import io.renren.common.page.PageData;
import io.renren.common.service.impl.BaseServiceImpl;
import io.renren.common.utils.ConvertUtils;
import io.renren.modules.appversion.dao.AppVersionDao;
import io.renren.modules.appversion.dto.AppVersionDTO;
import io.renren.modules.appversion.entity.AppVersionEntity;
import io.renren.modules.appversion.service.AppVersionService;
import io.renren.modules.oss.cloud.AbstractCloudStorageService;
import io.renren.modules.oss.cloud.OSSFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * APP 版本控制
 */
@Service
public class AppVersionServiceImpl extends BaseServiceImpl<AppVersionDao, AppVersionEntity>
        implements AppVersionService {
    private static final long MAX_APK_SIZE = 300L * 1024 * 1024;

    @Value("${renren.oss.qcloud.apk-domain:}")
    private String apkDomain;

    @Override
    public PageData<AppVersionDTO> page(Map<String, Object> params) {
        IPage<AppVersionEntity> page = baseDao.selectPage(
                getPage(params, "update_date", false),
                getWrapper(params)
        );
        List<AppVersionDTO> list = page.getRecords().stream()
                .map(this::toDto)
                .collect(Collectors.toList());
        return new PageData<>(list, page.getTotal());
    }

    @Override
    public List<AppVersionDTO> list(Map<String, Object> params) {
        return baseDao.selectList(getWrapper(params)).stream()
                .map(this::toDto)
                .collect(Collectors.toList());
    }

    @Override
    public AppVersionDTO get(Long id) {
        return toDto(baseDao.selectById(id));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(AppVersionDTO dto) {
        AppVersionEntity entity = ConvertUtils.sourceToTarget(dto, AppVersionEntity.class);
        fillEntity(dto, entity);
        entity.setId(null);
        insert(entity);
        if (Integer.valueOf(1).equals(entity.getStatus())) {
            clearPublishedExcept(entity.getId());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void update(AppVersionDTO dto) {
        if (dto == null || dto.getId() == null) {
            throw new RenException("缺少版本 ID");
        }
        if (baseDao.selectById(dto.getId()) == null) {
            throw new RenException("版本记录不存在");
        }
        AppVersionEntity entity = ConvertUtils.sourceToTarget(dto, AppVersionEntity.class);
        fillEntity(dto, entity);
        if (Integer.valueOf(1).equals(entity.getStatus())) {
            clearPublishedExcept(dto.getId());
        }
        updateById(entity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long[] ids) {
        if (ids == null || ids.length == 0) {
            return;
        }
        deleteBatchIds(Arrays.asList(ids));
    }

    @Override
    public AppVersionDTO latest() {
        List<AppVersionEntity> list = baseDao.selectList(
                new QueryWrapper<AppVersionEntity>()
                        .eq("status", 1)
                        .orderByDesc("update_date")
                        .orderByDesc("create_date")
                        .orderByDesc("id"));
        if (list.isEmpty()) {
            return null;
        }
        return toDto(list.get(0));
    }

    @Override
    public Map<String, Object> uploadApk(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new RenException("请选择要上传的 APK 文件");
        }
        if (file.getSize() > MAX_APK_SIZE) {
            throw new RenException("APK 文件不能超过 300MB");
        }
        String originalName = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String fileName = originalName.replace("\\", "/");
        int slash = fileName.lastIndexOf('/');
        if (slash >= 0) {
            fileName = fileName.substring(slash + 1);
        }
        if (StrUtil.isBlank(fileName) || !fileName.toLowerCase(Locale.ROOT).endsWith(".apk")) {
            throw new RenException("仅支持上传 .apk 安装包");
        }
        try {
            byte[] bytes = file.getBytes();
            if (bytes.length < 4 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
                throw new RenException("APK 文件格式不正确");
            }
            AbstractCloudStorageService storage = OSSFactory.build();
            String objectPath = storage.getPath("app/versions", "apk");
            String url = storage.upload(bytes, objectPath);
            if (StrUtil.isNotBlank(apkDomain)) {
                String domain = StrUtil.removeSuffix(apkDomain.trim(), "/");
                url = domain + "/" + objectPath;
            }
            Map<String, Object> data = new HashMap<>(3);
            data.put("url", url);
            data.put("fileName", fileName);
            data.put("fileSize", (long) bytes.length);
            return data;
        } catch (RenException e) {
            throw e;
        } catch (Exception e) {
            throw new RenException("APK 上传失败", e);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void publish(Long id) {
        if (id == null || baseDao.selectById(id) == null) {
            throw new RenException("版本记录不存在");
        }
        clearPublishedExcept(id);
        AppVersionEntity entity = new AppVersionEntity();
        entity.setId(id);
        entity.setStatus(1);
        updateById(entity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void unpublish(Long id) {
        if (id == null || baseDao.selectById(id) == null) {
            throw new RenException("版本记录不存在");
        }
        AppVersionEntity entity = new AppVersionEntity();
        entity.setId(id);
        entity.setStatus(0);
        updateById(entity);
    }

    private void clearPublishedExcept(Long id) {
        QueryWrapper<AppVersionEntity> wrapper = new QueryWrapper<AppVersionEntity>()
                .eq("status", 1);
        if (id != null) {
            wrapper.ne("id", id);
        }
        List<AppVersionEntity> published = baseDao.selectList(wrapper);
        for (AppVersionEntity item : published) {
            AppVersionEntity patch = new AppVersionEntity();
            patch.setId(item.getId());
            patch.setStatus(0);
            updateById(patch);
        }
    }

    private QueryWrapper<AppVersionEntity> getWrapper(Map<String, Object> params) {
        Object keywordObj = params.get("keyword");
        Object statusObj = params.get("status");
        String keyword = keywordObj == null ? null : String.valueOf(keywordObj);
        String status = statusObj == null ? null : String.valueOf(statusObj);
        QueryWrapper<AppVersionEntity> wrapper = new QueryWrapper<>();
        wrapper.and(StrUtil.isNotBlank(keyword), w -> w.like("version_name", keyword)
                .or().like("release_notes", keyword)
                .or().like("file_name", keyword));
        wrapper.eq(StrUtil.isNotBlank(status), "status", status);
        return wrapper;
    }

    private void fillEntity(AppVersionDTO dto, AppVersionEntity entity) {
        if (dto == null) {
            throw new RenException("版本信息不能为空");
        }
        String versionName = StrUtil.trim(dto.getVersionName());
        if (StrUtil.isBlank(versionName)) {
            throw new RenException("请输入版本号");
        }
        if (versionName.length() > 32) {
            throw new RenException("版本号最多 32 个字符");
        }
        String downloadUrl = StrUtil.trim(dto.getDownloadUrl());
        if (StrUtil.isBlank(downloadUrl)) {
            throw new RenException("请输入下载地址");
        }
        if (downloadUrl.length() > 500) {
            throw new RenException("下载地址过长");
        }
        if (!downloadUrl.startsWith("http://") && !downloadUrl.startsWith("https://")) {
            throw new RenException("下载地址必须以 http:// 或 https:// 开头");
        }
        String releaseNotes = dto.getReleaseNotes() == null ? "" : dto.getReleaseNotes().trim();
        if (releaseNotes.length() > 4000) {
            throw new RenException("更新说明最多 4000 个字符");
        }
        entity.setVersionName(versionName);
        entity.setDownloadUrl(downloadUrl);
        entity.setFileName(StrUtil.trimToEmpty(dto.getFileName()));
        entity.setFileSize(dto.getFileSize() == null || dto.getFileSize() < 0 ? null : dto.getFileSize());
        entity.setReleaseNotes(releaseNotes);
        entity.setForceUpdate(Integer.valueOf(1).equals(dto.getForceUpdate()) ? 1 : 0);
        entity.setStatus(Integer.valueOf(1).equals(dto.getStatus()) ? 1 : 0);
    }

    private AppVersionDTO toDto(AppVersionEntity entity) {
        if (entity == null) {
            return null;
        }
        return ConvertUtils.sourceToTarget(entity, AppVersionDTO.class);
    }
}
