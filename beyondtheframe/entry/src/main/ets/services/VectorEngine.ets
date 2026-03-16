/**
 * VectorEngine.ets
 * 矢量引擎 - 路径编辑、布尔运算、SVG 渲染
 * Beyond the Frame v1.0.0
 */

import { VectorAnchor, VectorPath, Point2D } from '../models/AppTypes'

const TAG = 'VectorEngine'

interface BoundingBox {
  x: number
  y: number
  w: number
  h: number
}

// ─── 钢笔工具状态 ──────────────────────────────────────────────────────────────
export enum PenToolState {
  Idle        = 'idle',      // 等待新建路径
  Drawing     = 'drawing',   // 正在绘制
  Editing     = 'editing',   // 编辑现有路径
  Closing     = 'closing',   // 即将闭合路径
}

// ─── 矢量引擎 ─────────────────────────────────────────────────────────────────
export class VectorEngine {
  private static _instance: VectorEngine | null = null

  // 当前正在绘制的路径
  private _currentPath: VectorPath | null = null
  private _penState: PenToolState = PenToolState.Idle

  // 鼠标/触控当前位置（用于预览贝塞尔曲线）
  private _previewX: number = 0
  private _previewY: number = 0

  // 拖拽控制柄时的起始状态
  private _draggingAnchorIdx: number = -1
  private _draggingHandle: 'cp1' | 'cp2' | 'anchor' | null = null

  static getInstance(): VectorEngine {
    if (!VectorEngine._instance) {
      VectorEngine._instance = new VectorEngine()
    }
    return VectorEngine._instance
  }

  get penState(): PenToolState { return this._penState }
  get currentPath(): VectorPath | null { return this._currentPath }
  get previewPoint(): Point2D { return { x: this._previewX, y: this._previewY } }

  // ─── 开始新路径 ─────────────────────────────────────────────────────────────
  startPath(x: number, y: number, fillColor: string | null = null, strokeColor: string = '#FFFFFFFF'): VectorPath {
    this._currentPath = {
      id: `vpath_${Date.now()}`,
      anchors: [],
      closed: false,
      fillColor,
      strokeColor,
      strokeWidth: 2,
      strokeDash: [],
    }
    this._penState = PenToolState.Drawing

    // 添加第一个锚点
    this.addAnchor(x, y, x, y, x, y)
    return this._currentPath
  }

  // ─── 添加锚点 ───────────────────────────────────────────────────────────────
  addAnchor(x: number, y: number, cp1x: number, cp1y: number, cp2x: number, cp2y: number): void {
    if (!this._currentPath) return
    const anchor: VectorAnchor = { x, y, cp1x, cp1y, cp2x, cp2y, type: 'smooth' }
    this._currentPath.anchors.push(anchor)
  }

  // ─── 拖拽最后一个锚点的控制柄 ───────────────────────────────────────────────
  dragLastAnchorHandle(cpX: number, cpY: number): void {
    if (!this._currentPath) return
    const anchors = this._currentPath.anchors
    if (anchors.length === 0) return
    const last = anchors[anchors.length - 1]
    // 对称控制柄
    last.cp2x = cpX
    last.cp2y = cpY
    last.cp1x = 2 * last.x - cpX
    last.cp1y = 2 * last.y - cpY
  }

  // ─── 更新鼠标预览位置 ───────────────────────────────────────────────────────
  updatePreview(x: number, y: number): void {
    this._previewX = x
    this._previewY = y
  }

  // ─── 闭合路径 ───────────────────────────────────────────────────────────────
  closePath(): void {
    if (!this._currentPath || this._currentPath.anchors.length < 2) return
    this._currentPath.closed = true
    this._penState = PenToolState.Idle
  }

  // ─── 完成路径（不闭合） ──────────────────────────────────────────────────────
  finishPath(): VectorPath | null {
    const path = this._currentPath
    this._currentPath = null
    this._penState = PenToolState.Idle
    return path
  }

  // ─── 取消当前路径 ───────────────────────────────────────────────────────────
  cancelPath(): void {
    this._currentPath = null
    this._penState = PenToolState.Idle
  }

  // ─── 将路径渲染到 Canvas ────────────────────────────────────────────────────
  renderPath(
    ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
    path: VectorPath,
    zoom: number = 1.0
  ): void {
    const anchors = path.anchors
    if (anchors.length < 1) return

    ctx.save()
    ctx.beginPath()

    ctx.moveTo(anchors[0].x, anchors[0].y)

    for (let i = 1; i < anchors.length; i++) {
      const prev = anchors[i - 1]
      const curr = anchors[i]
      ctx.bezierCurveTo(prev.cp2x, prev.cp2y, curr.cp1x, curr.cp1y, curr.x, curr.y)
    }

    if (path.closed && anchors.length > 1) {
      const last = anchors[anchors.length - 1]
      const first = anchors[0]
      ctx.bezierCurveTo(last.cp2x, last.cp2y, first.cp1x, first.cp1y, first.x, first.y)
      ctx.closePath()
    }

    // 填充
    if (path.fillColor && path.closed) {
      ctx.fillStyle = path.fillColor
      ctx.fill()
    }

    // 描边
    if (path.strokeColor) {
      ctx.strokeStyle = path.strokeColor
      ctx.lineWidth = path.strokeWidth
      if (path.strokeDash.length > 0) {
        ctx.setLineDash(path.strokeDash)
      }
      ctx.stroke()
    }

    ctx.restore()
  }

