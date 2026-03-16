/**
 * HistoryModel.ets
 * 时光回溯 — 非线性历史记录模型
 * Beyond the Frame v1.0.0
 */

import { HistoryActionType } from './AppTypes'
import { MAX_HISTORY_STEPS } from './AppTypes'

let _historyIdCounter: number = 1
function generateHistoryId(): string {
  return `hist_${Date.now()}_${_historyIdCounter++}`
}

// ─── 历史分支节点 ──────────────────────────────────────────────────────────────
@Observed
export class HistoryEntry {
  id: string = generateHistoryId()
  action: HistoryActionType = HistoryActionType.BrushStroke
  label: string = ''
  timestamp: number = Date.now()
  branchId: string = 'main'
  parentId: string = ''
  // 快照数据 (序列化的图层状态，每个图层的 pixelData base64)
  snapshot: Map<string, string> = new Map()
  // 只存储受影响的图层 id
  affectedLayerIds: string[] = []
  // 元数据
  metadata: Record<string, string | number | boolean> = {}

  constructor(action: HistoryActionType, label: string) {
    this.action = action
    this.label = label
  }
}

// ─── 历史分支 ─────────────────────────────────────────────────────────────────
@Observed
export class HistoryBranch {
  id: string = 'main'
  name: string = '主线'
  color: string = '#FF6C63FF'
  entryIds: string[] = []
  parentEntryId: string = ''   // 分叉点
  createdAt: number = Date.now()
}

// ─── 历史记录管理器 ───────────────────────────────────────────────────────────
@Observed
export class HistoryManager {
  entries: HistoryEntry[] = []
  currentIndex: number = -1     // 指向当前状态的历史条目
  branches: HistoryBranch[] = [new HistoryBranch()]
  activeBranchId: string = 'main'
  maxSteps: number = MAX_HISTORY_STEPS

  get canUndo(): boolean {
    return this.currentIndex > 0
  }

  get canRedo(): boolean {
    return this.currentIndex < this.entries.length - 1
  }

  get currentEntry(): HistoryEntry | null {
    if (this.currentIndex < 0 || this.currentIndex >= this.entries.length) return null
    return this.entries[this.currentIndex]
  }

  push(entry: HistoryEntry): void {
    // 如果当前不在末尾，截断 redo 历史
    if (this.currentIndex < this.entries.length - 1) {
      this.entries.splice(this.currentIndex + 1)
    }
    // 追加新条目
    this.entries.push(entry)
    this.currentIndex = this.entries.length - 1
    // 超过上限时移除最旧的条目
    if (this.entries.length > this.maxSteps) {
      this.entries.shift()
      this.currentIndex = this.entries.length - 1
    }
  }

  undo(): HistoryEntry | null {
    if (!this.canUndo) return null
    this.currentIndex--
    return this.entries[this.currentIndex]
  }

  redo(): HistoryEntry | null {
    if (!this.canRedo) return null
    this.currentIndex++
    return this.entries[this.currentIndex]
  }

  jumpTo(index: number): HistoryEntry | null {
    if (index < 0 || index >= this.entries.length) return null
    this.currentIndex = index
    return this.entries[index]
  }

  clear(): void {
    this.entries = []
    this.currentIndex = -1
  }

  createBranch(fromIndex: number): HistoryBranch {
    const branch = new HistoryBranch()
    branch.id = `branch_${Date.now()}`
    branch.name = `分支 ${this.branches.length}`
    branch.parentEntryId = fromIndex >= 0 ? this.entries[fromIndex]?.id ?? '' : ''
    const colors = ['#FF6C63FF', '#FFFF6B9D', '#FF00D4FF', '#FFFFD700', '#FF4ADE80']
    branch.color = colors[this.branches.length % colors.length]
    this.branches.push(branch)
    return branch
  }
}
