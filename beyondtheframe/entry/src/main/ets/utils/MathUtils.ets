/**
 * MathUtils.ets
 * 数学工具函数
 * Beyond the Frame v1.0.0
 */

import { Point2D, Rect2D, Size2D } from '../models/AppTypes'

export interface ScaledSize {
  width: number
  height: number
  scale: number
}

// ─── 基础数学 ─────────────────────────────────────────────────────────────────
export function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value))
}

export function lerp(a: number, b: number, t: number): number {
  return a + (b - a) * t
}

export function inverseLerp(a: number, b: number, value: number): number {
  if (a === b) return 0
  return (value - a) / (b - a)
}

export function remap(value: number, inMin: number, inMax: number, outMin: number, outMax: number): number {
  return lerp(outMin, outMax, inverseLerp(inMin, inMax, value))
}

export function snapToGrid(value: number, gridSize: number): number {
  return Math.round(value / gridSize) * gridSize
}

export function degToRad(deg: number): number {
  return deg * Math.PI / 180
}

export function radToDeg(rad: number): number {
  return rad * 180 / Math.PI
}

export function roundTo(value: number, decimals: number): number {
  const factor = Math.pow(10, decimals)
  return Math.round(value * factor) / factor
}

// ─── 点/向量运算 ──────────────────────────────────────────────────────────────
export function distance(p1: Point2D, p2: Point2D): number {
  const dx = p2.x - p1.x
  const dy = p2.y - p1.y
  return Math.sqrt(dx * dx + dy * dy)
}

export function midpoint(p1: Point2D, p2: Point2D): Point2D {
  return { x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2 }
}

export function normalizeVector(dx: number, dy: number): Point2D {
  const len = Math.sqrt(dx * dx + dy * dy)
  if (len === 0) return { x: 0, y: 0 }
  return { x: dx / len, y: dy / len }
}

export function dotProduct(ax: number, ay: number, bx: number, by: number): number {
  return ax * bx + ay * by
}

export function rotatePoint(x: number, y: number, cx: number, cy: number, angleDeg: number): Point2D {
  const rad = degToRad(angleDeg)
  const cos = Math.cos(rad)
  const sin = Math.sin(rad)
  const dx = x - cx
  const dy = y - cy
  return {
    x: cx + dx * cos - dy * sin,
    y: cy + dx * sin + dy * cos,
  }
}

// ─── 矩形运算 ─────────────────────────────────────────────────────────────────
export function rectContains(rect: Rect2D, x: number, y: number): boolean {
  return x >= rect.x && x <= rect.x + rect.width &&
         y >= rect.y && y <= rect.y + rect.height
}

export function rectIntersects(a: Rect2D, b: Rect2D): boolean {
  return a.x < b.x + b.width &&
         a.x + a.width > b.x &&
         a.y < b.y + b.height &&
         a.y + a.height > b.y
}

export function rectUnion(a: Rect2D, b: Rect2D): Rect2D {
  const x = Math.min(a.x, b.x)
  const y = Math.min(a.y, b.y)
  const right = Math.max(a.x + a.width, b.x + b.width)
  const bottom = Math.max(a.y + a.height, b.y + b.height)
  return { x, y, width: right - x, height: bottom - y }
}

export function rectIntersection(a: Rect2D, b: Rect2D): Rect2D | null {
  const x = Math.max(a.x, b.x)
  const y = Math.max(a.y, b.y)
  const right = Math.min(a.x + a.width, b.x + b.width)
  const bottom = Math.min(a.y + a.height, b.y + b.height)
  if (right <= x || bottom <= y) return null
  return { x, y, width: right - x, height: bottom - y }
}

export function normalizeRect(x1: number, y1: number, x2: number, y2: number): Rect2D {
  return {
    x: Math.min(x1, x2),
    y: Math.min(y1, y2),
    width: Math.abs(x2 - x1),
    height: Math.abs(y2 - y1),
  }
}

// ─── 贝塞尔曲线 ───────────────────────────────────────────────────────────────
// 二次贝塞尔插值
export function quadraticBezier(p0: Point2D, p1: Point2D, p2: Point2D, t: number): Point2D {
  const mt = 1 - t
  return {
    x: mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x,
    y: mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y,
  }
}

