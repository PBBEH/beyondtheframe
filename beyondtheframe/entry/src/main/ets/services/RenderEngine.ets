/**
 * RenderEngine.ets
 * 渲染引擎 - 管理各图层 OffscreenCanvas，负责图层合成
 * Beyond the Frame v1.0.0
 */

import { LayerModel } from '../models/LayerModel'
import { LayerType, BlendMode, RGBAColor } from '../models/AppTypes'
import { VectorPath } from '../models/AppTypes'
import { drawCheckerboard, drawBrushDab, drawBrushStroke } from '../utils/CanvasUtils'

interface IVectorRenderer {
  renderPathToLayer: (ctx: OffscreenCanvasRenderingContext2D, paths: VectorPath[]) => void
}

const TAG = 'RenderEngine'

// ─── 图层画布存储 ─────────────────────────────────────────────────────────────
// 每个图层有一个 OffscreenCanvas
// 键：layer.id，值：OffscreenCanvas

export class RenderEngine {
  private static _instance: RenderEngine | null = null
  private _layerCanvases: Map<string, OffscreenCanvas> = new Map()
  private _maskCanvases: Map<string, OffscreenCanvas> = new Map()
  private _snapshotStore: Map<string, Map<string, Uint8ClampedArray>> = new Map()
  private _canvasWidth: number = 0
  private _canvasHeight: number = 0

  static getInstance(): RenderEngine {
    if (!RenderEngine._instance) {
      RenderEngine._instance = new RenderEngine()
    }
    return RenderEngine._instance
  }

  // ─── 初始化画布 ─────────────────────────────────────────────────────────────
  initCanvas(width: number, height: number): void {
    if (this._canvasWidth === width && this._canvasHeight === height) return
    this._canvasWidth = width
    this._canvasHeight = height
    // 清除所有现有画布（尺寸变化时重建）
    this._layerCanvases.clear()
    this._maskCanvases.clear()
  }

  // ─── 获取或创建图层画布 ──────────────────────────────────────────────────────
  getLayerCanvas(layerId: string): OffscreenCanvas {
    if (!this._layerCanvases.has(layerId)) {
      const canvas = new OffscreenCanvas(this._canvasWidth, this._canvasHeight)
      this._layerCanvases.set(layerId, canvas)
    }
    return this._layerCanvases.get(layerId)!
  }

  getLayerContext(layerId: string): OffscreenCanvasRenderingContext2D {
    const canvas = this.getLayerCanvas(layerId)
    const settings: RenderingContextSettings = new RenderingContextSettings(true)
    return canvas.getContext('2d', settings)
  }

  getMaskCanvas(layerId: string): OffscreenCanvas {
    if (!this._maskCanvases.has(layerId)) {
      const canvas = new OffscreenCanvas(this._canvasWidth, this._canvasHeight)
      this._maskCanvases.set(layerId, canvas)
    }
    return this._maskCanvases.get(layerId)!
  }

  // ─── 清除图层画布 ────────────────────────────────────────────────────────────
  clearLayer(layerId: string): void {
    const ctx = this.getLayerContext(layerId)
    ctx.clearRect(0, 0, this._canvasWidth, this._canvasHeight)
  }

  // ─── 填充图层背景色 ──────────────────────────────────────────────────────────
  fillLayer(layerId: string, color: string): void {
    const ctx = this.getLayerContext(layerId)
    ctx.fillStyle = color
    ctx.fillRect(0, 0, this._canvasWidth, this._canvasHeight)
  }

  // ─── 删除图层画布 ────────────────────────────────────────────────────────────
  removeLayer(layerId: string): void {
    this._layerCanvases.delete(layerId)
    this._maskCanvases.delete(layerId)
  }

  // ─── 复制图层画布 ────────────────────────────────────────────────────────────
  duplicateLayer(srcId: string, dstId: string): void {
    const srcCtx = this.getLayerContext(srcId)
    const srcCanvas = this.getLayerCanvas(srcId)
    const dstCtx = this.getLayerContext(dstId)
    const imgData = srcCtx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    dstCtx.putImageData(imgData, 0, 0)
  }

