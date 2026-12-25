package io.renren.modules.appversion.controller;

import io.renren.common.annotation.LogOperation;
import io.renren.common.page.PageData;
import io.renren.common.utils.Result;
import io.renren.modules.appversion.dto.AppVersionDTO;
import io.renren.modules.appversion.service.AppVersionService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.apache.shiro.authz.annotation.RequiresPermissions;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

/**
 * APP 版本控制
 */
@RestController
@RequestMapping("/app/version")
@Tag(name = "APP版本控制")
@AllArgsConstructor
public class AppVersionController {
    private final AppVersionService appVersionService;

    /**
     * App 启动/手动检查更新使用；不要求登录，只返回当前已发布版本元数据。
     */
    @GetMapping("latest")
    @Operation(summary = "获取最新已发布版本（App 公开接口）")
    public Result<AppVersionDTO> latest() {
        return new Result<AppVersionDTO>().ok(appVersionService.latest());
    }

    @GetMapping("page")
    @Operation(summary = "分页")
    @RequiresPermissions("app:version:all")
    public Result<PageData<AppVersionDTO>> page(@Parameter(hidden = true) @RequestParam Map<String, Object> params) {
        return new Result<PageData<AppVersionDTO>>().ok(appVersionService.page(params));
    }

    @GetMapping("{id}")
    @Operation(summary = "信息")
    @RequiresPermissions("app:version:all")
    public Result<AppVersionDTO> info(@PathVariable("id") Long id) {
        return new Result<AppVersionDTO>().ok(appVersionService.get(id));
    }

    @PostMapping("upload")
    @Operation(summary = "上传 APK 安装包")
    @LogOperation("上传APP安装包")
    @RequiresPermissions("app:version:all")
    public Result<Map<String, Object>> upload(@RequestParam("file") MultipartFile file) {
        return new Result<Map<String, Object>>().ok(appVersionService.uploadApk(file));
    }

    @PostMapping
    @Operation(summary = "保存版本")
    @LogOperation("保存APP版本")
    @RequiresPermissions("app:version:all")
    public Result<Void> save(@RequestBody AppVersionDTO dto) {
        appVersionService.save(dto);
        return new Result<>();
    }

    @PutMapping
    @Operation(summary = "修改版本")
    @LogOperation("修改APP版本")
    @RequiresPermissions("app:version:all")
    public Result<Void> update(@RequestBody AppVersionDTO dto) {
        appVersionService.update(dto);
        return new Result<>();
    }

    @DeleteMapping
    @Operation(summary = "删除版本")
    @LogOperation("删除APP版本")
    @RequiresPermissions("app:version:all")
    public Result<Void> delete(@RequestBody Long[] ids) {
        appVersionService.delete(ids);
        return new Result<>();
    }

    @PutMapping("{id}/publish")
    @Operation(summary = "发布版本")
    @LogOperation("发布APP版本")
    @RequiresPermissions("app:version:all")
    public Result<Void> publish(@PathVariable("id") Long id) {
        appVersionService.publish(id);
        return new Result<>();
    }

    @PutMapping("{id}/unpublish")
    @Operation(summary = "下架版本")
    @LogOperation("下架APP版本")
    @RequiresPermissions("app:version:all")
    public Result<Void> unpublish(@PathVariable("id") Long id) {
        appVersionService.unpublish(id);
        return new Result<>();
    }
}
