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
import io.renren.modules.note.dao.NoteFavoriteDao;
import io.renren.modules.note.dao.NoteHotKeywordDao;
import io.renren.modules.note.dao.NoteSearchHistoryDao;
import io.renren.modules.note.dto.NoteDTO;
import io.renren.modules.note.dto.NoteHotKeywordDTO;
import io.renren.modules.note.dto.NoteMediaDTO;
import io.renren.modules.note.dto.NoteProfileDTO;
import io.renren.modules.note.dto.NoteSearchHistoryDTO;
import io.renren.modules.note.entity.NoteEntity;
import io.renren.modules.note.entity.NoteFavoriteEntity;
import io.renren.modules.note.entity.NoteHotKeywordEntity;
import io.renren.modules.note.entity.NoteSearchHistoryEntity;
import io.renren.modules.note.dao.NoteDao;
import io.renren.modules.note.service.NoteService;
import io.renren.modules.security.user.SecurityUser;
import io.renren.modules.security.user.UserDetail;
import io.renren.modules.sys.dto.SysUserDTO;
import io.renren.modules.sys.entity.SysUserEntity;
import io.renren.modules.sys.enums.SuperAdminEnum;
import io.renren.modules.sys.service.SysUserService;
import org.apache.shiro.subject.Subject;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 笔记内容
 */
@Service
public class NoteServiceImpl extends BaseServiceImpl<NoteDao, NoteEntity> implements NoteService {
    private static final List<String> DEFAULT_HOT_KEYWORDS =
            Arrays.asList("申论", "行测", "语句衔接");

    private final SysUserService sysUserService;
    private final NoteFavoriteDao noteFavoriteDao;
    private final NoteSearchHistoryDao noteSearchHistoryDao;
    private final NoteHotKeywordDao noteHotKeywordDao;

    public NoteServiceImpl(SysUserService sysUserService,
                           NoteFavoriteDao noteFavoriteDao,
                           NoteSearchHistoryDao noteSearchHistoryDao,
                           NoteHotKeywordDao noteHotKeywordDao) {
        this.sysUserService = sysUserService;
        this.noteFavoriteDao = noteFavoriteDao;
        this.noteSearchHistoryDao = noteSearchHistoryDao;
        this.noteHotKeywordDao = noteHotKeywordDao;
    }

    @Override
    public PageData<NoteDTO> page(Map<String, Object> params) {
        String favorite = params.get("favorite") == null ? null : String.valueOf(params.get("favorite"));
        String favoriteSort = params.get("favoriteSort") == null ? null : String.valueOf(params.get("favoriteSort"));
        if (("1".equals(favorite) || "true".equalsIgnoreCase(favorite))
                && ("asc".equalsIgnoreCase(favoriteSort) || "desc".equalsIgnoreCase(favoriteSort))) {
            return pageFavoritesByTime(params, favoriteSort);
        }
        IPage<NoteEntity> page = baseDao.selectPage(
                getPage(params, "update_date", false),
                getWrapper(params)
        );
        List<NoteDTO> list = page.getRecords().stream().map(this::toDto).collect(Collectors.toList());
        applyFavoriteInfo(list);
        return new PageData<>(list, page.getTotal());
    }

    /**
     * 收藏列表按收藏时间排序。收藏关系在 note_favorite 中，先按收藏时间取当前用户的
     * 笔记 ID 顺序，再与笔记筛选条件取交集，避免在 note 主表上拼复杂的关联子查询。
     */
    private PageData<NoteDTO> pageFavoritesByTime(Map<String, Object> params, String favoriteSort) {
        Long userId = SecurityUser.getUserId();
        if (userId == null) {
            return new PageData<>(Collections.emptyList(), 0);
        }
        long currentPage = Math.max(1L, parseLong(params.get("page"), 1L));
        long limit = Math.max(1L, Math.min(200L, parseLong(params.get("limit"), 10L)));

        QueryWrapper<NoteFavoriteEntity> favoriteWrapper = new QueryWrapper<NoteFavoriteEntity>()
                .eq("user_id", userId);
        if ("asc".equalsIgnoreCase(favoriteSort)) {
            favoriteWrapper.orderByAsc("create_date", "id");
        } else {
            favoriteWrapper.orderByDesc("create_date", "id");
        }
        List<NoteFavoriteEntity> favorites = noteFavoriteDao.selectList(favoriteWrapper);
        if (favorites.isEmpty()) {
            return new PageData<>(Collections.emptyList(), 0);
        }

        List<NoteEntity> matchedNotes = baseDao.selectList(getWrapper(params));
        Map<Long, NoteEntity> matchedById = matchedNotes.stream()
                .collect(Collectors.toMap(NoteEntity::getId, item -> item, (left, right) -> left));
        List<NoteDTO> ordered = favorites.stream()
                .map(item -> matchedById.get(item.getNoteId()))
                .filter(Objects::nonNull)
                .map(this::toDto)
                .collect(Collectors.toList());

        long total = ordered.size();
        int fromIndex = (int) Math.min((currentPage - 1) * limit, total);
        int toIndex = (int) Math.min(fromIndex + limit, total);
        List<NoteDTO> pageList = fromIndex >= toIndex
                ? Collections.emptyList()
                : new ArrayList<>(ordered.subList(fromIndex, toIndex));
        applyFavoriteInfo(pageList);
        return new PageData<>(pageList, total);
    }

