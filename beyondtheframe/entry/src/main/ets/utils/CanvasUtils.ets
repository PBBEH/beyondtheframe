/**
 * CanvasUtils.ets
 * Canvas 绘制工具函数
 * Beyond the Frame v1.0.0
 */

import { RGBAColor, Point2D } from '../models/AppTypes'
import { hexToRGBA, rgbaToHex } from './ColorUtils'
import { clamp, gaussianRandom } from './MathUtils'

// ─── 画笔绘制 ─────────────────────────────────────────────────────────────────
// 绘制单个笔刷印迹（圆形）
export function drawBrushDab(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  x: number, y: number,
  size: number, hardness: number,
  color: string, opacity: number
): void {
  const radius = size / 2
  ctx.save()
  ctx.globalAlpha = opacity

  if (hardness >= 0.99) {
    // 硬笔刷 - 实心圆
    ctx.beginPath()
    ctx.arc(x, y, radius, 0, Math.PI * 2)
    ctx.fillStyle = color
    ctx.fill()
  } else {
    // 软笔刷 - 径向渐变模拟高斯衰减
    const feather = 1 - hardness
    const innerRadius = radius * (1 - feather)
    const gradient = ctx.createRadialGradient(x, y, innerRadius, x, y, radius)
    gradient.addColorStop(0, color)
    gradient.addColorStop(1, color.replace(/rgba?\(([^)]+)\)/, 'rgba($1,0)'))

    // 如果是 hex 颜色，需要转换
    const rgba = hexToRGBA(color)
    const colorWithAlpha = `rgba(${rgba.r},${rgba.g},${rgba.b},${opacity})`
    const colorTransparent = `rgba(${rgba.r},${rgba.g},${rgba.b},0)`

    const grad = ctx.createRadialGradient(x, y, Math.max(0, innerRadius), x, y, radius)
    grad.addColorStop(0, colorWithAlpha)
    grad.addColorStop(1, colorTransparent)

    ctx.beginPath()
    ctx.arc(x, y, radius, 0, Math.PI * 2)
    ctx.fillStyle = grad
    ctx.fill()
  }

  ctx.restore()
}

// 绘制两点之间的笔刷描边（插值）
export function drawBrushStroke(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  x0: number, y0: number,
  x1: number, y1: number,
  size: number, hardness: number,
  color: string, opacity: number, flow: number,
  spacing: number
): void {
  const dx = x1 - x0
  const dy = y1 - y0
  const dist = Math.sqrt(dx * dx + dy * dy)
  const step = Math.max(1, size * spacing)
  const steps = Math.ceil(dist / step)

  if (steps === 0) {
    drawBrushDab(ctx, x0, y0, size, hardness, color, opacity * flow)
    return
  }

  for (let i = 0; i <= steps; i++) {
    const t = steps === 0 ? 0 : i / steps
    const px = x0 + dx * t
    const py = y0 + dy * t
    drawBrushDab(ctx, px, py, size, hardness, color, opacity * flow)
  }
}
// 散布笔刷（scatter）
export function drawScatterDab(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  x: number, y: number,
  size: number, hardness: number,
  color: string, opacity: number,
  scatter: number, count: number
): void {
  const scatterRadius = size * scatter / 100
  for (let i = 0; i < count; i++) {
    const sx = x + gaussianRandom(0, scatterRadius / 3)
    const sy = y + gaussianRandom(0, scatterRadius / 3)
    const sizeVar = size * (0.5 + Math.random() * 0.5)
    drawBrushDab(ctx, sx, sy, sizeVar, hardness, color, opacity / count)
  }
}

// ─── 选区绘制 ─────────────────────────────────────────────────────────────────
// 绘制选区蚂蚁线（矩形）
export function drawSelectionRect(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  x: number, y: number, width: number, height: number,
  time: number  // 用于动画偏移
): void {
  ctx.save()
  ctx.strokeStyle = '#FFFFFFFF'
  ctx.lineWidth = 1
  ctx.setLineDash([6, 4])
  ctx.lineDashOffset = -(time % 20) * 0.5
  ctx.strokeRect(x, y, width, height)
  ctx.strokeStyle = '#FF000000'
  ctx.lineDashOffset = 10 - (time % 20) * 0.5
  ctx.strokeRect(x, y, width, height)
  ctx.setLineDash([])
  ctx.restore()
}
// 绘制选区蚂蚁线（椭圆）
export function drawSelectionEllipse(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  cx: number, cy: number, rx: number, ry: number,
  time: number
): void {
  ctx.save()
  ctx.strokeStyle = '#FFFFFFFF'
  ctx.lineWidth = 1
  ctx.setLineDash([6, 4])
  ctx.lineDashOffset = -(time % 20) * 0.5
  ctx.beginPath()
  ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2)
  ctx.stroke()
  ctx.strokeStyle = '#FF000000'
  ctx.lineDashOffset = 10 - (time % 20) * 0.5
  ctx.beginPath()
  ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2)
  ctx.stroke()
  ctx.setLineDash([])
  ctx.restore()
}

