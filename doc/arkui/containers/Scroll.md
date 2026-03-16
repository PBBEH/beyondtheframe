# Scroll 滚动容器

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-scroll-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-container-scroll.md

## 组件说明

可滚动的容器组件，当子组件的布局尺寸超过 Scroll 的尺寸时，内容可以滚动。

**支持版本：** API version 7+

**约束：** 单个子组件，子组件最大尺寸 API 21+ 为 16,777,216px，API 20 及以下为 1,000,000px。

## 接口

```ts
Scroll(scroller?: Scroller)
```

## 属性

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| scrollable | ScrollDirection | 滚动方向。默认值：ScrollDirection.Vertical |
| scrollBar | BarState | 滚动条状态。默认值：BarState.Auto |
| scrollBarColor | string \| Color \| number | 滚动条颜色 |
| scrollBarWidth | string \| number | 滚动条宽度 |
| scrollSnap | ScrollSnapOptions | 限制滚动结束后的位置 |
| edgeEffect | EdgeEffect | 边缘滑动效果。默认值：EdgeEffect.None |
| enableScrollInteraction | boolean | 是否支持手势滚动。默认值：true |
| enablePaging | boolean | 是否开启划页功能。默认值：false |
| friction | number \| Resource | 摩擦系数（惯性滚动摩擦），取值范围(0, +∞)，默认值：0.6 |
| nestedScroll | NestedScrollOptions | 嵌套滚动设置 |

### ScrollDirection 枚举

| 名称 | 说明 |
|------|------|
| Vertical | 竖直滚动（默认值） |
| Horizontal | 水平滚动 |
| Free | 自由滚动 |
| None | 禁止滚动 |

## 事件

| 名称 | 说明 |
|------|------|
| onWillScroll | 滚动前触发，可通过返回值控制是否允许滚动及滚动量 |
| onDidScroll | 滚动时触发，返回滚动偏移量和状态 |
| onScrollFrameBegin | 每帧滚动开始前触发 |
| onScrollEdge | 滚动到边缘时触发 |
| onScrollStart | 滚动开始时触发 |
| onScrollStop | 滚动停止时触发 |

## Scroller 控制器

```ts
scroller: Scroller = new Scroller()
```

### Scroller 方法

| 方法 | 说明 |
|------|------|
| scrollTo(value: ScrollOptions) | 滚动到指定位置，支持动画 |
| scrollEdge(value: Edge) | 滚动到边缘（Top/Bottom/Start/End） |
| scrollBy(dx: Length, dy: Length) | 相对滚动指定距离 |
| scrollToIndex(value: number, smooth?: boolean, align?: ScrollAlign) | 滚动到列表项索引位置 |
| fling(velocity: number) | 以指定速度开始惯性滚动 |
| currentOffset() | 返回当前滚动偏移 `{xOffset: number, yOffset: number}` |
| contentSize() | 返回内容区总尺寸（API 22+） |
| getItemRect(index: number) | 获取子组件的位置和大小 |

## 示例

```ts
@Entry
@Component
struct ScrollExample {
  scroller: Scroller = new Scroller()

  build() {
    Scroll(this.scroller) {
      Column({ space: 10 }) {
        ForEach([...Array(20).keys()], (item: number) => {
          Text(`Item ${item}`)
            .width('90%')
            .height(80)
            .backgroundColor(0xFFFFFF)
            .textAlign(TextAlign.Center)
            .fontSize(16)
        })
      }
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
    .width('100%')
    .height('100%')
  }
}
```
