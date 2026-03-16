/**
 * MiniHistoryTree.ets
 * 迷你历史树 - 历史分支快速切换与回滚
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { HistoryManager, HistoryEntry } from '../../models/HistoryModel'

@Component
export struct MiniHistoryTree {
  @Link editorState: EditorState

  @State posX: number = 72
  @State posY: number = 500
  @State collapsed: boolean = false

  private _panStartPosX: number = 0
  private _panStartPosY: number = 0
  @Prop containerW: number = 400
  @Prop containerH: number = 800

  private readonly PANEL_W: number = 210

  build() {
    Column({ space: 0 }) {
      // 头部
      Row({ space: 8 }) {
        Text('⟲').fontSize(16).fontColor('#FF6C63FF')

        Text('历史记录').fontSize(12).fontColor('#FFB0B0C8').fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        // 清空历史
        Text('清空')
          .fontSize(10).fontColor('#FF6B6B8A')
          .padding({ left: 6, right: 6, top: 3, bottom: 3 })
          .backgroundColor('#FF1A1A2A')
          .borderRadius(4)
          .onClick(() => {
            this.editorState.history.clear()
          })

        Text(this.collapsed ? '▸' : '▾')
          .fontSize(12).fontColor('#FF6B6B8A')
          .width(24).height(32).textAlign(TextAlign.Center)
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
            nx = Math.max(0, Math.min(this.containerW - this.PANEL_W, nx))
            ny = Math.max(0, Math.min(this.containerH - 300, ny))
            this.posX = nx
            this.posY = ny
          })
      )

      if (!this.collapsed) {
        Column({ space: 0 }) {
          // 撤销/重做快捷按钮
          Row({ space: 0 }) {
            Row({ space: 6 }) {
              Text('↩').fontSize(14).fontColor(this.editorState.history.canUndo ? '#FFFFFFFF' : '#FF404060')
              Text('撤销').fontSize(11).fontColor(this.editorState.history.canUndo ? '#FFB0B0C8' : '#FF404060')
            }
            .layoutWeight(1)
            .height(32)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.editorState.history.canUndo ? '#FF1A1A2A' : '#00000000')
            .borderRadius({ topLeft: 6, bottomLeft: 6 })
            .enabled(this.editorState.history.canUndo)
            .opacity(this.editorState.history.canUndo ? 1.0 : 0.4)
            .onClick(() => { this.editorState.undo() })

            Row()
              .width(1).height('80%')
              .backgroundColor('#FF2A2A3A')

            Row({ space: 6 }) {
              Text('↪').fontSize(14).fontColor(this.editorState.history.canRedo ? '#FFFFFFFF' : '#FF404060')
              Text('重做').fontSize(11).fontColor(this.editorState.history.canRedo ? '#FFB0B0C8' : '#FF404060')
            }
            .layoutWeight(1)
            .height(32)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.editorState.history.canRedo ? '#FF1A1A2A' : '#00000000')
            .borderRadius({ topRight: 6, bottomRight: 6 })
            .enabled(this.editorState.history.canRedo)
            .opacity(this.editorState.history.canRedo ? 1.0 : 0.4)
            .onClick(() => { this.editorState.redo() })
          }
          .width('100%')
          .height(32)
          .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
          .borderRadius(6)
          .margin({ bottom: 8 })

          // 历史步骤列表
          Text(`共 ${this.editorState.history.entries.length} 步，当前第 ${this.editorState.history.currentIndex + 1} 步`)
            .fontSize(10).fontColor('#FF404060')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 4 })

          Scroll() {
            Column({ space: 0 }) {
              ForEach(
                this.editorState.history.entries.slice().reverse(),
                (entry: HistoryEntry, idx: number) => {
                  Row({ space: 6 }) {
                    // 时间线节点
                    Column() {
                      Row()
                        .width(2)
                        .height(this._isCurrentEntry(idx) ? 8 : 16)
                        .backgroundColor(this._isCurrentEntry(idx) ? '#FF6C63FF' : (this._isFutureEntry(idx) ? '#FF2A2A3A' : '#FF404060'))

                      Row()
                        .width(8).height(8)
                        .borderRadius(4)
                        .backgroundColor(this._isCurrentEntry(idx) ? '#FF6C63FF' : (this._isFutureEntry(idx) ? '#FF2A2A3A' : '#FF404060'))
                        .shadow(this._isCurrentEntry(idx) ? { radius: 6, color: '#806C63FF', offsetX: 0, offsetY: 0 } : {
                          radius: 0, color: '#00000000', offsetX: 0, offsetY: 0
                        })

                      Row()
                        .width(2)
                        .height(8)
                        .backgroundColor(this._isFutureEntry(idx) ? '#FF2A2A3A' : '#FF404060')
                    }
                    .width(12)
                    .height(32)
                    .alignItems(HorizontalAlign.Center)

                    // 步骤信息
                    Column({ space: 1 }) {
                      Text(entry.label)
                        .fontSize(12)
                        .fontColor(this._isCurrentEntry(idx) ? '#FFFFFFFF' : (this._isFutureEntry(idx) ? '#FF404060' : '#FF8888AA'))
                        .fontWeight(this._isCurrentEntry(idx) ? FontWeight.Medium : FontWeight.Normal)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      Text(this._formatTime(entry.timestamp))
                        .fontSize(9)
                        .fontColor('#FF404060')
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    // 跳转标记
                    if (this._isCurrentEntry(idx)) {
                      Text('◀').fontSize(10).fontColor('#FF6C63FF')
                    }
                  }
                  .width('100%')
                  .height(32)
                  .padding({ left: 4, right: 8 })
                  .backgroundColor(this._isCurrentEntry(idx) ? '#FF1E1E3A' : '#00000000')
                  .borderRadius(6)
                  .animation({ duration: 150 })
                  .onClick(() => {
                    // 跳转到指定历史节点
                    const targetIdx = this._realIdx(idx)
                    const current = this.editorState.history.currentIndex
                    if (targetIdx < current) {
                      for (let i = 0; i < current - targetIdx; i++) {
                        this.editorState.undo()
                      }
                    } else if (targetIdx > current) {
                      for (let i = 0; i < targetIdx - current; i++) {
                        this.editorState.redo()
                      }
                    }
                  })
                },
                (entry: HistoryEntry, idx: number) => `${entry.id}_${idx}`
              )
            }
          }
          .height(160)
          .scrollBar(BarState.Off)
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

  private _realIdx(idx: number): number {
    return this.editorState.history.entries.length - 1 - idx
  }

  private _isCurrentEntry(idx: number): boolean {
    return this._realIdx(idx) === this.editorState.history.currentIndex
  }

  private _isFutureEntry(idx: number): boolean {
    return this._realIdx(idx) > this.editorState.history.currentIndex
  }

  private _formatTime(timestamp: number): string {
    const d = new Date(timestamp)
    return `${d.getHours().toString().padStart(2, '0')}:${d.getMinutes().toString().padStart(2, '0')}:${d.getSeconds().toString().padStart(2, '0')}`
  }
}
