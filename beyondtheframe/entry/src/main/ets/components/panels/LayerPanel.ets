/**
 * LayerPanel.ets
 * 图层管理面板
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { LayerModel, createPixelLayer, createAdjustmentLayer, createTextLayer, createGroupLayer } from '../../models/LayerModel'
import { LayerType, BlendMode, BLEND_MODE_LABELS, AdjustmentType, HistoryActionType } from '../../models/AppTypes'
import { GlowButton } from '../common/GlowButton'
import { GlowSlider } from '../common/GlowSlider'
import { GlassPanel, LineDivider } from '../common/GlassPanel'

@Component
export struct LayerPanel {
  @Link editorState: EditorState
  @State showBlendModeMenu: boolean = false
  @State blendMenuLayerIdx: number = -1

  build() {
    Column() {
      // 面板标题 + 操作按钮
      Row() {
        Text('图层').fontSize(13).fontColor('#FFB0B0C8').fontWeight(FontWeight.Medium).layoutWeight(1)

        // 新建图层
        this._iconBtn('+', '新建图层', () => this._addLayer())
        // 添加调整图层
        this._iconBtn('◑', '调整图层', () => this._addAdjustmentLayer())
        // 添加图层组
        this._iconBtn('⊞', '图层组', () => this._addGroupLayer())
        // 删除图层
        this._iconBtn('🗑', '删除', () => this._deleteActiveLayer())
      }
      .width('100%')
      .height(40)
      .padding({ left: 12, right: 8 })
      .backgroundColor('#FF1A1A2A')
      .borderRadius({ topLeft: 8, topRight: 8 })
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      // 激活图层：混合模式 + 不透明度
      if (this.editorState.activeLayer !== null) {
        Column({ space: 8 }) {
          Row({ space: 8 }) {
            // 混合模式选择
            Row() {
              Text(BLEND_MODE_LABELS.get(this.editorState.activeLayer!.blendMode) ?? '正常')
                .fontSize(12)
                .fontColor('#FFFFFFFF')
                .layoutWeight(1)
              Text('▾').fontSize(10).fontColor('#FF6B6B8A')
            }
            .height(28)
            .padding({ left: 8, right: 8 })
            .backgroundColor('#FF1E1E2E')
            .borderRadius(6)
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .layoutWeight(1)
            .onClick(() => {
              this.showBlendModeMenu = !this.showBlendModeMenu
            })

            // 不透明度数值
            Row({ space: 4 }) {
              Text('不透明度').fontSize(11).fontColor('#FF6B6B8A')
              Text(`${Math.round(this.editorState.activeLayer!.opacity)}%`)
                .fontSize(12).fontColor('#FFFFFFFF').width(36)
            }
          }

          GlowSlider({
            value: this.editorState.activeLayer!.opacity,
            min: 0,
            max: 100,
            label: '',
            showValue: false,
            glowColor: '#FF6C63FF',
            onChange: (v) => {
              if (this.editorState.activeLayer) {
                this.editorState.activeLayer.opacity = v
              }
            }
          })
        }
        .width('100%')
        .padding({ left: 10, right: 10, top: 8, bottom: 4 })
        .backgroundColor('#FF141420')
        .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
      }

      // 混合模式菜单
      if (this.showBlendModeMenu) {
        this._blendModeMenu()
      }

      // 图层列表
      Scroll() {
        Column() {
          ForEach(this.editorState.project?.layers ?? [], (layer: LayerModel, index: number) => {
            LayerItem({
              layer: layer,
              isActive: index === (this.editorState.project?.activeLayerIndex ?? -1),
              onSelect: () => {
                this.editorState.project?.setActiveLayer(index)
              },
              onVisibilityToggle: () => {
                layer.visible = !layer.visible
              },
              onLockToggle: () => {
                layer.locked = !layer.locked
              },
              onDelete: () => {
                this._deleteLayer(index)
              },
              onDuplicate: () => {
                this._duplicateLayer(index)
              },
            })
          }, (layer: LayerModel) => layer.id)
        }
        .padding({ top: 4, bottom: 4 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF141420')
  }

  @Builder
  _iconBtn(icon: string, label: string, action: () => void) {
    Text(icon)
      .fontSize(16)
      .fontColor('#FF8888AA')
      .width(32)
      .height(32)
      .textAlign(TextAlign.Center)
      .borderRadius(6)
      .onClick(action)
  }

  @Builder
  _blendModeMenu() {
    Column() {
      Scroll() {
        Column() {
          ForEach(Array.from(BLEND_MODE_LABELS.keys()), (mode: BlendMode) => {
            Row() {
              Text(BLEND_MODE_LABELS.get(mode) ?? '')
                .fontSize(13)
                .fontColor(this.editorState.activeLayer?.blendMode === mode ? '#FF6C63FF' : '#FFB0B0C8')
                .layoutWeight(1)
              if (this.editorState.activeLayer?.blendMode === mode) {
                Text('✓').fontSize(12).fontColor('#FF6C63FF')
              }
            }
            .width('100%')
            .height(36)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#FF1E1E2E')
            .onClick(() => {
              if (this.editorState.activeLayer) {
                this.editorState.activeLayer.blendMode = mode
              }
              this.showBlendModeMenu = false
            })
          }, (mode: BlendMode) => mode)
        }
      }
      .constraintSize({ maxHeight: 240 })
    }
    .width('100%')
    .backgroundColor('#FF252535')
    .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
  }

  private _addLayer(): void {
    if (!this.editorState.project) return
    const layer = createPixelLayer()
    const idx = this.editorState.project.activeLayerIndex
    this.editorState.project.addLayer(layer, idx)
    this.editorState.pushHistory(HistoryActionType.LayerAdd, `新建图层: ${layer.name}`)
  }

  private _addAdjustmentLayer(): void {
    if (!this.editorState.project) return
    const layer = createAdjustmentLayer('亮度/对比度', AdjustmentType.BrightnessContrast)
    const idx = this.editorState.project.activeLayerIndex
    this.editorState.project.addLayer(layer, idx)
    this.editorState.pushHistory(HistoryActionType.LayerAdd, `新建调整图层`)
  }

  private _addGroupLayer(): void {
    if (!this.editorState.project) return
    const layer = createGroupLayer()
    this.editorState.project.addLayer(layer, this.editorState.project.activeLayerIndex)
    this.editorState.pushHistory(HistoryActionType.LayerAdd, `新建图层组`)
  }

  private _deleteActiveLayer(): void {
    if (!this.editorState.project) return
    this._deleteLayer(this.editorState.project.activeLayerIndex)
  }

  private _deleteLayer(index: number): void {
    if (!this.editorState.project) return
    const removed = this.editorState.project.removeLayer(index)
    if (removed) {
      this.editorState.pushHistory(HistoryActionType.LayerDelete, `删除图层: ${removed.name}`)
    }
  }

  private _duplicateLayer(index: number): void {
    if (!this.editorState.project) return
    const src = this.editorState.project.layers[index]
    const copy = src.clone()
    this.editorState.project.addLayer(copy, index)
    this.editorState.pushHistory(HistoryActionType.LayerDuplicate, `复制图层: ${src.name}`)
  }
}

// ─── 图层条目 ─────────────────────────────────────────────────────────────────
@Component
struct LayerItem {
  @ObjectLink layer: LayerModel
  @Prop isActive: boolean = false
  onSelect: () => void = () => {}
  onVisibilityToggle: () => void = () => {}
  onLockToggle: () => void = () => {}
  onDelete: () => void = () => {}
  onDuplicate: () => void = () => {}

  @State showMenu: boolean = false

  build() {
    Column() {
      Row({ space: 8 }) {
        // 可见性按钮
        Text(this.layer.visible ? '👁' : '  ')
          .fontSize(14)
          .fontColor(this.layer.visible ? '#FFB0B0C8' : '#FF404060')
          .width(20)
          .textAlign(TextAlign.Center)
          .onClick(this.onVisibilityToggle)

        // 缩略图
        Stack() {
          // 棋盘格
          Row()
            .width(36)
            .height(36)
            .borderRadius(4)
            .backgroundColor('#FF606060')

          // 图层类型图标
          Text(this._getTypeIcon())
            .fontSize(16)
            .position({ x: 10, y: 10 })
        }
        .width(36)
        .height(36)
        .clip(true)
        .borderRadius(4)
        .border({
          width: 1,
          color: this.isActive ? '#FF6C63FF' : '#FF2A2A3A',
          style: BorderStyle.Solid,
        })

        // 图层名称 + 类型
        Column({ space: 2 }) {
          Text(this.layer.name)
            .fontSize(13)
            .fontColor(this.isActive ? '#FFFFFFFF' : '#FFB0B0C8')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontWeight(this.isActive ? FontWeight.Medium : FontWeight.Normal)

          Text(this._getTypeLabel())
            .fontSize(10)
            .fontColor('#FF6B6B8A')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        // 锁定图标
        if (this.layer.locked) {
          Text('🔒').fontSize(12).fontColor('#FF6B6B8A')
        }

        // 蒙版图标
        if (this.layer.hasMask) {
          Text('◻').fontSize(14).fontColor('#FF6B6B8A')
        }

        // 裁剪蒙版图标
        if (this.layer.clippingMask) {
          Text('⌐').fontSize(14).fontColor('#FF6B6B8A')
        }

        // 更多菜单
        Text('⋯')
          .fontSize(16)
          .fontColor('#FF6B6B8A')
          .width(24)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.showMenu = !this.showMenu
          })
      }
      .width('100%')
      .height(52)
      .padding({ left: 8, right: 8 })
      .backgroundColor(this.isActive ? '#FF1E1E3A' : '#00000000')
      .borderRadius(6)
      .onClick(this.onSelect)

      // 右键菜单
      if (this.showMenu) {
        Column() {
          this._menuItem('复制图层', () => { this.onDuplicate(); this.showMenu = false })
          this._menuItem('删除图层', () => { this.onDelete(); this.showMenu = false })
          this._menuItem(this.layer.locked ? '解除锁定' : '锁定', () => {
            this.onLockToggle()
            this.showMenu = false
          })
        }
        .backgroundColor('#FF252535')
        .borderRadius(8)
        .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
        .padding({ top: 4, bottom: 4 })
        .margin({ left: 8, right: 8 })
        .shadow({ radius: 8, color: '#80000000', offsetX: 0, offsetY: 4 })
      }
    }
    .width('100%')
  }

  @Builder
  _menuItem(label: string, action: () => void) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor('#FFB0B0C8')
    }
    .width('100%')
    .height(36)
    .padding({ left: 12, right: 12 })
    .onClick(action)
  }

  private _getTypeIcon(): string {
    switch (this.layer.type) {
      case LayerType.Pixel:      return ''
      case LayerType.Adjustment: return '◑'
      case LayerType.Vector:     return '⬡'
      case LayerType.Text:       return 'T'
      case LayerType.Group:      return '⊞'
      case LayerType.AIGen:      return '✦'
      default:                   return ''
    }
  }

  private _getTypeLabel(): string {
    switch (this.layer.type) {
      case LayerType.Pixel:      return '像素图层'
      case LayerType.Adjustment: return '调整图层'
      case LayerType.Vector:     return '矢量图层'
      case LayerType.Text:       return '文字图层'
      case LayerType.Group:      return '图层组'
      case LayerType.AIGen:      return 'AI 生成'
      default:                   return '图层'
    }
  }
}
