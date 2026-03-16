/**
 * LayerModel.ets
 * 图层数据模型
 * Beyond the Frame v1.0.0
 */

import {
  LayerType, BlendMode, AdjustmentType,
  TextLayerProps, VectorPath,
  CurvePoint, RGBAColor
} from './AppTypes'

export interface LayerJSON {
  id: string
  name: string
  type: string
  visible: boolean
  locked: boolean
  opacity: number
  blendMode: string
  clippingMask: boolean
  translateX: number
  translateY: number
  scaleX: number
  scaleY: number
  rotation: number
  hasMask: boolean
  maskEnabled: boolean
  maskInverted: boolean
  pixelDataId: string
  adjustmentType: string
}

let _layerIdCounter: number = 1
function generateLayerId(): string {
  return `layer_${Date.now()}_${_layerIdCounter++}`
}

// ─── 调整图层参数 ──────────────────────────────────────────────────────────────
@Observed
export class AdjustmentParams {
  // 亮度/对比度
  brightness: number = 0       // -150 ~ +150
  contrast: number = 0         // -150 ~ +150
  // 曝光
  exposure: number = 0         // -5 ~ +5 EV
  // 高光/阴影
  highlights: number = 0       // -100 ~ +100
  shadows: number = 0          // -100 ~ +100
  whites: number = 0           // -100 ~ +100
  blacks: number = 0           // -100 ~ +100
  // 色温色调
  temperature: number = 0      // -100 ~ +100
  tint: number = 0             // -100 ~ +100
  // 饱和度
  vibrance: number = 0         // -100 ~ +100
  saturation: number = 0       // -100 ~ +100
  // 色相饱和度明度 (8色道)
  hslHue: number[] = [0, 0, 0, 0, 0, 0, 0, 0]
  hslSaturation: number[] = [0, 0, 0, 0, 0, 0, 0, 0]
  hslLuminance: number[] = [0, 0, 0, 0, 0, 0, 0, 0]
  // 曲线 (RGB + 各通道)
  curvesRGB: CurvePoint[] = [{ x: 0, y: 0 }, { x: 255, y: 255 }]
  curvesR: CurvePoint[] = [{ x: 0, y: 0 }, { x: 255, y: 255 }]
  curvesG: CurvePoint[] = [{ x: 0, y: 0 }, { x: 255, y: 255 }]
  curvesB: CurvePoint[] = [{ x: 0, y: 0 }, { x: 255, y: 255 }]
  // 色阶
  levelsInputMin: number = 0
  levelsInputMax: number = 255
  levelsGamma: number = 1.0
  levelsOutputMin: number = 0
  levelsOutputMax: number = 255
  // 锐化
  sharpness: number = 0        // 0 ~ 100
  // 降噪
  noiseReduction: number = 0   // 0 ~ 100
  // 暗角
  vignette: number = 0         // -100 ~ +100
  // LUT
  lutName: string = ''
  lutStrength: number = 100    // 0 ~ 100
}

// ─── 笔刷描边记录 ──────────────────────────────────────────────────────────────
export interface StrokePoint {
  x: number
  y: number
  pressure: number
}

// ─── 图层模型 ─────────────────────────────────────────────────────────────────
@Observed
export class LayerModel {
  id: string = generateLayerId()
  name: string = '图层'
  type: LayerType = LayerType.Pixel
  visible: boolean = true
  locked: boolean = false
  opacity: number = 100        // 0-100
  blendMode: BlendMode = BlendMode.Normal
  clippingMask: boolean = false
  // 位置/变换
  translateX: number = 0
  translateY: number = 0
  scaleX: number = 1.0
  scaleY: number = 1.0
  rotation: number = 0
  // 蒙版
  hasMask: boolean = false
  maskEnabled: boolean = true
  maskInverted: boolean = false
  // 缩略图 (base64 png)
  thumbnail: string = ''
  thumbnailDirty: boolean = true
  // 调整图层参数
  adjustmentType: AdjustmentType = AdjustmentType.BrightnessContrast
  adjustmentParams: AdjustmentParams = new AdjustmentParams()
  // 文字图层
  textProps: TextLayerProps | null = null
  // 矢量图层
  vectorPaths: VectorPath[] = []
  // 子图层 (图层组)
  children: LayerModel[] = []
  collapsed: boolean = false
  // 像素数据 - 存储为画布绘制指令序列 (实际像素由OffscreenCanvas管理)
  pixelDataId: string = ''  // 关联到 RenderEngine 中的 OffscreenCanvas
  // 内部状态
  selected: boolean = false

