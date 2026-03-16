/**
 * WorkspaceTabBar.ets
 * 悬浮工作区标签栏 - 顶部可拖拽工作区切换面板
 * Beyond the Frame v2.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { ToolType } from '../../models/AppTypes'

interface WorkspaceTab {
  id: string
  label: string
  icon: string
  defaultTool: ToolType
}

const WORKSPACE_TABS: WorkspaceTab[] = [
  { id: 'draw',    label: '绘制',   icon: '✏', defaultTool: ToolType.Brush },
  { id: 'select',  label: '选择',   icon: '⬜', defaultTool: ToolType.SelectRect },
  { id: 'vector',  label: '矢量',   icon: '✒', defaultTool: ToolType.Pen },
  { id: 'text',    label: '文字',   icon: 'T',  defaultTool: ToolType.Text },
  { id: 'adjust',  label: '调整',   icon: '◑', defaultTool: ToolType.Move },
  { id: 'mask',    label: '蒙版',   icon: '◐', defaultTool: ToolType.Brush },
]

@Component
export struct WorkspaceTabBar {
  @Link editorState: EditorState
  @State activeTab: string = 'draw'

  @State posX: number = 60
  @State posY: number = 8
  private _panStartX: number = 0
  private _panStartY: number = 0

  @Prop containerW: number = 400
  @Prop containerH: number = 800

  onTabChange: (tabId: string) => void = (_: string) => {}

  build() {
    Row({ space: 0 }) {
      // 拖拽把手
      Column() {
        Column().width(3).height(16).borderRadius(2).backgroundColor('#FF404060')
        Column().width(3).height(16).borderRadius(2).backgroundColor('#FF404060').margin({ top: 3 })
      }
      .width(16)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .gesture(
        PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
          .onActionStart(() => {
            this._panStartX = this.posX
            this._panStartY = this.posY
          })
          .onActionUpdate((event: GestureEvent) => {
            let nx = this._panStartX + event.offsetX
            let ny = this._panStartY + event.offsetY
            nx = Math.max(0, Math.min(this.containerW - 300, nx))
            ny = Math.max(0, Math.min(this.containerH - 44, ny))
            this.posX = nx
            this.posY = ny
          })
      )

      // 标签列表
      Row({ space: 2 }) {
        ForEach(WORKSPACE_TABS, (tab: WorkspaceTab) => {
          Row({ space: 4 }) {
            Text(tab.icon)
              .fontSize(12)
              .fontColor(this.activeTab === tab.id ? '#FF6C63FF' : '#FF8888AA')
            Text(tab.label)
              .fontSize(11)
              .fontColor(this.activeTab === tab.id ? '#FFFFFFFF' : '#FF6B6B8A')
              .fontWeight(this.activeTab === tab.id ? FontWeight.Medium : FontWeight.Normal)
          }
          .padding({ left: 10, right: 10 })
          .height(32)
          .borderRadius(8)
          .backgroundColor(this.activeTab === tab.id ? '#FF1E1E40' : '#00000000')
          .border({
            width: this.activeTab === tab.id ? 1 : 0,
            color: '#FF6C63FF',
            style: BorderStyle.Solid
          })
          .shadow(this.activeTab === tab.id ? {
            radius: 12,
            color: '#806C63FF',
            offsetX: 0, offsetY: 0
          } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
          .animation({ duration: 150 })
          .onClick(() => {
            this.activeTab = tab.id
            this.editorState.tool.setTool(tab.defaultTool)
            this.onTabChange(tab.id)
          })
        }, (t: WorkspaceTab) => t.id)
      }
      .padding({ left: 4, right: 8 })
    }
    .height(44)
    .backgroundColor('#FF060610')
    .borderRadius(12)
    .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 28, color: '#996C63FF', offsetX: 0, offsetY: 0 })
    .position({ x: this.posX, y: this.posY })
    .zIndex(150)
    .animation({ duration: 180, curve: Curve.EaseOut })
  }
}
