# Canvas自定义绘制

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-drawing-customization-on-canvas

Canvas提供画布组件，用于自定义绘制图形，开发者使用CanvasRenderingContext2D对象和OffscreenCanvasRenderingContext2D对象在Canvas组件上进行绘制。

---

## 基本用法

### 使用CanvasRenderingContext2D

```typescript
@Entry
@Component
struct CanvasExample1 {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .backgroundColor('#F5DC62')
        .onReady(() => {
          this.context.strokeRect(50, 50, 200, 150);
        })
    }
  }
}
```

### 离屏绘制

```typescript
@Entry
@Component
struct CanvasExample2 {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private offCanvas: OffscreenCanvas = new OffscreenCanvas(600, 600);

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .backgroundColor('#F5DC62')
        .onReady(() => {
          let offContext = this.offCanvas.getContext("2d", this.settings)
          offContext.strokeRect(50, 50, 200, 150);
          let image = this.offCanvas.transferToImageBitmap();
          this.context.transferFromImageBitmap(image);
        })
    }
  }
}
```

---

## 初始化画布组件

onReady(event: () => void)是Canvas组件初始化完成时的事件回调。

```typescript
Canvas(this.context)
  .width('100%')
  .height('100%')
  .backgroundColor('#F5DC62')
  .onReady(() => {
    this.context.fillStyle = '#0097D4';
    this.context.fillRect(50, 50, 100, 100);
  })
```

---

## 绘制基础形状

```typescript
Canvas(this.context)
  .width('100%')
  .height('100%')
  .backgroundColor('#F5DC62')
  .onReady(() => {
    // 绘制矩形
    this.context.beginPath();
    this.context.rect(100, 50, 100, 100);
    this.context.stroke();
    
    // 绘制圆形
    this.context.beginPath();
    this.context.arc(150, 250, 50, 0, 6.28);
    this.context.stroke();
    
    // 绘制椭圆
    this.context.beginPath();
    this.context.ellipse(150, 450, 50, 100, Math.PI * 0.25, Math.PI * 0, Math.PI * 2);
    this.context.stroke();
  })
```

---

## 绘制文本

```typescript
Canvas(this.context)
  .width('100%')
  .height('100%')
  .backgroundColor('#F5DC62')
  .onReady(() => {
    // 文本填充
    this.context.font = '50px bolder sans-serif';
    this.context.fillText("Hello World!", 50, 100);
    
    // 文本描边
    this.context.strokeStyle = "#ff0000"
    this.context.lineWidth = 2
    this.context.font = '50px bolder sans-serif';
    this.context.strokeText("Hello World!", 50, 150);
  })
```

---

## 绘制文本边框

```typescript
@Entry
@Component
struct measureTextAndRect {
  drawText: string = "Hello World"
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .backgroundColor('#F5DC62')
        .onReady(() => {
          this.context.textBaseline = 'top'
          this.context.font = '30px monospace'
          let textWidth = this.context.measureText(this.drawText).width
          let textHeight = this.context.measureText(this.drawText).height
          this.context.fillText(this.drawText, 20, 100)
          this.context.strokeRect(20, 100, textWidth, textHeight)
        })
    }
  }
}
```

---

## 绘制图片

```typescript
@Entry
@Component
struct GetImageData {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private offCanvas: OffscreenCanvas = new OffscreenCanvas(600, 600);
  private img: ImageBitmap = new ImageBitmap("/common/images/1234.png");

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .backgroundColor('#F5DC62')
        .onReady(() => {
          let offContext = this.offCanvas.getContext("2d", this.settings)
          offContext.drawImage(this.img, 0, 0, 130, 130);
          let imageData = offContext.getImageData(50, 50, 130, 130);
          offContext.putImageData(imageData, 150, 150);
          let image = this.offCanvas.transferToImageBitmap();
          this.context.transferFromImageBitmap(image);
        })
    }
  }
}
```

---

## 渐变效果

```typescript
Canvas(this.context)
  .width('100%')
  .height('100%')
  .backgroundColor('#F5DC62')
  .onReady(() => {
    // 径向渐变
    let grad = this.context.createRadialGradient(200, 200, 50, 200, 200, 200)
    grad.addColorStop(0.0, '#E87361');
    grad.addColorStop(0.5, '#FFFFF0');
    grad.addColorStop(1.0, '#BDDB69');
    this.context.fillStyle = grad;
    this.context.fillRect(0, 0, 400, 400);
  })
```

---

## 使用Path2D

```typescript
Canvas(this.context)
  .width('100%')
  .height('100%')
  .backgroundColor('#F5DC62')
  .onReady(() => {
    let region = new Path2D();
    region.arc(100, 75, 50, 0, 6.28);
    this.context.stroke(region);
  })
```

---

## 状态变量驱动画布刷新

```typescript
@Entry
@Component
struct CanvasContentUpdate {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  @State @Watch('draw') content: string = 'Hello World';

  draw() {
    this.context.clearRect(0, 0, 400, 200);
    this.context.fillText(this.content, 50, 100);
  }

  build() {
    Column() {
      Canvas(this.context)
        .width('100%')
        .height('25%')
        .backgroundColor('rgb(39, 135, 217)')
        .onReady(() => {
          this.context.font = '65px sans-serif';
          this.context.fillText(this.content, 50, 100);
        })
      TextInput({
        text: $$this.content
      })
        .fontSize(35)
    }
  }
}
```

---

## 加载Lottie动画

```typescript
import lottie from '@ohos/lottie';

// 具体接口请参考 lottie 库文档
```

---

## 常用方法

| 方法 | 说明 |
| --- | --- |
| fill() | 对封闭路径进行填充 |
| stroke() | 进行边框绘制操作 |
| clip() | 设置当前路径为剪切路径 |
| arc() | 绘制弧线路径 |
| ellipse() | 绘制椭圆 |
| rect() | 创建矩形路径 |
| fillText() | 文本填充 |
| strokeText() | 文本描边 |
| measureText() | 文本测量 |
| drawImage() | 图像绘制 |
| createLinearGradient() | 创建线性渐变 |
| createRadialGradient() | 创建径向渐变 |

---

## 常用属性

| 属性 | 说明 |
| --- | --- |
| fillStyle | 指定绘制的填充色 |
| strokeStyle | 设置描边的颜色 |
| globalAlpha | 设置透明度 |
| lineWidth | 设置线条宽度 |
| font | 设置文本字体 |
| textAlign | 设置文本对齐方式 |
