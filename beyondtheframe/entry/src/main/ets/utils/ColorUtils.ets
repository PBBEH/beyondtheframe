/**
 * ColorUtils.ets
 * 颜色转换、计算工具函数
 * Beyond the Frame v1.0.0
 */

import { RGBAColor, HSLAColor, HSBAColor, CurvePoint } from '../models/AppTypes'

// ─── RGBA <-> HEX 转换 ────────────────────────────────────────────────────────
export function rgbaToHex(r: number, g: number, b: number, a: number = 1.0): string {
  const toHex = (n: number): string => {
    const h = Math.round(Math.max(0, Math.min(255, n))).toString(16)
    return h.length === 1 ? '0' + h : h
  }
  const aHex = toHex(Math.round(a * 255))
  return `#${aHex}${toHex(r)}${toHex(g)}${toHex(b)}`
}

export function hexToRGBA(hex: string): RGBAColor {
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
  } else if (clean.length === 4) {
    // #ARGB shorthand
    a = parseInt(clean.charAt(0) + clean.charAt(0), 16) / 255
    r = parseInt(clean.charAt(1) + clean.charAt(1), 16)
    g = parseInt(clean.charAt(2) + clean.charAt(2), 16)
    b = parseInt(clean.charAt(3) + clean.charAt(3), 16)
  } else if (clean.length === 3) {
    r = parseInt(clean.charAt(0) + clean.charAt(0), 16)
    g = parseInt(clean.charAt(1) + clean.charAt(1), 16)
    b = parseInt(clean.charAt(2) + clean.charAt(2), 16)
  }
  return { r, g, b, a }
}

// HEX to CSS color string (for ArkUI)
export function hexToCSSColor(hex: string): string {
  const rgba = hexToRGBA(hex)
  return `rgba(${rgba.r},${rgba.g},${rgba.b},${rgba.a.toFixed(3)})`
}

// 提取 hex 颜色的不透明度 (0-100)
export function hexToOpacityPercent(hex: string): number {
  const clean = hex.replace('#', '')
  if (clean.length === 8) {
    return Math.round(parseInt(clean.substring(0, 2), 16) / 255 * 100)
  }
  return 100
}

// ─── RGB <-> HSL 转换 ─────────────────────────────────────────────────────────
export function rgbToHSL(r: number, g: number, b: number): HSLAColor {
  const rn = r / 255, gn = g / 255, bn = b / 255
  const max = Math.max(rn, gn, bn)
  const min = Math.min(rn, gn, bn)
  const delta = max - min
  let h = 0, s = 0
  const l = (max + min) / 2

  if (delta !== 0) {
    s = delta / (1 - Math.abs(2 * l - 1))
    if (max === rn) {
      h = 60 * (((gn - bn) / delta) % 6)
    } else if (max === gn) {
      h = 60 * (((bn - rn) / delta) + 2)
    } else {
      h = 60 * (((rn - gn) / delta) + 4)
    }
    if (h < 0) h += 360
  }

  return { h, s: s * 100, l: l * 100, a: 1 }
}

export function hslToRGB(h: number, s: number, l: number): RGBAColor {
  const sn = s / 100, ln = l / 100
  const c = (1 - Math.abs(2 * ln - 1)) * sn
  const x = c * (1 - Math.abs(((h / 60) % 2) - 1))
  const m = ln - c / 2
  let r = 0, g = 0, b = 0
  if (h < 60)      { r = c; g = x; b = 0 }
  else if (h < 120) { r = x; g = c; b = 0 }
  else if (h < 180) { r = 0; g = c; b = x }
  else if (h < 240) { r = 0; g = x; b = c }
  else if (h < 300) { r = x; g = 0; b = c }
  else              { r = c; g = 0; b = x }
  return {
    r: Math.round((r + m) * 255),
    g: Math.round((g + m) * 255),
    b: Math.round((b + m) * 255),
    a: 1,
  }
}

// ─── RGB <-> HSB/HSV 转换 ─────────────────────────────────────────────────────
export function rgbToHSB(r: number, g: number, b: number): HSBAColor {
  const rn = r / 255, gn = g / 255, bn = b / 255
  const max = Math.max(rn, gn, bn)
  const min = Math.min(rn, gn, bn)
  const delta = max - min
  let h = 0
  const sv = max === 0 ? 0 : delta / max
  const bv = max

  if (delta !== 0) {
    if (max === rn) h = 60 * (((gn - bn) / delta) % 6)
    else if (max === gn) h = 60 * ((bn - rn) / delta + 2)
    else h = 60 * ((rn - gn) / delta + 4)
    if (h < 0) h += 360
  }

  return { h, s: sv * 100, b: bv * 100, a: 1 }
}

