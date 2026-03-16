/**
 * ProjectModel.ets
 * 项目（画布）数据模型
 * Beyond the Frame v1.0.0
 */

import { LayerModel, LayerJSON, createBackgroundLayer } from './LayerModel'
import {
  ColorSpace, ProjectMeta, APP_VERSION, DEFAULT_DPI,
  AdjustmentType
} from './AppTypes'

export interface CanvasJSON {
  width: number
  height: number
  dpi: number
  colorSpace: string
  backgroundColor: string
}

export interface GuideJSON {
  id: string
  isHorizontal: boolean
  position: number
  color: string
  locked: boolean
}

export interface ArtboardJSON {
  id: string
  name: string
  x: number
  y: number
  width: number
  height: number
}

export interface ProjectManifest {
  id: string
  name: string
  version: string
  createdAt: number
  modifiedAt: number
  canvas: CanvasJSON
  layers: LayerJSON[]
  activeLayerIndex: number
  guides: GuideJSON[]
  artboards: ArtboardJSON[]
}

let _projectIdCounter: number = 1
function generateProjectId(): string {
  return `proj_${Date.now()}_${_projectIdCounter++}`
}

// ─── 画布信息 ─────────────────────────────────────────────────────────────────
@Observed
export class CanvasInfo {
  width: number = 1920
  height: number = 1080
  dpi: number = DEFAULT_DPI
  colorSpace: ColorSpace = ColorSpace.SRGB
  backgroundColor: string = '#FFFFFFFF'   // 默认白色背景
}

// ─── 参考线 ───────────────────────────────────────────────────────────────────
@Observed
export class GuideModel {
  id: string = `guide_${Date.now()}`
  isHorizontal: boolean = true
  position: number = 0    // px from top/left
  color: string = '#FF00AAFF'
  locked: boolean = false
}

// ─── 画板 (Artboard) ──────────────────────────────────────────────────────────
@Observed
export class ArtboardModel {
  id: string = `artboard_${Date.now()}`
  name: string = '画板 1'
  x: number = 0
  y: number = 0
  width: number = 1920
  height: number = 1080
}

// ─── 项目模型 ─────────────────────────────────────────────────────────────────
@Observed
export class ProjectModel {
  id: string = generateProjectId()
  name: string = '未命名'
  filePath: string = ''
  isNew: boolean = true
  isDirty: boolean = false
  version: string = APP_VERSION
  createdAt: number = Date.now()
  modifiedAt: number = Date.now()

  // 画布
  canvas: CanvasInfo = new CanvasInfo()

  // 图层
  layers: LayerModel[] = []
  activeLayerIndex: number = 0

  // 参考线
  guides: GuideModel[] = []
  guidesVisible: boolean = true
  guidesSmart: boolean = true
  guidesSnap: boolean = true

  // 画板
  artboards: ArtboardModel[] = []
  activeArtboardId: string = ''

  // 缩略图 (base64 png, 300x200 max)
  thumbnail: string = ''

  constructor(width?: number, height?: number, name?: string) {
    if (width) this.canvas.width = width
    if (height) this.canvas.height = height
    if (name) this.name = name

    // 默认创建背景图层
    const bg = createBackgroundLayer()
    this.layers.push(bg)
  }

  get activeLayer(): LayerModel | null {
    if (this.layers.length === 0) return null
    if (this.activeLayerIndex < 0 || this.activeLayerIndex >= this.layers.length) return null
    return this.layers[this.activeLayerIndex]
  }

  addLayer(layer: LayerModel, above?: number): number {
    const insertAt = (above !== undefined) ? above + 1 : this.layers.length
    this.layers.splice(insertAt, 0, layer)
    this.activeLayerIndex = insertAt
    this.markDirty()
    return insertAt
  }

  removeLayer(index: number): LayerModel | null {
    if (index < 0 || index >= this.layers.length) return null
    if (this.layers.length === 1) return null  // 至少保留一个图层
    const removed = this.layers.splice(index, 1)[0]
    // 调整 activeLayerIndex
    if (this.activeLayerIndex >= this.layers.length) {
      this.activeLayerIndex = this.layers.length - 1
    }
    this.markDirty()
    return removed
  }

  moveLayer(fromIndex: number, toIndex: number): void {
    if (fromIndex === toIndex) return
    if (fromIndex < 0 || fromIndex >= this.layers.length) return
    if (toIndex < 0 || toIndex >= this.layers.length) return
    const layer = this.layers.splice(fromIndex, 1)[0]
    this.layers.splice(toIndex, 0, layer)
    this.activeLayerIndex = toIndex
    this.markDirty()
  }

  setActiveLayer(index: number): void {
    if (index >= 0 && index < this.layers.length) {
      this.activeLayerIndex = index
    }
  }

  markDirty(): void {
    this.isDirty = true
    this.modifiedAt = Date.now()
  }

  markClean(): void {
    this.isDirty = false
  }

  toMeta(): ProjectMeta {
    return {
      id: this.id,
      name: this.name,
      createdAt: this.createdAt,
      modifiedAt: this.modifiedAt,
      thumbnailPath: '',
      width: this.canvas.width,
      height: this.canvas.height,
      dpi: this.canvas.dpi,
      colorSpace: this.canvas.colorSpace,
      version: this.version,
    }
  }

  toManifest(): ProjectManifest {
    const canvasJSON: CanvasJSON = {
      width: this.canvas.width,
      height: this.canvas.height,
      dpi: this.canvas.dpi,
      colorSpace: this.canvas.colorSpace as string,
      backgroundColor: this.canvas.backgroundColor,
    }
    const guidesJSON: GuideJSON[] = this.guides.map((g: GuideModel): GuideJSON => {
      const gj: GuideJSON = {
        id: g.id,
        isHorizontal: g.isHorizontal,
        position: g.position,
        color: g.color,
        locked: g.locked,
      }
      return gj
    })
    const artboardsJSON: ArtboardJSON[] = this.artboards.map((a: ArtboardModel): ArtboardJSON => {
      const aj: ArtboardJSON = {
        id: a.id,
        name: a.name,
        x: a.x,
        y: a.y,
        width: a.width,
        height: a.height,
      }
      return aj
    })
    return {
      id: this.id,
      name: this.name,
      version: this.version,
      createdAt: this.createdAt,
      modifiedAt: this.modifiedAt,
      canvas: canvasJSON,
      layers: this.layers.map((l: LayerModel): LayerJSON => l.toJSON()),
      activeLayerIndex: this.activeLayerIndex,
      guides: guidesJSON,
      artboards: artboardsJSON,
    }
  }
}

// ─── 最近文件记录 ──────────────────────────────────────────────────────────────
export interface RecentFile {
  id: string
  name: string
  filePath: string
  thumbnail: string
  modifiedAt: number
  width: number
  height: number
}