  // ─── 合并两个图层到目标图层 ──────────────────────────────────────────────────
  mergeLayers(bottomId: string, topId: string, resultId: string, topOpacity: number, topBlendMode: BlendMode): void {
    const bottomCtx = this.getLayerContext(bottomId)
    const topCanvas = this.getLayerCanvas(topId)
    const resultCtx = this.getLayerContext(resultId)

    // 先复制底层
    const bottomData = bottomCtx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    resultCtx.putImageData(bottomData, 0, 0)

    // 叠加顶层
    resultCtx.save()
    resultCtx.globalAlpha = topOpacity / 100
    resultCtx.globalCompositeOperation = topBlendMode as string
    resultCtx.drawImage(topCanvas.transferToImageBitmap(), 0, 0)
    resultCtx.restore()
  }

  // ─── 图层合成到显示上下文 ────────────────────────────────────────────────────
  composite(
    displayCtx: CanvasRenderingContext2D,
    layers: LayerModel[],
    backgroundColor: string,
    showCheckerboard: boolean = true
  ): void {
    const w = this._canvasWidth
    const h = this._canvasHeight

    displayCtx.save()

    // 先画透明背景棋盘格
    if (showCheckerboard) {
      drawCheckerboard(displayCtx, 0, 0, w, h, 12)
    }

    // 画背景色（如果不透明）
    if (backgroundColor !== '#00000000' && backgroundColor !== 'transparent') {
      displayCtx.fillStyle = backgroundColor
      displayCtx.fillRect(0, 0, w, h)
    }

    // 从底到顶合成所有图层
    for (let i = layers.length - 1; i >= 0; i--) {
      const layer = layers[i]
      if (!layer.visible) continue
      if (!this._layerCanvases.has(layer.id)) continue

      const layerCanvas = this._layerCanvases.get(layer.id)!

      displayCtx.save()

      // 应用图层变换
      if (layer.translateX !== 0 || layer.translateY !== 0) {
        displayCtx.translate(layer.translateX, layer.translateY)
      }
      if (layer.rotation !== 0) {
        displayCtx.rotate(layer.rotation * Math.PI / 180)
      }
      if (layer.scaleX !== 1 || layer.scaleY !== 1) {
        displayCtx.scale(layer.scaleX, layer.scaleY)
      }

      // 混合模式 + 不透明度
      displayCtx.globalAlpha = layer.opacity / 100
      displayCtx.globalCompositeOperation = layer.blendMode as string

      // 应用蒙版（如果有）
      if (layer.hasMask && layer.maskEnabled && this._maskCanvases.has(layer.id)) {
        // 用蒙版通道裁剪
        // TODO: 实现完整蒙版合成
      }

      displayCtx.drawImage(layerCanvas.transferToImageBitmap(), 0, 0)
      displayCtx.restore()
    }

    displayCtx.restore()
  }

  // ─── 导出合成图像数据 ────────────────────────────────────────────────────────
  exportComposite(layers: LayerModel[], backgroundColor: string): ImageData | null {
    if (this._canvasWidth === 0 || this._canvasHeight === 0) return null
    const tempCanvas = new OffscreenCanvas(this._canvasWidth, this._canvasHeight)
    const settings: RenderingContextSettings = new RenderingContextSettings(true)
    const tempCtx = tempCanvas.getContext('2d', settings)

    if (backgroundColor && backgroundColor !== '#00000000') {
      tempCtx.fillStyle = backgroundColor
      tempCtx.fillRect(0, 0, this._canvasWidth, this._canvasHeight)
    }

    for (let i = layers.length - 1; i >= 0; i--) {
      const layer = layers[i]
      if (!layer.visible) continue
      if (!this._layerCanvases.has(layer.id)) continue

      const layerCanvas = this._layerCanvases.get(layer.id)!
      tempCtx.save()
      tempCtx.globalAlpha = layer.opacity / 100
      tempCtx.globalCompositeOperation = layer.blendMode as string
      tempCtx.drawImage(layerCanvas.transferToImageBitmap(), 0, 0)
      tempCtx.restore()
    }

    return tempCtx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
  }

