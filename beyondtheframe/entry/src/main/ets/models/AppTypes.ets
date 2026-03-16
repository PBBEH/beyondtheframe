/**
 * AppTypes.ets
 * 全局类型定义、枚举、接口
 * Beyond the Frame v1.0.0
 */

// ─── 工具类型 ────────────────────────────────────────────────────────────────
export enum ToolType {
  Brush        = 'brush',
  Eraser       = 'eraser',
  SelectRect   = 'select_rect',
  SelectEllipse= 'select_ellipse',
  Lasso        = 'lasso',
  MagicWand    = 'magic_wand',
  Move         = 'move',
  Transform    = 'transform',
  Crop         = 'crop',
  Eyedropper   = 'eyedropper',
  Gradient     = 'gradient',
  Fill         = 'fill',
  Text         = 'text',
  Pen          = 'pen',
  Shape        = 'shape',
  Clone        = 'clone',
  Heal         = 'heal',
  Blend        = 'blend',
  Smudge       = 'smudge',
  Dodge        = 'dodge',
  Burn         = 'burn',
  Zoom         = 'zoom',
  Hand         = 'hand',
}

// ─── 图层类型 ─────────────────────────────────────────────────────────────────
export enum LayerType {
  Pixel      = 'pixel',
  Adjustment = 'adjustment',
  Vector     = 'vector',
  Text       = 'text',
  Group      = 'group',
  AIGen      = 'ai_gen',
}

// ─── 混合模式 ─────────────────────────────────────────────────────────────────
export enum BlendMode {
  Normal      = 'source-over',
  Multiply    = 'multiply',
  Screen      = 'screen',
  Overlay     = 'overlay',
  Darken      = 'darken',
  Lighten     = 'lighten',
  ColorDodge  = 'color-dodge',
  ColorBurn   = 'color-burn',
  HardLight   = 'hard-light',
  SoftLight   = 'soft-light',
  Difference  = 'difference',
  Exclusion   = 'exclusion',
  Hue         = 'hue',
  Saturation  = 'saturation',
  Color       = 'color',
  Luminosity  = 'luminosity',
}

export const BLEND_MODE_LABELS: Map<BlendMode, string> = new Map([
  [BlendMode.Normal,     '正常'],
  [BlendMode.Multiply,   '正片叠底'],
  [BlendMode.Screen,     '滤色'],
  [BlendMode.Overlay,    '叠加'],
  [BlendMode.Darken,     '变暗'],
  [BlendMode.Lighten,    '变亮'],
  [BlendMode.ColorDodge, '颜色减淡'],
  [BlendMode.ColorBurn,  '颜色加深'],
  [BlendMode.HardLight,  '强光'],
  [BlendMode.SoftLight,  '柔光'],
  [BlendMode.Difference, '差值'],
  [BlendMode.Exclusion,  '排除'],
  [BlendMode.Hue,        '色相'],
  [BlendMode.Saturation, '饱和度'],
  [BlendMode.Color,      '颜色'],
  [BlendMode.Luminosity, '明度'],
])

// ─── 形状工具类型 ──────────────────────────────────────────────────────────────
export enum ShapeType {
  Rectangle = 'rectangle',
  Ellipse   = 'ellipse',
  Polygon   = 'polygon',
  Star      = 'star',
  Line      = 'line',
  Arrow     = 'arrow',
}

// ─── 渐变类型 ─────────────────────────────────────────────────────────────────
export enum GradientType {
  Linear  = 'linear',
  Radial  = 'radial',
  Angular = 'angular',
  Diamond = 'diamond',
}

// ─── 选区操作类型 ──────────────────────────────────────────────────────────────
export enum SelectionOp {
  New       = 'new',
  Add       = 'add',
  Subtract  = 'subtract',
  Intersect = 'intersect',
}

