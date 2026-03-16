# Column 垂直线性布局容器

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-column-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-container-column.md

## 组件说明

沿垂直方向布局的容器组件。当不设置高度或宽度时，自动适配子组件大小。

**支持版本：** API version 7+，ArkTS卡片支持从 API version 9 开始，原子化服务支持从 API version 11 开始。

## 接口

```ts
Column(value?: ColumnOptions)
```

### ColumnOptions 参数

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| space | string \| number | 否 | 纵向布局元素垂直方向间距。默认值：0，取值范围：[0, +∞) |

**API 18+** 还支持 `ColumnOptionsV2`，其中 `space` 参数类型为 `LengthMetrics`。

## 属性

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| alignItems | HorizontalAlign | 设置子组件在水平方向上的对齐格式。默认值：HorizontalAlign.Center |
| justifyContent | FlexAlign | 设置子组件在垂直方向上的对齐格式。默认值：FlexAlign.Start |
| reverse | boolean | **API 12+** 是否反向布局。默认值：undefined（不反向） |

### HorizontalAlign 枚举

| 名称 | 说明 |
|------|------|
| Start | 按照语言方向起始端对齐（LTR时为左对齐） |
| Center | 居中对齐（默认值） |
| End | 按照语言方向末端对齐（LTR时为右对齐） |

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

当子组件缺少 `flexShrink` 设置时，所有子组件的主轴大小之和可以超过容器主轴大小，此时 `FlexAlign.Center` 和 `FlexAlign.End` 无法正常显示。

## 子组件

可以包含子组件。

## 示例

```ts
@Entry
@Component
struct ColumnExample {
  build() {
    Column({ space: 10 }) {
      // 水平居中对齐
      Column()
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

      Text('第一项').width('90%').height(50).backgroundColor(0xFFEFD5)
      Text('第二项').width('90%').height(50).backgroundColor(0xF5DEB3)
      Text('第三项').width('90%').height(50).backgroundColor(0xD2B48C)
    }
    .width('100%')
    .height('100%')
    .padding(10)
  }
}
```
