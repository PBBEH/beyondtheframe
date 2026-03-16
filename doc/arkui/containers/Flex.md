# Flex 弹性布局容器

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-flex-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-container-flex.md

## 组件说明

Flex 是以弹性方式布局子组件的容器组件，能够高效地排列、对齐子元素并分配剩余空间。

**性能提示：** Flex组件在渲染时存在二次布局过程，因此在对性能有严格要求的场景下，建议使用 Column、Row 代替。

**支持版本：** API version 7+，ArkTS卡片支持从 API version 9 开始，原子化服务支持从 API version 11 开始。

## 接口

```ts
Flex(value?: FlexOptions)
```

### FlexOptions 参数

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| direction | FlexDirection | 否 | 子组件在Flex容器上排列的方向，即主轴的方向。默认值：FlexDirection.Row |
| wrap | FlexWrap | 否 | Flex容器是单行/列还是多行/列排列。默认值：FlexWrap.NoWrap |
| justifyContent | FlexAlign | 否 | 所有子组件在Flex容器主轴上的对齐格式。默认值：FlexAlign.Start |
| alignItems | ItemAlign | 否 | 所有子组件在Flex容器交叉轴上的对齐格式。默认值：ItemAlign.Start |
| alignContent | FlexAlign | 否 | 交叉轴中有额外的空间时，多行内容的对齐方式。仅在wrap为Wrap或WrapReverse下生效。默认值：FlexAlign.Start |
| space | FlexSpaceOptions | 否 | **API 12+** 所有子组件主轴/交叉轴的space。space为负数、百分比或者justifyContent设置后不生效。 |

### FlexDirection 枚举

| 名称 | 说明 |
|------|------|
| Row | 主轴为水平方向，子组件从起始端沿着水平方向开始排布（默认值） |
| RowReverse | 主轴为水平方向，子组件从终点端沿着水平方向开始排布 |
| Column | 主轴为垂直方向，子组件从起始端沿着垂直方向开始排布 |
| ColumnReverse | 主轴为垂直方向，子组件从终点端沿着垂直方向开始排布 |

### FlexWrap 枚举

| 名称 | 说明 |
|------|------|
| NoWrap | 不换行，若超出父容器则截断（默认值） |
| Wrap | 换行，每行子组件按照主轴方向排列 |
| WrapReverse | 换行，每行子组件按照主轴反方向排列 |

### FlexAlign 枚举

| 名称 | 说明 |
|------|------|
| Start | 子组件在主轴方向起始端对齐 |
| Center | 子组件在主轴方向居中对齐 |
| End | 子组件在主轴方向终点端对齐 |
| SpaceBetween | 首个子组件与行首对齐，末尾子组件与行尾对齐，其余子组件等间距分布 |
| SpaceAround | 首尾子组件到父容器边缘距离与相邻子组件的间距比为1:2 |
| SpaceEvenly | 所有子组件等间距分布 |

### FlexSpaceOptions（API 12+）

| 参数名 | 类型 | 说明 |
|--------|------|------|
| main | LengthMetrics | 主轴方向子组件间距（不影响首尾子组件与边缘的距离） |
| cross | LengthMetrics | 交叉轴方向行/列间距 |

> **重要提示（修复编译错误）：** `space` 参数类型为 `FlexSpaceOptions`，其 `main` 和 `cross` 属性类型为 `LengthMetrics`（来自 `@kit.ArkUI`），而非简单的 number。
> 正确用法：`Flex({ space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(5) } })`

## 默认行为

- 主轴方向未设置大小时，Flex 在主轴方向自动扩展到父容器大小，不像 Column/Row 跟随子组件大小
- 无子组件或未设置尺寸时，宽高默认为 -1
- 主轴长度可设置为 'auto' 以根据子组件自适应

## 子组件

可以包含子组件。

## 示例

```ts
@Entry
@Component
struct FlexExample {
  build() {
    Column({ space: 5 }) {
      // 水平布局，主轴居中对齐
      Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.Center }) {
        Text('1').width(50).height(50).backgroundColor(0xF5DEB3)
        Text('2').width(50).height(50).backgroundColor(0xD2B48C)
        Text('3').width(50).height(50).backgroundColor(0xF5DEB3)
      }
      .width('90%').height(70).backgroundColor(0xAFEEEE)

      // 换行布局（API 12+ space 使用 LengthMetrics）
      // import { LengthMetrics } from '@kit.ArkUI'
      // Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(10) } }) { ... }
    }.width('100%')
  }
}
```
