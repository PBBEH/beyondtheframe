/**
 * NewCanvasDialog.ets
 * 新建画布对话框 - 手机自适应布局
 * Beyond the Frame v1.0.0
 */
import { ProjectModel } from '../../models/ProjectModel'
import { CanvasTemplate, CANVAS_TEMPLATES, ColorSpace, DEFAULT_DPI } from '../../models/AppTypes'
import { GlowButton } from '../common/GlowButton'
import mediaquery from '@ohos.mediaquery'
import { BP_SM } from '../../utils/BreakpointUtil'

@CustomDialog
export struct NewCanvasDialog {
  controller: CustomDialogController = new CustomDialogController({ builder: NewCanvasDialog() })

  @State selectedTemplate: CanvasTemplate | null = null
  @State customWidth: number = 1920
  @State customHeight: number = 1080
  @State dpi: number = DEFAULT_DPI
  @State colorSpace: ColorSpace = ColorSpace.SRGB
  @State projectName: string = '未命名'
  @State activeCategory: string = '移动端'
  @State _bp: string = 'md'

  onConfirm: (project: ProjectModel) => void = () => {}

  private _categories: string[] = ['移动端', '社交媒体', '印刷', '桌面', '自定义']
  private _smQuery: mediaquery.MediaQueryListener = mediaquery.matchMediaSync('(width < 600vp)')

  aboutToAppear(): void {
    this._bp = this._smQuery.matches ? BP_SM : 'md'
    this._smQuery.on('change', () => {
      this._bp = this._smQuery.matches ? BP_SM : 'md'
    })
  }

  aboutToDisappear(): void {
    this._smQuery.off('change')
  }

