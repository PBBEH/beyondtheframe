/**
 * EditorState.ets
 * 编辑器全局状态管理（单例）
 * Beyond the Frame v1.0.0
 */

import { ProjectModel } from '../models/ProjectModel'
import { LayerModel, createPixelLayer } from '../models/LayerModel'
import { HistoryManager, HistoryEntry } from '../models/HistoryModel'
import { BrushPreset, createBuiltinBrushes } from '../models/BrushModel'
import { RenderEngine } from '../services/RenderEngine'
import {
  ToolType, BlendMode, AdjustmentType, HistoryActionType,
  SymmetryMode, GridMode, RGBAColor, Point2D, Rect2D,
  MIN_ZOOM, MAX_ZOOM, DEFAULT_BRUSH_SIZE, DEFAULT_BRUSH_HARDNESS,
  DEFAULT_BRUSH_OPACITY, DEFAULT_BRUSH_FLOW
} from '../models/AppTypes'

export interface RecentFileEntry {
  id: string
  name: string
  filePath: string
  thumbnail: string
  modifiedAt: number
  width: number
  height: number
}

// ─── 选区状态 ─────────────────────────────────────────────────────────────────
@Observed
export class SelectionState {
  hasSelection: boolean = false
  // 矩形选区
  x: number = 0
  y: number = 0
  width: number = 0
  height: number = 0
  // 选区蒙版 (对于非矩形选区)
  maskData: Uint8Array | null = null
  // 选区变换
  feather: number = 0    // 羽化半径
  antiAlias: boolean = true
  inverted: boolean = false

  clear(): void {
    this.hasSelection = false
    this.x = 0
    this.y = 0
    this.width = 0
    this.height = 0
    this.maskData = null
    this.inverted = false
  }

  setRect(x: number, y: number, w: number, h: number): void {
    this.hasSelection = w > 0 && h > 0
    this.x = x
    this.y = y
    this.width = w
    this.height = h
  }
}

// ─── 变换状态 ─────────────────────────────────────────────────────────────────
@Observed
export class TransformState {
  active: boolean = false
  originX: number = 0
  originY: number = 0
  width: number = 0
  height: number = 0
  rotation: number = 0
  scaleX: number = 1.0
  scaleY: number = 1.0
  flipH: boolean = false
  flipV: boolean = false
  // 自由变换时的四个角点
  corners: Point2D[] = []
}

// ─── 颜色状态 ─────────────────────────────────────────────────────────────────
@Observed
export class ColorState {
  primaryHex: string = '#FF000000'    // 前景色 (ARGB hex)
  secondaryHex: string = '#FFFFFFFF'  // 背景色

  // 转换辅助
  getPrimaryRGBA(): RGBAColor {
    return hexToRGBA(this.primaryHex)
  }

  getSecondaryRGBA(): RGBAColor {
    return hexToRGBA(this.secondaryHex)
  }

  swap(): void {
    const tmp = this.primaryHex
    this.primaryHex = this.secondaryHex
    this.secondaryHex = tmp
  }

  resetDefault(): void {
    this.primaryHex = '#FF000000'
    this.secondaryHex = '#FFFFFFFF'
  }
}

function hexToRGBA(hex: string): RGBAColor {
  // 支持 #RRGGBB 和 #AARRGGBB 格式
  let clean = hex.replace('#', '')
  let a = 1.0, r = 0, g = 0, b = 0
  if (clean.length === 8) {
    a = parseInt(clean.substring(0, 2), 16) / 255
    r = parseInt(clean.substring(2, 4), 16)
    g = parseInt(clean.substring(4, 6), 16)
    b = parseInt(clean.substring(6, 8), 16)
  } else if (clean.length === 6) {
    r = parseInt(clean.substring(0, 2), 16)
    g = parseInt(clean.substring(2, 4), 16)
    b = parseInt(clean.substring(4, 6), 16)
  }
  return { r, g, b, a }
}

