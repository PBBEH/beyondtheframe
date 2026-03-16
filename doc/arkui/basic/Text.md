# Text 文本组件

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-text-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-basic-components-text.md

## 组件说明

显示一段文本的组件。

**支持版本：** API version 7+，ArkTS卡片支持从 API version 9 开始，原子化服务支持从 API version 11 开始。

## 接口

```ts
Text(content?: string | Resource, value?: TextOptions)
```

## 子组件

可以包含 Span、ImageSpan、SymbolSpan、ContainerSpan 子组件。

## 属性（主要）

### 布局与对齐

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| textAlign | TextAlign | 设置文本段落在水平方向的对齐方式。默认值：TextAlign.Start |
| textVerticalAlign | TextVerticalAlign | **API 12+** 文本段落在垂直方向的对齐方式 |
| baselineOffset | number \| string | 设置文本基线的偏移量 |
| maxLines | number | 文本最大行数 |
| textOverflow | {overflow: TextOverflow} | 文本超长时的截断方式 |

### 重要：constraintSize vs maxWidth

> **修复编译错误提示：**
> - `constraintSize` 是**通用属性方法**（所有组件均可使用），参数类型为 `ConstraintSizeOptions`
>   ```ts
>   Text('...').constraintSize({ maxWidth: 200 })
>   ```
> - `.maxWidth()` **不是** Text 的方法，Text 组件没有独立的 `.maxWidth()` 方法
> - 正确做法：使用 `.constraintSize({ maxWidth: xxx })` 限制文本最大宽度

### 字体样式

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| fontColor | ResourceColor | 文本颜色 |
| fontSize | number \| string \| Resource | 文本尺寸，Length为number类型时使用fp单位 |
| fontStyle | FontStyle | 文本字体样式。默认值：FontStyle.Normal |
| fontWeight | number \| FontWeight \| string | 文本字体粗细。默认值：FontWeight.Normal |
| fontFamily | string \| Resource | 文本字体列表 |
| letterSpacing | number \| string | 文本字符间距 |
| lineHeight | number \| string \| Resource | 文本行高 |
| lineSpacing | LengthMetrics | **API 12+** 文本行间距 |
| textIndent | number \| string | **API 10+** 首行文本缩进 |

### 文本装饰

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| decoration | TextDecorationOptions | 文本装饰线（下划线、删除线等） |

### 自适应字体

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| minFontSize | number \| string \| Resource | 文本最小显示字号 |
| maxFontSize | number \| string \| Resource | 文本最大显示字号 |
| heightAdaptivePolicy | TextHeightAdaptivePolicy | 文本自适应高度的方式 |

### 文本选择与复制

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| copyOption | CopyOptions | **API 9+** 设置文本是否可复制粘贴 |
| selection | [number, number] | **API 11+** 设置文本选中范围 |
| draggable | boolean | **API 9+** 文本是否可拖拽 |

## 事件

| 名称 | 说明 |
|------|------|
| onCopy(callback) | **API 11+** 长按文本触发复制后调用 |
| onTextSelectionChange(callback) | **API 11+** 文本选中区域变化时调用 |
| onMarqueeStateChange(callback) | **API 12+** 跑马灯状态变化时调用 |

## TextController

| 方法 | 说明 |
|------|------|
| closeSelectionMenu() | 关闭自定义选择菜单 |
| setStyledString(value) | **API 12+** 设置属性字符串 |
| getLayoutManager() | **API 12+** 获取布局管理器 |
| setTextSelection(selectionStart, selectionEnd) | 设置文字选中区域并高亮显示 |

## 示例

```ts
@Entry
@Component
struct TextExample {
  build() {
    Column({ space: 10 }) {
      // 基本用法
      Text('Hello World')
        .fontSize(20)
        .fontColor(Color.Black)
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)

      // 限制最大宽度（正确做法）
      Text('这是一段很长很长很长很长的文字内容')
        .constraintSize({ maxWidth: 200 })
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .maxLines(1)

      // 自适应字体大小
      Text('自适应字体')
        .minFontSize(12)
        .maxFontSize(20)
        .width(200)
        .height(50)
    }
  }
}
```