// 三次贝塞尔插值
export function cubicBezier(p0: Point2D, p1: Point2D, p2: Point2D, p3: Point2D, t: number): Point2D {
  const mt = 1 - t
  return {
    x: mt * mt * mt * p0.x + 3 * mt * mt * t * p1.x + 3 * mt * t * t * p2.x + t * t * t * p3.x,
    y: mt * mt * mt * p0.y + 3 * mt * mt * t * p1.y + 3 * mt * t * t * p2.y + t * t * t * p3.y,
  }
}

// 沿贝塞尔曲线采样点（用于画笔插值）
export function sampleBezierStroke(
  p0: Point2D, p1: Point2D, p2: Point2D, p3: Point2D,
  spacing: number
): Point2D[] {
  const result: Point2D[] = []
  const steps = Math.max(2, Math.ceil(distance(p0, p3) / spacing))
  for (let i = 0; i <= steps; i++) {
    result.push(cubicBezier(p0, p1, p2, p3, i / steps))
  }
  return result
}

// ─── 椭圆 ─────────────────────────────────────────────────────────────────────
export function isInsideEllipse(
  px: number, py: number,
  cx: number, cy: number, rx: number, ry: number
): boolean {
  if (rx === 0 || ry === 0) return false
  const dx = (px - cx) / rx
  const dy = (py - cy) / ry
  return dx * dx + dy * dy <= 1
}

// ─── 压力曲线 ─────────────────────────────────────────────────────────────────
// 将原始压力值映射到笔刷大小/不透明度倍率
export function mapPressure(pressure: number, curve: number[]): number {
  if (curve.length === 0) return pressure
  if (curve.length === 1) return curve[0]
  // 线性插值
  const t = clamp(pressure, 0, 1) * (curve.length - 1)
  const idx = Math.floor(t)
  const frac = t - idx
  if (idx >= curve.length - 1) return curve[curve.length - 1]
  return lerp(curve[idx], curve[idx + 1], frac)
}

// ─── 图像尺寸计算 ──────────────────────────────────────────────────────────────
export function fitSize(
  srcW: number, srcH: number,
  maxW: number, maxH: number
): ScaledSize {
  if (srcW === 0 || srcH === 0) return { width: 0, height: 0, scale: 1 }
  const scaleW = maxW / srcW
  const scaleH = maxH / srcH
  const scale = Math.min(scaleW, scaleH)
  return {
    width: Math.round(srcW * scale),
    height: Math.round(srcH * scale),
    scale,
  }
}

export function fillSize(
  srcW: number, srcH: number,
  maxW: number, maxH: number
): ScaledSize {
  if (srcW === 0 || srcH === 0) return { width: 0, height: 0, scale: 1 }
  const scaleW = maxW / srcW
  const scaleH = maxH / srcH
  const scale = Math.max(scaleW, scaleH)
  return {
    width: Math.round(srcW * scale),
    height: Math.round(srcH * scale),
    scale,
  }
}

// 格式化尺寸显示
export function formatSize(px: number): string {
  if (px >= 10000) return `${(px / 1000).toFixed(1)}K`
  return px.toString()
}

// 格式化缩放比例
export function formatZoom(zoom: number): string {
  const pct = Math.round(zoom * 100)
  return `${pct}%`
}

// 格式化文件大小
export function formatFileSize(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
  if (bytes < 1024 * 1024 * 1024) return `${(bytes / 1024 / 1024).toFixed(1)} MB`
  return `${(bytes / 1024 / 1024 / 1024).toFixed(2)} GB`
}

// ─── 随机数 ───────────────────────────────────────────────────────────────────
export function randomInRange(min: number, max: number): number {
  return min + Math.random() * (max - min)
}

export function randomInt(min: number, max: number): number {
  return Math.floor(randomInRange(min, max + 1))
}

// 高斯分布随机数（Box-Muller 变换）
export function gaussianRandom(mean: number = 0, std: number = 1): number {
  let u = 0, v = 0
  while (u === 0) u = Math.random()
  while (v === 0) v = Math.random()
  return mean + std * Math.sqrt(-2.0 * Math.log(u)) * Math.cos(2.0 * Math.PI * v)
}
