# 今日有进 App 图标系统

## 设计方向

这组图标以“Ink Stack / 墨叠笺”为主题：

- 暖炭黑 `#202624` 作为满版底色，避免偏青的视觉感。
- 三张错位纸页依次使用鼠尾草绿、暖灰和象牙白，延续笔记纸张层级。
- 珊瑚红只用于右上书签和末位学习点，不作为大面积背景。
- 七日学习点阵收在纸页页脚，对应应用首页的每周学习签名。
- 不使用文字、字母、数字、渐变、发光、3D 或通用钢笔笔尖。

主符号不依赖书本插画或勾线，在 48px 下仍可识别为“叠页笔记 + 珊瑚书签”，圆形、圆角方形和 Android 自适应遮罩均不会裁掉主体。

## 资产来源

导出使用 MIT 许可的开源技能 `anhao/icon-generator-skill`：

https://github.com/anhao/icon-generator-skill

技能自带脚本已复制到 `tools/icon_generator.py`，许可证见 `tools/LICENSE-icon-generator-skill.txt`。该技能只负责确定性导出，不需要 Sleek 或其他在线 AI 额度；源图由本目录的 `make_source_icon.py` 在本地绘制。

## 文件

```text
app-icons/
├─ preview.png                         图标方向与裁切预览板
├─ concepts/
│  └─ progress-page-1024.png          初版历史母版，不用于打包
├─ concepts-v2/
│  ├─ concept-sheet.png               第二代方向对比（历史）
│  ├─ concept-A-1024.png              Paper Fold 方向
│  ├─ concept-B-1024.png              Rising Page 方向
│  └─ concept-C-1024.png              Ink Spine 方向
├─ concepts-v3/
│  ├─ concept-sheet.png               第三代三配色对比
│  ├─ concept-A-1024.png              Ink Stack 最终选定方向
│  ├─ concept-B-1024.png              Paper Fold 浅色方向
│  └─ concept-C-1024.png              Coral Quire 朱砂方向
├─ source/
│  └─ icon-master-1024.png            1024×1024 不透明母版
├─ export/
│  ├─ android/
│  │  ├─ mipmap-mdpi/ic_launcher.png   48×48
│  │  ├─ mipmap-hdpi/ic_launcher.png   72×72
│  │  ├─ mipmap-xhdpi/ic_launcher.png  96×96
│  │  ├─ mipmap-xxhdpi/ic_launcher.png 144×144
│  │  ├─ mipmap-xxxhdpi/ic_launcher.png 192×192
│  │  ├─ mipmap-*/ic_launcher_foreground.png
│  │  ├─ mipmap-*/ic_launcher_background.png
│  │  ├─ mipmap-anydpi-v26/*.xml      Android 自适应图标 XML
│  │  ├─ play-store/play_store_icon.png 512×512
│  │  ├─ custom-128 / custom-216 / custom-1024
│  │  └─ extra/256x256.png、384x384.png
│  └─ ios/AppIcon.appiconset/         iOS 全套 PNG 与 Contents.json
├─ tools/icon_generator.py             开源导出脚本
├─ make_source_icon.py                 本地母版与预览绘制脚本
├─ make_v2_concepts.py                 第二代方向探索脚本
├─ make_v3_concepts.py                 第三代配色与排版探索脚本
└─ sleek-icon-run.json                 Sleek 失败记录，仅保留排查上下文
```

## 接入项目

Android 当前工程：

```powershell
cd D:\project\gk\gsy_github_app_flutter

Copy-Item '..\原型\2026-12-15\moblie\app-icons\export\android\mipmap-*' `
  'android\app\src\main\res\' -Recurse -Force
```

这会写入五档 `ic_launcher.png`、五档 Adaptive Icon 前景/背景以及 `mipmap-anydpi-v26` XML。正式替换前建议先提交或备份现有 `mipmap-*`。

iOS 工程接入时，将：

```text
export/ios/AppIcon.appiconset/
```

整体复制到 Xcode 工程的：

```text
ios/Runner/Assets.xcassets/AppIcon.appiconset/
```

并在 Xcode 的 Assets 中确认图标没有警告。

## 重新生成

本机可用的 Python：

```powershell
$py = 'D:\workbuddy\versions\5.12.3\resources\vendor\python\python.exe'
$env:PYTHONPATH = 'D:\project\gk\.tools\icon-generator-deps'
```

重新绘制母版：

```powershell
cd D:\project\gk
& $py '原型\2026-12-15\moblie\app-icons\make_source_icon.py'
```

重新导出完整打包集：

```powershell
& $py '原型\2026-12-15\moblie\app-icons\tools\icon_generator.py' `
  '原型\2026-12-15\moblie\app-icons\source\icon-master-1024.png' `
  -o '原型\2026-12-15\moblie\app-icons\export' `
  --mode cover `
  --android-adaptive `
  --adaptive-background '#202624' `
  --extra-sizes 256 384
```