  // ─── 序列化图层像素数据（用于保存） ──────────────────────────────────────────
  serializeLayerToBase64(layerId: string): string {
    const canvas = this._layerCanvases.get(layerId)
    if (!canvas) return ''
    const settings: RenderingContextSettings = new RenderingContextSettings(true)
    const ctx = canvas.getContext('2d', settings)
    const imageData = ctx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    // Encode raw RGBA bytes using manual base64
    const bytes = new Uint8Array(imageData.data.buffer)
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    let result = ''
    const len = bytes.length
    for (let i = 0; i < len; i += 3) {
      const b0 = bytes[i]
      const b1 = i + 1 < len ? bytes[i + 1] : 0
      const b2 = i + 2 < len ? bytes[i + 2] : 0
      result += chars.charAt(b0 >> 2)
      result += chars.charAt(((b0 & 3) << 4) | (b1 >> 4))
      result += i + 1 < len ? chars.charAt(((b1 & 15) << 2) | (b2 >> 6)) : '='
      result += i + 2 < len ? chars.charAt(b2 & 63) : '='
    }
    return result
  }

  // ─── 从 base64 还原图层像素数据 ──────────────────────────────────────────────
  deserializeLayerFromBase64(layerId: string, base64: string, width: number, height: number): void {
    if (!base64) return
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    const lookup: number[] = new Array(256).fill(-1)
    for (let i = 0; i < chars.length; i++) {
      lookup[chars.charCodeAt(i)] = i
    }
    const padded = base64.length % 4 === 0 ? base64 : base64 + '==='.slice(0, 4 - (base64.length % 4))
    const outputLen = (padded.length / 4) * 3 -
      (padded.endsWith('==') ? 2 : padded.endsWith('=') ? 1 : 0)
    const bytes = new Uint8ClampedArray(outputLen)
    let bi = 0
    for (let i = 0; i < padded.length; i += 4) {
      const c0 = lookup[padded.charCodeAt(i)] ?? 0
      const c1 = lookup[padded.charCodeAt(i + 1)] ?? 0
      const c2 = lookup[padded.charCodeAt(i + 2)] ?? 0
      const c3 = lookup[padded.charCodeAt(i + 3)] ?? 0
      if (bi < outputLen) bytes[bi++] = (c0 << 2) | (c1 >> 4)
      if (bi < outputLen) bytes[bi++] = ((c1 & 15) << 4) | (c2 >> 2)
      if (bi < outputLen) bytes[bi++] = ((c2 & 3) << 6) | c3
    }
    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.createImageData(width, height)
    imageData.data.set(bytes)
    ctx.putImageData(imageData, 0, 0)
  }

  // ─── 拾色器：获取指定坐标的颜色 ─────────────────────────────────────────────
  pickColor(x: number, y: number, layers: LayerModel[]): RGBAColor {
    const px = Math.floor(x)
    const py = Math.floor(y)
    if (px < 0 || py < 0 || px >= this._canvasWidth || py >= this._canvasHeight) {
      return { r: 0, g: 0, b: 0, a: 0 }
    }
    // 从合成结果中取色
    const compositeData = this.exportComposite(layers, '#00000000')
    if (!compositeData) return { r: 0, g: 0, b: 0, a: 0 }
    const idx = (py * this._canvasWidth + px) * 4
    return {
      r: compositeData.data[idx],
      g: compositeData.data[idx + 1],
      b: compositeData.data[idx + 2],
      a: compositeData.data[idx + 3] / 255,
    }
  }

