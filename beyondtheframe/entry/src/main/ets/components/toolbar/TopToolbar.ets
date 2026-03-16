/**
 * TopToolbar.ets
 * 顶部工具栏 - 文件操作、历史、视图控制
 * Beyond the Frame v1.0.0
 */

import router from '@ohos.router'
import { EditorState } from '../../viewmodel/EditorState'
import { formatZoom } from '../../utils/MathUtils'
import { GlowButton } from '../common/GlowButton'
import { ToolType } from '../../models/AppTypes'

@Component
export struct TopToolbar {
  @Link editorState: EditorState
  onSave: () => void = () => {}
  onExport: () => void = () => {}
  onNewCanvas: () => void = () => {}

  build() {
    Row() {
      // ── 左侧：文件/返回区 ───────────────────────────────────────────────────
      Row({ space: 4 }) {
        // 返回首页按钮
        Row() {
          Text('←')
            .fontSize(18)
            .fontColor('#FFB0B0C8')
        }
        .width(40).height(40)
        .justifyContent(FlexAlign.Center)
        .borderRadius(8)
        .onClick(() => {
          router.back()
        })

        // 项目名称
        Text(this.editorState.project?.name ?? '未命名')
          .fontSize(14)
          .fontColor('#FFFFFFFF')
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .constraintSize({ maxWidth: 160 })
          .margin({ right: 4 })

        // 未保存指示点
        if (this.editorState.project?.isDirty ?? false) {
          Circle()
            .width(6)
            .height(6)
            .fill('#FFFF6B9D')
        }
      }
      .height('100%')
      .alignItems(VerticalAlign.Center)

      // ── 中间：撤销/重做 + 快捷操作 ─────────────────────────────────────────
      Row({ space: 2 }) {
        // 撤销
        this._toolBtn('⟲', '撤销', !this.editorState.history.canUndo, () => {
          this.editorState.undo()
        })

        // 重做
        this._toolBtn('⟳', '重做', !this.editorState.history.canRedo, () => {
          this.editorState.redo()
        })

        // 分隔
        Row().width(1).height(20).backgroundColor('#FF2A2A3A').margin({ left: 4, right: 4 })

        // 选择工具组 - 快捷图标
        this._toolBtn('⬜', '矩形选框',
          false,
          () => { this.editorState.tool.setTool(ToolType.SelectRect) },
          this.editorState.tool.activeTool === ToolType.SelectRect
        )

        this._toolBtn('⭕', '椭圆选框',
          false,
          () => { this.editorState.tool.setTool(ToolType.SelectEllipse) },
          this.editorState.tool.activeTool === ToolType.SelectEllipse
        )

        // 取消选区
        if (this.editorState.selection.hasSelection) {
          this._toolBtn('✕', '取消选区', false, () => {
            this.editorState.selection.clear()
          })
        }

        // 分隔
        Row().width(1).height(20).backgroundColor('#FF2A2A3A').margin({ left: 4, right: 4 })

        // 对称模式
        this._toolBtn('⊣⊢', '对称绘制', false, () => {
          // 切换对称模式
        })
      }
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)

      // ── 右侧：视图控制 + 保存/导出 ─────────────────────────────────────────
      Row({ space: 6 }) {
        // 缩放比例
        Row({ space: 4 }) {
          this._toolBtn('-', '缩小', false, () => {
            this.editorState.viewport.zoom = Math.max(0.05, this.editorState.viewport.zoom / 1.25)
          })

          Text(formatZoom(this.editorState.viewport.zoom))
            .fontSize(12)
            .fontColor('#FFB0B0C8')
            .width(48)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.editorState.viewport.fitToScreen(
                this.editorState.project?.canvas.width ?? 1920,
                this.editorState.project?.canvas.height ?? 1080
              )
            })

          this._toolBtn('+', '放大', false, () => {
            this.editorState.viewport.zoom = Math.min(64, this.editorState.viewport.zoom * 1.25)
          })
        }

        // 分隔
        Row().width(1).height(20).backgroundColor('#FF2A2A3A').margin({ left: 2, right: 2 })

        // 视图选项
        this._toolBtn('⊞', '网格', false, () => {
          this.editorState.ui.showGrid = !this.editorState.ui.showGrid
        }, this.editorState.ui.showGrid)

        this._toolBtn('⊟', '标尺', false, () => {
          this.editorState.ui.showRuler = !this.editorState.ui.showRuler
        }, this.editorState.ui.showRuler)

        // 分隔
        Row().width(1).height(20).backgroundColor('#FF2A2A3A').margin({ left: 2, right: 2 })

        // AI 菜单按钮
        GlowButton({
          label: 'AI',
          glowColor: '#FF00D4FF',
          small: true,
          onPressed: () => {
            // TODO: 打开 AI 功能菜单
          }
        })

        // 保存按钮
        GlowButton({
          label: '保存',
          glowColor: '#FF6C63FF',
          small: true,
          outlined: true,
          onPressed: this.onSave
        })

