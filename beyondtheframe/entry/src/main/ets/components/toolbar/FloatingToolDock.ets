/**
 * FloatingToolDock.ets
 * 悬浮工具栏 - 可拖拽、吸附边缘、状态机管理
 * Beyond the Frame v1.0.0
 *
 * 手机模式：底部水平工具条，仅显示8个核心工具
 * 平板/桌面：垂直浮动工具栏，18个工具
 */

import { EditorState } from '../../viewmodel/EditorState'
import { ToolType } from '../../models/AppTypes'
import mediaquery from '@ohos.mediaquery'
import { BP_SM } from '../../utils/BreakpointUtil'

// 悬浮面板状态
enum DockState {
  Docked   = 'docked',
  Floating = 'floating',
  Expanded = 'expanded',
  Pinned   = 'pinned',
  Hidden   = 'hidden',
}

interface QuickTool {
  type: ToolType
  emoji: string
  label: string
}

// 全部工具（平板/桌面）
const QUICK_TOOLS: QuickTool[] = [
  { type: ToolType.Brush,        emoji: '🖌', label: '画笔' },
  { type: ToolType.Eraser,       emoji: '⌫', label: '橡皮' },
  { type: ToolType.SelectRect,   emoji: '⬜', label: '选区' },
  { type: ToolType.Lasso,        emoji: '〇', label: '套索' },
  { type: ToolType.Move,         emoji: '↖', label: '移动' },
  { type: ToolType.Transform,    emoji: '⤢', label: '变换' },
  { type: ToolType.Text,         emoji: 'T',  label: '文字' },
  { type: ToolType.Shape,        emoji: '⬡', label: '形状' },
  { type: ToolType.Pen,          emoji: '✒', label: '钢笔' },
  { type: ToolType.Eyedropper,   emoji: '💉', label: '吸管' },
  { type: ToolType.Fill,         emoji: '◼', label: '填充' },
  { type: ToolType.Gradient,     emoji: '▦', label: '渐变' },
  { type: ToolType.Crop,         emoji: '⊞', label: '裁剪' },
  { type: ToolType.Clone,        emoji: '⊙', label: '仿制' },
  { type: ToolType.Dodge,        emoji: '◎', label: '减淡' },
  { type: ToolType.Burn,         emoji: '◉', label: '加深' },
  { type: ToolType.Zoom,         emoji: '🔍', label: '缩放' },
  { type: ToolType.Hand,         emoji: '✋', label: '抓手' },
]

// 手机精简工具（8个最常用）
const PHONE_TOOLS: QuickTool[] = [
  { type: ToolType.Move,         emoji: '↖', label: '移动' },
  { type: ToolType.Brush,        emoji: '🖌', label: '画笔' },
  { type: ToolType.Eraser,       emoji: '⌫', label: '橡皮' },
  { type: ToolType.SelectRect,   emoji: '⬜', label: '选区' },
  { type: ToolType.Eyedropper,   emoji: '💉', label: '吸管' },
  { type: ToolType.Fill,         emoji: '◼', label: '填充' },
  { type: ToolType.Text,         emoji: 'T',  label: '文字' },
  { type: ToolType.Zoom,         emoji: '🔍', label: '缩放' },
]

@Component
export struct FloatingToolDock {
  @Link editorState: EditorState

  // 位置状态（平板/桌面用）
  @State posX: number = 16
  @State posY: number = 200
  @State dockState: DockState = DockState.Docked
  @State showExpanded: boolean = false

  // 拖拽状态
  private _panStartPosX: number = 0
  private _panStartPosY: number = 0

  // 容器尺寸
  @Prop containerW: number = 400
  @Prop containerH: number = 800

  // 工具按钮宽度
  private readonly DOCK_W: number = 48

  // 断点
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

  build() {
    if (this._bp === BP_SM) {
      // 手机模式：底部水平工具条
      this._buildPhoneHorizontalStrip()
    } else if (this.dockState === DockState.Hidden) {
      this._buildMinimalHUD()
    } else {
      Stack() {
        this._buildDockBody()
      }
      .position({ x: this.posX, y: this.posY })
      .zIndex(100)
    }
  }