// ─── 视口状态 ─────────────────────────────────────────────────────────────────
@Observed
export class ViewportState {
  zoom: number = 1.0
  panX: number = 0       // 画布中心在屏幕上的偏移 X
  panY: number = 0       // 画布中心在屏幕上的偏移 Y
  rotation: number = 0   // 画布旋转角度
  // 容器尺寸（渲染时填充）
  containerWidth: number = 0
  containerHeight: number = 0

  fitToScreen(canvasWidth: number, canvasHeight: number): void {
    if (this.containerWidth === 0 || this.containerHeight === 0) return
    const scaleW = this.containerWidth / canvasWidth
    const scaleH = this.containerHeight / canvasHeight
    this.zoom = Math.min(scaleW, scaleH) * 0.9
    this.panX = 0
    this.panY = 0
  }

  clampZoom(): void {
    if (this.zoom < MIN_ZOOM) this.zoom = MIN_ZOOM
    if (this.zoom > MAX_ZOOM) this.zoom = MAX_ZOOM
  }

  // 屏幕坐标 -> 画布坐标
  screenToCanvas(screenX: number, screenY: number): Point2D {
    const cx = this.containerWidth / 2 + this.panX
    const cy = this.containerHeight / 2 + this.panY
    return {
      x: (screenX - cx) / this.zoom,
      y: (screenY - cy) / this.zoom,
    }
  }

  // 画布坐标 -> 屏幕坐标
  canvasToScreen(canvasX: number, canvasY: number): Point2D {
    const cx = this.containerWidth / 2 + this.panX
    const cy = this.containerHeight / 2 + this.panY
    return {
      x: canvasX * this.zoom + cx,
      y: canvasY * this.zoom + cy,
    }
  }
}

// ─── 工具状态 ─────────────────────────────────────────────────────────────────
@Observed
export class ToolState {
  activeTool: ToolType = ToolType.Brush
  previousTool: ToolType = ToolType.Brush  // 用于临时切换后返回

  // 画笔参数（当前激活笔刷）
  brush: BrushPreset = new BrushPreset()
  builtinBrushes: BrushPreset[] = createBuiltinBrushes()
  customBrushes: BrushPreset[] = []

  // 橡皮擦
  eraserSize: number = 20
  eraserHardness: number = 0.8
  eraserOpacity: number = 1.0

  // 套索/选区
  selectionFeather: number = 0
  selectionAntiAlias: boolean = true

  // 魔棒
  magicWandTolerance: number = 32
  magicWandContiguous: boolean = true

  // 渐变
  gradientStartColor: string = '#FF000000'
  gradientEndColor: string = '#00000000'
  gradientType: string = 'linear'

  // 填充
  fillTolerance: number = 32
  fillAntiAlias: boolean = true
  fillContiguous: boolean = true

  // 文字（当前编辑状态）
  textEditing: boolean = false
  textLayerId: string = ''

  // 仿制图章
  cloneSourceX: number = -1
  cloneSourceY: number = -1
  cloneSourceSet: boolean = false

  // 对称
  symmetryMode: SymmetryMode = SymmetryMode.None

  // 形状
  activeShapeType: string = 'rectangle'

  setTool(tool: ToolType): void {
    this.previousTool = this.activeTool
    this.activeTool = tool
  }

  restorePreviousTool(): void {
    const tmp = this.activeTool
    this.activeTool = this.previousTool
    this.previousTool = tmp
  }
}

// ─── UI 状态 ─────────────────────────────────────────────────────────────────
@Observed
export class UIState {
  // 面板显示
  showLayerPanel: boolean = true
  showColorPanel: boolean = true
  showHistoryPanel: boolean = false
  showBrushPanel: boolean = false
  showAdjustmentPanel: boolean = false
  showFilterPanel: boolean = false
  showPropertyPanel: boolean = true

  // 右侧面板激活标签
  rightPanelTab: string = 'layers'  // 'layers' | 'colors' | 'history' | 'brushes'

  // 辅助显示
  showRuler: boolean = true
  showGrid: boolean = false
  gridMode: GridMode = GridMode.Line
  gridSize: number = 50
  showGuides: boolean = true
  snapToGrid: boolean = false
  snapToGuides: boolean = true
  snapToCanvas: boolean = true