  // ─── 渲染路径控制柄（编辑模式） ──────────────────────────────────────────────
  renderHandles(
    ctx: CanvasRenderingContext2D,
    path: VectorPath,
    selectedIdx: number = -1
  ): void {
    const anchors = path.anchors
    ctx.save()

    for (let i = 0; i < anchors.length; i++) {
      const a = anchors[i]
      const isSelected = i === selectedIdx

      // 控制柄线
      ctx.strokeStyle = '#806C63FF'
      ctx.lineWidth = 1
      ctx.setLineDash([3, 3])

      if (i > 0 || path.closed) {
        ctx.beginPath()
        ctx.moveTo(a.x, a.y)
        ctx.lineTo(a.cp1x, a.cp1y)
        ctx.stroke()
      }

      if (i < anchors.length - 1 || path.closed) {
        ctx.beginPath()
        ctx.moveTo(a.x, a.y)
        ctx.lineTo(a.cp2x, a.cp2y)
        ctx.stroke()
      }

      ctx.setLineDash([])

      // 控制柄点（菱形）
      const drawDiamond = (x: number, y: number, size: number): void => {
        ctx.beginPath()
        ctx.moveTo(x, y - size)
        ctx.lineTo(x + size, y)
        ctx.lineTo(x, y + size)
        ctx.lineTo(x - size, y)
        ctx.closePath()
        ctx.fillStyle = '#FF6C63FF'
        ctx.fill()
        ctx.strokeStyle = '#FFFFFFFF'
        ctx.lineWidth = 1
        ctx.stroke()
      }

      if (i > 0 || path.closed) {
        drawDiamond(a.cp1x, a.cp1y, 4)
      }
      if (i < anchors.length - 1 || path.closed) {
        drawDiamond(a.cp2x, a.cp2y, 4)
      }

      // 锚点（方形）
      ctx.fillStyle = isSelected ? '#FF6C63FF' : '#FFFFFFFF'
      ctx.fillRect(a.x - 5, a.y - 5, 10, 10)
      ctx.strokeStyle = isSelected ? '#FFFFFFFF' : '#FF6C63FF'
      ctx.lineWidth = 1.5
      ctx.strokeRect(a.x - 5, a.y - 5, 10, 10)
    }

    ctx.restore()
  }

  // ─── 渲染预览线（从最后锚点到当前鼠标位置） ──────────────────────────────────
  renderPreviewLine(ctx: CanvasRenderingContext2D, path: VectorPath): void {
    if (!path || path.anchors.length === 0) return
    const last = path.anchors[path.anchors.length - 1]

    ctx.save()
    ctx.strokeStyle = '#AA6C63FF'
    ctx.lineWidth = 1
    ctx.setLineDash([4, 4])
    ctx.beginPath()
    ctx.moveTo(last.x, last.y)
    ctx.lineTo(this._previewX, this._previewY)
    ctx.stroke()
    ctx.setLineDash([])
    ctx.restore()
  }

  // ─── 将路径转换为 SVG Path 字符串 ───────────────────────────────────────────
  pathToSVG(path: VectorPath): string {
    const anchors = path.anchors
    if (anchors.length === 0) return ''
    const parts: string[] = [`M${anchors[0].x.toFixed(2)},${anchors[0].y.toFixed(2)}`]

    for (let i = 1; i < anchors.length; i++) {
      const prev = anchors[i - 1]
      const curr = anchors[i]
      parts.push(
        `C${prev.cp2x.toFixed(2)},${prev.cp2y.toFixed(2)} ` +
        `${curr.cp1x.toFixed(2)},${curr.cp1y.toFixed(2)} ` +
        `${curr.x.toFixed(2)},${curr.y.toFixed(2)}`
      )
    }

    if (path.closed && anchors.length > 1) {
      const last = anchors[anchors.length - 1]
      const first = anchors[0]
      parts.push(
        `C${last.cp2x.toFixed(2)},${last.cp2y.toFixed(2)} ` +
        `${first.cp1x.toFixed(2)},${first.cp1y.toFixed(2)} ` +
        `${first.x.toFixed(2)},${first.y.toFixed(2)}Z`
      )
    }

    return parts.join(' ')
  }