  // ─── 手机水平工具条 ─────────────────────────────────────────────────────────
  @Builder
  _buildPhoneHorizontalStrip() {
    Row({ space: 0 }) {
      ForEach(PHONE_TOOLS, (tool: QuickTool) => {
        Column({ space: 2 }) {
          Text(tool.emoji)
            .fontSize(18)
            .fontColor(this.editorState.tool.activeTool === tool.type ? '#FF6C63FF' : '#FF8888AA')
            .animation({ duration: 120 })
          Text(tool.label)
            .fontSize(8)
            .fontColor(this.editorState.tool.activeTool === tool.type ? '#FF6C63FF' : '#FF5A5A78')
        }
        .layoutWeight(1)
        .height(48)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor(this.editorState.tool.activeTool === tool.type ? '#FF1E1E40' : '#00000000')
        .borderRadius(8)
        .shadow(this.editorState.tool.activeTool === tool.type ? {
          radius: 10, color: '#AA6C63FF', offsetX: 0, offsetY: 0,
        } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
        .animation({ duration: 150 })
        .onClick(() => {
          this.editorState.tool.setTool(tool.type)
        })
      }, (tool: QuickTool) => tool.type)
    }
    .width('100%')
    .height(48)
    .backgroundColor('#FF060610')
    .border({ width: { top: 1 }, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 16, color: '#806C63FF', offsetX: 0, offsetY: -2 })
    .position({ x: 0, y: this.containerH - 48 })
    .zIndex(100)
  }

  // ─── 平板/桌面垂直工具栏主体 ───────────────────────────────────────────────
  @Builder
  _buildDockBody() {
    Column({ space: 0 }) {
      // 拖拽把手
      Column() {
        Column()
          .width(20)
          .height(3)
          .borderRadius(2)
          .backgroundColor('#FF404060')
          .margin({ bottom: 2 })
        Column()
          .width(20)
          .height(3)
          .borderRadius(2)
          .backgroundColor('#FF404060')
      }
      .width(this.DOCK_W)
      .height(28)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .gesture(
        PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
          .onActionStart((event: GestureEvent) => {
            this._panStartPosX = this.posX
            this._panStartPosY = this.posY
          })
          .onActionUpdate((event: GestureEvent) => {
            let nx = this._panStartPosX + event.offsetX
            let ny = this._panStartPosY + event.offsetY
            nx = Math.max(0, Math.min(this.containerW - this.DOCK_W, nx))
            ny = Math.max(0, Math.min(this.containerH - 200, ny))
            this.posX = nx
            this.posY = ny
            this.dockState = DockState.Floating
          })
          .onActionEnd(() => {
            this._snapToEdge()
          })
      )

      // 工具按钮列表（可滚动，限高）
      Scroll() {
        Column({ space: 0 }) {
          ForEach(QUICK_TOOLS, (tool: QuickTool) => {
            this._buildToolItem(tool)
          }, (tool: QuickTool) => tool.type)
        }
      }
      .constraintSize({ maxHeight: this.showExpanded ? 600 : 352 })
      .scrollBar(BarState.Off)

      // 展开/收起按钮
      Column() {
        Text(this.showExpanded ? '▴' : '▾')
          .fontSize(12)
          .fontColor('#FF6B6B8A')
      }
      .width(this.DOCK_W)
      .height(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.showExpanded = !this.showExpanded
      })

      // 颜色预览
      Stack() {
        // 背景色
        Row()
          .width(20).height(20).borderRadius(3)
          .backgroundColor(this.editorState.colors.secondaryHex)
          .border({ width: 1, color: '#FF2A2A4A', style: BorderStyle.Solid })
          .offset({ x: 6, y: 6 })
        // 前景色
        Row()
          .width(24).height(24).borderRadius(4)
          .backgroundColor(this.editorState.colors.primaryHex)
          .border({ width: 2, color: '#FF404060', style: BorderStyle.Solid })
          .shadow({ radius: 6, color: '#806C63FF', offsetX: 0, offsetY: 0 })
      }
      .width(this.DOCK_W).height(36)
    }
    .width(this.DOCK_W)
    .backgroundColor('#FF060610')
    .borderRadius(14)
    .border({
      width: 1.5,
      color: '#FF3A3A6A',
      style: BorderStyle.Solid,
    })
    .shadow({
      radius: 32,
      color: '#996C63FF',
      offsetX: 0,
      offsetY: 0,
    })
    .clip(true)
    .animation({ duration: 180, curve: Curve.EaseOut })
  }

  @Builder
  _buildToolItem(tool: QuickTool) {
    Column({ space: 1 }) {
      Text(tool.emoji)
        .fontSize(20)
        .fontColor(this.editorState.tool.activeTool === tool.type ? '#FF6C63FF' : '#FF8888AA')
        .animation({ duration: 120 })

      Text(tool.label)
        .fontSize(8)
        .fontColor(this.editorState.tool.activeTool === tool.type ? '#FF6C63FF' : '#FF5A5A78')
        .animation({ duration: 120 })
    }
    .width(this.DOCK_W)
    .height(44)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.editorState.tool.activeTool === tool.type ? '#FF1E1E40' : '#00000000')
    .borderRadius(10)
    .margin({ left: 2, right: 2 })
    .shadow(this.editorState.tool.activeTool === tool.type ? {
      radius: 16,
      color: '#AA6C63FF',
      offsetX: 0,
      offsetY: 0,
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0,
    })
    .animation({ duration: 150 })
    .onClick(() => {
      this.editorState.tool.setTool(tool.type)
    })
  }

  @Builder
  _buildMinimalHUD() {
    Row({ space: 8 }) {
      Text('🖌').fontSize(20).fontColor('#AA6C63FF')
        .width(36).height(36)
        .textAlign(TextAlign.Center)
        .backgroundColor('#AA141420')
        .borderRadius(18)
        .onClick(() => {
          this.editorState.tool.setTool(ToolType.Brush)
        })
      Text('⌫').fontSize(20).fontColor('#AA8888AA')
        .width(36).height(36)
        .textAlign(TextAlign.Center)
        .backgroundColor('#AA141420')
        .borderRadius(18)
        .onClick(() => {
          this.editorState.tool.setTool(ToolType.Eraser)
        })

      Text('◉').fontSize(16).fontColor('#AA6C63FF')
        .width(36).height(36)
        .textAlign(TextAlign.Center)
        .backgroundColor('#AA141420')
        .borderRadius(18)
        .onClick(() => {
          this.dockState = DockState.Docked
        })
    }
    .position({ x: this.posX, y: this.posY + 200 })
    .zIndex(100)
    .animation({ duration: 200 })
  }

  // 吸附到最近边缘
  private _snapToEdge(): void {
    const cx = this.posX + this.DOCK_W / 2
    const snapThreshold = 80

    if (cx < snapThreshold) {
      this.posX = 12
      this.dockState = DockState.Docked
    } else if (cx > this.containerW - snapThreshold) {
      this.posX = this.containerW - this.DOCK_W - 12
      this.dockState = DockState.Docked
    } else {
      this.dockState = DockState.Floating
    }
  }

  enterImmersive(): void {
    this.dockState = DockState.Hidden
  }

  exitImmersive(): void {
    this.dockState = DockState.Docked
  }
}
