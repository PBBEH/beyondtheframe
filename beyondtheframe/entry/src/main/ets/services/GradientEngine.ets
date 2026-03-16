/**
 * GradientEngine.ets
 * 渐变引擎 - 线性/径向/角度渐变工具的渲染逻辑
 * Beyond the Frame v1.0.0
 */

import { GradientType } from '../models/AppTypes'

export class GradientEngine {
  private static _instance: GradientEngine | null = null

  static getInstance(): GradientEngine {
    if (!GradientEngine._instance) {
      GradientEngine._instance = new GradientEngine()
    }
    return GradientEngine._instance
  }

  /**
   * 在画布区域上绘制渐变
   * @param ctx 目标图层 Context
   * @param x0,y0 起点（画布坐标）
   * @param x1,y1 终点（画布坐标）
   * @param startColor  起点颜色 (#AARRGGBB)
   * @param endColor    终点颜色 (#AARRGGBB)
   * @param type        渐变类型
   * @param canvasW     画布宽
   * @param canvasH     画布高
   * @param opacity     全局透明度 0-1
   */
  applyGradient(
    ctx: OffscreenCanvasRenderingContext2D,
    x0: number, y0: number,
    x1: number, y1: number,
    startColor: string,
    endColor: string,
    type: GradientType,
    canvasW: number,
    canvasH: number,
    opacity: number = 1.0
  ): void {
    ctx.save()
    ctx.globalAlpha = opacity

    let gradient: CanvasGradient

    switch (type) {
      case GradientType.Radial: {
        const cx = (x0 + x1) / 2
        const cy = (y0 + y1) / 2
        const radius = Math.sqrt((x1 - x0) ** 2 + (y1 - y0) ** 2) / 2
        gradient = ctx.createRadialGradient(cx, cy, 0, cx, cy, Math.max(1, radius))
        break
      }
      case GradientType.Angular: {
        // 角度渐变：用线性渐变近似（简化实现）
        gradient = ctx.createLinearGradient(x0, y0, x1, y1)
        break
      }
      case GradientType.Diamond: {
        // 菱形渐变：用径向渐变近似
        const cx2 = (x0 + x1) / 2
        const cy2 = (y0 + y1) / 2
        const r2 = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)) / 2
        gradient = ctx.createRadialGradient(cx2, cy2, 0, cx2, cy2, Math.max(1, r2))
        break
      }
      case GradientType.Linear:
      default: {
        gradient = ctx.createLinearGradient(x0, y0, x1, y1)
        break
      }
    }

    gradient.addColorStop(0, this._argbToRgba(startColor))
    gradient.addColorStop(1, this._argbToRgba(endColor))

    ctx.fillStyle = gradient
    ctx.fillRect(0, 0, canvasW, canvasH)

    ctx.restore()
  }

  /**
   * 渲染预览渐变到显示 Context（用于拖拽时的视觉反馈）
   */
  renderPreview(
    ctx: CanvasRenderingContext2D,
    x0: number, y0: number,
    x1: number, y1: number,
    startColor: string,
    endColor: string
  ): void {
    ctx.save()
    ctx.globalAlpha = 0.6

    const gradient = ctx.createLinearGradient(x0, y0, x1, y1)
    gradient.addColorStop(0, this._argbToRgba(startColor))
    gradient.addColorStop(1, this._argbToRgba(endColor))

    // 绘制渐变线（仅视觉指示）
    ctx.strokeStyle = '#FFFFFFFF'
    ctx.lineWidth = 2
    ctx.setLineDash([6, 3])
    ctx.beginPath()
    ctx.moveTo(x0, y0)
    ctx.lineTo(x1, y1)
    ctx.stroke()
    ctx.setLineDash([])

    // 起点圆圈
    ctx.fillStyle = '#FFFFFFFF'
    ctx.beginPath()
    ctx.arc(x0, y0, 6, 0, Math.PI * 2)
    ctx.fill()

    // 终点方块
    ctx.fillStyle = '#FFFFFFFF'
    ctx.fillRect(x1 - 5, y1 - 5, 10, 10)

    ctx.restore()
  }

  // 将 #AARRGGBB 转为 canvas 能识别的 rgba()
  private _argbToRgba(hex: string): string {
    const clean = hex.replace('#', '')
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
    return `rgba(${r},${g},${b},${a.toFixed(3)})`
  }
}