  // ─── 魔棒工具：泛洪填充选区 ──────────────────────────────────────────────────
  floodFillSelection(
    startX: number, startY: number,
    layerId: string, tolerance: number, contiguous: boolean
  ): Uint8Array {
    const w = this._canvasWidth
    const h = this._canvasHeight
    const mask = new Uint8Array(w * h)

    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.getImageData(0, 0, w, h)
    const data = imageData.data

    const px = Math.floor(startX)
    const py = Math.floor(startY)
    if (px < 0 || py < 0 || px >= w || py >= h) return mask

    const idx0 = (py * w + px) * 4
    const targetR = data[idx0]
    const targetG = data[idx0 + 1]
    const targetB = data[idx0 + 2]
    const targetA = data[idx0 + 3]

    const colorMatch = (idx: number): boolean => {
      const dr = Math.abs(data[idx] - targetR)
      const dg = Math.abs(data[idx + 1] - targetG)
      const db = Math.abs(data[idx + 2] - targetB)
      const da = Math.abs(data[idx + 3] - targetA)
      return dr + dg + db + da <= tolerance * 4
    }

    if (contiguous) {
      // 广度优先泛洪填充
      const queue: number[] = [py * w + px]
      const visited = new Uint8Array(w * h)
      visited[py * w + px] = 1

      while (queue.length > 0) {
        const pos = queue.shift()!
        mask[pos] = 255
        const cx = pos % w
        const cy = Math.floor(pos / w)
        const neighbors = [
          cy > 0 ? pos - w : -1,
          cy < h - 1 ? pos + w : -1,
          cx > 0 ? pos - 1 : -1,
          cx < w - 1 ? pos + 1 : -1,
        ]
        for (const n of neighbors) {
          if (n < 0 || visited[n]) continue
          visited[n] = 1
          if (colorMatch(n * 4)) {
            queue.push(n)
          }
        }
      }
    } else {
      // 全局颜色选择
      for (let i = 0; i < w * h; i++) {
        if (colorMatch(i * 4)) {
          mask[i] = 255
        }
      }
    }

    return mask
  }

  // ─── 填充工具 ────────────────────────────────────────────────────────────────
  fillArea(
    startX: number, startY: number,
    layerId: string, color: string,
    tolerance: number, contiguous: boolean,
    antiAlias: boolean
  ): void {
    const mask = this.floodFillSelection(startX, startY, layerId, tolerance, contiguous)
    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    const data = imageData.data

    // 解析填充颜色
    const colorCanvas = new OffscreenCanvas(1, 1)
    const colorSettings: RenderingContextSettings = new RenderingContextSettings(false)
    const colorCtx = colorCanvas.getContext('2d', colorSettings)
    colorCtx.fillStyle = color
    colorCtx.fillRect(0, 0, 1, 1)
    const colorData = colorCtx.getImageData(0, 0, 1, 1).data
    const fr = colorData[0], fg = colorData[1], fb = colorData[2], fa = colorData[3]

    for (let i = 0; i < mask.length; i++) {
      if (mask[i] > 0) {
        const idx = i * 4
        const alpha = mask[i] / 255
        data[idx] = Math.round(data[idx] * (1 - alpha) + fr * alpha)
        data[idx + 1] = Math.round(data[idx + 1] * (1 - alpha) + fg * alpha)
        data[idx + 2] = Math.round(data[idx + 2] * (1 - alpha) + fb * alpha)
        data[idx + 3] = Math.min(255, data[idx + 3] + fa * alpha)
      }
    }

    ctx.putImageData(imageData, 0, 0)
  }

