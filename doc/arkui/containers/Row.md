# Row 水平线性布局容器

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-row-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-container-row.md

## 组件说明

沿水平方向布局的容器组件。当不设置宽度或高度时，自动适配子组件大小。

**支持版本：** API version 7+，ArkTS卡片支持从 API version 9 开始，原子化服务支持从 API version 11 开始。

## 接口

```ts
Row(value?: RowOptions)
```

### RowOptions 参数

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| space | string \| number | 否 | 横向布局元素水平方向间距。默认值：0，取值范围：[0, +∞) |

**API 18+** 还支持 `RowOptionsV2`，其中 `space` 参数类型为 `LengthMetrics`。

## 属性

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| alignItems | VerticalAlign | 设置子组件在垂直方向上的对齐格式。默认值：VerticalAlign.Center |
| justifyContent | FlexAlign | **API 8+** 设置子组件在水平方向上的对齐格式。默认值：FlexAlign.Start |
| reverse | boolean | **API 12+** 是否反向布局。默认值：undefined（不反向） |

### VerticalAlign 枚举

| 名称 | 说明 |
|------|------|
| Top | 顶部对齐 |
| Center | 居中对齐（默认值） |
| Bottom | 底部对齐 |

### FlexAlign 枚举

| 名称 | 说明 |
|------|------|
| Start | 子组件在主轴方向起始端对齐（默认值） |
| Center | 子组件在主轴方向居中对齐 |
| End | 子组件在主轴方向终点端对齐 |
| SpaceBetween | 首个子组件与行首对齐，末尾子组件与行尾对齐 |
| SpaceAround | 首尾子组件到容器边缘距离与相邻间距比为1:2 |
| SpaceEvenly | 所有子组件等间距分布 |

## 重要约束

子组件默认不压缩（`flexShrink` 默认为 0），除非显式设置。

## 子组件

可以包含子组件。

## 示例

```ts
@Entry
@Component
struct RowExample {
  build() {
    Row({ space: 10 }) {
      Text('第一项').height(50).backgroundColor(0xFFEFD5).padding(10)
      Text('第二项').height(50).backgroundColor(0xF5DEB3).padding(10)
      Text('第三项').height(50).backgroundColor(0xD2B48C).padding(10)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.SpaceBetween)
    .padding(10)
  }
}
```
