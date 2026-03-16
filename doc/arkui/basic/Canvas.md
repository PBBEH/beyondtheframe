# Canvas 画布组件

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-canvas-V5
> 状态: 官方 URL 返回 404，内容来源于 OpenHarmony 文档库

## 组件说明

提供画布组件，用于自定义绘制图形。

**支持版本：** API version 8+

## 接口

```ts
Canvas(context?: CanvasRenderingContext2D | DrawingRenderingContext)
```

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| context | CanvasRenderingContext2D \| DrawingRenderingContext | 否 | 图形绘制上下文 |

## 属性

支持通用属性。

## 事件

| 名称 | 说明 |
|------|------|
| onReady(event: () => void) | Canvas组件初始化完成时触发，可在此回调中进行绘制 |

## 使用说明

1. 创建 `CanvasRenderingContext2D` 对象
2. 将其传入 `Canvas` 组件
3. 在 `onReady` 回调或其他时机调用绘制方法

## 示例

```ts
@Entry
@Component
struct CanvasExample {
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .backgroundColor('#ffff00')
        .onReady(() => {
          this.context.fillStyle = '#0000ff'
          this.context.fillRect(0, 0, 140, 140)
          this.context.fillStyle = '#ffffff'
          this.context.font = '30px'
          this.context.fillText('Hello World', 20, 75)
        })
    }
    .width('100%')
    .height('100%')
  }
}
```

## 相关文档

- [CanvasRenderingContext2D](../canvas/CanvasRenderingContext2D.md) - 画布2D渲染上下文
- [OffscreenCanvasRenderingContext2D](../canvas/OffscreenCanvasRenderingContext2D.md) - 离屏画布渲染上下文
