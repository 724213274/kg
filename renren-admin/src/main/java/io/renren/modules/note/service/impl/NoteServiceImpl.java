package io.renren.modules.note.service.impl;

import cn.hutool.core.util.StrUtil;
import cn.hutool.http.HtmlUtil;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import io.renren.common.exception.RenException;
import io.renren.common.page.PageData;
import io.renren.common.service.impl.BaseServiceImpl;
import io.renren.common.utils.ConvertUtils;
import io.renren.common.utils.JsonUtils;
import io.renren.common.xss.XssUtils;
import io.renren.modules.note.dao.NoteDao;
import io.renren.modules.note.dto.NoteDTO;
import io.renren.modules.note.dto.NoteMediaDTO;
import io.renren.modules.note.entity.NoteEntity;
import io.renren.modules.note.service.NoteService;
import io.renren.modules.sys.dto.SysUserDTO;
import io.renren.modules.sys.service.SysUserService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 笔记内容
 */
@Service
public class NoteServiceImpl extends BaseServiceImpl<NoteDao, NoteEntity> implements NoteService {
    private final SysUserService sysUserService;

    public NoteServiceImpl(SysUserService sysUserService) {
        this.sysUserService = sysUserService;
    }

    @Override
    public PageData<NoteDTO> page(Map<String, Object> params) {
        IPage<NoteEntity> page = baseDao.selectPage(
                getPage(params, "update_date", false),
                getWrapper(params)
        );
        List<NoteDTO> list = page.getRecords().stream().map(this::toDto).collect(Collectors.toList());
        return new PageData<>(list, page.getTotal());
    }

    @Override
    public List<NoteDTO> list(Map<String, Object> params) {
        return baseDao.selectList(getWrapper(params)).stream().map(this::toDto).collect(Collectors.toList());
    }

    @Override
    public NoteDTO get(Long id) {
        return toDto(baseDao.selectById(id));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(NoteDTO dto) {
        NoteEntity entity = ConvertUtils.sourceToTarget(dto, NoteEntity.class);
        fillEntity(dto, entity);
        insert(entity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void update(NoteDTO dto) {
        NoteEntity entity = ConvertUtils.sourceToTarget(dto, NoteEntity.class);
        fillEntity(dto, entity);
        updateById(entity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long[] ids) {
        deleteBatchIds(Arrays.asList(ids));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void publish(Long[] ids) {
        for (Long id : ids) {
            NoteEntity entity = new NoteEntity();
            entity.setId(id);
            entity.setStatus("已发布");
            updateById(entity);
        }
    }

    @Override
    public Map<String, Object> overview() {
        Map<String, Object> result = new HashMap<>(3);
        result.put("total", baseDao.selectCount(new QueryWrapper<>()));
        result.put("published", baseDao.selectCount(new QueryWrapper<NoteEntity>().eq("status", "已发布")));
        result.put("draft", baseDao.selectCount(new QueryWrapper<NoteEntity>().eq("status", "草稿")));
        return result;
    }

    private QueryWrapper<NoteEntity> getWrapper(Map<String, Object> params) {
        String keyword = (String) params.get("keyword");
        String subject = (String) params.get("subject");
        String status = (String) params.get("status");
        String id = (String) params.get("id");

        QueryWrapper<NoteEntity> wrapper = new QueryWrapper<>();
        wrapper.eq(StrUtil.isNotBlank(id), "id", id);
        wrapper.and(StrUtil.isNotBlank(keyword), w -> w.like("title", keyword).or().like("summary", keyword));
        wrapper.eq(StrUtil.isNotBlank(subject), "subject", subject);
        wrapper.eq(StrUtil.isNotBlank(status), "status", status);
        return wrapper;
    }

    private NoteDTO toDto(NoteEntity entity) {
        if (entity == null) {
            return null;
        }
        NoteDTO dto = ConvertUtils.sourceToTarget(entity, NoteDTO.class);
        dto.setMedia(JsonUtils.parseArray(entity.getMedia(), NoteMediaDTO.class));
        dto.setCreatorName(resolveCreatorName(entity.getCreator()));
        dto.setCreatorNameID(entity.getCreator());
        return dto;
    }

    private String resolveCreatorName(Long creatorId) {
        if (creatorId == null) {
            return null;
        }
        SysUserDTO user = sysUserService.get(creatorId);
        if (user == null || StrUtil.isBlank(user.getUsername())) {
            return null;
        }
        return user.getUsername();
    }

    private void fillEntity(NoteDTO dto, NoteEntity entity) {
        List<NoteMediaDTO> media = dto.getMedia() == null ? Collections.emptyList() : dto.getMedia();
        entity.setMedia(JsonUtils.toJsonString(media));

        if (!"行测".equals(dto.getSubject()) && !"申论".equals(dto.getSubject())) {
            throw new RenException("科目只能是行测或申论");
        }

        String content = XssUtils.filter(dto.getContent() == null ? "" : dto.getContent());
        entity.setTitle(HtmlUtil.cleanHtmlTag(dto.getTitle() == null ? "" : dto.getTitle()).trim());
        entity.setContent(content);
        entity.setStatus("已发布".equals(dto.getStatus()) ? "已发布" : "草稿");
        entity.setType(detectType(content, media));

        String summary = HtmlUtil.cleanHtmlTag(dto.getSummary() == null ? "" : dto.getSummary()).trim();
        entity.setSummary(StrUtil.isBlank(summary) ? buildSummary(content) : summary);

        if (StrUtil.isBlank(dto.getCover())) {
            String cover = media.stream()
                    .filter(item -> "image".equals(item.getType()))
                    .map(NoteMediaDTO::getUrl)
                    .filter(StrUtil::isNotBlank)
                    .findFirst()
                    .orElse("");
            // Empty string is intentional: MyBatis-Plus skips null fields, so
            // this is required to clear the old cover when all images are removed.
            entity.setCover(cover);
        }
    }

    private String buildSummary(String content) {
        String text = HtmlUtil.cleanHtmlTag(content == null ? "" : content)
                .replaceAll("\\s+", " ")
                .trim();
        return text.length() > 120 ? text.substring(0, 120) : text;
    }

    private String detectType(String content, List<NoteMediaDTO> media) {
        String text = HtmlUtil.cleanHtmlTag(content == null ? "" : content).trim();
        if (StrUtil.isNotBlank(text)) {
            return "图文";
        }
        if (media.stream().anyMatch(item -> "video".equals(item.getType()))) {
            return "视频";
        }
        if (media.stream().anyMatch(item -> "image".equals(item.getType()))) {
            return "图片";
        }
        return "图文";
    }
}
