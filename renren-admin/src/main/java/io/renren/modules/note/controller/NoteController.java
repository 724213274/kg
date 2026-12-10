package io.renren.modules.note.controller;

import io.renren.common.annotation.LogOperation;
import io.renren.common.page.PageData;
import io.renren.common.utils.Result;
import io.renren.common.validator.ValidatorUtils;
import io.renren.common.validator.group.AddGroup;
import io.renren.common.validator.group.DefaultGroup;
import io.renren.common.validator.group.UpdateGroup;
import io.renren.modules.note.dto.NoteDTO;
import io.renren.modules.note.service.NoteService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.apache.shiro.authz.annotation.RequiresPermissions;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 笔记上传
 */
@RestController
@RequestMapping("/note")
@Tag(name = "笔记上传")
@AllArgsConstructor
public class NoteController {
    private final NoteService noteService;

    @GetMapping("page")
    @Operation(summary = "分页")
    @RequiresPermissions("note:all")
    public Result<PageData<NoteDTO>> page(@Parameter(hidden = true) @RequestParam Map<String, Object> params) {
        return new Result<PageData<NoteDTO>>().ok(noteService.page(params));
    }

    @GetMapping("overview")
    @Operation(summary = "统计")
    @RequiresPermissions("note:all")
    public Result<Map<String, Object>> overview() {
        return new Result<Map<String, Object>>().ok(noteService.overview());
    }

    @GetMapping("{id}")
    @Operation(summary = "信息")
    @RequiresPermissions("note:all")
    public Result<NoteDTO> info(@PathVariable("id") Long id) {
        return new Result<NoteDTO>().ok(noteService.get(id));
    }

    @PostMapping
    @Operation(summary = "保存")
    @LogOperation("保存笔记")
    @RequiresPermissions("note:all")
    public Result save(@RequestBody NoteDTO dto) {
        ValidatorUtils.validateEntity(dto, AddGroup.class, DefaultGroup.class);
        noteService.save(dto);
        return new Result();
    }

    @PutMapping
    @Operation(summary = "修改")
    @LogOperation("修改笔记")
    @RequiresPermissions("note:all")
    public Result update(@RequestBody NoteDTO dto) {
        ValidatorUtils.validateEntity(dto, UpdateGroup.class, DefaultGroup.class);
        noteService.update(dto);
        return new Result();
    }

    @DeleteMapping
    @Operation(summary = "删除")
    @LogOperation("删除笔记")
    @RequiresPermissions("note:all")
    public Result delete(@RequestBody Long[] ids) {
        noteService.delete(ids);
        return new Result();
    }

    @PutMapping("publish")
    @Operation(summary = "发布")
    @LogOperation("发布笔记")
    @RequiresPermissions("note:all")
    public Result publish(@RequestBody Long[] ids) {
        noteService.publish(ids);
        return new Result();
    }
}