// ─── 调整图层类型 ──────────────────────────────────────────────────────────────
export enum AdjustmentType {
  BrightnessContrast = 'brightness_contrast',
  Curves             = 'curves',
  Levels             = 'levels',
  HSL                = 'hsl',
  ColorBalance       = 'color_balance',
  Vibrance           = 'vibrance',
  Exposure           = 'exposure',
  GradientMap        = 'gradient_map',
  ToneSeparation     = 'tone_separation',
  LUT                = 'lut',
  Invert             = 'invert',
  Threshold          = 'threshold',
  Posterize          = 'posterize',
}

// ─── 颜色空间 ─────────────────────────────────────────────────────────────────
export enum ColorSpace {
  SRGB   = 'sRGB',
  P3     = 'Display P3',
  AdobeRGB = 'Adobe RGB',
}

// ─── 导出格式 ─────────────────────────────────────────────────────────────────
export enum ExportFormat {
  PNG  = 'png',
  JPEG = 'jpg',
  WEBP = 'webp',
  HEIF = 'heif',
  TIFF = 'tiff',
  BMP  = 'bmp',
  SVG  = 'svg',
  PDF  = 'pdf',
  BTF  = 'btf',
}

// ─── 颜色结构 ─────────────────────────────────────────────────────────────────
export interface RGBAColor {
  r: number  // 0-255
  g: number  // 0-255
  b: number  // 0-255
  a: number  // 0-1
}

export interface HSLAColor {
  h: number  // 0-360
  s: number  // 0-100
  l: number  // 0-100
  a: number  // 0-1
}

export interface HSBAColor {
  h: number  // 0-360
  s: number  // 0-100
  b: number  // 0-100
  a: number  // 0-1
}

export interface CurvePoint {
  x: number  // 0-255 input
  y: number  // 0-255 output
}

// ─── 几何结构 ─────────────────────────────────────────────────────────────────
export interface Point2D {
  x: number
  y: number
}

export interface Rect2D {
  x: number
  y: number
  width: number
  height: number
}

export interface Size2D {
  width: number
  height: number
}

// ─── 画布模板 ─────────────────────────────────────────────────────────────────
export interface CanvasTemplate {
  name: string
  width: number
  height: number
  dpi: number
  colorSpace: ColorSpace
  category: string
}

export const CANVAS_TEMPLATES: CanvasTemplate[] = [
  { name: '手机壁纸',   width: 1080, height: 2340, dpi: 72,  colorSpace: ColorSpace.SRGB, category: '移动端' },
  { name: '方形',      width: 1080, height: 1080, dpi: 72,  colorSpace: ColorSpace.SRGB, category: '社交媒体' },
  { name: '横幅',      width: 1920, height: 1080, dpi: 72,  colorSpace: ColorSpace.SRGB, category: '社交媒体' },
  { name: '海报 A4',   width: 2480, height: 3508, dpi: 300, colorSpace: ColorSpace.SRGB, category: '印刷' },
  { name: '名片',      width: 1039, height: 591,  dpi: 300, colorSpace: ColorSpace.SRGB, category: '印刷' },
  { name: '4K 壁纸',   width: 3840, height: 2160, dpi: 72,  colorSpace: ColorSpace.SRGB, category: '桌面' },
  { name: 'iPad',      width: 2048, height: 2732, dpi: 264, colorSpace: ColorSpace.P3,   category: '移动端' },
  { name: '自定义',    width: 1920, height: 1080, dpi: 72,  colorSpace: ColorSpace.SRGB, category: '自定义' },
]

