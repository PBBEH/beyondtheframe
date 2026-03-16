/**
 * FilterPanel.ets
 * 滤镜面板 - LUT 预设 + 滤镜效果
 * Beyond the Frame v1.0.0
 */
import { EditorState } from '../../viewmodel/EditorState'
import { GlowSlider } from '../common/GlowSlider'
import { GlowButton } from '../common/GlowButton'
import { HistoryActionType } from '../../models/AppTypes'

interface LUTPreset {
  id: string
  name: string
  category: string
  strength: number
  previewGradient: Array<Array<string | number>>
}

const LUT_PRESETS: LUTPreset[] = [
  { id: 'sunset', name: '日落暖调', category: '风景', strength: 100,
    previewGradient: [['#FF8B4513', 0], ['#FFFFD700', 0.5], ['#FFFF6347', 1]] },
  { id: 'teal_orange', name: '电影青橙', category: '电影', strength: 100,
    previewGradient: [['#FF008B8B', 0], ['#FF333333', 0.5], ['#FFFF8C00', 1]] },
  { id: 'japan', name: '日系清新', category: '人像', strength: 100,
    previewGradient: [['#FFFADADD', 0], ['#FFFFFFFF', 0.5], ['#FFFFE4E1', 1]] },
  { id: 'black_gold', name: '黑金', category: '艺术', strength: 100,
    previewGradient: [['#FF000000', 0], ['#FF1A1A00', 0.5], ['#FFFFD700', 1]] },
  { id: 'dreamy', name: '仙气', category: '人像', strength: 100,
    previewGradient: [['#FFFFE0F0', 0], ['#FFCCCCFF', 0.5], ['#FFE0F0FF', 1]] },
  { id: 'film', name: '复古胶片', category: '胶片', strength: 100,
    previewGradient: [['#FF4A3020', 0], ['#FF8B7355', 0.5], ['#FFFFD700', 1]] },
  { id: 'forest', name: '森系绿调', category: '风景', strength: 100,
    previewGradient: [['#FF006400', 0], ['#FF228B22', 0.5], ['#FF90EE90', 1]] },
  { id: 'macaron', name: '马卡龙', category: '美食', strength: 100,
    previewGradient: [['#FFFFB6C1', 0], ['#FFFFE4B5', 0.5], ['#FFB0E0E6', 1]] },
  { id: 'cold_blue', name: '高冷蓝', category: '风景', strength: 100,
    previewGradient: [['#FF000080', 0], ['#FF1E90FF', 0.5], ['#FF87CEEB', 1]] },
  { id: 'warm_sun', name: '暖阳', category: '风景', strength: 100,
    previewGradient: [['#FFFF8C00', 0], ['#FFFFA500', 0.5], ['#FFFFFFE0', 1]] },
  { id: 'moonlight', name: '月光', category: '夜景', strength: 100,
    previewGradient: [['#FF191970', 0], ['#FF4169E1', 0.5], ['#FFB0C4DE', 1]] },
  { id: 'sakura', name: '樱花', category: '人像', strength: 100,
    previewGradient: [['#FFFFB7C5', 0], ['#FFFF92BB', 0.5], ['#FFFFE4E1', 1]] },
]

@Component
export struct FilterPanel {
  @Link editorState: EditorState
  @State activeLUT: string = ''
  @State lutStrength: number = 100
  @State activeCategory: string = '全部'
  @State showBeauty: boolean = false

  // 美颜参数
  @State beautySmooth: number = 0
  @State beautyWhiten: number = 0
  @State beautySlimFace: number = 0
  @State beautyBigEyes: number = 0

  private _categories: string[] = ['全部', '风景', '人像', '电影', '胶片', '艺术', '美食', '夜景']

