# BeyondTheFrame 编译错误修复进度
> 生成时间：2026-03-14
> 项目路径：`D:\vibecoding\beyondtheframe`

---

## 背景
DevEco Studio 编译报 132 个 ArkTS 错误，分布在 20 个文件。
错误日志：`D:\vibecoding\log2.txt`

---

## 已修复文件（✅ 已完成）

### 1. `entry/src/main/ets/utils/ColorUtils.ets`
- 所有颜色转换函数返回类型从内联 `{ h: number, s: number, l: number }` 改为 `HSLAColor` / `HSBAColor` / `RGBAColor`
- 返回的对象字面量加了 `a: 1` 字段
- 所有解构 `const { r, g, b } = ...` 改为显式赋值

### 2. `entry/src/main/ets/utils/MathUtils.ets`
- 新增 `ScaledSize` 接口（`{ width, height, scale }`）
- `normalizeVector` 返回类型改为 `Point2D`
- `fitSize` / `fillSize` 返回类型改为 `ScaledSize`
- 添加了 `Size2D` 到 import（备用）

### 3. `entry/src/main/ets/models/LayerModel.ets`
- 新增 `LayerJSON` 接口（放在文件顶部，import 之后）
- `clone()` 中的 `{ ...this.textProps }` 改为手动属性复制
- `clone()` 中的 `vectorPaths.map(p => ({ ...p }))` 改为手动复制 VectorPath
- `toJSON()` 返回类型改为 `LayerJSON`

### 4. `entry/src/main/ets/models/ProjectModel.ets`
- 新增接口：`CanvasJSON`, `GuideJSON`, `ArtboardJSON`, `ProjectManifest`
- `import` 加了 `LayerJSON` 从 LayerModel
- `moveLayer()` 中的 `const [layer] = splice(...)` 改为 `splice(...)[0]`
- `toManifest()` 返回类型改为 `ProjectManifest`，内部用显式类型变量构建

### 5. `entry/src/main/ets/viewmodel/EditorState.ets`
- 新增 `RecentFileEntry` 接口
- `recentFiles` 类型从内联匿名对象改为 `Array<RecentFileEntry>`

### 6. `entry/src/main/ets/pages/SplashPage.ets`
- `steps.forEach(([msg, wait], idx) =>` 改为 `steps.forEach((step: [string, number], idx: number) =>` + 手动取值

### 7. `entry/src/main/ets/services/FileService.ets`
- 新增接口：`BtfLayerEntry`, `BtfData`, `LoadResult`
- import 加了 `ProjectManifest`
- `layersData` 类型改为 `BtfLayerEntry[]`
- `btfData` 类型改为 `BtfData`
- `loadProject` 返回类型改为 `Promise<LoadResult>`
- `String.fromCharCode.apply(null, ...)` 改为 `for` 循环逐字符拼接
- 类型强转改为 `(x as Object) as string/number/boolean` 模式
- `return { project, layerPixelData }` 改为 `const result: LoadResult = {...}; return result`

### 8. `entry/src/main/ets/services/RenderEngine.ets`
- import 加了 `RGBAColor`
- 4处 `drawImage(offscreenCanvas, ...)` 改为 `drawImage(offscreenCanvas.transferToImageBitmap(), ...)`
- `pickColor()` 返回类型改为 `RGBAColor`

### 9. `entry/src/main/ets/services/ExportService.ets`
- 新增 `ExportBatchItem` 接口
- `batchExport` 参数类型改为 `Array<ExportBatchItem>`
- 内部解构改为 `batchItem.config` / `batchItem.outputPath`

### 10. `entry/src/main/ets/pages/HomePage.ets`
- 新增 `TemplateInfo` 接口 `{ name, w, h }`
- `Flex({ space: { main: { value:16, unit: LengthUnit.VP }...}})` → `Flex({ space: { main: 16, cross: 16 } })`
- ForEach 内联类型改为 `TemplateInfo`
- `_getTemplatesForCategory` 函数体重构（用独立类型化数组变量代替嵌套对象字面量）

### 11. `entry/src/main/ets/pages/EditorPage.ets`
- 新增 `PanelTab` 接口
- `RIGHT_PANELS` 类型改为 `Array<PanelTab>`
- ForEach 内联类型改为 `PanelTab`

### 12. `entry/src/main/ets/pages/SettingsPage.ets`
- 新增 `SettingsItem` 接口
- `_section` Builder 参数类型改为 `Array<SettingsItem>`
- ForEach 内联类型改为 `SettingsItem`
- `_section('通用', [...])` 的匿名数组改为显式类型变量 `const generalItems: SettingsItem[]`

---

## 已修复文件（续）

### 13. `components/canvas/MainCanvas.ets` ✅
- 文件读取后确认已正确 import `rgbaToHex`，无需修改

### 14. `components/panels/LayerPanel.ets` ✅
- 文件读取后确认 `createGroupLayer` 已正确 import，无需修改

### 15. `components/panels/AdjustmentPanel.ets` ✅
- 文件读取后确认 `AdjItem` 接口已定义，`_curveCtx` 已正确声明，无需修改

### 16. `components/panels/BrushPanel.ets` ✅
- 添加 `interface BrushCatItem { cat: BrushCategory; label: string }`
- ForEach 内联类型改为 `BrushCatItem`
- `Flex space` 中 `LengthUnit.VP` 改为 `{ main: 8, cross: 8 }`

### 17. `components/panels/HistoryPanel.ets` ✅
- 添加 `interface BranchItem { id: string; name: string; color: string }`
- ForEach 内联类型改为 `BranchItem`

### 18. `components/dialogs/ExportDialog.ets` ✅
- 添加 `interface FormatInfo { id: ExportFormat; label: string; ext: string; supportsAlpha: boolean; supportsQuality: boolean }`
- `_formats` 类型改为 `Array<FormatInfo>`，ForEach 内联类型改为 `FormatInfo`

### 19. `components/dialogs/NewCanvasDialog.ets` ✅
- `Flex space LengthUnit.VP` → `{ main: 12, cross: 12 }`
- `Select.fontSize(13)` → `.font({ size: 13 })`
- `Stack.justifyContent(FlexAlign.Center)` → `.alignContent(Alignment.Center)`
- `Text.maxWidth(80)` → `.constraintSize({ maxWidth: 80 })`

### 20. `components/common/GlowButton.ets` ✅
- `LongPressGesture({ minDuration: 50 })` → `LongPressGesture({ duration: 50 })`
- `IconButton` 中 `@Prop size` 重命名为 `@Prop btnSize`，所有 `this.size` 更新为 `this.btnSize`

---

## 恢复会话方法

下次打开 Claude Code 后，将此文件路径告诉 Claude：
```
D:\vibecoding\data\BeyondTheFrame_FixProgress.md
```
然后说：**"继续修复 BeyondTheFrame 编译错误，进度文档在上面路径"**

Claude 会读取此文件，跳过已完成的部分，直接修复剩余的 8 个文件。

---

## 快速验证
修复完成后在 DevEco Studio 执行 `Build > Make Module 'entry'`，
目标：错误数从 132 → 0，只剩 WARN（deprecated API 警告可忽略，不影响运行）