  // ─── 仿制图章工具 ────────────────────────────────────────────────────────────
  cloneStamp(
    srcLayerId: string, srcX: number, srcY: number,
    dstLayerId: string, dstX: number, dstY: number,
    size: number, hardness: number, opacity: number
  ): void {
    const srcCtx = this.getLayerContext(srcLayerId)
    const dstCtx = this.getLayerContext(dstLayerId)

    const r = Math.ceil(size / 2)
    const sampleData = srcCtx.getImageData(srcX - r, srcY - r, r * 2, r * 2)

    dstCtx.save()
    dstCtx.globalAlpha = opacity
    // 将仿制内容绘制到目标位置（简化版，无羽化）
    const tempCanvas = new OffscreenCanvas(r * 2, r * 2)
    const settings: RenderingContextSettings = new RenderingContextSettings(true)
    const tempCtx = tempCanvas.getContext('2d', settings)
    tempCtx.putImageData(sampleData, 0, 0)

    // 圆形裁剪
    dstCtx.beginPath()
    dstCtx.arc(dstX, dstY, r, 0, Math.PI * 2)
    dstCtx.clip()
    dstCtx.drawImage(tempCanvas.transferToImageBitmap(), dstX - r, dstY - r)
    dstCtx.restore()
  }

  // ─── 渲染矢量路径到图层 ──────────────────────────────────────────────────────
  renderVectorPaths(layerId: string, paths: VectorPath[], vectorEngine: object): void {
    // 使用鸭子类型调用 VectorEngine.renderPathToLayer
    const engine = vectorEngine as IVectorRenderer
    if (typeof engine.renderPathToLayer === 'function') {
      const ctx = this.getLayerContext(layerId)
      engine.renderPathToLayer(ctx, paths)
    }
  }

  // ─── 裁剪图层画布 ────────────────────────────────────────────────────────────
  cropLayer(layerId: string, cropX: number, cropY: number, cropW: number, cropH: number): void {
    if (!this._layerCanvases.has(layerId)) return
    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.getImageData(cropX, cropY, cropW, cropH)
    // 创建新画布
    const newCanvas = new OffscreenCanvas(cropW, cropH)
    const settings: RenderingContextSettings = new RenderingContextSettings(true)
    const newCtx = newCanvas.getContext('2d', settings)
    newCtx.putImageData(imageData, 0, 0)
    this._layerCanvases.set(layerId, newCanvas)
  }

