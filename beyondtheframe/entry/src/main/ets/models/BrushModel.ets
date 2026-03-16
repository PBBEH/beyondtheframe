/**
 * BrushModel.ets
 * 笔刷数据模型
 * Beyond the Frame v1.0.0
 */

import {
  DEFAULT_BRUSH_SIZE, DEFAULT_BRUSH_HARDNESS,
  DEFAULT_BRUSH_OPACITY, DEFAULT_BRUSH_FLOW, DEFAULT_BRUSH_SPACING
} from './AppTypes'

// ─── 笔刷类型 ─────────────────────────────────────────────────────────────────
export enum BrushCategory {
  Basic    = 'basic',
  Texture  = 'texture',
  Ink      = 'ink',
  Scatter  = 'scatter',
  Wet      = 'wet',
  Special  = 'special',
  Custom   = 'custom',
}

export enum BrushTip {
  Circle   = 'circle',
  Ellipse  = 'ellipse',
  Custom   = 'custom',
}

// ─── 动态设置（压力/速度映射） ───────────────────────────────────────────────────
@Observed
export class BrushDynamics {
  // 大小动态
  sizeByPressure: boolean = true
  sizeBySpeed: boolean = false
  sizePressureCurve: number[] = [0, 0.5, 1.0]  // 简化曲线点

  // 不透明度动态
  opacityByPressure: boolean = false
  opacityBySpeed: boolean = false

  // 流量动态
  flowByPressure: boolean = false

  // 散布动态
  scatterByPressure: boolean = false

  // 倾斜响应
  tiltEnabled: boolean = true
  tiltAngle: boolean = true   // 用倾斜方向控制笔刷角度
}

// ─── 笔墨意境引擎设置 ──────────────────────────────────────────────────────────
@Observed
export class InkAestheticSettings {
  enabled: boolean = false
  // 水墨扩散
  inkDiffusion: number = 0.3    // 0-1
  inkConcentration: number = 0.7  // 0-1 (浓度)
  // 纸张纹理
  paperTexture: string = ''     // 纹理名称
  paperTextureStrength: number = 0.3
  // 湿度
  wetness: number = 0.2         // 0-1
  // 笔锋
  penTip: boolean = true        // 笔锋效果
}

// ─── 笔刷预设 ─────────────────────────────────────────────────────────────────
@Observed
export class BrushPreset {
  id: string = `brush_${Date.now()}`
  name: string = '笔刷'
  category: BrushCategory = BrushCategory.Basic
  icon: string = ''  // resource path
  isBuiltin: boolean = true

  // 基础参数
  size: number = DEFAULT_BRUSH_SIZE           // px, 1-2000
  hardness: number = DEFAULT_BRUSH_HARDNESS   // 0-1
  opacity: number = DEFAULT_BRUSH_OPACITY     // 0-1
  flow: number = DEFAULT_BRUSH_FLOW           // 0-1
  spacing: number = DEFAULT_BRUSH_SPACING     // 0-5 (笔触间距比例)

  // 形状
  tip: BrushTip = BrushTip.Circle
  angle: number = 0            // 0-360
  roundness: number = 1.0      // 0-1
  flipX: boolean = false
  flipY: boolean = false

  // 散布
  scatter: number = 0          // 0-1000%
  scatterCount: number = 1     // 1-16

  // 纹理
  textureEnabled: boolean = false
  textureName: string = ''
  textureScale: number = 100   // %
  textureStrength: number = 50 // %
  textureBlend: string = 'multiply'

  // 动态
  dynamics: BrushDynamics = new BrushDynamics()

  // 笔墨意境
  inkAesthetic: InkAestheticSettings = new InkAestheticSettings()

  // 平滑（笔触平稳化）
  smoothing: number = 0.5      // 0-1

  // 颜色混合 (混合器画笔)
  colorMix: number = 0         // 0-1 (0=纯色, 1=纯混合)
  wetness: number = 0          // 0-1
  load: number = 1.0           // 0-1
  refill: boolean = true

