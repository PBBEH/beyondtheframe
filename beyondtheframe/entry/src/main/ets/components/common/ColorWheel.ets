/**
 * ColorWheel.ets
 * 色相/饱和度色轮 + 明度滑块
 * Beyond the Frame v1.0.0
 */

import { rgbToHSB, hsbToRGB, rgbaToHex } from '../../utils/ColorUtils'

@Component
export struct ColorWheel {
  @Prop hue: number = 0          // 0-360
  @Prop saturation: number = 100  // 0-100
  @Prop brightnessVal: number = 100  // 0-100
  @Prop alpha: number = 100          // 0-100
  @Prop elemSize: number = 200
  @State _wheelCtx: CanvasRenderingContext2D | null = null
  @State _rendered: boolean = false
  onColorChange: (h: number, s: number, b: number, a: number) => void = () => {}

  private _wheelSettings: RenderingContextSettings = new RenderingContextSettings(true)

  build() {
    Column({ space: 12 }) {
      // 色轮画布
      Stack() {
        Canvas(this._wheelCtx!)
          .width(this.elemSize)
          .height(this.elemSize)
          .onReady(() => {
            this._renderWheel()
          })

        // 选择指针
        Circle()
          .width(14)
          .height(14)
          .fill('#00000000')
          .border({ width: 2.5, color: '#FFFFFFFF', style: BorderStyle.Solid })
          .shadow({ radius: 4, color: '#00000080', offsetX: 0, offsetY: 1 })
          .position({
            x: this._getSelectorX() - 7,
            y: this._getSelectorY() - 7
          })
      }
      .width(this.elemSize)
      .height(this.elemSize)
      .clip(true)
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down || event.type === TouchType.Move) {
          const touch = event.touches[0]
          this._handleWheelTouch(touch.x, touch.y)
        }
      })

      // 明度滑块
      Column({ space: 4 }) {
        Text('明度').fontSize(11).fontColor('#FF6B6B8A')

        // 明度渐变条
        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(16)
            .borderRadius(8)
            .linearGradient({
              direction: GradientDirection.Left,
              colors: [
                ['#FF000000', 0.0],
                [this._getHSBColor(this.hue, this.saturation, 100), 1.0]
              ]
            })

          // 指针
          Circle()
            .width(18)
            .height(18)
            .fill('#FFFFFFFF')
            .border({ width: 2, color: '#FFFFFFFF', style: BorderStyle.Solid })
            .shadow({ radius: 4, color: '#00000080', offsetX: 0, offsetY: 1 })
            .offset({ x: `calc(${this.brightnessVal}% - 9px)` })
        }
        .height(18)
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down || event.type === TouchType.Move) {
            const x = event.touches[0].x
            const trackW = this.elemSize
            const pct = Math.max(0, Math.min(1, x / trackW))
            this.brightnessVal = Math.round(pct * 100)
            this._notifyChange()
          }
        })
      }

      // 不透明度滑块
      Column({ space: 4 }) {
        Text('不透明度').fontSize(11).fontColor('#FF6B6B8A')
        Stack({ alignContent: Alignment.Start }) {
          // 棋盘格背景
          Row()
            .width('100%')
            .height(16)
            .borderRadius(8)
            .linearGradient({
              direction: GradientDirection.Left,
              colors: [
                ['#00000000', 0.0],
                [this._getCurrentFullColor(), 1.0]
              ]
            })

          Circle()
            .width(18)
            .height(18)
            .fill('#FFFFFFFF')
            .border({ width: 2, color: '#FFFFFFFF', style: BorderStyle.Solid })
            .shadow({ radius: 4, color: '#00000080', offsetX: 0, offsetY: 1 })
            .offset({ x: `calc(${this.alpha}% - 9px)` })
        }
        .height(18)
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down || event.type === TouchType.Move) {
            const x = event.touches[0].x
            const pct = Math.max(0, Math.min(1, x / this.elemSize))
            this.alpha = Math.round(pct * 100)
            this._notifyChange()
          }
        })
      }
    }
    .width(this.elemSize)
  }

  private _renderWheel(): void {
    if (!this._wheelCtx) return
    const ctx = this._wheelCtx
    const cx = this.elemSize / 2
    const cy = this.elemSize / 2
    const radius = this.elemSize / 2 - 4

    ctx.clearRect(0, 0, this.elemSize, this.elemSize)

    // 绘制色相环（使用多个径向渐变扇形近似）
    const steps = 360
    for (let i = 0; i < steps; i++) {
      const startAngle = (i / steps) * Math.PI * 2 - Math.PI / 2
      const endAngle = ((i + 1) / steps) * Math.PI * 2 - Math.PI / 2
      const hue = i
      const gradient = ctx.createRadialGradient(cx, cy, 0, cx, cy, radius)
      const rgb = hsbToRGB(hue, 100, this.brightnessVal)
      gradient.addColorStop(0, '#FFFFFFFF')
      gradient.addColorStop(1, `rgb(${rgb.r},${rgb.g},${rgb.b})`)

      ctx.beginPath()
      ctx.moveTo(cx, cy)
      ctx.arc(cx, cy, radius, startAngle, endAngle)
      ctx.closePath()
      ctx.fillStyle = gradient
      ctx.fill()
    }

    // 圆形裁剪区域（外边框）
    ctx.beginPath()
    ctx.arc(cx, cy, radius, 0, Math.PI * 2)
    ctx.strokeStyle = '#FF2A2A3A'
    ctx.lineWidth = 2
    ctx.stroke()

    this._rendered = true
  }

  private _handleWheelTouch(touchX: number, touchY: number): void {
    const cx = this.elemSize / 2
    const cy = this.elemSize / 2
    const radius = this.elemSize / 2 - 4

    const dx = touchX - cx
    const dy = touchY - cy
    const dist = Math.sqrt(dx * dx + dy * dy)

    if (dist > radius) return

    // 计算色相（角度）
    let angle = Math.atan2(dy, dx) + Math.PI / 2
    if (angle < 0) angle += Math.PI * 2
    this.hue = (angle / (Math.PI * 2)) * 360

    // 计算饱和度（距离）
    this.saturation = Math.min(100, (dist / radius) * 100)

    this._notifyChange()
  }

  private _getSelectorX(): number {
    const cx = this.elemSize / 2
    const radius = this.elemSize / 2 - 4
    const angle = (this.hue / 360) * Math.PI * 2 - Math.PI / 2
    const r = (this.saturation / 100) * radius
    return cx + r * Math.cos(angle)
  }

  private _getSelectorY(): number {
    const cy = this.elemSize / 2
    const radius = this.elemSize / 2 - 4
    const angle = (this.hue / 360) * Math.PI * 2 - Math.PI / 2
    const r = (this.saturation / 100) * radius
    return cy + r * Math.sin(angle)
  }

  private _getHSBColor(h: number, s: number, b: number): string {
    const rgb = hsbToRGB(h, s, b)
    return `rgb(${rgb.r},${rgb.g},${rgb.b})`
  }

  private _getCurrentFullColor(): string {
    return this._getHSBColor(this.hue, this.saturation, this.brightnessVal)
  }

  private _notifyChange(): void {
    this.onColorChange(this.hue, this.saturation, this.brightnessVal, this.alpha)
  }
}