    private long parseLong(Object value, long defaultValue) {
        if (value == null) {
            return defaultValue;
        }
        try {
            return Long.parseLong(String.valueOf(value));
        } catch (NumberFormatException ignored) {
            return defaultValue;
        }
    }

    @Override
    public List<NoteDTO> list(Map<String, Object> params) {
        List<NoteDTO> list = baseDao.selectList(getWrapper(params)).stream()
                .map(this::toDto)
                .collect(Collectors.toList());
        applyFavoriteInfo(list);
        return list;
    }

    @Override
    public NoteDTO get(Long id) {
        NoteEntity entity = baseDao.selectById(id);
        if (entity != null) {
            requireNoteAccess(entity);
        }
        NoteDTO dto = toDto(entity);
        if (dto != null) {
            applyFavoriteInfo(Collections.singletonList(dto));
        }
        return dto;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(NoteDTO dto) {
        saveAndGetId(dto);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Long saveAndGetId(NoteDTO dto) {
        NoteEntity entity = ConvertUtils.sourceToTarget(dto, NoteEntity.class);
        entity.setCreator(requireUserId());
        fillEntity(dto, entity);
        insert(entity);
        return entity.getId();
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void update(NoteDTO dto) {
        NoteEntity existing = dto.getId() == null ? null : baseDao.selectById(dto.getId());
        if (existing == null) {
            throw new RenException("笔记不存在或已删除");
        }
        requireNoteAccess(existing);
        NoteEntity entity = ConvertUtils.sourceToTarget(dto, NoteEntity.class);
        fillEntity(dto, entity);
        updateById(entity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long[] ids) {
        if (ids == null || ids.length == 0) {
            return;
        }
        List<Long> idList = Arrays.asList(ids);
        if (!canManageAllData()) {
            Long userId = requireUserId();
            List<NoteEntity> owned = baseDao.selectBatchIds(idList);
            boolean hasOther = owned.stream()
                    .anyMatch(item -> !Objects.equals(item.getCreator(), userId));
            if (hasOther || owned.size() != idList.size()) {
                throw new RenException("无权删除他人笔记");
            }
        }
        deleteBatchIds(idList);
        noteFavoriteDao.delete(new QueryWrapper<NoteFavoriteEntity>().in("note_id", idList));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void publish(Long[] ids) {
        requireAllDataAdmin();
        for (Long id : ids) {
            NoteEntity entity = new NoteEntity();
            entity.setId(id);
            entity.setStatus("已发布");
            updateById(entity);
        }
    }

    @Override
    public Map<String, Object> overview() {
        requireAllDataAdmin();
        Map<String, Object> result = new HashMap<>(4);
        result.put("total", baseDao.selectCount(new QueryWrapper<>()));
        result.put("published", baseDao.selectCount(new QueryWrapper<NoteEntity>().eq("status", "已发布")));
        result.put("draft", baseDao.selectCount(new QueryWrapper<NoteEntity>().eq("status", "草稿")));
        result.put("favorites", noteFavoriteDao.selectCount(new QueryWrapper<>()));
        return result;
    }

    @Override
    public NoteProfileDTO profile() {
        Long userId = SecurityUser.getUserId();
        if (userId == null) {
            throw new RenException("登录已失效，请重新登录");
        }
        SysUserDTO user = sysUserService.get(userId);
        if (user == null) {
            throw new RenException("用户不存在");
        }

        List<NoteEntity> notes = baseDao.selectList(
                new QueryWrapper<NoteEntity>().eq("creator", userId));
        long total = notes.size();
        long published = notes.stream().filter(item -> "已发布".equals(item.getStatus())).count();
        long draft = notes.stream().filter(item -> "草稿".equals(item.getStatus())).count();
        long favoriteCount = noteFavoriteDao.selectCount(
                new QueryWrapper<NoteFavoriteEntity>().eq("user_id", userId));

        Set<LocalDate> activeDates = notes.stream()
                .map(item -> item.getUpdateDate() != null ? item.getUpdateDate() : item.getCreateDate())
                .filter(Objects::nonNull)
                .map(this::toLocalDate)
                .collect(Collectors.toSet());

        LocalDate today = LocalDate.now();
        long streakDays = 0;
        LocalDate cursor = null;
        if (activeDates.contains(today)) {
            cursor = today;
        } else if (activeDates.contains(today.minusDays(1))) {
            cursor = today.minusDays(1);
        }
        while (cursor != null && activeDates.contains(cursor)) {
            streakDays++;
            cursor = cursor.minusDays(1);
        }

        LocalDate monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        List<Boolean> weeklyCheckins = new ArrayList<>(7);
        long weeklyActiveDays = 0;
        for (int i = 0; i < 7; i++) {
            boolean checked = activeDates.contains(monday.plusDays(i));
            weeklyCheckins.add(checked);
            if (checked) {
                weeklyActiveDays++;
            }
        }

        long joinedDays = 1;
        if (user.getCreateDate() != null) {
            joinedDays = Math.max(1, ChronoUnit.DAYS.between(toLocalDate(user.getCreateDate()), today) + 1);
        }

        NoteProfileDTO result = new NoteProfileDTO();
        result.setUserId(userId);
        result.setUsername(user.getUsername());
        result.setNickname(StrUtil.isNotBlank(user.getRealName()) ? user.getRealName() : user.getUsername());
        result.setHeadUrl(StrUtil.isBlank(user.getHeadUrl()) ? "" : user.getHeadUrl());
        result.setJoinedDays(joinedDays);
        result.setTotal(total);
        result.setPublished(published);
        result.setDraft(draft);
        result.setFavoriteCount(favoriteCount);
        result.setStreakDays(streakDays);
        result.setWeeklyActiveDays(weeklyActiveDays);
        result.setWeeklyCheckins(weeklyCheckins);
        return result;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public NoteProfileDTO updateProfile(NoteProfileDTO dto) {
        Long userId = SecurityUser.getUserId();
        if (userId == null) {
            throw new RenException("登录已失效，请重新登录");
        }
        String nickname = dto == null ? "" : StrUtil.trim(dto.getNickname());
        if (StrUtil.isBlank(nickname)) {
            throw new RenException("昵称不能为空");
        }
        if (nickname.length() > 32) {
            throw new RenException("昵称最多 32 个字符");
        }
        String headUrl = dto == null || dto.getHeadUrl() == null ? "" : dto.getHeadUrl().trim();
        if (headUrl.length() > 500) {
            throw new RenException("头像地址过长");
        }

        SysUserEntity entity = new SysUserEntity();
        entity.setId(userId);
        entity.setRealName(nickname);
        // Use an empty string instead of null so MyBatis-Plus clears an old avatar.
        entity.setHeadUrl(headUrl);
        sysUserService.updateById(entity);

        UserDetail principal = SecurityUser.getUser();
        if (principal != null) {
            principal.setRealName(nickname);
            principal.setHeadUrl(headUrl);
        }
        return profile();
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> toggleFavorite(Long noteId) {
        NoteEntity note = noteId == null ? null : baseDao.selectById(noteId);
        if (note == null) {
            throw new RenException("笔记不存在或已删除");
        }
        requireNoteAccess(note);
        Long userId = requireUserId();
        NoteFavoriteEntity existing = noteFavoriteDao.selectOne(
                new QueryWrapper<NoteFavoriteEntity>()
                        .eq("user_id", userId)
                        .eq("note_id", noteId)
                        .last("limit 1"));
        boolean favorited;
        if (existing != null) {
            noteFavoriteDao.deleteById(existing.getId());
            favorited = false;
        } else {
            NoteFavoriteEntity entity = new NoteFavoriteEntity();
            entity.setUserId(userId);
            entity.setNoteId(noteId);
            noteFavoriteDao.insert(entity);
            favorited = true;
        }
        return favoriteResult(noteId, favorited);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> removeFavorite(Long noteId) {
        if (noteId == null) {
            throw new RenException("缺少笔记 ID");
        }
        Long userId = requireUserId();
        NoteEntity note = baseDao.selectById(noteId);
        if (note != null) {
            requireNoteAccess(note);
        }
        noteFavoriteDao.delete(new QueryWrapper<NoteFavoriteEntity>()
                .eq("user_id", userId)
                .eq("note_id", noteId));
        return favoriteResult(noteId, false);
    }

    @Override
    public Map<String, Object> searchSuggestions() {
        Long userId = requireUserId();
        List<NoteSearchHistoryEntity> historyRows = noteSearchHistoryDao.selectList(
                new QueryWrapper<NoteSearchHistoryEntity>()
                        .eq("user_id", userId)
                        .orderByDesc("last_search_date"));
        List<String> recent = historyRows.stream()
                .map(NoteSearchHistoryEntity::getKeyword)
                .filter(StrUtil::isNotBlank)
                .distinct()
                .limit(6)
                .collect(Collectors.toList());

        List<String> hot = noteHotKeywordDao.selectList(
                        new QueryWrapper<NoteHotKeywordEntity>()
                                .eq("enabled", 1)
                                .orderByAsc("sort")
                                .orderByAsc("id"))
                .stream()
                .map(NoteHotKeywordEntity::getKeyword)
                .filter(StrUtil::isNotBlank)
                .distinct()
                .limit(8)
                .collect(Collectors.toList());

        if (hot.isEmpty()) {
            hot = noteSearchHistoryDao.selectList(
                            new QueryWrapper<NoteSearchHistoryEntity>()
                                    .orderByDesc("search_count")
                                    .orderByDesc("last_search_date"))
                    .stream()
                    .map(NoteSearchHistoryEntity::getKeyword)
                    .filter(StrUtil::isNotBlank)
                    .distinct()
                    .limit(8)
                    .collect(Collectors.toList());
        }
        if (hot.isEmpty()) {
            hot = new ArrayList<>(DEFAULT_HOT_KEYWORDS);
        }

        Map<String, Object> result = new HashMap<>(4);
        result.put("recent", recent);
        result.put("hot", hot);
        return result;
    }

    @Override
    public void recordSearchHistory(String rawKeyword) {
        String keyword = StrUtil.trim(rawKeyword);
        if (StrUtil.isBlank(keyword)) {
            return;
        }
        if (keyword.length() > 64) {
            keyword = keyword.substring(0, 64);
        }
        Long userId = SecurityUser.getUserId();
        if (userId == null) {
            return;
        }
        NoteSearchHistoryEntity existing = noteSearchHistoryDao.selectOne(
                new QueryWrapper<NoteSearchHistoryEntity>()
                        .eq("user_id", userId)
                        .eq("keyword", keyword)
                        .last("limit 1"));
        Date now = new Date();
        if (existing != null) {
            existing.setSearchCount((existing.getSearchCount() == null ? 0L : existing.getSearchCount()) + 1);
            existing.setLastSearchDate(now);
            noteSearchHistoryDao.updateById(existing);
        } else {
            NoteSearchHistoryEntity entity = new NoteSearchHistoryEntity();
            entity.setUserId(userId);
            entity.setKeyword(keyword);
            entity.setSearchCount(1L);
            entity.setLastSearchDate(now);
            noteSearchHistoryDao.insert(entity);
        }
    }

    @Override
    public List<NoteSearchHistoryDTO> searchHistory() {
        requireAllDataAdmin();
        return noteSearchHistoryDao.selectList(
                        new QueryWrapper<NoteSearchHistoryEntity>()
                                .orderByDesc("last_search_date"))
                .stream()
                .limit(50)
                .map(item -> {
                    NoteSearchHistoryDTO dto = new NoteSearchHistoryDTO();
                    dto.setId(item.getId());
                    dto.setKeyword(item.getKeyword());
                    dto.setSearchCount(item.getSearchCount());
                    dto.setLastSearchDate(item.getLastSearchDate());
                    return dto;
                })
                .collect(Collectors.toList());
    }

    @Override
    public List<NoteHotKeywordDTO> hotKeywordList() {
        requireAllDataAdmin();
        return noteHotKeywordDao.selectList(
                        new QueryWrapper<NoteHotKeywordEntity>()
                                .orderByAsc("sort")
                                .orderByAsc("id"))
                .stream()
                .map(this::toHotKeywordDto)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public NoteHotKeywordDTO saveHotKeyword(NoteHotKeywordDTO dto) {
        requireAllDataAdmin();
        if (dto == null) {
            throw new RenException("热词不能为空");
        }
        String keyword = StrUtil.trim(dto.getKeyword());
        if (StrUtil.isBlank(keyword)) {
            throw new RenException("请输入热词");
        }
        if (keyword.length() > 32) {
            throw new RenException("热词最多 32 个字符");
        }
        QueryWrapper<NoteHotKeywordEntity> duplicate = new QueryWrapper<NoteHotKeywordEntity>()
                .eq("keyword", keyword);
        if (dto.getId() != null) {
            duplicate.ne("id", dto.getId());
        }
        if (noteHotKeywordDao.selectCount(duplicate) > 0) {
            throw new RenException("热词已存在");
        }

        NoteHotKeywordEntity entity;
        if (dto.getId() != null) {
            entity = noteHotKeywordDao.selectById(dto.getId());
            if (entity == null) {
                throw new RenException("热词不存在");
            }
        } else {
            entity = new NoteHotKeywordEntity();
        }
        entity.setKeyword(keyword);
        entity.setSort(dto.getSort() == null ? 0 : dto.getSort());
        entity.setEnabled(dto.getEnabled() == null ? 1 : (dto.getEnabled() == 0 ? 0 : 1));
        if (entity.getId() == null) {
            noteHotKeywordDao.insert(entity);
        } else {
            noteHotKeywordDao.updateById(entity);
        }
        return toHotKeywordDto(noteHotKeywordDao.selectById(entity.getId()));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteHotKeywords(Long[] ids) {
        requireAllDataAdmin();
        if (ids == null || ids.length == 0) {
            return;
        }
        noteHotKeywordDao.deleteBatchIds(Arrays.asList(ids));
    }

    private Long requireUserId() {
        Long userId = SecurityUser.getUserId();
        if (userId == null) {
            throw new RenException("登录已失效，请重新登录");
        }
        return userId;
    }

    /**
     * Full note-page access requires the note:all permission. Built-in super
     * administrators receive all permissions automatically; other users must be
     * explicitly granted the note menu/superadmin role.
     */
    private boolean canManageAllData() {
        UserDetail user = SecurityUser.getUser();
        if (user == null || user.getId() == null) {
            return false;
        }
        if (user.getSuperAdmin() != null
                && user.getSuperAdmin() == SuperAdminEnum.YES.value()) {
            return true;
        }
        Subject subject = SecurityUser.getSubject();
        return subject != null && subject.isPermitted("note:all");
    }

    private void requireAllDataAdmin() {
        if (!canManageAllData()) {
            throw new RenException("无权限查看全部笔记数据");
        }
    }

    private void requireNoteAccess(NoteEntity entity) {
        if (entity == null || canManageAllData()) {
            return;
        }
        Long userId = requireUserId();
        if (!Objects.equals(entity.getCreator(), userId)) {
            throw new RenException("无权访问该笔记");
        }
    }

    private Map<String, Object> favoriteResult(Long noteId, boolean favorited) {
        long count = noteFavoriteDao.selectCount(
                new QueryWrapper<NoteFavoriteEntity>().eq("note_id", noteId));
        Map<String, Object> result = new HashMap<>(2);
        result.put("favorited", favorited);
        result.put("favoriteCount", count);
        Date favoriteTime = null;
        Long userId = SecurityUser.getUserId();
        if (favorited && userId != null) {
            NoteFavoriteEntity mine = noteFavoriteDao.selectOne(
                    new QueryWrapper<NoteFavoriteEntity>()
                            .eq("user_id", userId)
                            .eq("note_id", noteId)
                            .orderByDesc("create_date", "id")
                            .last("limit 1"));
            if (mine != null) {
                favoriteTime = mine.getCreateDate();
            }
        }
        result.put("favoriteTime", favoriteTime);
        return result;
    }

    private void applyFavoriteInfo(List<NoteDTO> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        List<Long> noteIds = list.stream()
                .map(NoteDTO::getId)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
        if (noteIds.isEmpty()) {
            return;
        }
        List<NoteFavoriteEntity> allFavorites = noteFavoriteDao.selectList(
                new QueryWrapper<NoteFavoriteEntity>().in("note_id", noteIds));
        Map<Long, Long> countMap = allFavorites.stream()
                .collect(Collectors.groupingBy(NoteFavoriteEntity::getNoteId, Collectors.counting()));

        Long userId = SecurityUser.getUserId();
        Set<Long> myFavoriteIds = new HashSet<>();
        Map<Long, Date> myFavoriteTimes = new HashMap<>();
        if (userId != null) {
            for (NoteFavoriteEntity favorite : allFavorites) {
                if (!Objects.equals(userId, favorite.getUserId())) {
                    continue;
                }
                myFavoriteIds.add(favorite.getNoteId());
                Date existing = myFavoriteTimes.get(favorite.getNoteId());
                if (existing == null || (favorite.getCreateDate() != null
                        && favorite.getCreateDate().after(existing))) {
                    myFavoriteTimes.put(favorite.getNoteId(), favorite.getCreateDate());
                }
            }
        }
        for (NoteDTO dto : list) {
            dto.setFavorited(myFavoriteIds.contains(dto.getId()));
            dto.setFavoriteCount(countMap.getOrDefault(dto.getId(), 0L).intValue());
            dto.setFavoriteTime(myFavoriteTimes.get(dto.getId()));
        }
    }

    private QueryWrapper<NoteEntity> getWrapper(Map<String, Object> params) {
        String keyword = (String) params.get("keyword");
        String subject = (String) params.get("subject");
        String status = (String) params.get("status");
        String id = (String) params.get("id");
        String favorite = params.get("favorite") == null ? null : String.valueOf(params.get("favorite"));

        QueryWrapper<NoteEntity> wrapper = new QueryWrapper<>();
        if (!canManageAllData()) {
            wrapper.eq("creator", requireUserId());
        }
        wrapper.eq(StrUtil.isNotBlank(id), "id", id);
        wrapper.and(StrUtil.isNotBlank(keyword), w -> w.like("title", keyword)
                .or().like("summary", keyword)
                .or().like("content", keyword)
                .or().like("subject", keyword));
        wrapper.eq(StrUtil.isNotBlank(subject), "subject", subject);
        wrapper.eq(StrUtil.isNotBlank(status), "status", status);
        if ("1".equals(favorite) || "true".equalsIgnoreCase(favorite)) {
            Long userId = SecurityUser.getUserId();
            if (userId == null) {
                wrapper.eq("id", -1L);
            } else {
                wrapper.inSql("id", "select note_id from note_favorite where user_id = " + userId);
            }
        } else if ("0".equals(favorite) || "false".equalsIgnoreCase(favorite)) {
            Long userId = SecurityUser.getUserId();
            if (userId == null) {
                // No current user means nothing is favorited.
            } else {
                wrapper.notInSql("id", "select note_id from note_favorite where user_id = " + userId);
            }
        }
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
        dto.setFavorited(false);
        dto.setFavoriteCount(0);
        dto.setFavoriteTime(null);
        return dto;
    }

    private NoteHotKeywordDTO toHotKeywordDto(NoteHotKeywordEntity entity) {
        if (entity == null) {
            return null;
        }
        NoteHotKeywordDTO dto = new NoteHotKeywordDTO();
        dto.setId(entity.getId());
        dto.setKeyword(entity.getKeyword());
        dto.setSort(entity.getSort());
        dto.setEnabled(entity.getEnabled());
        dto.setCreateDate(entity.getCreateDate());
        dto.setUpdateDate(entity.getUpdateDate());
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
                    .orElseGet(() -> media.stream()
                            .filter(item -> "video".equals(item.getType()))
                            .map(NoteMediaDTO::getPoster)
                            .filter(StrUtil::isNotBlank)
                            .findFirst()
                            .orElse(""));
            // Empty string is intentional: MyBatis-Plus skips null fields, so
            // this is required to clear the old cover when all media is removed.
            entity.setCover(cover);
        } else {
            entity.setCover(dto.getCover());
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

    private LocalDate toLocalDate(Date date) {
        return Instant.ofEpochMilli(date.getTime())
                .atZone(ZoneId.systemDefault())
                .toLocalDate();
    }
}
