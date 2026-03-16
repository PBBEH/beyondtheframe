/**
 * ContextBubble.ets
 * 上下文气泡 - 长按呼出，包含撤销/重做、缩放、辅助线、磁吸开关
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { MIN_ZOOM, MAX_ZOOM } from '../../models/AppTypes'
import mediaquery from '@ohos.mediaquery'
import { BP_SM } from '../../utils/BreakpointUtil'

@Component
export struct ContextBubble {
  @Link editorState: EditorState
  @Link visible: boolean
  @Prop posX: number = 100
  @Prop posY: number = 100
  @Prop containerW: number = 400
  @Prop containerH: number = 800

  @State _bp: string = 'md'
  private _smQuery: mediaquery.MediaQueryListener = mediaquery.matchMediaSync('(width < 600vp)')

  aboutToAppear(): void {
    this._bp = this._smQuery.matches ? BP_SM : 'md'
    this._smQuery.on('change', () => {
      this._bp = this._smQuery.matches ? BP_SM : 'md'
    })
  }

  aboutToDisappear(): void {
    this._smQuery.off('change')
  }

  private _bubbleW(): number {
    if (this._bp === BP_SM) {
      return Math.min(280, this.containerW - 24)
    }
    return 280
  }

  private _clampedX(): number {
    const w = this._bubbleW()
    return Math.max(8, Math.min(this.containerW - w - 8, this.posX))
  }

  private _clampedY(): number {
    const h = this._bp === BP_SM ? 88 : 102
    return Math.max(8, Math.min(this.containerH - h - 8, this.posY))
  }

  hide(): void {
    this.visible = false
  }

  build() {
    Column({ space: 0 }) {
        // 主按钮行 - 撤销/重做/缩放
        Row({ space: 0 }) {
          // 撤销
          this._bubbleBtn('↩', '撤销', this.editorState.history.canUndo, () => {
            this.editorState.undo()
            this.hide()
          })

          this._dividerV()

          // 重做
          this._bubbleBtn('↪', '重做', this.editorState.history.canRedo, () => {
            this.editorState.redo()
            this.hide()
          })

          this._dividerV()

          // 缩小
          this._bubbleBtn('－', '', (this.editorState.viewport.zoom > MIN_ZOOM), () => {
            this.editorState.viewport.zoom = Math.max(MIN_ZOOM, this.editorState.viewport.zoom / 1.25)
            this.editorState.viewport.clampZoom()
          })

          // 缩放显示
          Column() {
            Text(`${Math.round(this.editorState.viewport.zoom * 100)}%`)
              .fontSize(this._bp === BP_SM ? 11 : 12).fontColor('#FF6C63FF').fontWeight(FontWeight.Medium)
          }
          .width(this._bp === BP_SM ? 40 : 52).height(48)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.editorState.viewport.zoom = 1.0
            this.editorState.viewport.panX = 0
            this.editorState.viewport.panY = 0
          })

          // 放大
          this._bubbleBtn('＋', '', (this.editorState.viewport.zoom < MAX_ZOOM), () => {
            this.editorState.viewport.zoom = Math.min(MAX_ZOOM, this.editorState.viewport.zoom * 1.25)
            this.editorState.viewport.clampZoom()
          })

          this._dividerV()

          // 适应屏幕
          this._bubbleBtn('⤢', '适屏', true, () => {
            const p = this.editorState.project
            if (p) this.editorState.viewport.fitToScreen(p.canvas.width, p.canvas.height)
          })
        }
        .width('100%')
        .height(this._bp === BP_SM ? 48 : 56)
        .borderRadius({ topLeft: 12, topRight: 12 })

        // 分隔线
        Row()
          .width('100%').height(1)
          .backgroundColor('#FF2A2A3A')

        // 辅助功能行
        Row({ space: 0 }) {
          // 网格
          this._toggleBtn('⊞', '网格', this.editorState.ui.showGrid, () => {
            this.editorState.ui.showGrid = !this.editorState.ui.showGrid
          })

          this._dividerV()

          // 参考线
          this._toggleBtn('┼', '参考线', this.editorState.ui.showGuides, () => {
            this.editorState.ui.showGuides = !this.editorState.ui.showGuides
          })

          this._dividerV()

          // 磁吸
          this._toggleBtn('◫', '磁吸', this.editorState.ui.snapToGrid, () => {
            this.editorState.ui.snapToGrid = !this.editorState.ui.snapToGrid
          })

          this._dividerV()

          // 标尺
          this._toggleBtn('📐', '标尺', this.editorState.ui.showRuler, () => {
            this.editorState.ui.showRuler = !this.editorState.ui.showRuler
          })

          this._dividerV()

          // 关闭气泡
          Column() {
            Text('✕')
              .fontSize(14).fontColor('#FF6B6B8A')
          }
          .width(this._bp === BP_SM ? 36 : 44).height(this._bp === BP_SM ? 38 : 44)
          .justifyContent(FlexAlign.Center)
          .onClick(() => { this.hide() })
        }
        .width('100%')
        .height(this._bp === BP_SM ? 38 : 44)
        .borderRadius({ bottomLeft: 12, bottomRight: 12 })
      }
      .width(this._bubbleW())
      .backgroundColor('#FF080812')
      .borderRadius(14)
      .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
      .shadow({ radius: 32, color: '#996C63FF', offsetX: 0, offsetY: 0 })
      .position({ x: this._clampedX(), y: this._clampedY() })
      .zIndex(200)
      .clip(true)
      .animation({ duration: 150, curve: Curve.EaseOut })
  }

  @Builder
  _bubbleBtn(icon: string, label: string, enabled: boolean, action: () => void) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(this._bp === BP_SM ? 16 : 18)
        .fontColor(enabled ? '#FFFFFFFF' : '#FF404060')
        .animation({ duration: 100 })
      if (label.length > 0) {
        Text(label)
          .fontSize(9)
          .fontColor(enabled ? '#FF8888AA' : '#FF303048')
      }
    }
    .layoutWeight(1)
    .height(this._bp === BP_SM ? 48 : 56)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .enabled(enabled)
    .opacity(enabled ? 1.0 : 0.4)
    .onClick(action)
  }

  @Builder
  _toggleBtn(icon: string, label: string, active: boolean, action: () => void) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(this._bp === BP_SM ? 14 : 16)
        .fontColor(active ? '#FF6C63FF' : '#FF6B6B8A')
        .animation({ duration: 100 })
      Text(label)
        .fontSize(this._bp === BP_SM ? 8 : 9)
        .fontColor(active ? '#FF6C63FF' : '#FF505068')
    }
    .layoutWeight(1)
    .height(this._bp === BP_SM ? 38 : 44)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(active ? '#FF1E1E36' : '#00000000')
    .animation({ duration: 150 })
    .onClick(action)
  }

  @Builder
  _dividerV() {
    Row()
      .width(1).height('70%')
      .backgroundColor('#FF2A2A3A')
  }
}
