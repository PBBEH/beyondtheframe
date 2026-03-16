/**
 * BrushHUD.ets
 * 笔刷参数悬浮 HUD - 大小、硬度、流量、平滑、笔刷预览
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { BrushPreset } from '../../models/BrushModel'

@Component
export struct BrushHUD {
  @Link editorState: EditorState

  @State posX: number = 72
  @State posY: number = 200
  @State collapsed: boolean = false
  @State showBrushPicker: boolean = false

  private _panStartPosX: number = 0
  private _panStartPosY: number = 0

  @Prop containerW: number = 400
  @Prop containerH: number = 800

  private readonly HUD_W: number = 220
  private readonly HUD_H: number = 240

  build() {
    Stack() {
      this._buildHUD()
      if (this.showBrushPicker) {
        this._buildBrushPicker()
      }
    }
    .position({ x: this.posX, y: this.posY })
    .zIndex(90)
  }

  @Builder
  _buildHUD() {
    Column({ space: 0 }) {
      // 拖拽头部
      Row() {
        // 笔刷预览圆圈
        Stack() {
          // 外环
          Row()
            .width(this.editorState.tool.brush.size * 0.5 + 24)
            .height(this.editorState.tool.brush.size * 0.5 + 24)
            .borderRadius((this.editorState.tool.brush.size * 0.5 + 24) / 2)
            .border({ width: 1.5, color: '#FF6C63FF', style: BorderStyle.Solid })
          // 内实心
          Row()
            .width(Math.max(8, this.editorState.tool.brush.size * 0.5 * this.editorState.tool.brush.hardness))
            .height(Math.max(8, this.editorState.tool.brush.size * 0.5 * this.editorState.tool.brush.hardness))
            .borderRadius(Math.max(4, this.editorState.tool.brush.size * 0.25 * this.editorState.tool.brush.hardness))
            .backgroundColor(this.editorState.colors.primaryHex)
        }
        .width(48)
        .height(36)

        Text('笔刷参数')
          .fontSize(12)
          .fontColor('#FFB0B0C8')
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .margin({ left: 8 })

        // 笔刷选择按钮
        Text('🖌')
          .fontSize(16)
          .fontColor('#FF6C63FF')
          .width(28).height(28)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.showBrushPicker = !this.showBrushPicker
          })

        // 折叠按钮
        Text(this.collapsed ? '▸' : '▾')
          .fontSize(12)
          .fontColor('#FF6B6B8A')
          .width(24).height(28)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.collapsed = !this.collapsed
          })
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
            ny = Math.max(0, Math.min(this.containerH - this.HUD_H, ny))
            this.posX = nx
            this.posY = ny
          })
      )

      if (!this.collapsed) {
        Column({ space: 10 }) {
          // 大小
          this._buildParamRow('大小', this.editorState.tool.brush.size, 1, 500, '${Math.round(v)}px', (v: number) => {
            this.editorState.tool.brush.size = Math.round(v)
          })

          // 硬度
          this._buildParamRow('硬度', this.editorState.tool.brush.hardness * 100, 0, 100, '${Math.round(v)}%', (v: number) => {
            this.editorState.tool.brush.hardness = v / 100
          })

          // 不透明度
          this._buildParamRow('透明度', this.editorState.tool.brush.opacity * 100, 0, 100, '${Math.round(v)}%', (v: number) => {
            this.editorState.tool.brush.opacity = v / 100
          })

          // 流量
          this._buildParamRow('流量', this.editorState.tool.brush.flow * 100, 0, 100, '${Math.round(v)}%', (v: number) => {
            this.editorState.tool.brush.flow = v / 100
          })

          // 平滑
          this._buildParamRow('平滑', this.editorState.tool.brush.smoothing * 100, 0, 100, '${Math.round(v)}%', (v: number) => {
            this.editorState.tool.brush.smoothing = v / 100
          })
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
    .clip(true)
  }

  @Builder
  _buildParamRow(label: string, value: number, min: number, max: number, _fmt: string, onChange: (v: number) => void) {
    Row({ space: 8 }) {
      Text(label)
        .fontSize(11)
        .fontColor('#FF8888AA')
        .width(40)

      Slider({
        value: value,
        min: min,
        max: max,
        step: 1,
        style: SliderStyle.InSet,
      })
        .layoutWeight(1)
        .height(24)
        .trackColor('#FF2A2A3A')
        .selectedColor('#FF6C63FF')
        .trackThickness(4)
        .blockColor('#FFFFFFFF')
        .onChange((v: number) => { onChange(v) })

      Text(`${Math.round(value)}`)
        .fontSize(11)
        .fontColor('#FFB0B0C8')
        .width(36)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .height(28)
  }

  @Builder
  _buildBrushPicker() {
    Column() {
      Text('笔刷库').fontSize(12).fontColor('#FFB0B0C8').fontWeight(FontWeight.Medium)
        .padding({ left: 10, top: 8, bottom: 6 })

      Scroll() {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.editorState.tool.builtinBrushes, (brush: BrushPreset, idx: number) => {
            Column({ space: 4 }) {
              // 笔刷预览
              Stack() {
                Row()
                  .width(44).height(44)
                  .borderRadius(22)
                  .backgroundColor('#FF1A1A2A')
                  .border({
                    width: this.editorState.tool.brush.name === brush.name ? 2 : 1,
                    color: this.editorState.tool.brush.name === brush.name ? '#FF6C63FF' : '#FF2A2A3A',
                    style: BorderStyle.Solid,
                  })
                // 简化笔刷图示
                Row()
                  .width(Math.max(4, brush.size * 0.3))
                  .height(Math.max(4, brush.size * 0.3))
                  .borderRadius(Math.max(2, brush.size * 0.15))
                  .backgroundColor('#FF888888')
              }
              .width(48).height(48)

              Text(brush.name)
                .fontSize(9)
                .fontColor('#FF6B6B8A')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width(48)
                .textAlign(TextAlign.Center)
            }
            .width(56)
            .padding(4)
            .onClick(() => {
              // 切换笔刷预设
              this.editorState.tool.brush.size = brush.size
              this.editorState.tool.brush.hardness = brush.hardness
              this.editorState.tool.brush.opacity = brush.opacity
              this.editorState.tool.brush.flow = brush.flow
              this.editorState.tool.brush.name = brush.name
              this.showBrushPicker = false
            })
          }, (brush: BrushPreset, idx: number) => `${idx}_${brush.name}`)
        }
        .padding({ left: 6, right: 6, bottom: 8 })
      }
      .height(160)
      .scrollBar(BarState.Off)
    }
    .width(this.HUD_W)
    .backgroundColor('#FF0A0A18')
    .borderRadius(12)
    .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .position({ x: 0, y: this.collapsed ? 44 : this.HUD_H + 4 })
    .shadow({ radius: 24, color: '#996C63FF', offsetX: 0, offsetY: 0 })
    .zIndex(10)
  }
}
