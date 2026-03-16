/**
 * GlowSlider.ets
 * 发光滑块组件
 * Beyond the Frame v1.0.0
 */

import { clamp } from '../../utils/MathUtils'

@Component
export struct GlowSlider {
  @Prop value: number = 50
  @Prop min: number = 0
  @Prop max: number = 100
  @Prop step: number = 1
  @Prop label: string = ''
  @Prop showValue: boolean = true
  @Prop glowColor: string = '#FF6C63FF'
  @Prop trackColor: string = '#FF2A2A3A'
  @Prop gradientTrack: boolean = false
  @Prop gradientStart: string = '#FF000000'
  @Prop gradientEnd: string = '#FF6C63FF'
  @Prop disabled: boolean = false
  @State isDragging: boolean = false
  @State trackWidth: number = 0
  onChange: (value: number) => void = () => {}

  private _panOffset: number = 0

  build() {
    Column({ space: 6 }) {
      // 标签行
      if (this.label.length > 0 || this.showValue) {
        Row() {
          if (this.label.length > 0) {
            Text(this.label)
              .fontSize(12)
              .fontColor('#FFB0B0C8')
              .layoutWeight(1)
          }
          if (this.showValue) {
            Text(this._formatValue())
              .fontSize(12)
              .fontColor(this.isDragging ? this.glowColor : '#FF6B6B8A')
              .animation({ duration: 150 })
          }
        }
        .width('100%')
      }

      // 滑轨
      Stack({ alignContent: Alignment.Start }) {
        // 背景轨道
        Row()
          .width('100%')
          .height(4)
          .borderRadius(2)
          .backgroundColor(this.trackColor)

        // 填充轨道（渐变或纯色）
        Row()
          .width(`${this._fillPercent()}%`)
          .height(4)
          .borderRadius(2)
          .linearGradient(this.gradientTrack ? {
            direction: GradientDirection.Left,
            colors: [[this.gradientStart, 0.0], [this.gradientEnd, 1.0]]
          } : {
            direction: GradientDirection.Left,
            colors: [[this.glowColor, 0.0], [this.glowColor, 1.0]]
          })

        // 滑块
        Row()
          .width(18)
          .height(18)
          .borderRadius(9)
          .backgroundColor('#FFFFFFFF')
          .shadow({
            radius: this.isDragging ? 12 : 6,
            color: this.glowColor + (this.isDragging ? 'C0' : '80'),
            offsetX: 0,
            offsetY: 0,
          })
          .border({
            width: 2,
            color: this.glowColor,
            style: BorderStyle.Solid,
          })
          .offset({ x: `calc(${this._fillPercent()}% - 9px)` })
          .scale({ x: this.isDragging ? 1.2 : 1.0, y: this.isDragging ? 1.2 : 1.0 })
          .animation({ duration: 100, curve: Curve.EaseOut })
      }
      .height(18)
      .width('100%')
      .onAreaChange((_, newArea) => {
        this.trackWidth = newArea.width as number
      })
      .gesture(
        PanGesture({ direction: PanDirection.Horizontal, distance: 1 })
          .onActionStart((event: GestureEvent) => {
            this.isDragging = true
            const x = event.offsetX
            this._updateValue(x)
          })
          .onActionUpdate((event: GestureEvent) => {
            const x = event.offsetX
            this._updateValue(x)
          })
          .onActionEnd(() => {
            this.isDragging = false
          })
      )
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          const x = event.touches[0].x
          const startX = 9  // 滑块半径
          const pct = clamp((x - startX) / (this.trackWidth - 18), 0, 1)
          const newValue = this.min + pct * (this.max - this.min)
          const stepped = Math.round(newValue / this.step) * this.step
          this.onChange(clamp(stepped, this.min, this.max))
        }
      })
    }
    .opacity(this.disabled ? 0.4 : 1.0)
  }

  private _updateValue(offsetX: number): void {
    if (this.trackWidth === 0) return
    const pct = clamp(offsetX / (this.trackWidth - 18), 0, 1)
    const newValue = this.min + pct * (this.max - this.min)
    const stepped = Math.round(newValue / this.step) * this.step
    const clamped = clamp(stepped, this.min, this.max)
    this.onChange(clamped)
  }

  private _fillPercent(): number {
    if (this.max === this.min) return 0
    return ((this.value - this.min) / (this.max - this.min)) * 100
  }

  private _formatValue(): string {
    if (Number.isInteger(this.step)) {
      return `${Math.round(this.value)}`
    }
    return this.value.toFixed(1)
  }
}

// ─── 双值滑块（范围滑块） ──────────────────────────────────────────────────────
@Component
export struct RangeSlider {
  @Prop minValue: number = 0
  @Prop maxValue: number = 100
  @Prop rangeMin: number = 0
  @Prop rangeMax: number = 100
  @Prop glowColor: string = '#FF6C63FF'
  onRangeChange: (min: number, max: number) => void = () => {}

  build() {
    // 简化版，使用两个滑块
    Column({ space: 4 }) {
      GlowSlider({
        value: this.rangeMin,
        min: this.minValue,
        max: this.rangeMax,
        label: '最小',
        glowColor: this.glowColor,
        onChange: (v) => {
          this.onRangeChange(v, this.rangeMax)
        }
      })
      GlowSlider({
        value: this.rangeMax,
        min: this.rangeMin,
        max: this.maxValue,
        label: '最大',
        glowColor: this.glowColor,
        onChange: (v) => {
          this.onRangeChange(this.rangeMin, v)
        }
      })
    }
  }
}