  // ─── 翻转图层（水平/垂直） ───────────────────────────────────────────────────
  flipLayer(layerId: string, horizontal: boolean): void {
    const canvas = this.getLayerCanvas(layerId)
    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    const data = imageData.data
    const w = this._canvasWidth
    const h = this._canvasHeight

    const newData = new Uint8ClampedArray(data.length)
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        const srcIdx = (y * w + x) * 4
        const dstX = horizontal ? (w - 1 - x) : x
        const dstY = horizontal ? y : (h - 1 - y)
        const dstIdx = (dstY * w + dstX) * 4
        newData[dstIdx] = data[srcIdx]
        newData[dstIdx + 1] = data[srcIdx + 1]
        newData[dstIdx + 2] = data[srcIdx + 2]
        newData[dstIdx + 3] = data[srcIdx + 3]
      }
    }

    const newImageData = ctx.createImageData(w, h)
    newImageData.data.set(newData)
    ctx.putImageData(newImageData, 0, 0)
  }

  // ─── 旋转图层 ────────────────────────────────────────────────────────────────
  rotateLayer90(layerId: string, clockwise: boolean): void {
    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    const data = imageData.data
    const w = this._canvasWidth
    const h = this._canvasHeight

    const newData = new Uint8ClampedArray(data.length)
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        const srcIdx = (y * w + x) * 4
        const dstX = clockwise ? (h - 1 - y) : y
        const dstY = clockwise ? x : (w - 1 - x)
        const dstIdx = (dstY * h + dstX) * 4
        if (dstIdx < newData.length) {
          newData[dstIdx] = data[srcIdx]
          newData[dstIdx + 1] = data[srcIdx + 1]
          newData[dstIdx + 2] = data[srcIdx + 2]
          newData[dstIdx + 3] = data[srcIdx + 3]
        }
      }
    }

    const newImageData = ctx.createImageData(w, h)
    newImageData.data.set(newData)
    ctx.putImageData(newImageData, 0, 0)
  }

  // ─── 应用高斯模糊（简化版） ──────────────────────────────────────────────────
  applyBlur(layerId: string, radius: number): void {
    if (radius <= 0) return
    const ctx = this.getLayerContext(layerId)
    const imageData = ctx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
    const data = imageData.data
    const w = this._canvasWidth
    const h = this._canvasHeight
    const r = Math.round(radius)

    // 水平模糊
    const tmp = new Uint8ClampedArray(data.length)
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        let sumR = 0, sumG = 0, sumB = 0, sumA = 0, count = 0
        for (let kx = -r; kx <= r; kx++) {
          const nx = Math.max(0, Math.min(w - 1, x + kx))
          const idx = (y * w + nx) * 4
          sumR += data[idx]; sumG += data[idx + 1]
          sumB += data[idx + 2]; sumA += data[idx + 3]
          count++
        }
        const tidx = (y * w + x) * 4
        tmp[tidx] = sumR / count; tmp[tidx + 1] = sumG / count
        tmp[tidx + 2] = sumB / count; tmp[tidx + 3] = sumA / count
      }
    }

    // 垂直模糊
    const result = new Uint8ClampedArray(data.length)
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        let sumR = 0, sumG = 0, sumB = 0, sumA = 0, count = 0
        for (let ky = -r; ky <= r; ky++) {
          const ny = Math.max(0, Math.min(h - 1, y + ky))
          const idx = (ny * w + x) * 4
          sumR += tmp[idx]; sumG += tmp[idx + 1]
          sumB += tmp[idx + 2]; sumA += tmp[idx + 3]
          count++
        }
        const ridx = (y * w + x) * 4
        result[ridx] = sumR / count; result[ridx + 1] = sumG / count
        result[ridx + 2] = sumB / count; result[ridx + 3] = sumA / count
      }
    }

    const resultImageData = ctx.createImageData(w, h)
    resultImageData.data.set(result)
    ctx.putImageData(resultImageData, 0, 0)
  }

  // ─── 仅更新尺寸，不清空图层 ─────────────────────────────────────────────────
  updateCanvasSize(width: number, height: number): void {
    this._canvasWidth = width
    this._canvasHeight = height
  }

  // ─── 历史快照存取（用于撤销/重做） ────────────────────────────────────────────
  takeSnapshot(historyEntryId: string, layerIds: string[]): void {
    const snaps: Map<string, Uint8ClampedArray> = new Map()
    for (const layerId of layerIds) {
      if (!this._layerCanvases.has(layerId)) continue
      const ctx = this.getLayerContext(layerId)
      const imgData = ctx.getImageData(0, 0, this._canvasWidth, this._canvasHeight)
      snaps.set(layerId, new Uint8ClampedArray(imgData.data))
    }
    this._snapshotStore.set(historyEntryId, snaps)
  }

  restoreSnapshot(historyEntryId: string): boolean {
    const snaps = this._snapshotStore.get(historyEntryId)
    if (!snaps) return false
    snaps.forEach((data: Uint8ClampedArray, layerId: string) => {
      const ctx = this.getLayerContext(layerId)
      const imgData = ctx.createImageData(this._canvasWidth, this._canvasHeight)
      imgData.data.set(data)
      ctx.putImageData(imgData, 0, 0)
    })
    return true
  }

  pruneSnapshots(keepIds: string[]): void {
    const keepSet = new Set<string>(keepIds)
    const toDelete: string[] = []
    this._snapshotStore.forEach((_val: Map<string, Uint8ClampedArray>, key: string) => {
      if (!keepSet.has(key)) {
        toDelete.push(key)
      }
    })
    for (const key of toDelete) {
      this._snapshotStore.delete(key)
    }
  }

  get canvasWidth(): number { return this._canvasWidth }
  get canvasHeight(): number { return this._canvasHeight }
}