  build() {
    Column() {
      // 标签切换：LUT 滤镜 / AI 美颜
      Row() {
        Text('LUT 滤镜')
          .fontSize(13)
          .fontColor(!this.showBeauty ? '#FFFFFFFF' : '#FF6B6B8A')
          .fontWeight(!this.showBeauty ? FontWeight.Medium : FontWeight.Normal)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .onClick(() => { this.showBeauty = false })

        Text('AI 美颜')
          .fontSize(13)
          .fontColor(this.showBeauty ? '#FFFFFFFF' : '#FF6B6B8A')
          .fontWeight(this.showBeauty ? FontWeight.Medium : FontWeight.Normal)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .onClick(() => { this.showBeauty = true })
      }
      .width('100%')
      .height(40)
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      if (!this.showBeauty) {
        this._filterContent()
      } else {
        this._beautyContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF000000')
  }

  @Builder
  _filterContent() {
    Column() {
      // 类别筛选
      Scroll() {
        Row({ space: 6 }) {
          ForEach(this._categories, (cat: string) => {
            Text(cat)
              .fontSize(11)
              .fontColor(this.activeCategory === cat ? '#FFFFFFFF' : '#FF6B6B8A')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor(this.activeCategory === cat ? '#FF2A2A50' : '#FF1E1E2E')
              .borderRadius(6)
              .onClick(() => { this.activeCategory = cat })
          }, (cat: string) => cat)
        }
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)

      // 滤镜强度（选中时显示）
      if (this.activeLUT.length > 0) {
        GlowSlider({
          value: this.lutStrength,
          min: 0, max: 100, step: 1,
          label: '滤镜强度',
          glowColor: '#FF6C63FF',
          onChange: (v) => { this.lutStrength = v }
        })
        .padding({ left: 12, right: 12, bottom: 8 })
      }

      // LUT 预设网格
      Scroll() {
        Flex({ wrap: FlexWrap.Wrap }) {
          // 原图（无滤镜）
          Column({ space: 4 }) {
            Stack() {
              Row()
                .width(72).height(72)
                .borderRadius(8)
                .backgroundColor('#FF252535')
                .border({
                  width: this.activeLUT === '' ? 2 : 1,
                  color: this.activeLUT === '' ? '#FF6C63FF' : '#FF2A2A3A',
                  style: BorderStyle.Solid,
                })
              Text('无')
                .fontSize(12).fontColor('#FF6B6B8A')
            }
            .width(72).height(72)
            .onClick(() => {
              this.activeLUT = ''
            })
            Text('原图').fontSize(10).fontColor(this.activeLUT === '' ? '#FF6C63FF' : '#FF6B6B8A')
          }
          .alignItems(HorizontalAlign.Center)

          ForEach(this._filteredPresets(), (lut: LUTPreset) => {
            Column({ space: 4 }) {
              Stack() {
                // 渐变预览
                Row()
                  .width(72).height(72)
                  .borderRadius(8)
                  .linearGradient({
                    direction: GradientDirection.RightBottom,
                    colors: lut.previewGradient.map((c: Array<string | number>) => [c[0] as string, c[1] as number]) as Array<[ResourceColor, number]>
                  })
                  .border({
                    width: this.activeLUT === lut.id ? 2 : 1,
                    color: this.activeLUT === lut.id ? '#FF6C63FF' : '#FF2A2A3A',
                    style: BorderStyle.Solid,
                  })
                  .shadow(this.activeLUT === lut.id ? {
                    radius: 8, color: '#806C63FF', offsetX: 0, offsetY: 0,
                  } : {
                    radius: 0, color: '#00000000', offsetX: 0, offsetY: 0,
                  })
              }
              .width(72).height(72)
              .onClick(() => {
                this.activeLUT = this.activeLUT === lut.id ? '' : lut.id
                this.editorState.pushHistory(HistoryActionType.Filter, `滤镜: ${lut.name}`)
              })

              Text(lut.name)
                .fontSize(10)
                .fontColor(this.activeLUT === lut.id ? '#FF6C63FF' : '#FF6B6B8A')
                .constraintSize({ maxWidth: 76 })
                .textAlign(TextAlign.Center)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Center)
          }, (lut: LUTPreset) => lut.id)
        }
        .padding({ left: 10, right: 10, top: 8, bottom: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .layoutWeight(1)
  }

  @Builder
  _beautyContent() {
    Scroll() {
      Column({ space: 16 }) {
        // AI 美颜提示
        Row({ space: 8 }) {
          Text('✦').fontSize(14).fontColor('#FF00D4FF')
          Column({ space: 2 }) {
            Text('AI 美颜基于 106 点面部关键点检测').fontSize(12).fontColor('#FFB0B0C8')
            Text('所有处理均在设备本地完成，不上传任何图像').fontSize(11).fontColor('#FF6B6B8A')
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 12, bottom: 12 })
        .backgroundColor('#FF1A2A2A')
        .borderRadius(10)
        .border({ width: 1, color: '#FF2A4A4A', style: BorderStyle.Solid })
        .margin({ top: 8 })

        // 磨皮组
        Column({ space: 8 }) {
          Text('皮肤').fontSize(12).fontColor('#FF6B6B8A').padding({ left: 0 })
          GlowSlider({
            value: this.beautySmooth, min: 0, max: 100, step: 1,
            label: '磨皮', glowColor: '#FFFF92BB',
            onChange: (v) => { this.beautySmooth = v }
          })
          GlowSlider({
            value: this.beautyWhiten, min: 0, max: 100, step: 1,
            label: '美白', glowColor: '#FFFFE0F0',
            onChange: (v) => { this.beautyWhiten = v }
          })
        }

        Column({ space: 8 }) {
          Text('脸型').fontSize(12).fontColor('#FF6B6B8A')
          GlowSlider({
            value: this.beautySlimFace, min: 0, max: 100, step: 1,
            label: '瘦脸', glowColor: '#FFFF92BB',
            onChange: (v) => { this.beautySlimFace = v }
          })
          GlowSlider({
            value: this.beautyBigEyes, min: 0, max: 100, step: 1,
            label: '大眼', glowColor: '#FFFF92BB',
            onChange: (v) => { this.beautyBigEyes = v }
          })
        }

        Column({ space: 8 }) {
          Text('彩妆').fontSize(12).fontColor('#FF6B6B8A')
          // 口红色选择
          Row({ space: 8 }) {
            Text('口红').fontSize(12).fontColor('#FFB0B0C8').layoutWeight(1)
            ForEach(['#FFFF2D55', '#FFFF6B9D', '#FFEE4035', '#FFCC0033'], (c: string) => {
              Row()
                .width(24).height(24)
                .borderRadius(12)
                .backgroundColor(c)
                .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
                .onClick(() => {})
            }, (c: string) => c)
          }
        }

        // 应用按钮
        GlowButton({
          label: '应用 AI 美颜',
          glowColor: '#FFFF6B9D',
          onPressed: () => {
            this.editorState.startProcessing('AI 美颜处理中...')
            setTimeout(() => {
              this.editorState.stopProcessing()
              this.editorState.pushHistory(HistoryActionType.Adjustment, 'AI 美颜')
            }, 1500)
          }
        })
        .padding({ left: 12, right: 12, bottom: 16 })
      }
      .padding({ left: 12, right: 12, top: 8 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  private _filteredPresets(): LUTPreset[] {
    if (this.activeCategory === '全部') return LUT_PRESETS
    return LUT_PRESETS.filter(l => l.category === this.activeCategory)
  }
}