  build() {
    Column({ space: 0 }) {
      // 标题栏
      Row() {
        Text('新建画布')
          .fontSize(this._bp === BP_SM ? 16 : 18)
          .fontColor('#FFFFFFFF')
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)

        Text('✕')
          .fontSize(20)
          .fontColor('#FF6B6B8A')
          .width(36).height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => { this.controller.close() })
      }
      .width('100%')
      .height(this._bp === BP_SM ? 48 : 56)
      .padding({ left: this._bp === BP_SM ? 16 : 24, right: 16 })
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      // 手机：水平分类标签
      if (this._bp === BP_SM) {
        Scroll() {
          Row({ space: 0 }) {
            ForEach(this._categories, (cat: string) => {
              Text(cat)
                .fontSize(13)
                .fontColor(this.activeCategory === cat ? '#FFFFFFFF' : '#FF6B6B8A')
                .fontWeight(this.activeCategory === cat ? FontWeight.Medium : FontWeight.Normal)
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                .backgroundColor(this.activeCategory === cat ? '#FF1E1E2E' : '#00000000')
                .borderRadius(8)
                .border({
                  width: this.activeCategory === cat ? 1 : 0,
                  color: '#FF6C63FF',
                  style: BorderStyle.Solid,
                })
                .onClick(() => { this.activeCategory = cat })
            }, (cat: string) => cat)
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .height(44)
        .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
      }

      // 内容区
      if (this._bp === BP_SM) {
        // 手机：纯垂直布局
        this._buildPhoneContent()
      } else {
        // 平板/桌面：左侧分类 + 右侧内容
        this._buildDesktopContent()
      }

      // 底部操作按钮
      Row({ space: 12 }) {
        GlowButton({
          label: '取消',
          outlined: true,
          small: this._bp === BP_SM,
          onPressed: () => { this.controller.close() }
        })
        GlowButton({
          label: '创建画布',
          glowColor: '#FF6C63FF',
          small: this._bp === BP_SM,
          onPressed: () => {
            const project = new ProjectModel(this.customWidth, this.customHeight, this.projectName)
            project.canvas.dpi = this.dpi
            project.canvas.colorSpace = this.colorSpace
            this.onConfirm(project)
            this.controller.close()
          }
        })
      }
      .width('100%')
      .height(this._bp === BP_SM ? 52 : 64)
      .padding({ left: this._bp === BP_SM ? 16 : 24, right: this._bp === BP_SM ? 16 : 24 })
      .justifyContent(FlexAlign.End)
      .alignItems(VerticalAlign.Center)
      .border({ width: { top: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
    }
    .constraintSize({ maxWidth: this._bp === BP_SM ? 360 : 580, minWidth: this._bp === BP_SM ? 280 : 320 })
    .width(this._bp === BP_SM ? '95%' : '92%')
    .constraintSize({ maxHeight: this._bp === BP_SM ? '90%' : 520 })
    .backgroundColor('#FF080812')
    .borderRadius(this._bp === BP_SM ? 16 : 20)
    .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 40, color: '#996C63FF', offsetX: 0, offsetY: 0 })
    .clip(true)
  }

  // ─── 手机内容区 ─────────────────────────────────────────────────────────────
  @Builder
  _buildPhoneContent() {
    Scroll() {
      Column({ space: 12 }) {
        // 模板网格 (2列)
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceAround }) {
          ForEach(this._filteredTemplates(), (tmpl: CanvasTemplate) => {
            TemplateCard({
              template: tmpl,
              isSelected: this.selectedTemplate?.name === tmpl.name,
              compact: true,
              onSelect: () => {
                this.selectedTemplate = tmpl
                if (tmpl.name !== '自定义') {
                  this.customWidth = tmpl.width
                  this.customHeight = tmpl.height
                  this.dpi = tmpl.dpi
                  this.colorSpace = tmpl.colorSpace
                }
              }
            })
          }, (t: CanvasTemplate) => t.name)
        }
        .padding({ left: 8, right: 8, top: 12 })

        // 设置区域
        this._buildSettings()
      }
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  // ─── 平板/桌面内容区 ─────────────────────────────────────────────────────────
  @Builder
  _buildDesktopContent() {
    Row({ space: 0 }) {
      // 左侧分类
      Column() {
        ForEach(this._categories, (cat: string) => {
          Row() {
            Text(cat)
              .fontSize(13)
              .fontColor(this.activeCategory === cat ? '#FFFFFFFF' : '#FF6B6B8A')
              .fontWeight(this.activeCategory === cat ? FontWeight.Medium : FontWeight.Normal)
              .layoutWeight(1)
            if (this.activeCategory === cat) {
              Row().width(3).height(16).borderRadius(1.5).backgroundColor('#FF6C63FF')
            }
          }
          .width('100%')
          .height(40)
          .padding({ left: 16, right: 12 })
          .backgroundColor(this.activeCategory === cat ? '#FF1E1E2E' : '#00000000')
          .onClick(() => { this.activeCategory = cat })
        }, (cat: string) => cat)
      }
      .width(100)
      .height('100%')
      .backgroundColor('#FF060610')
      .border({ width: { right: 1 }, color: '#FF2A2A4A', style: BorderStyle.Solid })

      // 右侧内容
      Scroll() {
        Column({ space: 16 }) {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceAround }) {
            ForEach(this._filteredTemplates(), (tmpl: CanvasTemplate) => {
              TemplateCard({
                template: tmpl,
                isSelected: this.selectedTemplate?.name === tmpl.name,
                onSelect: () => {
                  this.selectedTemplate = tmpl
                  if (tmpl.name !== '自定义') {
                    this.customWidth = tmpl.width
                    this.customHeight = tmpl.height
                    this.dpi = tmpl.dpi
                    this.colorSpace = tmpl.colorSpace
                  }
                }
              })
            }, (t: CanvasTemplate) => t.name)
          }
          .padding({ left: 16, right: 16, top: 16 })

          this._buildSettings()
        }
      }
      .layoutWeight(1)
      .height('100%')
    }
    .layoutWeight(1)
  }

  // ─── 通用设置区域 ───────────────────────────────────────────────────────────
  @Builder
  _buildSettings() {
    Column({ space: 12 }) {
      Text('画布设置')
        .fontSize(13)
        .fontColor('#FF6B6B8A')
        .width('100%')
        .padding({ left: 16 })

      // 项目名称
      Column({ space: 4 }) {
        Text('项目名称').fontSize(12).fontColor('#FF6B6B8A').padding({ left: 16 })
        TextInput({ text: this.projectName })
          .fontSize(14)
          .fontColor('#FFFFFFFF')
          .backgroundColor('#FF1E1E2E')
          .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
          .borderRadius(8)
          .height(40)
          .padding({ left: 12, right: 12 })
          .margin({ left: 16, right: 16 })
          .onChange((v: string) => { this.projectName = v })
      }

      // 宽高
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text('宽度 (px)').fontSize(12).fontColor('#FF6B6B8A')
          TextInput({ text: `${this.customWidth}` })
            .fontSize(14)
            .fontColor('#FFFFFFFF')
            .backgroundColor('#FF1E1E2E')
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .borderRadius(8)
            .height(40)
            .type(InputType.Number)
            .onChange((v: string) => {
              const n = parseInt(v)
              if (!isNaN(n) && n > 0 && n <= 32768) this.customWidth = n
            })
        }
        .layoutWeight(1)

        Column({ space: 4 }) {
          Text('高度 (px)').fontSize(12).fontColor('#FF6B6B8A')
          TextInput({ text: `${this.customHeight}` })
            .fontSize(14)
            .fontColor('#FFFFFFFF')
            .backgroundColor('#FF1E1E2E')
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .borderRadius(8)
            .height(40)
            .type(InputType.Number)
            .onChange((v: string) => {
              const n = parseInt(v)
              if (!isNaN(n) && n > 0 && n <= 32768) this.customHeight = n
            })
        }
        .layoutWeight(1)
      }
      .padding({ left: 16, right: 16 })

      // DPI + 颜色空间
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text('DPI').fontSize(12).fontColor('#FF6B6B8A')
          TextInput({ text: `${this.dpi}` })
            .fontSize(14)
            .fontColor('#FFFFFFFF')
            .backgroundColor('#FF1E1E2E')
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .borderRadius(8)
            .height(40)
            .type(InputType.Number)
            .onChange((v: string) => {
              const n = parseInt(v)
              if (!isNaN(n) && n >= 72 && n <= 600) this.dpi = n
            })
        }
        .layoutWeight(1)

        Column({ space: 4 }) {
          Text('颜色空间').fontSize(12).fontColor('#FF6B6B8A')
          Select([
            { value: 'sRGB' },
            { value: 'Display P3' },
            { value: 'Adobe RGB' },
          ])
            .selected(0)
            .value(this.colorSpace)
            .font({ size: 13 })
            .fontColor('#FFFFFFFF')
            .selectedOptionFontColor('#FF6C63FF')
            .optionBgColor('#FF1E1E2E')
            .backgroundColor('#FF1E1E2E')
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
            .borderRadius(8)
            .height(40)
            .onSelect((index: number) => {
              const spaces = [ColorSpace.SRGB, ColorSpace.P3, ColorSpace.AdobeRGB]
              this.colorSpace = spaces[index]
            })
        }
        .layoutWeight(1)
      }
      .padding({ left: 16, right: 16 })

      // 预估大小
      Row() {
        Text('预估大小: ')
          .fontSize(12).fontColor('#FF6B6B8A')
        Text(this._estimateSize())
          .fontSize(12).fontColor('#FFB0B0C8')
      }
      .padding({ left: 16, bottom: 16 })
    }
  }

  private _filteredTemplates(): CanvasTemplate[] {
    return CANVAS_TEMPLATES.filter(t => t.category === this.activeCategory || this.activeCategory === '自定义')
  }

  private _estimateSize(): string {
    const bytes = this.customWidth * this.customHeight * 4
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(0)} KB`
    if (bytes < 1024 * 1024 * 1024) return `${(bytes / 1024 / 1024).toFixed(1)} MB`
    return `${(bytes / 1024 / 1024 / 1024).toFixed(2)} GB`
  }
}

@Component
struct TemplateCard {
  @Prop template: CanvasTemplate = CANVAS_TEMPLATES[0]
  @Prop isSelected: boolean = false
  @Prop compact: boolean = false
  onSelect: () => void = () => {}

  build() {
    Column({ space: this.compact ? 4 : 6 }) {
      // 预览区域
      Stack() {
        Row()
          .width(this._thumbW())
          .height(this._thumbH())
          .borderRadius(4)
          .backgroundColor('#FF252535')
          .border({
            width: this.isSelected ? 0 : 1,
            color: '#FF2A2A3A', style: BorderStyle.Solid,
          })
          .shadow(this.isSelected ? {
            radius: 8, color: '#806C63FF', offsetX: 0, offsetY: 0,
          } : {
            radius: 0, color: '#00000000', offsetX: 0, offsetY: 0,
          })
      }
      .width(this.compact ? 64 : 76)
      .height(this.compact ? 56 : 70)
      .alignContent(Alignment.Center)
      .backgroundColor(this.isSelected ? '#FF1E1E3A' : '#00000000')
      .borderRadius(8)
      .border({
        width: this.isSelected ? 2 : 1,
        color: this.isSelected ? '#FF6C63FF' : '#FF2A2A3A',
        style: BorderStyle.Solid,
      })

      Text(this.template.name)
        .fontSize(this.compact ? 10 : 11)
        .fontColor(this.isSelected ? '#FF6C63FF' : '#FFB0B0C8')
        .constraintSize({ maxWidth: this.compact ? 68 : 80 })
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(`${this.template.width}×${this.template.height}`)
        .fontSize(9)
        .fontColor('#FF6B6B8A')
    }
    .width(this.compact ? 72 : 80)
    .alignItems(HorizontalAlign.Center)
    .onClick(this.onSelect)
  }

  private _thumbW(): number {
    const ratio = this.template.width / this.template.height
    const maxDim = this.compact ? 48 : 60
    if (ratio >= 1) return maxDim
    return Math.round(maxDim * ratio)
  }

  private _thumbH(): number {
    const ratio = this.template.width / this.template.height
    const maxDim = this.compact ? 48 : 60
    if (ratio < 1) return maxDim
    return Math.round(maxDim / ratio)
  }
}
