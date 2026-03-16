# CanvasRenderingContext2D 画布2D渲染上下文

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-canvasrenderingcontext2d-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-canvasrenderingcontext2d.md

## 说明

使用 RenderingContext 在 Canvas 组件上进行绘制，绘制对象可以是矩形、文本、图片等。

**支持版本：** API version 8+

## 构造函数

```ts
// 基础构造
constructor(settings?: RenderingContextSettings)

// API 12+ 支持单位参数
constructor(settings?: RenderingContextSettings, unit?: LengthMetricsUnit)
```

### RenderingContextSettings

| 参数名 | 类型 | 说明 |
|--------|------|------|
| antialias | boolean | 是否开启抗锯齿，默认值：false |

## 属性

### 填充与描边

| 名称 | 类型 | 说明 |
|------|------|------|
| fillStyle | string \| number \| CanvasGradient \| CanvasPattern | 指定绘制的填充色 |
| strokeStyle | string \| number \| CanvasGradient \| CanvasPattern | 线段的颜色 |
| lineWidth | number | 设置绘制线条的宽度（只写） |
| lineCap | CanvasLineCap | 线条末端样式：butt/round/square |
| lineJoin | CanvasLineJoin | 线条相交的方式：round/bevel/miter |
| miterLimit | number | 设置斜接面限制值 |

### 文本

| 名称 | 类型 | 说明 |
|------|------|------|
| font | string | 文本绘制字体（如 '30px sans-serif'） |
| textAlign | CanvasTextAlign | 文本对齐方式：left/right/center/start/end |
| textBaseline | CanvasTextBaseline | 文本基线：alphabetic/top/hanging/middle/ideographic/bottom |
| letterSpacing | string | **API 18+** 文字间距 |

### 阴影

| 名称 | 类型 | 说明 |
|------|------|------|
| shadowBlur | number | 设置阴影模糊级别 |
| shadowColor | string | 设置阴影的颜色 |
| shadowOffsetX | number | 设置阴影距形状水平方向的偏移距离 |
| shadowOffsetY | number | 设置阴影距形状垂直方向的偏移距离 |

### 透明度与滤镜

| 名称 | 类型 | 说明 |
|------|------|------|
| globalAlpha | number | 设置透明度，0.0（完全透明）到1.0（完全不透明） |
| globalCompositeOperation | string | 设置合成操作的方式 |
| filter | string | **API 12+** 设置滤镜效果 |

### 只读属性

| 名称 | 类型 | 说明 |
|------|------|------|
| width | number | 画布宽度 |
| height | number | 画布高度 |
| canvas | Canvas | **API 12+** 关联的 Canvas 组件对象 |

## 方法

### 路径操作

| 方法 | 说明 |
|------|------|
| `beginPath()` | 创建一个新的绘制路径 |
| `moveTo(x, y)` | 路径从当前点移动到指定点 |
| `lineTo(x, y)` | 增加一个新点并创建一条线 |
| `closePath()` | 关闭当前路径 |
| `arc(x, y, radius, startAngle, endAngle, anticlockwise?)` | 绘制弧线 |
| `arcTo(x1, y1, x2, y2, radius)` | 依据控制点和半径绘制弧线 |
| `ellipse(x, y, radiusX, radiusY, rotation, startAngle, endAngle, anticlockwise?)` | 绘制椭圆 |
| `rect(x, y, w, h)` | 创建矩形路径 |
| `roundRect(x, y, w, h, radii)` | **API 20+** 创建圆角矩形路径 |
| `bezierCurveTo(cp1x, cp1y, cp2x, cp2y, x, y)` | 三次贝塞尔曲线 |
| `quadraticCurveTo(cpx, cpy, x, y)` | 二次贝塞尔曲线 |

### 绘制操作

| 方法 | 说明 |
|------|------|
| `fill(fillRule?)` | 对封闭路径进行填充 |
| `stroke(path?)` | 进行边框绘制操作 |
| `clip(fillRule?)` | 设置当前路径为裁剪区域 |
| `fillRect(x, y, w, h)` | 填充一个矩形 |
| `strokeRect(x, y, w, h)` | 绘制矩形边框 |
| `clearRect(x, y, w, h)` | 清除指定区域内的内容 |
| `fillText(text, x, y, maxWidth?)` | 绘制填充类文本 |
| `strokeText(text, x, y, maxWidth?)` | 绘制描边类文本 |
| `drawImage(image, ...)` | 绘制图像到画布 |

### 变换操作

| 方法 | 说明 |
|------|------|
| `scale(x, y)` | 缩放变换 |
| `rotate(angle)` | 旋转变换（弧度） |
| `translate(x, y)` | 平移变换 |
| `transform(a, b, c, d, e, f)` | 设置变换矩阵 |
| `setTransform(a, b, c, d, e, f)` | 重置当前变换为恒等矩阵，再创建新变换 |
| `resetTransform()` | **API 12+** 重置当前变换为恒等矩阵 |

### 状态管理

| 方法 | 说明 |
|------|------|
| `save()` | 保存绘图上下文 |
| `restore()` | 恢复保存的绘图上下文 |
| `saveLayer()` | **API 12+** 保存当前图层，返回图层描述 |
| `restoreLayer()` | **API 12+** 恢复图层 |
| `reset()` | **API 12+** 重置Canvas |

### 图像数据

| 方法 | 说明 |
|------|------|
| `createImageData(sw, sh)` | 创建 ImageData 对象 |
| `getImageData(sx, sy, sw, sh)` | 获取指定区域的像素数据 |
| `putImageData(imagedata, dx, dy, ...)` | 将 ImageData 数据写入画布 |

### 工具方法

| 方法 | 说明 |
|------|------|
| `measureText(text)` | 返回 TextMetrics 对象（包含文字宽度等信息） |
| `createLinearGradient(x0, y0, x1, y1)` | 创建线性渐变 |
| `createRadialGradient(x0, y0, r0, x1, y1, r1)` | 创建径向渐变 |
| `createPattern(image, repetition)` | 使用图像创建模式 |

## 示例

```ts
@Entry
@Component
struct CanvasExample {
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  build() {
    Canvas(this.context)
      .width(300)
      .height(300)
      .onReady(() => {
        // 绘制矩形
        this.context.fillStyle = '#0000ff'
        this.context.fillRect(20, 20, 100, 100)

        // 绘制圆形
        this.context.beginPath()
        this.context.arc(200, 75, 50, 0, Math.PI * 2)
        this.context.fillStyle = '#ff0000'
        this.context.fill()

        // 绘制文本
        this.context.fillStyle = '#000000'
        this.context.font = '20px sans-serif'
        this.context.fillText('Hello Canvas', 20, 200)

        // 使用变换
        this.context.save()
        this.context.translate(150, 150)
        this.context.rotate(Math.PI / 4)
        this.context.fillStyle = '#00ff00'
        this.context.fillRect(-25, -25, 50, 50)
        this.context.restore()
      })
  }
}
```

## 重要说明

> **修复编译错误提示：**
> - `CanvasRenderingContext2D` 用于 **Canvas 组件**的绘制上下文，需要通过 `Canvas(this.context)` 传入
> - `OffscreenCanvasRenderingContext2D` 用于**离屏绘制**，构造时需要传入宽高，不能互换使用
> - Canvas不可见时避免频繁绘制调用，以防止命令队列积压