        // 导出按钮
        GlowButton({
          label: '导出',
          glowColor: '#FFFF6B9D',
          small: true,
          onPressed: this.onExport
        })
      }
      .height('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height(52)
    .padding({ left: 8, right: 12 })
    .backgroundColor('#FF000000')
    .border({
      width: { bottom: 1 },
      color: '#FF2A2A4A',
      style: BorderStyle.Solid,
    })
    .shadow({ radius: 16, color: '#806C63FF', offsetX: 0, offsetY: 2 })
  }

  @Builder
  _toolBtn(icon: string, label: string, disabled: boolean, action: () => void, active: boolean = false) {
    Stack() {
      if (active) {
        Row()
          .width(32)
          .height(32)
          .borderRadius(6)
          .backgroundColor('#FF2A2A50')
      }

      Text(icon)
        .fontSize(14)
        .fontColor(disabled ? '#FF404060' : (active ? '#FF6C63FF' : '#FFB0B0C8'))
        .textAlign(TextAlign.Center)
        .width(32)
        .height(32)
    }
    .width(32)
    .height(32)
    .onClick(() => {
      if (!disabled) action()
    })
    .opacity(disabled ? 0.4 : 1.0)
  }
}

// ─── 底部状态栏（Mobile 用） ──────────────────────────────────────────────────
@Component
export struct BottomStatusBar {
  @Link editorState: EditorState

  build() {
    Row() {
      // 光标坐标
      Text(`X: ${Math.round(this.editorState.ui.cursorX)}  Y: ${Math.round(this.editorState.ui.cursorY)}`)
        .fontSize(11)
        .fontColor('#FF6B6B8A')
        .margin({ left: 8 })

      Blank()

      // 画布尺寸
      Text(`${this.editorState.project?.canvas.width ?? 0} × ${this.editorState.project?.canvas.height ?? 0} px`)
        .fontSize(11)
        .fontColor('#FF6B6B8A')
        .margin({ right: 8 })
    }
    .width('100%')
    .height(22)
    .backgroundColor('#FF000000')
    .border({
      width: { top: 1 },
      color: '#FF2A2A4A',
      style: BorderStyle.Solid,
    })
  }
}

// ─── 上下文工具选项栏（工具属性快捷设置） ──────────────────────────────────────
@Component
export struct ToolOptionsBar {
  @Link editorState: EditorState

  build() {
    Row({ space: 12 }) {
      this._buildOptionsForTool()
    }
    .width('100%')
    .height(38)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FF000000')
    .border({
      width: { bottom: 1 },
      color: '#FF1E1E2A',
      style: BorderStyle.Solid,
    })
  }

  @Builder
  _buildOptionsForTool() {
    if (this.editorState.tool.activeTool === ToolType.Brush || this.editorState.tool.activeTool === ToolType.Eraser || this.editorState.tool.activeTool === ToolType.Smudge) {
      this._brushOptions()
    } else if (this.editorState.tool.activeTool === ToolType.SelectRect || this.editorState.tool.activeTool === ToolType.SelectEllipse || this.editorState.tool.activeTool === ToolType.Lasso) {
      this._selectionOptions()
    } else if (this.editorState.tool.activeTool === ToolType.Text) {
      this._textOptions()
    } else if (this.editorState.tool.activeTool === ToolType.Transform) {
      this._transformOptions()
    } else {
      Text(`工具: ${this.editorState.tool.activeTool}`)
        .fontSize(12)
        .fontColor('#FF6B6B8A')
    }
  }

  @Builder
  _brushOptions() {
    Text('大小').fontSize(11).fontColor('#FF6B6B8A')
    Text(`${Math.round(this.editorState.tool.brush.size)}`)
      .fontSize(12).fontColor('#FFFFFFFF').width(32)

    Text('硬度').fontSize(11).fontColor('#FF6B6B8A')
    Text(`${Math.round(this.editorState.tool.brush.hardness * 100)}%`)
      .fontSize(12).fontColor('#FFFFFFFF').width(36)

    Text('不透明度').fontSize(11).fontColor('#FF6B6B8A')
    Text(`${Math.round(this.editorState.tool.brush.opacity * 100)}%`)
      .fontSize(12).fontColor('#FFFFFFFF').width(36)

    Text('流量').fontSize(11).fontColor('#FF6B6B8A')
    Text(`${Math.round(this.editorState.tool.brush.flow * 100)}%`)
      .fontSize(12).fontColor('#FFFFFFFF').width(36)
  }

  @Builder
  _selectionOptions() {
    Text('羽化').fontSize(11).fontColor('#FF6B6B8A')
    Text(`${this.editorState.tool.selectionFeather}px`)
      .fontSize(12).fontColor('#FFFFFFFF').width(32)

    Text('消除锯齿').fontSize(11).fontColor('#FF6B6B8A')
    Toggle({ type: ToggleType.Switch, isOn: this.editorState.tool.selectionAntiAlias })
      .onChange((val: boolean) => {
        this.editorState.tool.selectionAntiAlias = val
      })
      .width(36).height(20)
  }

  @Builder
  _textOptions() {
    Text('字体').fontSize(11).fontColor('#FF6B6B8A')
    Text('HarmonyOS Sans').fontSize(12).fontColor('#FFFFFFFF')

    Text('大小').fontSize(11).fontColor('#FF6B6B8A')
    Text('48').fontSize(12).fontColor('#FFFFFFFF').width(32)
  }

  @Builder
  _transformOptions() {
    Text('自由变换').fontSize(12).fontColor('#FFB0B0C8')
    Blank()
    Text('确认').fontSize(12).fontColor('#FF6C63FF').onClick(() => {
      this.editorState.transform.active = false
    })
    Text('取消').fontSize(12).fontColor('#FFFF4444').onClick(() => {
      this.editorState.transform.active = false
    })
  }
}