  clone(): BrushPreset {
    const copy = new BrushPreset()
    copy.name = this.name + ' 副本'
    copy.category = this.category
    copy.isBuiltin = false
    copy.size = this.size
    copy.hardness = this.hardness
    copy.opacity = this.opacity
    copy.flow = this.flow
    copy.spacing = this.spacing
    copy.tip = this.tip
    copy.angle = this.angle
    copy.roundness = this.roundness
    copy.scatter = this.scatter
    copy.scatterCount = this.scatterCount
    copy.textureEnabled = this.textureEnabled
    copy.textureName = this.textureName
    return copy
  }
}

// ─── 内置笔刷预设库 ───────────────────────────────────────────────────────────
export function createBuiltinBrushes(): BrushPreset[] {
  const brushes: BrushPreset[] = []

  // 基础圆形（硬）
  const hard = new BrushPreset()
  hard.id = 'builtin_hard_circle'
  hard.name = '硬圆笔刷'
  hard.category = BrushCategory.Basic
  hard.hardness = 0.98
  hard.spacing = 0.05
  brushes.push(hard)

  // 基础圆形（软）
  const soft = new BrushPreset()
  soft.id = 'builtin_soft_circle'
  soft.name = '软圆笔刷'
  soft.category = BrushCategory.Basic
  soft.hardness = 0.0
  soft.spacing = 0.1
  soft.size = 30
  brushes.push(soft)

  // 铅笔
  const pencil = new BrushPreset()
  pencil.id = 'builtin_pencil'
  pencil.name = '铅笔'
  pencil.category = BrushCategory.Basic
  pencil.hardness = 0.9
  pencil.opacity = 0.8
  pencil.spacing = 0.03
  pencil.dynamics.sizeByPressure = true
  pencil.dynamics.opacityByPressure = true
  brushes.push(pencil)

  // 毛笔（水墨）
  const ink = new BrushPreset()
  ink.id = 'builtin_ink_brush'
  ink.name = '毛笔'
  ink.category = BrushCategory.Ink
  ink.size = 40
  ink.hardness = 0.3
  ink.spacing = 0.02
  ink.dynamics.sizeByPressure = true
  ink.dynamics.opacityByPressure = true
  ink.inkAesthetic.enabled = true
  ink.inkAesthetic.inkDiffusion = 0.4
  ink.inkAesthetic.penTip = true
  brushes.push(ink)

  // 水彩
  const watercolor = new BrushPreset()
  watercolor.id = 'builtin_watercolor'
  watercolor.name = '水彩'
  watercolor.category = BrushCategory.Wet
  watercolor.size = 50
  watercolor.hardness = 0.0
  watercolor.opacity = 0.6
  watercolor.flow = 0.5
  watercolor.spacing = 0.1
  watercolor.wetness = 0.5
  watercolor.colorMix = 0.3
  watercolor.dynamics.sizeByPressure = true
  watercolor.inkAesthetic.wetness = 0.4
  brushes.push(watercolor)

  // 喷枪
  const airbrush = new BrushPreset()
  airbrush.id = 'builtin_airbrush'
  airbrush.name = '喷枪'
  airbrush.category = BrushCategory.Basic
  airbrush.size = 60
  airbrush.hardness = 0.0
  airbrush.flow = 0.15
  airbrush.spacing = 0.02
  airbrush.dynamics.opacityByPressure = true
  brushes.push(airbrush)

  // 散布星点
  const starScatter = new BrushPreset()
  starScatter.id = 'builtin_star_scatter'
  starScatter.name = '星点散布'
  starScatter.category = BrushCategory.Scatter
  starScatter.size = 10
  starScatter.scatter = 300
  starScatter.scatterCount = 8
  starScatter.spacing = 0.5
  starScatter.dynamics.sizeByPressure = true
  brushes.push(starScatter)

  // 油画刀
  const palette = new BrushPreset()
  palette.id = 'builtin_palette_knife'
  palette.name = '油画刀'
  palette.category = BrushCategory.Texture
  palette.size = 80
  palette.hardness = 0.8
  palette.roundness = 0.15
  palette.spacing = 0.01
  palette.dynamics.tiltEnabled = true
  palette.dynamics.tiltAngle = true
  brushes.push(palette)

  return brushes
}
