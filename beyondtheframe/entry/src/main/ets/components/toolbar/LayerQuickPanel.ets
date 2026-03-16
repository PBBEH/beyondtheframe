/**
 * LayerQuickPanel.ets
 * 图层快速操作面板 - 悬浮图层信息与控制
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { LayerModel, createPixelLayer } from '../../models/LayerModel'
import { BlendMode, BLEND_MODE_LABELS, HistoryActionType } from '../../models/AppTypes'
import { RenderEngine } from '../../services/RenderEngine'

@Component
export struct LayerQuickPanel {
  @Link editorState: EditorState

  @State posX: number = 16
  @State posY: number = 520
  @State collapsed: boolean = false
  @State showBlendPicker: boolean = false

  private _panStartPosX: number = 0
  private _panStartPosY: number = 0
  @Prop containerW: number = 400
  @Prop containerH: number = 800

  private readonly PANEL_W: number = 220

  build() {
    Column({ space: 0 }) {
      // 头部：图层信息 + 拖拽
      Row({ space: 8 }) {
        // 图层缩略图
        Stack() {
          Row()
            .width(36).height(36)
            .borderRadius(6)
            .backgroundColor('#FF1E1E2E')
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })

          if (this.editorState.activeLayer?.thumbnail) {
            Image(this.editorState.activeLayer.thumbnail)
              .width(34).height(34)
              .borderRadius(5)
              .objectFit(ImageFit.Cover)
          } else {
            Text('🖼').fontSize(16)
          }
        }
        .width(36).height(36)

        Column({ space: 2 }) {
          Text(this.editorState.activeLayer?.name ?? '无图层')
            .fontSize(12).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            .constraintSize({ maxWidth: 100 })

          Row({ space: 4 }) {
            // 可见性
            Text(this.editorState.activeLayer?.visible ?? false ? '👁' : '👁‍🗨')
              .fontSize(14).fontColor(this.editorState.activeLayer?.visible ?? false ? '#FF6C63FF' : '#FF6B6B8A')
              .width(24).height(24).textAlign(TextAlign.Center)
              .onClick(() => {
                const layer = this.editorState.activeLayer
                if (layer) {
                  layer.visible = !layer.visible
                  this.editorState.pushHistory(HistoryActionType.LayerVisibility, '切换可见性')
                }
              })

            // 锁定
            Text(this.editorState.activeLayer?.locked ?? false ? '🔒' : '🔓')
              .fontSize(12).fontColor(this.editorState.activeLayer?.locked ?? false ? '#FFFFD700' : '#FF6B6B8A')
              .width(24).height(24).textAlign(TextAlign.Center)
              .onClick(() => {
                const layer = this.editorState.activeLayer
                if (layer) layer.locked = !layer.locked
              })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 折叠按钮
        Text(this.collapsed ? '▸' : '▾')
          .fontSize(12).fontColor('#FF6B6B8A')
          .width(24).height(36).textAlign(TextAlign.Center)
          .onClick(() => { this.collapsed = !this.collapsed })
      }
      .width('100%')
      .height(48)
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
            nx = Math.max(0, Math.min(this.containerW - this.PANEL_W, nx))
            ny = Math.max(0, Math.min(this.containerH - 200, ny))
            this.posX = nx
            this.posY = ny
          })
      )

      if (!this.collapsed) {
        Column({ space: 8 }) {
          // 不透明度滑块
          this._buildOpacityRow()

          // 混合模式
          this._buildBlendModeRow()

          // 操作按钮
          this._buildActionButtons()
        }
        .padding({ left: 10, right: 10, bottom: 10 })
        .animation({ duration: 180, curve: Curve.EaseOut })
      }
    }
    .width(this.PANEL_W)
    .backgroundColor('#FF080812')
    .borderRadius(14)
    .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 32, color: '#996C63FF', offsetX: 0, offsetY: 0 })
    .position({ x: this.posX, y: this.posY })
    .zIndex(90)
    .clip(true)
  }

  @Builder
  _buildOpacityRow() {
    Row({ space: 8 }) {
      Text('透明度').fontSize(11).fontColor('#FF8888AA').width(44)

      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%').height(4)
          .borderRadius(2)
          .backgroundColor('#FF2A2A3A')

        Row()
          .width(`${this.editorState.activeLayer?.opacity ?? 100}%`)
          .height(4)
          .borderRadius(2)
          .backgroundColor('#FF6C63FF')
      }
      .layoutWeight(1).height(20)
      .onTouch((event: TouchEvent) => {
        if ((event.type === TouchType.Down || event.type === TouchType.Move) && event.touches.length > 0) {
          const layer = this.editorState.activeLayer
          if (layer) {
            const trackW = this.PANEL_W - 10 - 10 - 44 - 8 - 36 - 8
            const relX = Math.max(0, Math.min(trackW, event.touches[0].x))
            layer.opacity = Math.round((relX / trackW) * 100)
          }
        }
      })

      Text(`${this.editorState.activeLayer?.opacity ?? 100}%`)
        .fontSize(11).fontColor('#FFB0B0C8').width(36).textAlign(TextAlign.End)
    }
    .width('100%')
  }

  @Builder
  _buildBlendModeRow() {
    Row({ space: 8 }) {
      Text('混合').fontSize(11).fontColor('#FF8888AA').width(44)

      Row() {
        Text(BLEND_MODE_LABELS.get(this.editorState.activeLayer?.blendMode ?? BlendMode.Normal) ?? '正常')
          .fontSize(11).fontColor('#FFFFFFFF').layoutWeight(1)
        Text('▾').fontSize(10).fontColor('#FF6B6B8A')
      }
      .layoutWeight(1)
      .height(28)
      .padding({ left: 8, right: 8 })
      .backgroundColor('#FF1A1A2A')
      .borderRadius(6)
      .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
      .onClick(() => { this.showBlendPicker = !this.showBlendPicker })

      if (this.showBlendPicker) {
        this._buildBlendDropdown()
      }
    }
    .width('100%')
  }

  @Builder
  _buildBlendDropdown() {
    Scroll() {
      Column() {
        ForEach([
          BlendMode.Normal, BlendMode.Multiply, BlendMode.Screen,
          BlendMode.Overlay, BlendMode.Darken, BlendMode.Lighten,
          BlendMode.ColorDodge, BlendMode.ColorBurn, BlendMode.SoftLight,
          BlendMode.HardLight, BlendMode.Difference, BlendMode.Exclusion,
        ], (mode: BlendMode) => {
          Text(BLEND_MODE_LABELS.get(mode) ?? mode)
            .fontSize(12)
            .fontColor(this.editorState.activeLayer?.blendMode === mode ? '#FF6C63FF' : '#FFB0B0C8')
            .width('100%').height(32)
            .padding({ left: 12 })
            .backgroundColor(this.editorState.activeLayer?.blendMode === mode ? '#FF1E1E3A' : '#00000000')
            .onClick(() => {
              const layer = this.editorState.activeLayer
              if (layer) {
                layer.blendMode = mode
                this.editorState.pushHistory(HistoryActionType.LayerBlendMode, '更改混合模式')
              }
              this.showBlendPicker = false
            })
        }, (mode: BlendMode) => mode)
      }
    }
    .height(200)
    .width(140)
    .backgroundColor('#FF1A1A2A')
    .borderRadius(8)
    .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
    .shadow({ radius: 12, color: '#60000000', offsetX: 0, offsetY: 4 })
    .position({ x: 52, y: 28 })
    .zIndex(20)
  }

  @Builder
  _buildActionButtons() {
    Row({ space: 6 }) {
      // 新建图层
      this._actionBtn('+', '新建', () => {
        const project = this.editorState.project
        if (!project) return
        const layer = createPixelLayer()
        const idx = project.activeLayerIndex
        project.layers.splice(idx, 0, layer)
        project.activeLayerIndex = idx
        RenderEngine.getInstance().getLayerContext(layer.id)
        this.editorState.pushHistory(HistoryActionType.LayerAdd, '新建图层')
      })

      // 复制图层
      this._actionBtn('⊙', '复制', () => {
        const project = this.editorState.project
        if (!project) return
        const layer = this.editorState.activeLayer
        if (!layer) return
        const copy = layer.clone()
        const idx = project.activeLayerIndex
        project.layers.splice(idx, 0, copy)
        RenderEngine.getInstance().duplicateLayer(layer.id, copy.id)
        project.activeLayerIndex = idx
        this.editorState.pushHistory(HistoryActionType.LayerDuplicate, '复制图层')
      })

      // 删除图层
      this._actionBtn('✕', '删除', () => {
        const project = this.editorState.project
        if (!project) return
        project.removeLayer(project.activeLayerIndex)
        this.editorState.pushHistory(HistoryActionType.LayerDelete, '删除图层')
      }, '#FFFF4444')

      // 向上移动
      this._actionBtn('↑', '上移', () => {
        const project = this.editorState.project
        if (!project) return
        const idx = project.activeLayerIndex
        if (idx > 0) {
          project.moveLayer(idx, idx - 1)
          this.editorState.pushHistory(HistoryActionType.LayerMove, '上移图层')
        }
      })

      // 向下移动
      this._actionBtn('↓', '下移', () => {
        const project = this.editorState.project
        if (!project) return
        const idx = project.activeLayerIndex
        if (idx < project.layers.length - 1) {
          project.moveLayer(idx, idx + 1)
          this.editorState.pushHistory(HistoryActionType.LayerMove, '下移图层')
        }
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  _actionBtn(icon: string, label: string, action: () => void, iconColor: string = '#FF8888AA') {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(14).fontColor(iconColor)
        .width(32).height(28)
        .textAlign(TextAlign.Center)
        .backgroundColor('#FF1A1A2A')
        .borderRadius(6)
        .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })

      Text(label).fontSize(9).fontColor('#FF6B6B8A')
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(action)
  }
}
