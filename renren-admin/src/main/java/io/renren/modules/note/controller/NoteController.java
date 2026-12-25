package io.renren.modules.note.controller;

import io.renren.common.annotation.LogOperation;
import io.renren.common.page.PageData;
import io.renren.common.utils.Result;
import io.renren.common.validator.ValidatorUtils;
import io.renren.common.validator.group.AddGroup;
import io.renren.common.validator.group.DefaultGroup;
import io.renren.common.validator.group.UpdateGroup;
import io.renren.modules.note.dto.NoteDTO;
import io.renren.modules.note.dto.NoteHotKeywordDTO;
import io.renren.modules.note.dto.NoteProfileDTO;
import io.renren.modules.note.dto.NoteSearchHistoryDTO;
import io.renren.modules.note.service.NoteService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.apache.shiro.authz.annotation.RequiresPermissions;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 笔记上传与个人学习数据
 */
@RestController
@RequestMapping("/note")
@Tag(name = "笔记上传")
@AllArgsConstructor
public class NoteController {
    private final NoteService noteService;

    @GetMapping("page")
    @Operation(summary = "分页")
    public Result<PageData<NoteDTO>> page(@Parameter(hidden = true) @RequestParam Map<String, Object> params) {
        // 普通用户由服务层按 creator=当前用户过滤；仅授权管理员查看全量。
        return new Result<PageData<NoteDTO>>().ok(noteService.page(params));
    }

    @GetMapping("overview")
    @Operation(summary = "管理端统计")
    @RequiresPermissions("note:all")
    public Result<Map<String, Object>> overview() {
        return new Result<Map<String, Object>>().ok(noteService.overview());
    }

    @GetMapping("profile")
    @Operation(summary = "当前用户资料与学习统计")
    public Result<NoteProfileDTO> profile() {
        return new Result<NoteProfileDTO>().ok(noteService.profile());
    }

    @PutMapping("profile")
    @Operation(summary = "修改当前用户资料")
    @LogOperation("修改个人资料")
    public Result<NoteProfileDTO> updateProfile(@RequestBody NoteProfileDTO dto) {
        return new Result<NoteProfileDTO>().ok(noteService.updateProfile(dto));
    }

    @GetMapping("search/suggestions")
    @Operation(summary = "搜索建议（最近搜索与热门词）")
    public Result<Map<String, Object>> searchSuggestions() {
        return new Result<Map<String, Object>>().ok(noteService.searchSuggestions());
    }

    @PostMapping("search/history")
    @Operation(summary = "记录搜索历史")
    public Result<Void> recordSearchHistory(@RequestBody NoteSearchHistoryDTO dto) {
        noteService.recordSearchHistory(dto == null ? null : dto.getKeyword());
        return new Result<>();
    }

    @GetMapping("search/history")
    @Operation(summary = "搜索历史列表")
    @RequiresPermissions("note:all")
    public Result<List<NoteSearchHistoryDTO>> searchHistory() {
        return new Result<List<NoteSearchHistoryDTO>>().ok(noteService.searchHistory());
    }

    @GetMapping("hot-keyword/list")
    @Operation(summary = "热门搜索词列表")
    @RequiresPermissions("note:all")
    public Result<List<NoteHotKeywordDTO>> hotKeywordList() {
        return new Result<List<NoteHotKeywordDTO>>().ok(noteService.hotKeywordList());
    }

    @PostMapping("hot-keyword")
    @Operation(summary = "保存热门搜索词")
    @LogOperation("保存热门搜索词")
    @RequiresPermissions("note:all")
    public Result<NoteHotKeywordDTO> saveHotKeyword(@RequestBody NoteHotKeywordDTO dto) {
        return new Result<NoteHotKeywordDTO>().ok(noteService.saveHotKeyword(dto));
    }

    @DeleteMapping("hot-keyword")
    @Operation(summary = "删除热门搜索词")
    @LogOperation("删除热门搜索词")
    @RequiresPermissions("note:all")
    public Result<Void> deleteHotKeywords(@RequestBody Long[] ids) {
        noteService.deleteHotKeywords(ids);
        return new Result<>();
    }

    @GetMapping("{id}")
    @Operation(summary = "信息")
    public Result<NoteDTO> info(@PathVariable("id") Long id) {
        return new Result<NoteDTO>().ok(noteService.get(id));
    }

    @PostMapping("{id}/favorite")
    @Operation(summary = "切换收藏状态")
    @LogOperation("收藏笔记")
    public Result<Map<String, Object>> toggleFavorite(@PathVariable("id") Long id) {
        return new Result<Map<String, Object>>().ok(noteService.toggleFavorite(id));
    }

    @DeleteMapping("{id}/favorite")
    @Operation(summary = "取消收藏")
    @LogOperation("取消收藏笔记")
    public Result<Map<String, Object>> removeFavorite(@PathVariable("id") Long id) {
        return new Result<Map<String, Object>>().ok(noteService.removeFavorite(id));
    }

    @PostMapping
    @Operation(summary = "保存")
    @LogOperation("保存笔记")
    public Result<Map<String, Object>> save(@RequestBody NoteDTO dto) {
        ValidatorUtils.validateEntity(dto, AddGroup.class, DefaultGroup.class);
        Long id = noteService.saveAndGetId(dto);
        Map<String, Object> data = new HashMap<>(1);
        data.put("id", id);
        return new Result<Map<String, Object>>().ok(data);
    }

    @PutMapping
    @Operation(summary = "修改")
    @LogOperation("修改笔记")
    public Result<Void> update(@RequestBody NoteDTO dto) {
        ValidatorUtils.validateEntity(dto, UpdateGroup.class, DefaultGroup.class);
        noteService.update(dto);
        return new Result<>();
    }

    @DeleteMapping
    @Operation(summary = "删除")
    @LogOperation("删除笔记")
    public Result<Void> delete(@RequestBody Long[] ids) {
        noteService.delete(ids);
        return new Result<>();
    }

    @PutMapping("publish")
    @Operation(summary = "发布")
    @LogOperation("发布笔记")
    @RequiresPermissions("note:all")
    public Result<Void> publish(@RequestBody Long[] ids) {
        noteService.publish(ids);
        return new Result<>();
    }
}