// ─── 历史记录操作类型 ──────────────────────────────────────────────────────────
export enum HistoryActionType {
  BrushStroke       = 'brush_stroke',
  EraseStroke       = 'erase_stroke',
  LayerAdd          = 'layer_add',
  LayerDelete       = 'layer_delete',
  LayerMove         = 'layer_move',
  LayerRename       = 'layer_rename',
  LayerOpacity      = 'layer_opacity',
  LayerBlendMode    = 'layer_blend_mode',
  LayerVisibility   = 'layer_visibility',
  LayerDuplicate    = 'layer_duplicate',
  LayerMerge        = 'layer_merge',
  Transform         = 'transform',
  Selection         = 'selection',
  Fill              = 'fill',
  Adjustment        = 'adjustment',
  Filter            = 'filter',
  TextEdit          = 'text_edit',
  ImagePaste        = 'image_paste',
  Crop              = 'crop',
  Flatten           = 'flatten',
}

// ─── 对称模式 ─────────────────────────────────────────────────────────────────
export enum SymmetryMode {
  None       = 'none',
  Horizontal = 'horizontal',
  Vertical   = 'vertical',
  Both       = 'both',
  Radial4    = 'radial_4',
  Radial8    = 'radial_8',
}

// ─── 网格模式 ─────────────────────────────────────────────────────────────────
export enum GridMode {
  None   = 'none',
  Pixel  = 'pixel',
  Line   = 'line',
  Dot    = 'dot',
}

// ─── 指针信息（触控笔/手指） ─────────────────────────────────────────────────────
export interface PointerInfo {
  x: number
  y: number
  pressure: number   // 0-1, 触控笔压力
  tiltX: number      // -90 to 90 degrees
  tiltY: number      // -90 to 90 degrees
  type: 'finger' | 'stylus' | 'mouse'
}

// ─── 文字图层属性 ──────────────────────────────────────────────────────────────
export interface TextLayerProps {
  content: string
  fontFamily: string
  fontSize: number
  fontWeight: FontWeight
  fontStyle: FontStyle
  color: string
  letterSpacing: number
  lineHeight: number
  textAlign: TextAlign
  underline: boolean
  strikethrough: boolean
  // effects
  shadowColor: string
  shadowBlur: number
  shadowOffsetX: number
  shadowOffsetY: number
  strokeColor: string
  strokeWidth: number
}

// ─── 矢量路径节点 ──────────────────────────────────────────────────────────────
export interface VectorAnchor {
  x: number
  y: number
  cp1x: number  // control point 1
  cp1y: number
  cp2x: number  // control point 2
  cp2y: number
  type: 'smooth' | 'corner' | 'cusp'
}

export interface VectorPath {
  id: string
  anchors: VectorAnchor[]
  closed: boolean
  fillColor: string | null
  strokeColor: string | null
  strokeWidth: number
  strokeDash: number[]
}

// ─── 导出配置 ─────────────────────────────────────────────────────────────────
export interface ExportConfig {
  format: ExportFormat
  quality: number      // 0-100 for JPEG/WebP
  scale: number        // 1x, 2x, 3x
  includeAlpha: boolean
  colorSpace: ColorSpace
  dpi: number
  trimTransparent: boolean
}

// ─── 项目元数据 ───────────────────────────────────────────────────────────────
export interface ProjectMeta {
  id: string
  name: string
  createdAt: number
  modifiedAt: number
  thumbnailPath: string
  width: number
  height: number
  dpi: number
  colorSpace: ColorSpace
  version: string
}

// ─── 常量 ─────────────────────────────────────────────────────────────────────
export const APP_VERSION = '1.0.0'
export const BTF_VERSION = '1'
export const MAX_HISTORY_STEPS = 100
export const MAX_LAYERS = 200
export const AUTO_SAVE_INTERVAL_MS = 30000
export const MIN_ZOOM = 0.05
export const MAX_ZOOM = 64.0
export const DEFAULT_DPI = 72
export const MAX_CANVAS_SIZE = 32768
export const DEFAULT_BRUSH_SIZE = 20
export const DEFAULT_BRUSH_HARDNESS = 0.8
export const DEFAULT_BRUSH_OPACITY = 1.0
export const DEFAULT_BRUSH_FLOW = 1.0
export const DEFAULT_BRUSH_SPACING = 0.1
