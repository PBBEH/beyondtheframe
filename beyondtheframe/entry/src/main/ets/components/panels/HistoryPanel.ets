/**
 * HistoryPanel.ets
 * 时光回溯历史记录面板
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { HistoryEntry } from '../../models/HistoryModel'
import { HistoryActionType } from '../../models/AppTypes'
import { GlowButton } from '../common/GlowButton'

interface BranchItem {
  id: string;
  name: string;
  color: string;
}

@Component
export struct HistoryPanel {
  @Link editorState: EditorState

  build() {
    Column() {
      // 标题 + 操作
      Row() {
        Text('历史记录').fontSize(13).fontColor('#FFB0B0C8').fontWeight(FontWeight.Medium).layoutWeight(1)

        // 创建分支
        Text('分支').fontSize(11).fontColor('#FF6B6B8A')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .onClick(() => {
            const idx = this.editorState.history.currentIndex
            this.editorState.history.createBranch(idx)
          })
      }
      .height(40)
      .padding({ left: 12, right: 8 })
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      // 分支列表（如果有多分支）
      if (this.editorState.history.branches.length > 1) {
        Scroll() {
          Row({ space: 6 }) {
            ForEach(this.editorState.history.branches, (branch: BranchItem) => {
              Text(branch.name)
                .fontSize(11)
                .fontColor(this.editorState.history.activeBranchId === branch.id ? '#FFFFFFFF' : '#FF6B6B8A')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor(this.editorState.history.activeBranchId === branch.id ? branch.color + '40' : '#FF1E1E2E')
                .borderRadius(6)
                .border({
                  width: 1,
                  color: this.editorState.history.activeBranchId === branch.id ? branch.color : '#FF2A2A3A',
                  style: BorderStyle.Solid,
                })
                .onClick(() => {
                  this.editorState.history.activeBranchId = branch.id
                })
            }, (b: BranchItem) => b.id)
          }
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
      }

      // 历史条目列表
      Scroll() {
        Column() {
          if (this.editorState.history.entries.length === 0) {
            Column() {
              Text('暂无历史记录').fontSize(12).fontColor('#FF6B6B8A')
            }
            .width('100%')
            .height(100)
            .justifyContent(FlexAlign.Center)
          } else {
            ForEach(this.editorState.history.entries, (entry: HistoryEntry, index: number) => {
              HistoryEntryItem({
                entry: entry,
                index: index,
                isCurrent: index === this.editorState.history.currentIndex,
                isUndone: index > this.editorState.history.currentIndex,
                onJump: () => {
                  this.editorState.history.jumpTo(index)
                }
              })
            }, (entry: HistoryEntry) => entry.id)
          }
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 底部控制
      Row({ space: 8 }) {
        GlowButton({
          label: '← 撤销',
          small: true,
          outlined: true,
          disabled: !this.editorState.history.canUndo,
          onPressed: () => { this.editorState.undo() }
        })
        GlowButton({
          label: '重做 →',
          small: true,
          outlined: true,
          disabled: !this.editorState.history.canRedo,
          onPressed: () => { this.editorState.redo() }
        })
      }
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .border({ width: { top: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF000000')
  }
}

@Component
struct HistoryEntryItem {
  @Prop entry: HistoryEntry = new HistoryEntry(HistoryActionType.BrushStroke, '')
  @Prop index: number = 0
  @Prop isCurrent: boolean = false
  @Prop isUndone: boolean = false
  onJump: () => void = () => {}

  build() {
    Row({ space: 8 }) {
      // 时间轴线
      Column() {
        if (this.index > 0) {
          Row().width(1).height(8).backgroundColor('#FF2A2A3A')
        }
        Circle()
          .width(this.isCurrent ? 10 : 6)
          .height(this.isCurrent ? 10 : 6)
          .fill(this.isCurrent ? '#FF6C63FF' : (this.isUndone ? '#FF2A2A3A' : '#FF4A4A6A'))
          .shadow(this.isCurrent ? {
            radius: 6,
            color: '#806C63FF',
            offsetX: 0, offsetY: 0,
          } : {
            radius: 0, color: '#00000000', offsetX: 0, offsetY: 0,
          })
      }
      .width(16)
      .alignItems(HorizontalAlign.Center)

      // 操作图标 + 标签
      Text(this._getActionIcon())
        .fontSize(14)
        .opacity(this.isUndone ? 0.3 : 1.0)

      Column({ space: 1 }) {
        Text(this.entry.label)
          .fontSize(12)
          .fontColor(this.isCurrent ? '#FFFFFFFF' : (this.isUndone ? '#FF404060' : '#FFB0B0C8'))
          .fontWeight(this.isCurrent ? FontWeight.Medium : FontWeight.Normal)

        Text(this._formatTime(this.entry.timestamp))
          .fontSize(10)
          .fontColor('#FF404060')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(40)
    .padding({ left: 8, right: 12 })
    .backgroundColor(this.isCurrent ? '#FF1E1E3A' : '#00000000')
    .onClick(this.onJump)
  }

  private _getActionIcon(): string {
    const icons: Record<string, string> = {
      [HistoryActionType.BrushStroke]: '🖌',
      [HistoryActionType.EraseStroke]: '⌫',
      [HistoryActionType.LayerAdd]: '➕',
      [HistoryActionType.LayerDelete]: '➖',
      [HistoryActionType.LayerMove]: '↕',
      [HistoryActionType.LayerOpacity]: '◎',
      [HistoryActionType.Transform]: '⤢',
      [HistoryActionType.Selection]: '⬜',
      [HistoryActionType.Fill]: '◼',
      [HistoryActionType.Adjustment]: '◑',
      [HistoryActionType.Filter]: '✦',
      [HistoryActionType.Crop]: '⊞',
      [HistoryActionType.Flatten]: '⊟',
    }
    return icons[this.entry.action] ?? '•'
  }

  private _formatTime(timestamp: number): string {
    const now = Date.now()
    const diff = now - timestamp
    if (diff < 60000) return '刚刚'
    if (diff < 3600000) return `${Math.floor(diff / 60000)} 分钟前`
    if (diff < 86400000) return `${Math.floor(diff / 3600000)} 小时前`
    const date = new Date(timestamp)
    return `${date.getMonth() + 1}/${date.getDate()} ${date.getHours()}:${date.getMinutes().toString().padStart(2, '0')}`
  }
}
