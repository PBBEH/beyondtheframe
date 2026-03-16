/**
 * LeftToolbar.ets
 * 左侧工具栏 - 工具选择面板
 * Beyond the Frame v1.0.0
 */

import { ToolType } from '../../models/AppTypes'
import { EditorState } from '../../viewmodel/EditorState'

// ─── 工具分组定义 ─────────────────────────────────────────────────────────────
interface ToolDef {
  type: ToolType
  icon: string    // SVG path 字符串（内联 SVG）
  label: string
  shortcut: string
}

const TOOL_GROUPS: ToolDef[][] = [
  // 选择工具组
  [
    { type: ToolType.Move,         icon: 'move',       label: '移动',    shortcut: 'V' },
    { type: ToolType.Transform,    icon: 'transform',  label: '变换',    shortcut: 'T' },
  ],
  // 选区工具组
  [
    { type: ToolType.SelectRect,   icon: 'rect_sel',   label: '矩形选框', shortcut: 'M' },
    { type: ToolType.SelectEllipse,icon: 'ellipse_sel',label: '椭圆选框', shortcut: '' },
    { type: ToolType.Lasso,        icon: 'lasso',      label: '套索',    shortcut: 'L' },
    { type: ToolType.MagicWand,    icon: 'magic_wand', label: '魔棒',    shortcut: 'W' },
  ],
  // 绘画工具组
  [
    { type: ToolType.Brush,        icon: 'brush',      label: '画笔',    shortcut: 'B' },
    { type: ToolType.Eraser,       icon: 'eraser',     label: '橡皮擦',  shortcut: 'E' },
    { type: ToolType.Clone,        icon: 'clone',      label: '仿制图章', shortcut: 'S' },
    { type: ToolType.Heal,         icon: 'heal',       label: '修复画笔', shortcut: 'J' },
    { type: ToolType.Smudge,       icon: 'smudge',     label: '涂抹',    shortcut: '' },
    { type: ToolType.Dodge,        icon: 'dodge',      label: '减淡',    shortcut: '' },
    { type: ToolType.Burn,         icon: 'burn',       label: '加深',    shortcut: '' },
  ],
  // 颜色工具组
  [
    { type: ToolType.Fill,         icon: 'fill',       label: '填充',    shortcut: 'G' },
    { type: ToolType.Gradient,     icon: 'gradient',   label: '渐变',    shortcut: '' },
    { type: ToolType.Eyedropper,   icon: 'eyedropper', label: '吸管',    shortcut: 'I' },
  ],
  // 矢量工具组
  [
    { type: ToolType.Pen,          icon: 'pen',        label: '钢笔',    shortcut: 'P' },
    { type: ToolType.Shape,        icon: 'shape',      label: '形状',    shortcut: 'U' },
  ],
  // 文字工具
  [
    { type: ToolType.Text,         icon: 'text',       label: '文字',    shortcut: 'K' },
  ],
  // 辅助工具组
  [
    { type: ToolType.Crop,         icon: 'crop',       label: '裁剪',    shortcut: 'C' },
    { type: ToolType.Zoom,         icon: 'zoom',       label: '缩放',    shortcut: 'Z' },
    { type: ToolType.Hand,         icon: 'hand',       label: '抓手',    shortcut: 'H' },
  ],
]

@Component
export struct LeftToolbar {
  @Link editorState: EditorState
  @Prop floating: boolean = false
  @Prop containerW: number = 400
  @Prop containerH: number = 800
  @Prop startX: number = 12
  @Prop startY: number = 80

  @State posX: number = 12
  @State posY: number = 80
  private _panStartX: number = 0
  private _panStartY: number = 0
  private _initialized: boolean = false

  private readonly PANEL_W: number = 64

