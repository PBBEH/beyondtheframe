/**
 * ColorWheelHUD.ets
 * 悬浮色轮 HUD - 环形色轮 + 前景色预览 + 常用色卡
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { hsbToHex, hexToHsb } from '../../utils/ColorUtils'

@Component
export struct ColorWheelHUD {
  @Link editorState: EditorState

  @State posX: number = 300
  @State posY: number = 200
  @State collapsed: boolean = false

  // HSB 内部状态（与 primaryHex 同步）
  @State _hue: number = 0
  @State _saturation: number = 100
  @State _brightness: number = 100

  private _panStartPosX: number = 0
  private _panStartPosY: number = 0

  // 色环 Canvas
  private _wheelCtxSettings: RenderingContextSettings = new RenderingContextSettings(true)
  private _wheelCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this._wheelCtxSettings)

  @Prop containerW: number = 400
  @Prop containerH: number = 800

  private readonly HUD_W: number = 200
  private readonly WHEEL_SIZE: number = 140

  // 常用色卡
  @State recentColors: string[] = [
    '#FFFFFFFF', '#FF000000', '#FFFF0000', '#FF00FF00',
    '#FF0000FF', '#FFFFFF00', '#FFFF00FF', '#FF00FFFF',
  ]

  aboutToAppear(): void {
    this._syncFromHex(this.editorState.colors.primaryHex)
  }

  build() {
    Column({ space: 0 }) {
      // 拖拽头部
      Row() {
        // 前景/背景色预览
        Stack() {
          // 背景色
          Row()
            .width(22).height(22)
            .borderRadius(4)
            .backgroundColor(this.editorState.colors.secondaryHex)
            .border({ width: 1.5, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .offset({ x: 8, y: 8 })

          // 前景色
          Row()
            .width(26).height(26)
            .borderRadius(5)
            .backgroundColor(this.editorState.colors.primaryHex)
            .border({ width: 2, color: '#FF6C63FF', style: BorderStyle.Solid })
            .shadow({ radius: 6, color: '#806C63FF', offsetX: 0, offsetY: 0 })
        }
        .width(44).height(36)

        Text('颜色').fontSize(12).fontColor('#FFB0B0C8').fontWeight(FontWeight.Medium)
          .layoutWeight(1).margin({ left: 4 })

        // 交换按钮
        Text('⇄').fontSize(14).fontColor('#FF6C63FF')
          .width(24).height(28).textAlign(TextAlign.Center)
          .onClick(() => { this.editorState.colors.swap() })

        // 折叠按钮
        Text(this.collapsed ? '▸' : '▾')
          .fontSize(12).fontColor('#FF6B6B8A')
          .width(24).height(28).textAlign(TextAlign.Center)
          .onClick(() => { this.collapsed = !this.collapsed })
      }
      .width('100%')
      .height(40)
      .padding({ left: 10, right: 10 })
      .gesture(
        PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
          .onActionStart(() => {
            this._panStartPosX = this.posX
            this._panStartPosY = this.posY
          })
          .onActionUpdate((event: GestureEvent) => {
            let nx = this._panStartPosX + event.offsetX
            let ny = this._panStartPosY + event.offsetY
            nx = Math.max(0, Math.min(this.containerW - this.HUD_W, nx))
            ny = Math.max(0, Math.min(this.containerH - 320, ny))
            this.posX = nx
            this.posY = ny
          })
      )

      if (!this.collapsed) {
        Column({ space: 8 }) {
          // 色相环（用渐变矩形近似）
          this._buildHueBar()

          // 饱和度/亮度控制
          this._buildSBArea()

          // HSB 数值输入
          this._buildHSBInputs()

          // 常用色卡
          this._buildRecentColors()
        }
        .padding({ left: 10, right: 10, bottom: 10 })
        .animation({ duration: 180, curve: Curve.EaseOut })
      }
    }
    .width(this.HUD_W)
    .backgroundColor('#FF080812')
    .borderRadius(14)
    .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 32, color: '#996C63FF', offsetX: 0, offsetY: 0 })
    .position({ x: this.posX, y: this.posY })
    .zIndex(90)
    .clip(true)
  }

  @Builder
  _buildHueBar() {
    Column({ space: 4 }) {
      Text('色相').fontSize(10).fontColor('#FF6B6B8A').alignSelf(ItemAlign.Start)

      // 彩虹渐变条
      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(12)
          .borderRadius(6)
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [
              ['#FFFF0000', 0/6],
              ['#FFFFFF00', 1/6],
              ['#FF00FF00', 2/6],
              ['#FF00FFFF', 3/6],
              ['#FF0000FF', 4/6],
              ['#FFFF00FF', 5/6],
              ['#FFFF0000', 6/6],
            ]
          })

        // 当前色相指示器
        Row()
          .width(14).height(16)
          .borderRadius(3)
          .border({ width: 2, color: '#FFFFFFFF', style: BorderStyle.Solid })
          .backgroundColor('#00000000')
          .offset({ x: `${this._hue / 360 * 100}%` })
          .translate({ x: -7 })
      }
      .width('100%')
      .height(16)
      .gesture(
        PanGesture({ fingers: 1, direction: PanDirection.Horizontal, distance: 1 })
          .onActionUpdate((event: GestureEvent) => {
            // 需要获取实际宽度，此处用近似值
            const barWidth = this.HUD_W - 20
            const relX = Math.max(0, Math.min(barWidth, event.offsetX + barWidth * this._hue / 360))
            this._hue = Math.round((relX / barWidth) * 360)
            this._applyHSB()
          })
      )
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down || event.type === TouchType.Move) {
          if (event.touches.length > 0) {
            const barW = this.HUD_W - 20
            const localX = event.touches[0].x - 10
            this._hue = Math.round(Math.max(0, Math.min(360, (localX / barW) * 360)))
            this._applyHSB()
          }
        }
      })
    }
  }

  @Builder
  _buildSBArea() {
    Row({ space: 8 }) {
      // 饱和度滑块
      Column({ space: 4 }) {
        Text('饱和').fontSize(10).fontColor('#FF6B6B8A')
        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width(64)
            .height(8)
            .borderRadius(4)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [['#FFFFFFFF', 0], [hsbToHex(this._hue, 100, this._brightness), 1]]
            })

          Row()
            .width(12).height(12)
            .borderRadius(6)
            .backgroundColor('#FFFFFFFF')
            .border({ width: 1.5, color: '#FF6C63FF', style: BorderStyle.Solid })
            .offset({ x: `${this._saturation}%` })
            .translate({ x: -6 })
        }
        .width(64).height(12)
        .onTouch((event: TouchEvent) => {
          if ((event.type === TouchType.Down || event.type === TouchType.Move) && event.touches.length > 0) {
            this._saturation = Math.round(Math.max(0, Math.min(100, (event.touches[0].x / 64) * 100)))
            this._applyHSB()
          }
        })

        Text(`${Math.round(this._saturation)}%`).fontSize(9).fontColor('#FF8888AA')
      }
      .alignItems(HorizontalAlign.Center)

      // 明度滑块
      Column({ space: 4 }) {
        Text('明度').fontSize(10).fontColor('#FF6B6B8A')
        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width(64)
            .height(8)
            .borderRadius(4)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [['#FF000000', 0], [hsbToHex(this._hue, this._saturation, 100), 1]]
            })

          Row()
            .width(12).height(12)
            .borderRadius(6)
            .backgroundColor('#FFFFFFFF')
            .border({ width: 1.5, color: '#FF6C63FF', style: BorderStyle.Solid })
            .offset({ x: `${this._brightness}%` })
            .translate({ x: -6 })
        }
        .width(64).height(12)
        .onTouch((event: TouchEvent) => {
          if ((event.type === TouchType.Down || event.type === TouchType.Move) && event.touches.length > 0) {
            this._brightness = Math.round(Math.max(0, Math.min(100, (event.touches[0].x / 64) * 100)))
            this._applyHSB()
          }
        })

        Text(`${Math.round(this._brightness)}%`).fontSize(9).fontColor('#FF8888AA')
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceEvenly)
  }

  @Builder
  _buildHSBInputs() {
    Row({ space: 4 }) {
      Column({ space: 2 }) {
        Text('H').fontSize(9).fontColor('#FF6B6B8A')
        TextInput({ text: `${Math.round(this._hue)}` })
          .fontSize(11).fontColor('#FFFFFFFF')
          .backgroundColor('#FF1A1A2A')
          .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
          .borderRadius(6)
          .width(52).height(26)
          .textAlign(TextAlign.Center)
          .type(InputType.Number)
          .onChange((v: string) => {
            const n = parseInt(v)
            if (!isNaN(n)) { this._hue = Math.max(0, Math.min(360, n)); this._applyHSB() }
          })
      }
      .alignItems(HorizontalAlign.Center)

      Column({ space: 2 }) {
        Text('S').fontSize(9).fontColor('#FF6B6B8A')
        TextInput({ text: `${Math.round(this._saturation)}` })
          .fontSize(11).fontColor('#FFFFFFFF')
          .backgroundColor('#FF1A1A2A')
          .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
          .borderRadius(6)
          .width(52).height(26)
          .textAlign(TextAlign.Center)
          .type(InputType.Number)
          .onChange((v: string) => {
            const n = parseInt(v)
            if (!isNaN(n)) { this._saturation = Math.max(0, Math.min(100, n)); this._applyHSB() }
          })
      }
      .alignItems(HorizontalAlign.Center)

      Column({ space: 2 }) {
        Text('B').fontSize(9).fontColor('#FF6B6B8A')
        TextInput({ text: `${Math.round(this._brightness)}` })
          .fontSize(11).fontColor('#FFFFFFFF')
          .backgroundColor('#FF1A1A2A')
          .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
          .borderRadius(6)
          .width(52).height(26)
          .textAlign(TextAlign.Center)
          .type(InputType.Number)
          .onChange((v: string) => {
            const n = parseInt(v)
            if (!isNaN(n)) { this._brightness = Math.max(0, Math.min(100, n)); this._applyHSB() }
          })
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceEvenly)
  }

  @Builder
  _buildRecentColors() {
    Column({ space: 4 }) {
      Text('常用色').fontSize(10).fontColor('#FF6B6B8A').alignSelf(ItemAlign.Start)
      Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center }) {
        ForEach(this.recentColors, (color: string) => {
          Row()
            .width(20).height(20)
            .borderRadius(4)
            .backgroundColor(color)
            .border({
              width: this.editorState.colors.primaryHex === color ? 2 : 1,
              color: this.editorState.colors.primaryHex === color ? '#FF6C63FF' : '#FF2A2A3A',
              style: BorderStyle.Solid,
            })
            .shadow(this.editorState.colors.primaryHex === color ? {
              radius: 6, color: '#806C63FF', offsetX: 0, offsetY: 0,
            } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
            .onClick(() => {
              this.editorState.colors.primaryHex = color
              this._syncFromHex(color)
            })
        }, (color: string) => color)
      }
      .width('100%')
    }
  }

  private _applyHSB(): void {
    const hex = hsbToHex(this._hue, this._saturation, this._brightness)
    this.editorState.colors.primaryHex = hex
    // 添加到常用色
    if (!this.recentColors.includes(hex)) {
      this.recentColors = [hex, ...this.recentColors.slice(0, 7)]
    }
  }

  private _syncFromHex(hex: string): void {
    const hsb = hexToHsb(hex)
    this._hue = hsb.h
    this._saturation = hsb.s
    this._brightness = hsb.b
  }
}