  // ─── 布尔运算（简化版：使用矩形包围盒近似） ──────────────────────────────────
  getBoundingBox(path: VectorPath): BoundingBox {
    if (path.anchors.length === 0) { const bb: BoundingBox = { x: 0, y: 0, w: 0, h: 0 }; return bb }
    let minX = Infinity, minY = Infinity
    let maxX = -Infinity, maxY = -Infinity
    for (const a of path.anchors) {
      minX = Math.min(minX, a.x, a.cp1x, a.cp2x)
      minY = Math.min(minY, a.y, a.cp1y, a.cp2y)
      maxX = Math.max(maxX, a.x, a.cp1x, a.cp2x)
      maxY = Math.max(maxY, a.y, a.cp1y, a.cp2y)
    }
    const bb: BoundingBox = { x: minX, y: minY, w: maxX - minX, h: maxY - minY }
    return bb
  }

  // ─── 点是否在路径包围盒内 ───────────────────────────────────────────────────
  hitTest(path: VectorPath, x: number, y: number, threshold: number = 8): boolean {
    // 简化：检查与每段曲线的距离
    const anchors = path.anchors
    for (let i = 0; i < anchors.length - 1; i++) {
      const a = anchors[i]
      const b = anchors[i + 1]
      // 采样贝塞尔曲线上的点
      for (let t = 0; t <= 1; t += 0.05) {
        const pt = this._bezierPoint(a.x, a.y, a.cp2x, a.cp2y, b.cp1x, b.cp1y, b.x, b.y, t)
        const dx = pt.x - x
        const dy = pt.y - y
        if (dx * dx + dy * dy <= threshold * threshold) return true
      }
    }
    return false
  }

  private _bezierPoint(
    x0: number, y0: number,
    cx0: number, cy0: number,
    cx1: number, cy1: number,
    x1: number, y1: number,
    t: number
  ): Point2D {
    const t2 = t * t
    const t3 = t2 * t
    const mt = 1 - t
    const mt2 = mt * mt
    const mt3 = mt2 * mt
    return {
      x: mt3 * x0 + 3 * mt2 * t * cx0 + 3 * mt * t2 * cx1 + t3 * x1,
      y: mt3 * y0 + 3 * mt2 * t * cy0 + 3 * mt * t2 * cy1 + t3 * y1,
    }
  }

  // ─── 渲染矢量形状到图层 ─────────────────────────────────────────────────────
  renderPathToLayer(
    layerCtx: OffscreenCanvasRenderingContext2D,
    paths: VectorPath[]
  ): void {
    for (const path of paths) {
      this.renderPath(layerCtx, path)
    }
  }

  // ─── 绘制预设形状 ───────────────────────────────────────────────────────────
  createRectPath(x: number, y: number, w: number, h: number, fillColor: string | null, strokeColor: string): VectorPath {
    const path: VectorPath = {
      id: `vpath_rect_${Date.now()}`,
      anchors: [
        { x, y, cp1x: x, cp1y: y, cp2x: x, cp2y: y, type: 'corner' },
        { x: x + w, y, cp1x: x + w, cp1y: y, cp2x: x + w, cp2y: y, type: 'corner' },
        { x: x + w, y: y + h, cp1x: x + w, cp1y: y + h, cp2x: x + w, cp2y: y + h, type: 'corner' },
        { x, y: y + h, cp1x: x, cp1y: y + h, cp2x: x, cp2y: y + h, type: 'corner' },
      ],
      closed: true,
      fillColor,
      strokeColor,
      strokeWidth: 2,
      strokeDash: [],
    }
    return path
  }

  createEllipsePath(cx: number, cy: number, rx: number, ry: number, fillColor: string | null, strokeColor: string): VectorPath {
    const k = 0.5522848  // 贝塞尔近似系数
    const path: VectorPath = {
      id: `vpath_ellipse_${Date.now()}`,
      anchors: [
        { x: cx,      y: cy - ry, cp1x: cx + rx * k, cp1y: cy - ry,      cp2x: cx - rx * k, cp2y: cy - ry,      type: 'smooth' },
        { x: cx + rx, y: cy,      cp1x: cx + rx,      cp1y: cy - ry * k,  cp2x: cx + rx,      cp2y: cy + ry * k,  type: 'smooth' },
        { x: cx,      y: cy + ry, cp1x: cx - rx * k, cp1y: cy + ry,      cp2x: cx + rx * k, cp2y: cy + ry,      type: 'smooth' },
        { x: cx - rx, y: cy,      cp1x: cx - rx,      cp1y: cy + ry * k,  cp2x: cx - rx,      cp2y: cy - ry * k,  type: 'smooth' },
      ],
      closed: true,
      fillColor,
      strokeColor,
      strokeWidth: 2,
      strokeDash: [],
    }
    return path
  }
}