export function hsbToRGB(h: number, s: number, b: number): RGBAColor {
  const sn = s / 100, bn = b / 100
  const c = bn * sn
  const x = c * (1 - Math.abs(((h / 60) % 2) - 1))
  const m = bn - c
  let r = 0, g = 0, bv = 0
  if (h < 60)      { r = c; g = x; bv = 0 }
  else if (h < 120) { r = x; g = c; bv = 0 }
  else if (h < 180) { r = 0; g = c; bv = x }
  else if (h < 240) { r = 0; g = x; bv = c }
  else if (h < 300) { r = x; g = 0; bv = c }
  else              { r = c; g = 0; bv = x }
  return {
    r: Math.round((r + m) * 255),
    g: Math.round((g + m) * 255),
    b: Math.round((bv + m) * 255),
    a: 1,
  }
}

// ─── 颜色调整算法 ─────────────────────────────────────────────────────────────
// 亮度对比度 (简化版，与 Photoshop 接近)
export function applyBrightnessContrast(
  r: number, g: number, b: number,
  brightness: number, contrast: number
): RGBAColor {
  // brightness: -150 ~ +150
  // contrast: -150 ~ +150
  const b2 = brightness / 150
  const c2 = contrast / 150
  const factor = (1 + c2) / (1 - c2 + 0.001)
  const apply = (v: number): number => {
    let n = v / 255
    n = n + b2
    n = factor * (n - 0.5) + 0.5
    return Math.max(0, Math.min(255, Math.round(n * 255)))
  }
  return { r: apply(r), g: apply(g), b: apply(b), a: 1 }
}

// 曲线应用（线性插值）
export function applyCurve(value: number, points: CurvePoint[]): number {
  if (points.length < 2) return value
  // 确保按 x 排序
  const sorted = [...points].sort((a, b) => a.x - b.x)
  if (value <= sorted[0].x) return sorted[0].y
  if (value >= sorted[sorted.length - 1].x) return sorted[sorted.length - 1].y
  // 找到插值区间
  for (let i = 0; i < sorted.length - 1; i++) {
    if (value >= sorted[i].x && value <= sorted[i + 1].x) {
      const t = (value - sorted[i].x) / (sorted[i + 1].x - sorted[i].x)
      return sorted[i].y + t * (sorted[i + 1].y - sorted[i].y)
    }
  }
  return value
}

// 色温调整 (Color Temperature)
export function applyColorTemperature(
  r: number, g: number, b: number, temperature: number
): RGBAColor {
  // temperature: -100 (冷) ~ +100 (暖)
  const t = temperature / 100
  return {
    r: Math.max(0, Math.min(255, Math.round(r + t * 30))),
    g: Math.max(0, Math.min(255, Math.round(g + t * 10))),
    b: Math.max(0, Math.min(255, Math.round(b - t * 30))),
    a: 1,
  }
}

// 色相旋转
export function applyHueRotation(r: number, g: number, b: number, hueDelta: number): RGBAColor {
  const hsl = rgbToHSL(r, g, b)
  hsl.h = (hsl.h + hueDelta + 360) % 360
  return hslToRGB(hsl.h, hsl.s, hsl.l)
}

// 饱和度调整
export function applySaturation(r: number, g: number, b: number, saturation: number): RGBAColor {
  // saturation: -100 ~ +100
  const hsl = rgbToHSL(r, g, b)
  hsl.s = Math.max(0, Math.min(100, hsl.s + saturation))
  return hslToRGB(hsl.h, hsl.s, hsl.l)
}

// 曝光调整
export function applyExposure(r: number, g: number, b: number, exposure: number): RGBAColor {
  // exposure: -5 ~ +5 EV
  const factor = Math.pow(2, exposure)
  return {
    r: Math.max(0, Math.min(255, Math.round(r * factor))),
    g: Math.max(0, Math.min(255, Math.round(g * factor))),
    b: Math.max(0, Math.min(255, Math.round(b * factor))),
    a: 1,
  }
}

// 色阶调整
export function applyLevels(
  value: number,
  inputMin: number, inputMax: number, gamma: number,
  outputMin: number, outputMax: number
): number {
  // 输入映射
  let v = (value - inputMin) / (inputMax - inputMin)
  v = Math.max(0, Math.min(1, v))
  // Gamma
  v = Math.pow(v, 1 / gamma)
  // 输出映射
  return Math.max(0, Math.min(255, Math.round(outputMin + v * (outputMax - outputMin))))
}

