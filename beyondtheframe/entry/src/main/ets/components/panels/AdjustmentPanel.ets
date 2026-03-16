/**
 * AdjustmentPanel.ets
 * 色彩调整面板 - 完整调整工具集
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { AdjustmentParams } from '../../models/LayerModel'
import { AdjustmentType, HistoryActionType } from '../../models/AppTypes'
import { GlowSlider } from '../common/GlowSlider'
import { GlowButton } from '../common/GlowButton'
import { GlassPanel, CollapsibleSection, LineDivider } from '../common/GlassPanel'

interface AdjItem {
  type: AdjustmentType;
  label: string;
}

@Component
export struct AdjustmentPanel {
  @Link editorState: EditorState
  @State activeAdjType: AdjustmentType = AdjustmentType.BrightnessContrast
  @State params: AdjustmentParams = new AdjustmentParams()
  @State hslActiveColor: number = 0  // 0=全部, 1-8=各色道
  private _curveCtxSettings: RenderingContextSettings = new RenderingContextSettings(true)
  private _curveCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this._curveCtxSettings)

  aboutToAppear(): void {
    this._syncFromLayer()
  }

  build() {
    Column({ space: 0 }) {
      // 调整类型选择
      Scroll() {
        Row({ space: 6 }) {
          ForEach([
            { type: AdjustmentType.BrightnessContrast, label: '亮/对' },
            { type: AdjustmentType.Curves,             label: '曲线' },
            { type: AdjustmentType.Levels,             label: '色阶' },
            { type: AdjustmentType.HSL,                label: 'HSL' },
            { type: AdjustmentType.Exposure,           label: '曝光' },
            { type: AdjustmentType.Vibrance,           label: '自然' },
            { type: AdjustmentType.LUT,                label: 'LUT' },
          ], (item: AdjItem) => {
            Column() {
              Text(item.label)
                .fontSize(11)
                .fontColor(this.activeAdjType === item.type ? '#FF6C63FF' : '#FF6B6B8A')
                .fontWeight(this.activeAdjType === item.type ? FontWeight.Medium : FontWeight.Normal)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor(this.activeAdjType === item.type ? '#FF2A2A50' : '#00000000')
                .borderRadius(6)
                .onClick(() => {
                  this.activeAdjType = item.type
                })

              if (this.activeAdjType === item.type) {
                Row().width('100%').height(2).borderRadius(1).backgroundColor('#FF6C63FF')
              }
            }
          }, (item: AdjItem) => item.type)
        }
        .padding({ top: 6, bottom: 6, left: 8, right: 8 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      Scroll() {
        Column({ space: 0 }) {
          if (this.activeAdjType === AdjustmentType.BrightnessContrast) {
            this._brightnessContrastUI()
          } else if (this.activeAdjType === AdjustmentType.Exposure) {
            this._exposureUI()
          } else if (this.activeAdjType === AdjustmentType.HSL) {
            this._hslUI()
          } else if (this.activeAdjType === AdjustmentType.Curves) {
            this._curvesUI()
          } else if (this.activeAdjType === AdjustmentType.Levels) {
            this._levelsUI()
          } else if (this.activeAdjType === AdjustmentType.Vibrance) {
            this._vibranceUI()
          } else if (this.activeAdjType === AdjustmentType.LUT) {
            this._lutUI()
          }

          // 效果增强部分（通用）
          LineDivider({ lineMargin: 4 })
          this._enhanceUI()
        }
        .padding({ top: 8, bottom: 8 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 底部操作按钮
      Row({ space: 8 }) {
        GlowButton({
          label: '重置',
          small: true,
          outlined: true,
          onPressed: () => {
            this.params = new AdjustmentParams()
            this._applyToLayer()
          }
        })
        GlowButton({
          label: '应用',
          small: true,
          glowColor: '#FF6C63FF',
          onPressed: () => {
            this._applyToLayer()
            this.editorState.pushHistory(HistoryActionType.Adjustment, '色彩调整')
          }
        })
      }
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .width('100%')
      .justifyContent(FlexAlign.End)
      .border({ width: { top: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF000000')
  }

  @Builder
  _brightnessContrastUI() {
    Column({ space: 8 }) {
      GlowSlider({
        value: this.params.brightness,
        min: -150, max: 150, step: 1,
        label: '亮度', glowColor: '#FFFFD700',
        onChange: (v) => { this.params.brightness = v }
      })
      GlowSlider({
        value: this.params.contrast,
        min: -150, max: 150, step: 1,
        label: '对比度', glowColor: '#FFB0B0C8',
        onChange: (v) => { this.params.contrast = v }
      })
    }
    .padding({ left: 12, right: 12, top: 8 })
  }

  @Builder
  _exposureUI() {
    Column({ space: 8 }) {
      GlowSlider({
        value: this.params.exposure,
        min: -5, max: 5, step: 0.1,
        label: '曝光度 (EV)', glowColor: '#FFFFD700',
        onChange: (v) => { this.params.exposure = v }
      })
      GlowSlider({
        value: this.params.highlights,
        min: -100, max: 100, step: 1,
        label: '高光', glowColor: '#FFFFFFFF',
        onChange: (v) => { this.params.highlights = v }
      })
      GlowSlider({
        value: this.params.shadows,
        min: -100, max: 100, step: 1,
        label: '阴影', glowColor: '#FF6B6B8A',
        onChange: (v) => { this.params.shadows = v }
      })
      GlowSlider({
        value: this.params.whites,
        min: -100, max: 100, step: 1,
        label: '白色', glowColor: '#FFDDDDDD',
        onChange: (v) => { this.params.whites = v }
      })
      GlowSlider({
        value: this.params.blacks,
        min: -100, max: 100, step: 1,
        label: '黑色', glowColor: '#FF444460',
        onChange: (v) => { this.params.blacks = v }
      })
      GlowSlider({
        value: this.params.temperature,
        min: -100, max: 100, step: 1,
        label: '色温', glowColor: '#FFFF8800',
        gradientTrack: true,
        gradientStart: '#FF4488FF', gradientEnd: '#FFFF8800',
        onChange: (v) => { this.params.temperature = v }
      })
      GlowSlider({
        value: this.params.tint,
        min: -100, max: 100, step: 1,
        label: '色调', glowColor: '#FFFF66AA',
        gradientTrack: true,
        gradientStart: '#FF00FF88', gradientEnd: '#FFFF00AA',
        onChange: (v) => { this.params.tint = v }
      })
    }
    .padding({ left: 12, right: 12, top: 8 })
  }

  @Builder
  _hslUI() {
    Column({ space: 8 }) {
      // 色道选择
      Scroll() {
        Row({ space: 4 }) {
          ForEach(['全部', '红', '橙', '黄', '绿', '青', '蓝', '紫'], (c: string, i: number) => {
            Text(c)
              .fontSize(11)
              .fontColor(this.hslActiveColor === i ? '#FFFFFFFF' : '#FF6B6B8A')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor(this.hslActiveColor === i ? '#FF2A2A50' : '#FF1E1E2E')
              .borderRadius(6)
              .border({
                width: this.hslActiveColor === i ? 1 : 0,
                color: '#FF6C63FF',
                style: BorderStyle.Solid
              })
              .onClick(() => {
                this.hslActiveColor = i
              })
          }, (c: string) => c)
        }
        .padding({ left: 12, right: 12, top: 4 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)

      Column({ space: 8 }) {
        GlowSlider({
          value: this.hslActiveColor === 0 ? 0 : this.params.hslHue[this.hslActiveColor - 1],
          min: -180, max: 180, step: 1,
          label: '色相', glowColor: '#FFFF4040',
          gradientTrack: true, gradientStart: '#FFFF0000', gradientEnd: '#FF00FF00',
          onChange: (v) => {
            if (this.hslActiveColor > 0) {
              this.params.hslHue[this.hslActiveColor - 1] = v
            }
          }
        })
        GlowSlider({
          value: this.hslActiveColor === 0 ? this.params.saturation : this.params.hslSaturation[this.hslActiveColor - 1],
          min: -100, max: 100, step: 1,
          label: '饱和度', glowColor: '#FF40FF40',
          onChange: (v) => {
            if (this.hslActiveColor === 0) {
              this.params.saturation = v
            } else {
              this.params.hslSaturation[this.hslActiveColor - 1] = v
            }
          }
        })
        GlowSlider({
          value: this.hslActiveColor === 0 ? 0 : this.params.hslLuminance[this.hslActiveColor - 1],
          min: -100, max: 100, step: 1,
          label: '明度', glowColor: '#FFB0B0C8',
          onChange: (v) => {
            if (this.hslActiveColor > 0) {
              this.params.hslLuminance[this.hslActiveColor - 1] = v
            }
          }
        })
      }
      .padding({ left: 12, right: 12 })
    }
  }

  @Builder
  _curvesUI() {
    Column({ space: 8 }) {
      Text('曲线（简化版控制点）')
        .fontSize(11).fontColor('#FF6B6B8A')
        .padding({ left: 12 })
      // TODO: 实现完整的贝塞尔曲线编辑器
      Row() {
        Column() {
          Canvas(this._curveCtx)
            .width(200).height(200)
            .backgroundColor('#FF1E1E2E')
            .borderRadius(8)
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
        }
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ left: 12, right: 12 })
    }
  }

  @Builder
  _levelsUI() {
    Column({ space: 8 }) {
      GlowSlider({
        value: this.params.levelsInputMin,
        min: 0, max: 253, step: 1,
        label: '输入最小值', glowColor: '#FF6B6B8A',
        onChange: (v) => { this.params.levelsInputMin = Math.min(v, this.params.levelsInputMax - 2) }
      })
      GlowSlider({
        value: this.params.levelsInputMax,
        min: 2, max: 255, step: 1,
        label: '输入最大值', glowColor: '#FFFFFFFF',
        onChange: (v) => { this.params.levelsInputMax = Math.max(v, this.params.levelsInputMin + 2) }
      })
      GlowSlider({
        value: this.params.levelsGamma * 100,
        min: 10, max: 1000, step: 1,
        label: 'Gamma', glowColor: '#FFFFD700',
        onChange: (v) => { this.params.levelsGamma = v / 100 }
      })
    }
    .padding({ left: 12, right: 12, top: 8 })
  }

  @Builder
  _vibranceUI() {
    Column({ space: 8 }) {
      GlowSlider({
        value: this.params.vibrance,
        min: -100, max: 100, step: 1,
        label: '自然饱和度', glowColor: '#FF00D4FF',
        onChange: (v) => { this.params.vibrance = v }
      })
      GlowSlider({
        value: this.params.saturation,
        min: -100, max: 100, step: 1,
        label: '饱和度', glowColor: '#FF40FF40',
        onChange: (v) => { this.params.saturation = v }
      })
    }
    .padding({ left: 12, right: 12, top: 8 })
  }

  @Builder
  _lutUI() {
    Column({ space: 8 }) {
      Text('LUT 滤镜').fontSize(13).fontColor('#FFB0B0C8').padding({ left: 12 })

      // LUT 预设列表
      Scroll() {
        Row({ space: 8 }) {
          ForEach([
            '日落', '电影青橙', '日系清新', '黑金', '仙气', '复古胶片',
            '森系绿调', '马卡龙', '高冷蓝', '暖阳', '月光'
          ], (name: string) => {
            Column() {
              Row()
                .width(60).height(60)
                .borderRadius(8)
                .backgroundColor('#FF252535')
                .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
              Text(name)
                .fontSize(10)
                .fontColor('#FF6B6B8A')
                .margin({ top: 4 })
                .constraintSize({ maxWidth: 64 })
                .textAlign(TextAlign.Center)
            }
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.params.lutName = name
            })
          }, (name: string) => name)
        }
        .padding({ left: 12, right: 12 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)

      GlowSlider({
        value: this.params.lutStrength,
        min: 0, max: 100, step: 1,
        label: '滤镜强度', glowColor: '#FF6C63FF',
        onChange: (v) => { this.params.lutStrength = v }
      })
      .padding({ left: 12, right: 12 })
    }
  }

  @Builder
  _enhanceUI() {
    Column({ space: 8 }) {
      GlowSlider({
        value: this.params.sharpness,
        min: 0, max: 100, step: 1,
        label: '锐化', glowColor: '#FF00D4FF',
        onChange: (v) => { this.params.sharpness = v }
      })
      GlowSlider({
        value: this.params.noiseReduction,
        min: 0, max: 100, step: 1,
        label: '降噪', glowColor: '#FF6B6B8A',
        onChange: (v) => { this.params.noiseReduction = v }
      })
      GlowSlider({
        value: this.params.vignette,
        min: -100, max: 100, step: 1,
        label: '暗角', glowColor: '#FF444460',
        onChange: (v) => { this.params.vignette = v }
      })
    }
    .padding({ left: 12, right: 12, top: 4 })
  }

  private _syncFromLayer(): void {
    const layer = this.editorState.activeLayer
    if (layer && layer.adjustmentParams) {
      this.params = layer.adjustmentParams
    }
  }

  private _applyToLayer(): void {
    const layer = this.editorState.activeLayer
    if (layer) {
      layer.adjustmentParams = this.params
      layer.thumbnailDirty = true
    }
  }
}