  // 全屏模式
  isFullscreen: boolean = false

  // 指针信息显示（底部状态栏）
  cursorX: number = 0
  cursorY: number = 0

  // 对话框
  showNewCanvasDialog: boolean = false
  showExportDialog: boolean = false
  showColorPickerDialog: boolean = false
  colorPickerTarget: 'primary' | 'secondary' = 'primary'

  // 加载/处理状态
  isProcessing: boolean = false
  processingMessage: string = ''

  // 信息提示
  toastMessage: string = ''
  showToast: boolean = false

  // 布局模式
  isTablet: boolean = false   // 由 MediaQuery 决定
  isPhone: boolean = true
}

// ─── 主编辑器状态 ─────────────────────────────────────────────────────────────
@Observed
export class EditorState {
  project: ProjectModel | null = null
  history: HistoryManager = new HistoryManager()
  viewport: ViewportState = new ViewportState()
  selection: SelectionState = new SelectionState()
  transform: TransformState = new TransformState()
  colors: ColorState = new ColorState()
  tool: ToolState = new ToolState()
  ui: UIState = new UIState()

  // 最近文件
  recentFiles: Array<RecentFileEntry> = []

  // 自动保存定时器
  private _autoSaveTimer: number = -1

  get hasProject(): boolean {
    return this.project !== null
  }

  get activeLayer(): LayerModel | null {
    return this.project?.activeLayer ?? null
  }

  // 推送历史记录（自动快照当前所有图层像素）
  pushHistory(action: HistoryActionType, label: string, affectedLayerIds?: string[]): void {
    const entry = new HistoryEntry(action, label)
    const project = this.project
    if (project) {
      const layerIds = affectedLayerIds ?? project.layers.map((l: LayerModel) => l.id)
      entry.affectedLayerIds = layerIds
      RenderEngine.getInstance().takeSnapshot(entry.id, layerIds)
    }
    this.history.push(entry)
    // 清理不再需要的快照
    const validIds = this.history.entries.map((e: HistoryEntry) => e.id)
    RenderEngine.getInstance().pruneSnapshots(validIds)
    project?.markDirty()
  }

  // 推送初始状态（项目打开/新建时调用）
  pushInitialHistory(): void {
    const project = this.project
    if (!project) return
    const entry = new HistoryEntry(HistoryActionType.BrushStroke, '初始状态')
    entry.label = '初始状态'
    const layerIds = project.layers.map((l: LayerModel) => l.id)
    entry.affectedLayerIds = layerIds
    RenderEngine.getInstance().takeSnapshot(entry.id, layerIds)
    // 直接设置而不通过 push（避免截断逻辑）
    this.history.entries = [entry]
    this.history.currentIndex = 0
  }

  // 撤销
  undo(): void {
    if (!this.history.canUndo) return
    this.history.currentIndex--
    const entry = this.history.entries[this.history.currentIndex]
    if (entry) {
      RenderEngine.getInstance().restoreSnapshot(entry.id)
    }
  }

  // 重做
  redo(): void {
    if (!this.history.canRedo) return
    this.history.currentIndex++
    const entry = this.history.entries[this.history.currentIndex]
    if (entry) {
      RenderEngine.getInstance().restoreSnapshot(entry.id)
    }
  }

  showToast(msg: string): void {
    this.ui.toastMessage = msg
    this.ui.showToast = true
  }

  startProcessing(msg: string): void {
    this.ui.isProcessing = true
    this.ui.processingMessage = msg
  }

  stopProcessing(): void {
    this.ui.isProcessing = false
    this.ui.processingMessage = ''
  }
}

// ─── 全局单例 ─────────────────────────────────────────────────────────────────
// 存储在 AppStorage 中以便跨组件共享
export function initEditorState(): EditorState {
  const existing = AppStorage.get<EditorState>('editorState')
  if (existing) return existing
  const state = new EditorState()
  AppStorage.setOrCreate<EditorState>('editorState', state)
  return state
}

export function getEditorState(): EditorState {
  return AppStorage.get<EditorState>('editorState') ?? new EditorState()
}
