/**
 * BrushPanel.ets
 * 笔刷设置面板
 * Beyond the Frame v1.0.0
 */
import { EditorState } from '../../viewmodel/EditorState'
import { BrushPreset, BrushCategory, createBuiltinBrushes } from '../../models/BrushModel'
import { GlowSlider } from '../common/GlowSlider'
import { GlassPanel, CollapsibleSection } from '../common/GlassPanel'

interface BrushCatItem {
  cat: BrushCategory;
  label: string;
}

@Component
export struct BrushPanel {
  @Link editorState: EditorState
  @State activeCategory: BrushCategory = BrushCategory.Basic
  @State previewCanvasCtx: CanvasRenderingContext2D | null = null

  private _previewSettings: RenderingContextSettings = new RenderingContextSettings(true)

  build() {
    Column() {
      // 笔刷类别选择
      Scroll() {
        Row({ space: 4 }) {
          ForEach([
            { cat: BrushCategory.Basic,   label: '基础' },
            { cat: BrushCategory.Ink,     label: '水墨' },
            { cat: BrushCategory.Wet,     label: '水彩' },
            { cat: BrushCategory.Texture, label: '纹理' },
            { cat: BrushCategory.Scatter, label: '散布' },
            { cat: BrushCategory.Special, label: '特效' },
            { cat: BrushCategory.Custom,  label: '自定义' },
          ], (item: BrushCatItem) => {
            Text(item.label)
              .fontSize(11)
              .fontColor(this.activeCategory === item.cat ? '#FFFFFFFF' : '#FF6B6B8A')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor(this.activeCategory === item.cat ? '#FF2A2A50' : '#FF1E1E2E')
              .borderRadius(6)
              .onClick(() => { this.activeCategory = item.cat })
          }, (item: BrushCatItem) => item.cat)
        }
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      // 笔刷预设网格
      Scroll() {
        Column({ space: 8 }) {
          // 笔刷网格
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceAround }) {
            ForEach(
              this._filteredBrushes(),
              (brush: BrushPreset) => {
                BrushPresetItem({
                  preset: brush,
                  isActive: this.editorState.tool.brush.id === brush.id,
                  onSelect: () => {
                    this.editorState.tool.brush = brush
                  }
                })
              },
              (brush: BrushPreset) => brush.id
            )
          }
          .padding({ left: 8, right: 8 })

          // 当前笔刷预览 + 参数
          Column({ space: 0 }) {
            // 笔刷预览
            Canvas(this.previewCanvasCtx!)
              .width('100%')
              .height(60)
              .backgroundColor('#FF1E1E2E')
              .borderRadius(8)
              .onReady(() => { this._renderBrushPreview() })
              .margin({ bottom: 8 })

            // 基础参数
            CollapsibleSection({ title: '基础参数', defaultExpanded: true }) {
              Column({ space: 8 }) {
                GlowSlider({
                  value: this.editorState.tool.brush.size,
                  min: 1, max: 500, step: 1,
                  label: '大小', glowColor: '#FF6C63FF',
                  onChange: (v) => { this.editorState.tool.brush.size = v }
                })
                GlowSlider({
                  value: this.editorState.tool.brush.hardness * 100,
                  min: 0, max: 100, step: 1,
                  label: '硬度', glowColor: '#FF6C63FF',
                  onChange: (v) => { this.editorState.tool.brush.hardness = v / 100 }
                })
                GlowSlider({
                  value: this.editorState.tool.brush.opacity * 100,
                  min: 1, max: 100, step: 1,
                  label: '不透明度', glowColor: '#FF6C63FF',
                  onChange: (v) => { this.editorState.tool.brush.opacity = v / 100 }
                })
                GlowSlider({
                  value: this.editorState.tool.brush.flow * 100,
                  min: 1, max: 100, step: 1,
                  label: '流量', glowColor: '#FF00D4FF',
                  onChange: (v) => { this.editorState.tool.brush.flow = v / 100 }
                })
                GlowSlider({
                  value: this.editorState.tool.brush.spacing * 100,
                  min: 1, max: 500, step: 1,
                  label: '间距', glowColor: '#FF6B6B8A',
                  onChange: (v) => { this.editorState.tool.brush.spacing = v / 100 }
                })
              }
            }

            CollapsibleSection({ title: '形状参数', defaultExpanded: false }) {
              Column({ space: 8 }) {
                GlowSlider({
                  value: this.editorState.tool.brush.angle,
                  min: 0, max: 360, step: 1,
                  label: '角度', glowColor: '#FFFFD700',
                  onChange: (v) => { this.editorState.tool.brush.angle = v }
                })
                GlowSlider({
                  value: this.editorState.tool.brush.roundness * 100,
                  min: 1, max: 100, step: 1,
                  label: '圆度', glowColor: '#FFFFD700',
                  onChange: (v) => { this.editorState.tool.brush.roundness = v / 100 }
                })
              }
            }

            CollapsibleSection({ title: '散布参数', defaultExpanded: false }) {
              Column({ space: 8 }) {
                GlowSlider({
                  value: this.editorState.tool.brush.scatter,
                  min: 0, max: 1000, step: 10,
                  label: '散布', glowColor: '#FFFF6B9D',
                  onChange: (v) => { this.editorState.tool.brush.scatter = v }
                })
                GlowSlider({
                  value: this.editorState.tool.brush.scatterCount,
                  min: 1, max: 16, step: 1,
                  label: '数量', glowColor: '#FFFF6B9D',
                  onChange: (v) => { this.editorState.tool.brush.scatterCount = v }
                })
              }
            }

            // 笔墨意境
            CollapsibleSection({ title: '笔墨意境', defaultExpanded: false }) {
              Column({ space: 8 }) {
                Row() {
                  Text('启用').fontSize(12).fontColor('#FFB0B0C8').layoutWeight(1)
                  Toggle({ type: ToggleType.Switch, isOn: this.editorState.tool.brush.inkAesthetic.enabled })
                    .onChange((v) => {
                      this.editorState.tool.brush.inkAesthetic.enabled = v
                    })
                    .width(40).height(22)
                }
                if (this.editorState.tool.brush.inkAesthetic.enabled) {
                  GlowSlider({
                    value: this.editorState.tool.brush.inkAesthetic.inkDiffusion * 100,
                    min: 0, max: 100, step: 1,
                    label: '墨水扩散', glowColor: '#FF6B6B8A',
                    onChange: (v) => { this.editorState.tool.brush.inkAesthetic.inkDiffusion = v / 100 }
                  })
                  GlowSlider({
                    value: this.editorState.tool.brush.inkAesthetic.inkConcentration * 100,
                    min: 0, max: 100, step: 1,
                    label: '墨水浓度', glowColor: '#FF6B6B8A',
                    onChange: (v) => { this.editorState.tool.brush.inkAesthetic.inkConcentration = v / 100 }
                  })
                  GlowSlider({
                    value: this.editorState.tool.brush.inkAesthetic.wetness * 100,
                    min: 0, max: 100, step: 1,
                    label: '湿润度', glowColor: '#FF00D4FF',
                    onChange: (v) => { this.editorState.tool.brush.inkAesthetic.wetness = v / 100 }
                  })
                }
              }
            }
          }
          .padding({ left: 8, right: 8, top: 8 })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF000000')
  }

  private _filteredBrushes(): BrushPreset[] {
    const allBrushes = [
      ...this.editorState.tool.builtinBrushes,
      ...this.editorState.tool.customBrushes
    ]
    if (this.activeCategory === BrushCategory.Custom) {
      return this.editorState.tool.customBrushes
    }
    return allBrushes.filter(b => b.category === this.activeCategory)
  }

  private _renderBrushPreview(): void {
    if (!this.previewCanvasCtx) return
    const ctx = this.previewCanvasCtx
    const w = 256
    const h = 60
    ctx.clearRect(0, 0, w, h)
    ctx.fillStyle = '#FF1E1E2E'
    ctx.fillRect(0, 0, w, h)

    // 绘制示例描边
    const brush = this.editorState.tool.brush
    ctx.save()
    ctx.globalAlpha = brush.opacity
    ctx.fillStyle = '#FFFFFFFF'
    const y = h / 2
    const steps = 20
    for (let i = 0; i <= steps; i++) {
      const t = i / steps
      const x = 20 + t * (w - 40)
      const size = brush.size * (0.5 + 0.5 * Math.sin(t * Math.PI))
      const r = Math.max(1, Math.min(size / 4, 20))
      ctx.beginPath()
      ctx.arc(x, y, r, 0, Math.PI * 2)
      ctx.fill()
    }
    ctx.restore()
  }
}

@Component
struct BrushPresetItem {
  @Prop preset: BrushPreset = new BrushPreset()
  @Prop isActive: boolean = false
  onSelect: () => void = () => {}
  @State pressed: boolean = false

  build() {
    Column({ space: 4 }) {
      Stack() {
        Row()
          .width(56)
          .height(56)
          .borderRadius(10)
          .backgroundColor(this.isActive ? '#FF2A2A50' : '#FF1E1E2E')
          .border({
            width: this.isActive ? 2 : 1,
            color: this.isActive ? '#FF6C63FF' : '#FF2A2A3A',
            style: BorderStyle.Solid,
          })
          .shadow(this.isActive ? {
            radius: 8, color: '#806C63FF', offsetX: 0, offsetY: 0,
          } : {
            radius: 0, color: '#00000000', offsetX: 0, offsetY: 0,
          })

        // 笔刷预览（简化：用圆圈表示）
        Circle()
          .width(Math.min(40, Math.max(8, this.preset.size / 3)))
          .height(Math.min(40, Math.max(8, this.preset.size / 3)))
          .fill(this.isActive ? '#FF6C63FF' : '#FF606080')
          .opacity(this.preset.hardness)
      }
      .width(56)
      .height(56)

      Text(this.preset.name)
        .fontSize(10)
        .fontColor(this.isActive ? '#FF6C63FF' : '#FF6B6B8A')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .constraintSize({ maxWidth: 60 })
        .textAlign(TextAlign.Center)
    }
    .width(64)
    .alignItems(HorizontalAlign.Center)
    .scale({ x: this.pressed ? 0.92 : 1.0, y: this.pressed ? 0.92 : 1.0 })
    .animation({ duration: 80 })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true
      } else if (event.type === TouchType.Up) {
        this.pressed = false
        this.onSelect()
      } else if (event.type === TouchType.Cancel) {
        this.pressed = false
      }
    })
  }
}