// ─── 变换控制点绘制 ───────────────────────────────────────────────────────────
export function drawTransformHandles(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  x: number, y: number, width: number, height: number
): void {
  ctx.save()
  // 边框
  ctx.strokeStyle = '#FF00AAFF'
  ctx.lineWidth = 1.5
  ctx.setLineDash([])
  ctx.strokeRect(x, y, width, height)

  // 8个控制手柄
  const handles: Point2D[] = [
    { x, y },
    { x: x + width / 2, y },
    { x: x + width, y },
    { x: x + width, y: y + height / 2 },
    { x: x + width, y: y + height },
    { x: x + width / 2, y: y + height },
    { x, y: y + height },
    { x, y: y + height / 2 },
  ]

  for (const h of handles) {
    ctx.fillStyle = '#FFFFFFFF'
    ctx.strokeStyle = '#FF00AAFF'
    ctx.lineWidth = 1.5
    ctx.fillRect(h.x - 4, h.y - 4, 8, 8)
    ctx.strokeRect(h.x - 4, h.y - 4, 8, 8)
  }

  // 旋转手柄（顶部中心上方）
  ctx.beginPath()
  ctx.moveTo(x + width / 2, y)
  ctx.lineTo(x + width / 2, y - 20)
  ctx.stroke()
  ctx.fillStyle = '#FFFFFFFF'
  ctx.beginPath()
  ctx.arc(x + width / 2, y - 24, 5, 0, Math.PI * 2)
  ctx.fill()
  ctx.stroke()

  ctx.restore()
}

// ─── 透明背景棋盘格 ───────────────────────────────────────────────────────────
export function drawCheckerboard(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  x: number, y: number, width: number, height: number,
  tileSize: number = 10
): void {
  ctx.save()
  const cols = Math.ceil(width / tileSize)
  const rows = Math.ceil(height / tileSize)
  for (let row = 0; row < rows; row++) {
    for (let col = 0; col < cols; col++) {
      const isLight = (row + col) % 2 === 0
      ctx.fillStyle = isLight ? '#808080' : '#606060'
      ctx.fillRect(
        x + col * tileSize,
        y + row * tileSize,
        tileSize,
        tileSize
      )
    }
  }
  ctx.restore()
}

// ─── 网格绘制 ─────────────────────────────────────────────────────────────────
export function drawGrid(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  canvasWidth: number, canvasHeight: number,
  gridSize: number, zoom: number
): void {
  const scaledGrid = gridSize * zoom
  if (scaledGrid < 4) return  // 太小就不画

  ctx.save()
  ctx.strokeStyle = 'rgba(200,200,255,0.2)'
  ctx.lineWidth = 0.5

  // 垂直线
  let x = 0
  while (x <= canvasWidth) {
    ctx.beginPath()
    ctx.moveTo(x, 0)
    ctx.lineTo(x, canvasHeight)
    ctx.stroke()
    x += gridSize
  }

  // 水平线
  let y = 0
  while (y <= canvasHeight) {
    ctx.beginPath()
    ctx.moveTo(0, y)
    ctx.lineTo(canvasWidth, y)
    ctx.stroke()
    y += gridSize
  }

  ctx.restore()
}

// ─── 标尺绘制 ─────────────────────────────────────────────────────────────────
export function drawRuler(
  ctx: CanvasRenderingContext2D | OffscreenCanvasRenderingContext2D,
  isHorizontal: boolean,
  length: number, thickness: number,
  zoom: number, offset: number,
  unit: string = 'px'
): void {
  ctx.save()
  ctx.fillStyle = '#FF1E1E2E'
  ctx.fillRect(0, 0, isHorizontal ? length : thickness, isHorizontal ? thickness : length)

  ctx.fillStyle = '#FFB0B0C8'
  ctx.strokeStyle = '#FFB0B0C8'
  ctx.lineWidth = 0.5
  ctx.font = '9px monospace'
  ctx.textAlign = 'left'
  ctx.textBaseline = 'top'

  // 确定合适的刻度间隔
  const minTickSpacing = 40
  let tickStep = 1
  const candidates = [1, 2, 5, 10, 25, 50, 100, 200, 500, 1000]
  for (const c of candidates) {
    if (c * zoom >= minTickSpacing) {
      tickStep = c
      break
    }
  }

  const start = Math.floor(-offset / zoom / tickStep) * tickStep
  const end = start + length / zoom + tickStep

  for (let v = start; v <= end; v += tickStep) {
    const pos = v * zoom + offset
    if (pos < 0 || pos > length) continue

    const isLarge = v % (tickStep * 5) === 0
    const tickLen = isLarge ? thickness * 0.5 : thickness * 0.3

    ctx.beginPath()
    if (isHorizontal) {
      ctx.moveTo(pos, thickness - tickLen)
      ctx.lineTo(pos, thickness)
    } else {
      ctx.moveTo(thickness - tickLen, pos)
      ctx.lineTo(thickness, pos)
    }
    ctx.stroke()

    if (isLarge) {
      if (isHorizontal) {
        ctx.fillText(`${v}`, pos + 2, 1)
      } else {
        ctx.save()
        ctx.translate(thickness - 12, pos)
        ctx.rotate(-Math.PI / 2)
        ctx.fillText(`${v}`, 0, 0)
        ctx.restore()
      }
    }
  }

  ctx.restore()
}

// ─── 图层合成 ─────────────────────────────────────────────────────────────────
// 将 ImageData 中的每个像素应用不透明度
export function applyOpacityToImageData(imageData: ImageData, opacity: number): ImageData {
  const data = imageData.data
  for (let i = 3; i < data.length; i += 4) {
    data[i] = Math.round(data[i] * opacity)
  }
  return imageData
}