// ─── 颜色预设方块 ─────────────────────────────────────────────────────────────
@Component
export struct ColorSwatch {
  @Prop color: string = '#FF000000'
  @Prop elemSize: number = 28
  @Prop selected: boolean = false
  @Prop showCheckerboard: boolean = true
  onTap: () => void = () => {}

  build() {
    Stack() {
      // 棋盘格（透明色显示）
      if (this.showCheckerboard) {
        Row()
          .width(this.elemSize)
          .height(this.elemSize)
          .borderRadius(6)
          .backgroundImage($r('app.media.background'))  // 棋盘格图片
      }

      // 颜色方块
      Row()
        .width(this.elemSize)
        .height(this.elemSize)
        .borderRadius(6)
        .backgroundColor(this.color)
        .border({
          width: this.selected ? 2 : 1,
          color: this.selected ? '#FF6C63FF' : '#FF2A2A3A',
          style: BorderStyle.Solid,
        })
        .shadow(this.selected ? {
          radius: 6,
          color: '#806C63FF',
          offsetX: 0,
          offsetY: 0,
        } : {
          radius: 0,
          color: '#00000000',
          offsetX: 0,
          offsetY: 0,
        })
    }
    .width(this.elemSize)
    .height(this.elemSize)
    .onClick(this.onTap)
  }
}