// ─── 颜色混合 ─────────────────────────────────────────────────────────────────
// 线性插值混合
export function lerpColor(c1: RGBAColor, c2: RGBAColor, t: number): RGBAColor {
  return {
    r: Math.round(c1.r + (c2.r - c1.r) * t),
    g: Math.round(c1.g + (c2.g - c1.g) * t),
    b: Math.round(c1.b + (c2.b - c1.b) * t),
    a: c1.a + (c2.a - c1.a) * t,
  }
}

// Alpha 合成（Porter-Duff source-over）
export function compositeOver(
  srcR: number, srcG: number, srcB: number, srcA: number,
  dstR: number, dstG: number, dstB: number, dstA: number
): RGBAColor {
  const outA = srcA + dstA * (1 - srcA)
  if (outA === 0) return { r: 0, g: 0, b: 0, a: 0 }
  return {
    r: Math.round((srcR * srcA + dstR * dstA * (1 - srcA)) / outA),
    g: Math.round((srcG * srcA + dstG * dstA * (1 - srcA)) / outA),
    b: Math.round((srcB * srcA + dstB * dstA * (1 - srcA)) / outA),
    a: outA,
  }
}

// ─── 颜色实用函数 ─────────────────────────────────────────────────────────────
// 相对亮度（感知亮度）
export function luminance(r: number, g: number, b: number): number {
  const toLinear = (v: number): number => {
    const vn = v / 255
    return vn <= 0.03928 ? vn / 12.92 : Math.pow((vn + 0.055) / 1.055, 2.4)
  }
  return 0.2126 * toLinear(r) + 0.7152 * toLinear(g) + 0.0722 * toLinear(b)
}

// 获取合适的文字颜色（白或黑）
export function getContrastColor(bgHex: string): string {
  const rgba0 = hexToRGBA(bgHex)
  return luminance(rgba0.r, rgba0.g, rgba0.b) > 0.179 ? '#FF000000' : '#FFFFFFFF'
}

// 颜色名称近似（基于色相区间）
export function getColorName(hex: string): string {
  const rgba1 = hexToRGBA(hex)
  const r = rgba1.r; const g = rgba1.g; const b = rgba1.b
  const hsl0 = rgbToHSL(r, g, b)
  const h = hsl0.h; const s = hsl0.s; const l = hsl0.l
  if (s < 10) {
    if (l < 10) return '黑色'
    if (l > 90) return '白色'
    return '灰色'
  }
  if (h < 30 || h >= 330) return '红色'
  if (h < 60) return '橙色'
  if (h < 90) return '黄色'
  if (h < 150) return '绿色'
  if (h < 210) return '青色'
  if (h < 270) return '蓝色'
  if (h < 330) return '紫色'
  return '未知'
}

// 生成渐变色板
export function generateColorSwatch(baseHex: string, count: number = 9): string[] {
  const rgba2 = hexToRGBA(baseHex)
  const r = rgba2.r; const g = rgba2.g; const b = rgba2.b
  const hsl1 = rgbToHSL(r, g, b)
  const h = hsl1.h; const s = hsl1.s
  const result: string[] = []
  for (let i = 0; i < count; i++) {
    const l = (i / (count - 1)) * 90 + 5
    const rgb = hslToRGB(h, s, l)
    result.push(rgbaToHex(rgb.r, rgb.g, rgb.b))
  }
  return result
}

// 最近使用颜色列表（最多保留 N 个）
export function addToRecentColors(hex: string, recent: string[], maxCount: number = 20): string[] {
  const filtered = recent.filter(c => c !== hex)
  return [hex, ...filtered].slice(0, maxCount)
}

// ─── HSB <-> HEX 快捷转换 ─────────────────────────────────────────────────────
export function hsbToHex(h: number, s: number, b: number): string {
  const rgb = hsbToRGB(h, s, b)
  return rgbaToHex(rgb.r, rgb.g, rgb.b, 1.0)
}

export function hexToHsb(hex: string): HSBAColor {
  const rgba = hexToRGBA(hex)
  return rgbToHSB(rgba.r, rgba.g, rgba.b)
}

// ─── 创建带透明度的 Hex ───────────────────────────────────────────────────────
export function setHexAlpha(hex: string, alpha: number): string {
  const rgba = hexToRGBA(hex)
  return rgbaToHex(rgba.r, rgba.g, rgba.b, alpha)
}
