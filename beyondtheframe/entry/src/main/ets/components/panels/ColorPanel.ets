/**
 * ColorPanel.ets
 * 颜色选择面板
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { ColorWheel, ColorSwatch } from '../common/ColorWheel'
import { GlowSlider } from '../common/GlowSlider'
import { GlassPanel, TabSelector } from '../common/GlassPanel'
import { NumericInput } from '../common/GlassPanel'
import {
  rgbToHSB, hsbToRGB, rgbToHSL, hslToRGB,
  rgbaToHex, hexToRGBA, addToRecentColors, generateColorSwatch
} from '../../utils/ColorUtils'
import { clamp } from '../../utils/MathUtils'

@Component
export struct ColorPanel {
  @Link editorState: EditorState
  @State activeTab: number = 0  // 0=色轮, 1=HSB, 2=RGB, 3=HEX
  @State recentColors: string[] = [
    '#FF000000', '#FFFFFFFF', '#FFFF0000', '#FF00FF00', '#FF0000FF',
    '#FFFFFF00', '#FFFF00FF', '#FF00FFFF', '#FFFF8800', '#FF8800FF',
  ]
  @State showSwatches: boolean = false

  // HSB 中间状态
  @State hue: number = 0
  @State saturation: number = 0
  @State brightnessVal: number = 0
  @State alphaVal: number = 100
  @State hexInput: string = '#FF000000'

  aboutToAppear(): void {
    this._syncFromPrimary()
  }

  build() {
    Column({ space: 0 }) {
      // 标签切换
      TabSelector({
        tabs: ['色轮', 'HSB', 'RGB', 'HEX'],
        activeTab: this.activeTab,
        accentColor: '#FF6C63FF',
        onTabChange: (i) => {
          this.activeTab = i
        }
      })

      Column({ space: 12 }) {
        // 前景/背景色显示
        Row({ space: 8 }) {
          Column() {
            Text('前景色').fontSize(10).fontColor('#FF6B6B8A')
            ColorSwatch({
              color: this.editorState.colors.primaryHex,
              elemSize: 40,
              selected: true,
              onTap: () => {}
            })
          }
          .alignItems(HorizontalAlign.Center)

          Text('⇄')
            .fontSize(20)
            .fontColor('#FF6B6B8A')
            .onClick(() => {
              this.editorState.colors.swap()
              this._syncFromPrimary()
            })

          Column() {
            Text('背景色').fontSize(10).fontColor('#FF6B6B8A')
            ColorSwatch({
              color: this.editorState.colors.secondaryHex,
              elemSize: 40,
              onTap: () => {}
            })
          }
          .alignItems(HorizontalAlign.Center)

          Blank()

          // 重置
          Column() {
            Text('重置').fontSize(10).fontColor('#FF6B6B8A')
            Row()
              .width(40).height(40)
              .borderRadius(8)
              .onClick(() => {
                this.editorState.colors.resetDefault()
                this._syncFromPrimary()
              })
          }
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')

        // 根据标签显示内容
        if (this.activeTab === 0) {
          // 色轮
          Column() {
            ColorWheel({
              hue: this.hue,
              saturation: this.saturation,
              brightnessVal: this.brightnessVal,
              alpha: this.alphaVal,
              elemSize: 200,
              onColorChange: (h, s, b, a) => {
                this.hue = h
                this.saturation = s
                this.brightnessVal = b
                this.alphaVal = a
                this._applyHSB()
              }
            })
          }
          .alignItems(HorizontalAlign.Center)
        } else if (this.activeTab === 1) {
          // HSB 滑块
          Column({ space: 8 }) {
            GlowSlider({
              value: this.hue, min: 0, max: 360, step: 1,
              label: '色相 H', glowColor: '#FFFF4040',
              gradientTrack: true,
              gradientStart: '#FFFF0000', gradientEnd: '#FF00FF00',
              onChange: (v) => { this.hue = v; this._applyHSB() }
            })
            GlowSlider({
              value: this.saturation, min: 0, max: 100, step: 1,
              label: '饱和度 S', glowColor: '#FF6C63FF',
              onChange: (v) => { this.saturation = v; this._applyHSB() }
            })
            GlowSlider({
              value: this.brightnessVal, min: 0, max: 100, step: 1,
              label: '明度 B', glowColor: '#FFB0B0C8',
              onChange: (v) => { this.brightnessVal = v; this._applyHSB() }
            })
            GlowSlider({
              value: this.alphaVal, min: 0, max: 100, step: 1,
              label: '不透明度', glowColor: '#FF6C63FF',
              onChange: (v) => { this.alphaVal = v; this._applyHSB() }
            })
          }
        } else if (this.activeTab === 2) {
          // RGB 滑块
          this._rgbSliders()
        } else {
          // HEX 输入
          Column({ space: 8 }) {
            TextInput({ text: this.hexInput })
              .fontSize(14)
              .fontColor('#FFFFFFFF')
              .backgroundColor('#FF1E1E2E')
              .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .height(36)
              .onChange((val: string) => {
                this.hexInput = val
              })
              .onBlur(() => {
                this._applyHex(this.hexInput)
              })

            Text('格式: #AARRGGBB 或 #RRGGBB')
              .fontSize(10)
              .fontColor('#FF6B6B8A')
          }
        }
      }
      .padding(12)

      // 最近使用颜色
      Column({ space: 8 }) {
        Row() {
          Text('最近使用').fontSize(11).fontColor('#FF6B6B8A').layoutWeight(1)
        }
        Scroll() {
          Row({ space: 6 }) {
            ForEach(this.recentColors, (color: string) => {
              ColorSwatch({
                color: color,
                elemSize: 24,
                selected: this.editorState.colors.primaryHex === color,
                onTap: () => {
                  this.editorState.colors.primaryHex = color
                  this._syncFromPrimary()
                }
              })
            }, (color: string) => color)
          }
          .padding({ top: 2, bottom: 2 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }
      .padding({ left: 12, right: 12, bottom: 12 })
      .border({ width: { top: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
    }
    .width('100%')
    .backgroundColor('#FF000000')
  }

  @Builder
  _rgbSliders() {
    Column({ space: 8 }) {
      GlowSlider({
        value: hexToRGBA(this.editorState.colors.primaryHex).r, min: 0, max: 255, step: 1,
        label: 'R (红)', glowColor: '#FFFF4040',
        gradientTrack: true, gradientStart: '#FF000000', gradientEnd: '#FFFF0000',
        onChange: (v) => {
          const c = hexToRGBA(this.editorState.colors.primaryHex)
          this.editorState.colors.primaryHex = rgbaToHex(Math.round(v), c.g, c.b, c.a)
          this._syncFromPrimary()
        }
      })
      GlowSlider({
        value: hexToRGBA(this.editorState.colors.primaryHex).g, min: 0, max: 255, step: 1,
        label: 'G (绿)', glowColor: '#FF40FF40',
        gradientTrack: true, gradientStart: '#FF000000', gradientEnd: '#FF00FF00',
        onChange: (v) => {
          const c = hexToRGBA(this.editorState.colors.primaryHex)
          this.editorState.colors.primaryHex = rgbaToHex(c.r, Math.round(v), c.b, c.a)
          this._syncFromPrimary()
        }
      })
      GlowSlider({
        value: hexToRGBA(this.editorState.colors.primaryHex).b, min: 0, max: 255, step: 1,
        label: 'B (蓝)', glowColor: '#FF4040FF',
        gradientTrack: true, gradientStart: '#FF000000', gradientEnd: '#FF0000FF',
        onChange: (v) => {
          const c = hexToRGBA(this.editorState.colors.primaryHex)
          this.editorState.colors.primaryHex = rgbaToHex(c.r, c.g, Math.round(v), c.a)
          this._syncFromPrimary()
        }
      })
      GlowSlider({
        value: Math.round(hexToRGBA(this.editorState.colors.primaryHex).a * 100), min: 0, max: 100, step: 1,
        label: '不透明度', glowColor: '#FF6C63FF',
        onChange: (v) => {
          const c = hexToRGBA(this.editorState.colors.primaryHex)
          this.editorState.colors.primaryHex = rgbaToHex(c.r, c.g, c.b, v / 100)
          this._syncFromPrimary()
        }
      })
    }
  }

  private _syncFromPrimary(): void {
    const hex = this.editorState.colors.primaryHex
    this.hexInput = hex
    const rgba = hexToRGBA(hex)
    const hsb = rgbToHSB(rgba.r, rgba.g, rgba.b)
    this.hue = hsb.h
    this.saturation = hsb.s
    this.brightnessVal = hsb.b
    this.alphaVal = Math.round(rgba.a * 100)
  }

  private _applyHSB(): void {
    const rgb = hsbToRGB(this.hue, this.saturation, this.brightnessVal)
    const hex = rgbaToHex(rgb.r, rgb.g, rgb.b, this.alphaVal / 100)
    this.editorState.colors.primaryHex = hex
    this.hexInput = hex
    this.recentColors = addToRecentColors(hex, this.recentColors)
  }

  private _applyHex(hex: string): void {
    const cleaned = hex.trim()
    if (cleaned.match(/^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/)) {
      this.editorState.colors.primaryHex = cleaned.length === 7 ? '#FF' + cleaned.substring(1) : cleaned
      this._syncFromPrimary()
    }
  }
}