  build() {
    if (this.floating && !this._initialized && this.containerW > 0) {
      this.posX = Math.max(0, Math.min(this.containerW - this.PANEL_W, this.startX))
      this.posY = Math.max(0, Math.min(this.containerH - 260, this.startY))
      this._initialized = true
    }

    const panelH: number = this.floating
      ? Math.max(260, Math.min(this.containerH - 120, 620))
      : 0

    Column() {
      if (this.floating) {
        Row() {
          Column({ space: 3 }) {
            Row().width(16).height(3).borderRadius(2).backgroundColor('#FF404060')
            Row().width(16).height(3).borderRadius(2).backgroundColor('#FF404060')
          }
          .width(24)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)

          Text('工具')
            .fontSize(12)
            .fontColor('#FFB0B0C8')
            .layoutWeight(1)
        }
        .width('100%')
        .height(28)
        .padding({ left: 6, right: 6 })
        .backgroundColor('#AA0A0A12')
        .border({ width: { bottom: 1 }, color: '#402A2A4A', style: BorderStyle.Solid })
        .gesture(
          PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
            .onActionStart(() => {
              this._panStartX = this.posX
              this._panStartY = this.posY
            })
            .onActionUpdate((event: GestureEvent) => {
              const maxX = Math.max(0, this.containerW - this.PANEL_W)
              const maxY = Math.max(0, this.containerH - panelH)
              let nx = this._panStartX + event.offsetX
              let ny = this._panStartY + event.offsetY
              nx = Math.max(0, Math.min(maxX, nx))
              ny = Math.max(0, Math.min(maxY, ny))
              this.posX = nx
              this.posY = ny
            })
        )
      }

      // 工具列表（可滚动）
      Scroll() {
        Column({ space: 2 }) {
          ForEach(TOOL_GROUPS, (group: ToolDef[], groupIdx: number) => {
            Column({ space: 1 }) {
              ForEach(group, (tool: ToolDef) => {
                ToolButton({
                  toolDef: tool,
                  isActive: this.editorState.tool.activeTool === tool.type,
                  onSelect: () => {
                    this.editorState.tool.setTool(tool.type)
                  }
                })
              }, (tool: ToolDef) => tool.type)
            }

            // 分组分隔线（最后一组不显示）
            if (groupIdx < TOOL_GROUPS.length - 1) {
              Row()
                .width(32)
                .height(1)
                .backgroundColor('#FF2A2A3A')
                .margin({ top: 4, bottom: 4 })
            }
          }, (_: ToolDef[], idx: number) => idx.toString())
        }
        .padding({ top: 8, bottom: 8 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 底部颜色选择器（前景色/背景色）
      Column({ space: 4 }) {
        Row()
          .width(34)
          .height(1)
          .backgroundColor('#FF2A2A3A')

        // 前景/背景色块
        Stack() {
          // 背景色（右下）
          Row()
            .width(22)
            .height(22)
            .borderRadius(4)
            .backgroundColor(this.editorState.colors.secondaryHex)
            .border({ width: 1.5, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .offset({ x: 8, y: 8 })
            .onClick(() => {
              this.editorState.ui.colorPickerTarget = 'secondary'
              this.editorState.ui.showColorPickerDialog = true
            })

          // 前景色（左上）
          Row()
            .width(26)
            .height(26)
            .borderRadius(5)
            .backgroundColor(this.editorState.colors.primaryHex)
            .border({ width: 2, color: '#FF6C63FF', style: BorderStyle.Solid })
            .shadow({ radius: 8, color: '#996C63FF', offsetX: 0, offsetY: 0 })
            .onClick(() => {
              this.editorState.ui.colorPickerTarget = 'primary'
              this.editorState.ui.showColorPickerDialog = true
            })

          // 交换按钮（右上角）
          Text('⇄')
            .fontSize(12)
            .fontColor('#FF6B6B8A')
            .offset({ x: 22, y: -4 })
            .onClick(() => {
              this.editorState.colors.swap()
            })

          // 重置按钮（左下角）
          Text('⬛')
            .fontSize(8)
            .fontColor('#FF6B6B8A')
            .offset({ x: -4, y: 22 })
            .onClick(() => {
              this.editorState.colors.resetDefault()
            })
        }
        .width(44)
        .height(44)
        .margin({ bottom: 4 })
      }
      .padding({ bottom: 8 })
      .alignItems(HorizontalAlign.Center)
    }
    .width(this.floating ? this.PANEL_W : 60)
    .height(this.floating ? panelH : '100%')
    .backgroundColor(this.floating ? '#66000000' : '#FF000000')
    .border(this.floating ? {
      width: 1.5,
      color: '#FF3A3A6A',
      style: BorderStyle.Solid,
    } : {
      width: { right: 1 },
      color: '#FF2A2A4A',
      style: BorderStyle.Solid,
    })
    .borderRadius(this.floating ? 14 : 0)
    .shadow(this.floating ? { radius: 26, color: '#996C63FF', offsetX: 0, offsetY: 0 } :
      { radius: 16, color: '#806C63FF', offsetX: 2, offsetY: 0 })
    .backdropBlur(this.floating ? 18 : 0)
    .position(this.floating ? { x: this.posX, y: this.posY } : { x: 0, y: 0 })
  }
}

// ─── 工具按钮 ─────────────────────────────────────────────────────────────────
@Component
struct ToolButton {
  @Prop toolDef: ToolDef = { type: ToolType.Brush, icon: 'brush', label: '画笔', shortcut: 'B' }
  @Prop isActive: boolean = false
  @State pressed: boolean = false
  onSelect: () => void = () => {}

  build() {
    Column({ space: 2 }) {
      Stack() {
        // 激活背景
        if (this.isActive || this.pressed) {
          Row()
            .width(40)
            .height(40)
            .borderRadius(8)
            .backgroundColor(this.isActive ? '#FF2A2A50' : '#FF1E1E30')
            .shadow(this.isActive ? {
              radius: 12,
              color: '#996C63FF',
              offsetX: 0,
              offsetY: 0,
            } : {
              radius: 0,
              color: '#00000000',
              offsetX: 0,
              offsetY: 0,
            })
        }

        // 工具图标（使用文字 emoji 近似，实际应使用 SVG）
        Text(this._getToolEmoji())
          .fontSize(18)
          .fontColor(this.isActive ? '#FF6C63FF' : (this.pressed ? '#FFFFFFFF' : '#FF8888AA'))
          .animation({ duration: 100 })
      }
      .width(40)
      .height(40)
      .alignContent(Alignment.Center)
    }
    .scale({ x: this.pressed ? 0.9 : 1.0, y: this.pressed ? 0.9 : 1.0 })
    .animation({ duration: 80, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true
      } else if (event.type === TouchType.Up) {
        this.pressed = false
        this.onSelect()
      } else if (event.type === TouchType.Cancel) {
        this.pressed = false
      }
    })
  }

  private _getToolEmoji(): string {
    const emojiMap: Record<string, string> = {
      'move': '↖',
      'transform': '⤢',
      'rect_sel': '⬜',
      'ellipse_sel': '⭕',
      'lasso': '〇',
      'magic_wand': '✦',
      'brush': '🖌',
      'eraser': '⌫',
      'clone': '⊙',
      'heal': '✚',
      'smudge': '〜',
      'dodge': '◎',
      'burn': '◉',
      'fill': '◼',
      'gradient': '▦',
      'eyedropper': '💉',
      'pen': '✒',
      'shape': '⬡',
      'text': 'T',
      'crop': '⊞',
      'zoom': '🔍',
      'hand': '✋',
    }
    return emojiMap[this.toolDef.icon] ?? '?'
  }
}
