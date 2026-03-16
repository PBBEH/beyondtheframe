/**
 * AIPanel.ets
 * AI 功能面板 - 构图建议、配色推荐、智能抠图、超分辨率
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { AIService, BeautyParams } from '../../services/AIService'
import { RenderEngine } from '../../services/RenderEngine'
import { HistoryActionType } from '../../models/AppTypes'
import { GlassPanel, CollapsibleSection } from '../common/GlassPanel'
import { GlowButton } from '../common/GlowButton'
import { GlowSlider } from '../common/GlowSlider'

@Component
export struct AIPanel {
  @Link editorState: EditorState

  private _aiService: AIService = AIService.getInstance()
  private _renderEngine: RenderEngine = RenderEngine.getInstance()

  // 美颜参数
  @State beautySmooth: number = 0
  @State beautyWhitening: number = 0
  @State beautyThinFace: number = 0
  @State beautyBigEyes: number = 0

  // AI 建议结果
  @State compositionAdvice: string[] = []
  @State colorRecommendations: string[] = []
  @State aiResultMessage: string = ''

  // 超分选项
  @State srScale: number = 2

  build() {
    Scroll() {
      Column({ space: 12 }) {

        // ── AI 人像抠图 ──────────────────────────────────────────────────────
        GlassPanel({ title: 'AI 智能抠图', glowAccent: true, accentColor: '#FF6C63FF' }) {
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Text('🧑')
                .fontSize(24)

              Column({ space: 4 }) {
                Text('人像抠图')
                  .fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
                Text('自动识别人像，精准去除背景')
                  .fontSize(11).fontColor('#FF6B6B8A')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              GlowButton({
                label: '运行',
                small: true,
                onPressed: () => { this._runPortraitCutout() }
              })
            }

            Row({ space: 8 }) {
              Text('🎨')
                .fontSize(24)

              Column({ space: 4 }) {
                Text('主体识别')
                  .fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
                Text('检测图像中的主要对象')
                  .fontSize(11).fontColor('#FF6B6B8A')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              GlowButton({
                label: '运行',
                small: true,
                onPressed: () => { this._runSubjectDetect() }
              })
            }

            Row({ space: 8 }) {
              Text('✨')
                .fontSize(24)

              Column({ space: 4 }) {
                Text('智能填充')
                  .fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
                Text('基于选区自动填充背景')
                  .fontSize(11).fontColor('#FF6B6B8A')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              GlowButton({
                label: '运行',
                small: true,
                onPressed: () => { this._runSmartFill() }
              })
            }

            if (this.aiResultMessage.length > 0) {
              Row() {
                Text(this.aiResultMessage)
                  .fontSize(11)
                  .fontColor('#FF6B6B8A')
                  .fontStyle(FontStyle.Italic)
              }
              .width('100%')
              .padding({ top: 4 })
            }
          }
        }

        // ── 超分辨率放大 ──────────────────────────────────────────────────────
        GlassPanel({ title: 'AI 超分辨率', glowAccent: false }) {
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Text('🔍').fontSize(24)
              Column({ space: 4 }) {
                Text('智能放大').fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
                Text('Real-ESRGAN 无损放大，保留细节')
                  .fontSize(11).fontColor('#FF6B6B8A')
              }
              .alignItems(HorizontalAlign.Start).layoutWeight(1)
            }

            Row({ space: 8 }) {
              Text('倍数').fontSize(12).fontColor('#FF8888AA').width(40)

              Row({ space: 8 }) {
                ForEach([2, 4], (scale: number) => {
                  Row() {
                    Text(`${scale}×`).fontSize(13)
                      .fontColor(this.srScale === scale ? '#FF6C63FF' : '#FFB0B0C8')
                      .fontWeight(this.srScale === scale ? FontWeight.Bold : FontWeight.Normal)
                  }
                  .width(48).height(32)
                  .justifyContent(FlexAlign.Center)
                  .backgroundColor(this.srScale === scale ? '#FF1E1E3A' : '#FF1A1A2A')
                  .borderRadius(8)
                  .border({
                    width: 1,
                    color: this.srScale === scale ? '#FF6C63FF' : '#FF2A2A3A',
                    style: BorderStyle.Solid,
                  })
                  .onClick(() => { this.srScale = scale })
                }, (scale: number) => scale.toString())
              }

              Blank()

              GlowButton({
                label: `放大 ${this.srScale}×`,
                small: true,
                onPressed: () => { this._runSuperResolution() }
              })
            }
          }
        }

        // ── AI 美颜 ──────────────────────────────────────────────────────────
        CollapsibleSection({ title: 'AI 智能美颜', defaultExpanded: false }) {
          Column({ space: 8 }) {
            this._beautySlider('磨皮', this.beautySmooth, (v: number) => { this.beautySmooth = v })
            this._beautySlider('美白', this.beautyWhitening, (v: number) => { this.beautyWhitening = v })
            this._beautySlider('瘦脸', this.beautyThinFace, (v: number) => { this.beautyThinFace = v })
            this._beautySlider('大眼', this.beautyBigEyes, (v: number) => { this.beautyBigEyes = v })

            Row({ space: 8 }) {
              GlowButton({
                label: '重置',
                small: true,
                outlined: true,
                onPressed: () => {
                  this.beautySmooth = 0
                  this.beautyWhitening = 0
                  this.beautyThinFace = 0
                  this.beautyBigEyes = 0
                }
              })

              GlowButton({
                label: '应用美颜',
                small: true,
                onPressed: () => { this._runBeauty() }
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.End)
          }
        }

        // ── 构图建议 ──────────────────────────────────────────────────────────
        GlassPanel({ title: 'AI 构图分析' }) {
          Column({ space: 8 }) {
            GlowButton({
              label: '分析构图',
              small: true,
              outlined: true,
              onPressed: () => { this._getCompositionAdvice() }
            })

            if (this.compositionAdvice.length > 0) {
              Column({ space: 6 }) {
                ForEach(this.compositionAdvice, (advice: string) => {
                  Row({ space: 6 }) {
                    Text('💡').fontSize(12)
                    Text(advice)
                      .fontSize(12).fontColor('#FFB0B0C8')
                      .flexShrink(1)
                  }
                  .width('100%')
                }, (advice: string) => advice)
              }
            }
          }
        }

        // ── 配色推荐 ──────────────────────────────────────────────────────────
        GlassPanel({ title: 'AI 配色推荐' }) {
          Column({ space: 8 }) {
            GlowButton({
              label: '分析配色',
              small: true,
              outlined: true,
              onPressed: () => { this._getColorRecommendations() }
            })

            if (this.colorRecommendations.length > 0) {
              Column({ space: 6 }) {
                ForEach(this.colorRecommendations, (rec: string) => {
                  Row({ space: 6 }) {
                    Text('🎨').fontSize(12)
                    Text(rec)
                      .fontSize(12).fontColor('#FFB0B0C8')
                      .flexShrink(1)
                  }
                  .width('100%')
                }, (rec: string) => rec)
              }
            }
          }
        }

        // AI 状态提示
        Row({ space: 6 }) {
          Row()
            .width(6).height(6).borderRadius(3)
            .backgroundColor(this._aiService.isReady ? '#FF4ADE80' : '#FFFF6B9D')

          Text(this._aiService.isReady ? 'AI 引擎就绪' : 'AI 引擎加载中...')
            .fontSize(11)
            .fontColor(this._aiService.isReady ? '#FF4ADE80' : '#FFFF6B9D')
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .padding({ bottom: 16 })
      }
      .padding(12)
    }
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  _beautySlider(label: string, value: number, onChangeFn: (v: number) => void) {
    Row({ space: 8 }) {
      Text(label).fontSize(12).fontColor('#FF8888AA').width(40)
      GlowSlider({
        value: value, min: 0, max: 100, step: 1,
        onChange: onChangeFn
      })
      Text(`${Math.round(value)}`).fontSize(11).fontColor('#FFB0B0C8').width(32).textAlign(TextAlign.End)
    }
    .width('100%')
  }

  // ─── AI 功能实现 ──────────────────────────────────────────────────────────────
  private async _runPortraitCutout(): Promise<void> {
    const layer = this.editorState.activeLayer
    if (!layer) { this.aiResultMessage = '请先选择图层'; return }
    this.editorState.startProcessing('AI 人像抠图...')
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    const result = await this._aiService.portraitCutout(imageData, (p) => {
      this.editorState.ui.processingMessage = `AI 人像抠图 ${Math.round(p * 100)}%`
    })
    this.editorState.stopProcessing()
    this.aiResultMessage = result.success ? '抠图完成' : result.message
    if (result.success) {
      this.editorState.pushHistory(HistoryActionType.Adjustment, 'AI 人像抠图')
    }
  }

  private async _runSubjectDetect(): Promise<void> {
    const layer = this.editorState.activeLayer
    if (!layer) { this.aiResultMessage = '请先选择图层'; return }
    this.editorState.startProcessing('AI 主体识别...')
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    const result = await this._aiService.detectSubject(imageData)
    this.editorState.stopProcessing()
    this.aiResultMessage = result.success ? '主体已识别' : result.message
  }

  private async _runSmartFill(): Promise<void> {
    if (!this.editorState.selection.hasSelection) {
      this.aiResultMessage = '请先建立选区'
      return
    }
    const layer = this.editorState.activeLayer
    if (!layer) { this.aiResultMessage = '请先选择图层'; return }
    this.editorState.startProcessing('AI 智能填充...')
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    const mask = this.editorState.selection.maskData ?? new Uint8Array(imageData.width * imageData.height)
    const result = await this._aiService.smartFill(imageData, mask, (p) => {
      this.editorState.ui.processingMessage = `智能填充 ${Math.round(p * 100)}%`
    })
    this.editorState.stopProcessing()
    this.aiResultMessage = result.success ? '填充完成' : result.message
    if (result.success) {
      this.editorState.pushHistory(HistoryActionType.Fill, 'AI 智能填充')
    }
  }

  private async _runSuperResolution(): Promise<void> {
    const layer = this.editorState.activeLayer
    if (!layer) { this.aiResultMessage = '请先选择图层'; return }
    this.editorState.startProcessing(`AI 超分 ${this.srScale}× 处理中...`)
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    const scale = this.srScale === 4 ? 4 : 2
    const result = await this._aiService.superResolution(imageData, scale as (2 | 4), (p) => {
      this.editorState.ui.processingMessage = `超分处理 ${Math.round(p * 100)}%`
    })
    this.editorState.stopProcessing()
    this.aiResultMessage = result.success ? '超分完成' : result.message
    if (result.success) {
      this.editorState.pushHistory(HistoryActionType.Adjustment, 'AI 超分辨率')
    }
  }

  private async _runBeauty(): Promise<void> {
    const layer = this.editorState.activeLayer
    if (!layer) { this.aiResultMessage = '请先选择图层'; return }
    this.editorState.startProcessing('AI 美颜处理中...')
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    const landmarks = await this._aiService.detectFaceLandmarks(imageData)
    const beautyParams: BeautyParams = {
      smooth: this.beautySmooth,
      whitening: this.beautyWhitening,
      thinFace: this.beautyThinFace,
      bigEyes: this.beautyBigEyes,
      noseSlim: 0, faceSharp: 0, teethWhiten: 0,
      removeBlemish: false, removeDarkCircle: false,
      lipstickColor: '#00000000', lipstickOpacity: 0,
      blushColor: '#00000000', blushOpacity: 0,
      eyeshadowColor: '#00000000', eyeshadowOpacity: 0,
    }
    const result = await this._aiService.applyBeauty(imageData, beautyParams, landmarks)
    this.editorState.stopProcessing()
    this.aiResultMessage = result.success ? '美颜完成' : result.message
    if (result.success) {
      this.editorState.pushHistory(HistoryActionType.Adjustment, 'AI 美颜')
    }
  }

  private async _getCompositionAdvice(): Promise<void> {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    this.compositionAdvice = await this._aiService.getCompositionAdvice(imageData)
  }

  private async _getColorRecommendations(): Promise<void> {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const imageData = ctx.getImageData(0, 0,
      this._renderEngine.canvasWidth, this._renderEngine.canvasHeight)
    this.colorRecommendations = await this._aiService.getColorRecommendations(imageData)
  }
}