  constructor(name?: string, type?: LayerType) {
    if (name) {
      this.name = name
    }
    if (type) {
      this.type = type
    }
    this.pixelDataId = this.id
  }

  clone(): LayerModel {
    const copy = new LayerModel(this.name + ' 副本', this.type)
    copy.visible = this.visible
    copy.locked = this.locked
    copy.opacity = this.opacity
    copy.blendMode = this.blendMode
    copy.clippingMask = this.clippingMask
    copy.translateX = this.translateX
    copy.translateY = this.translateY
    copy.scaleX = this.scaleX
    copy.scaleY = this.scaleY
    copy.rotation = this.rotation
    copy.hasMask = this.hasMask
    copy.maskEnabled = this.maskEnabled
    copy.maskInverted = this.maskInverted
    copy.adjustmentType = this.adjustmentType
    if (this.textProps) {
      const tp = this.textProps
      copy.textProps = {
        content: tp.content,
        fontFamily: tp.fontFamily,
        fontSize: tp.fontSize,
        fontWeight: tp.fontWeight,
        fontStyle: tp.fontStyle,
        color: tp.color,
        letterSpacing: tp.letterSpacing,
        lineHeight: tp.lineHeight,
        textAlign: tp.textAlign,
        underline: tp.underline,
        strikethrough: tp.strikethrough,
        shadowColor: tp.shadowColor,
        shadowBlur: tp.shadowBlur,
        shadowOffsetX: tp.shadowOffsetX,
        shadowOffsetY: tp.shadowOffsetY,
        strokeColor: tp.strokeColor,
        strokeWidth: tp.strokeWidth,
      }
    }
    copy.vectorPaths = this.vectorPaths.map((p: VectorPath): VectorPath => {
      const vp: VectorPath = {
        id: p.id,
        anchors: p.anchors.slice(),
        closed: p.closed,
        fillColor: p.fillColor,
        strokeColor: p.strokeColor,
        strokeWidth: p.strokeWidth,
        strokeDash: p.strokeDash.slice(),
      }
      return vp
    })
    return copy
  }

  toJSON(): LayerJSON {
    return {
      id: this.id,
      name: this.name,
      type: this.type as string,
      visible: this.visible,
      locked: this.locked,
      opacity: this.opacity,
      blendMode: this.blendMode as string,
      clippingMask: this.clippingMask,
      translateX: this.translateX,
      translateY: this.translateY,
      scaleX: this.scaleX,
      scaleY: this.scaleY,
      rotation: this.rotation,
      hasMask: this.hasMask,
      maskEnabled: this.maskEnabled,
      maskInverted: this.maskInverted,
      pixelDataId: this.pixelDataId,
      adjustmentType: this.adjustmentType as string,
    }
  }
}

// ─── 默认创建背景图层 ──────────────────────────────────────────────────────────
export function createBackgroundLayer(): LayerModel {
  const layer = new LayerModel('背景', LayerType.Pixel)
  layer.locked = false
  return layer
}

export function createPixelLayer(name?: string): LayerModel {
  return new LayerModel(name ?? '新图层', LayerType.Pixel)
}

export function createAdjustmentLayer(name: string, type: AdjustmentType): LayerModel {
  const layer = new LayerModel(name, LayerType.Adjustment)
  layer.adjustmentType = type
  return layer
}

export function createTextLayer(content: string): LayerModel {
  const layer = new LayerModel('文字图层', LayerType.Text)
  layer.textProps = {
    content: content,
    fontFamily: 'HarmonyOS Sans',
    fontSize: 48,
    fontWeight: FontWeight.Normal,
    fontStyle: FontStyle.Normal,
    color: '#FFFFFF',
    letterSpacing: 0,
    lineHeight: 1.2,
    textAlign: TextAlign.Start,
    underline: false,
    strikethrough: false,
    shadowColor: '#00000000',
    shadowBlur: 0,
    shadowOffsetX: 0,
    shadowOffsetY: 0,
    strokeColor: '#00000000',
    strokeWidth: 0,
  }
  return layer
}

export function createGroupLayer(name?: string): LayerModel {
  const layer = new LayerModel(name ?? '图层组', LayerType.Group)
  return layer
}
