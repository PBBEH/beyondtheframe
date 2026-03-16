/**
 * ExportDialog.ets
 * 导出对话框
 * Beyond the Frame v1.0.0
 */

import { ExportConfig, ExportFormat, ColorSpace } from '../../models/AppTypes'
import { GlowButton } from '../common/GlowButton'
import { GlowSlider } from '../common/GlowSlider'

interface FormatInfo {
  id: ExportFormat;
  label: string;
  ext: string;
  supportsAlpha: boolean;
  supportsQuality: boolean;
}

@CustomDialog
export struct ExportDialog {
  controller: CustomDialogController = new CustomDialogController({ builder: ExportDialog() })

  @Prop canvasWidth: number = 1920
  @Prop canvasHeight: number = 1080

  @State activeFormat: ExportFormat = ExportFormat.PNG
  @State quality: number = 90
  @State exportScale: number = 1
  @State includeAlpha: boolean = true
  @State trimTransparent: boolean = false
  @State dpi: number = 72
  @State fileName: string = '导出图像'
  @State batchExport: boolean = false

  onExport: (config: ExportConfig, fileName: string) => void = () => {}

  private _formats: Array<FormatInfo> = [
    { id: ExportFormat.PNG,  label: 'PNG',  ext: '.png',  supportsAlpha: true,  supportsQuality: false },
    { id: ExportFormat.JPEG, label: 'JPEG', ext: '.jpg',  supportsAlpha: false, supportsQuality: true  },
    { id: ExportFormat.WEBP, label: 'WebP', ext: '.webp', supportsAlpha: true,  supportsQuality: true  },
    { id: ExportFormat.HEIF, label: 'HEIF', ext: '.heif', supportsAlpha: true,  supportsQuality: true  },
    { id: ExportFormat.TIFF, label: 'TIFF', ext: '.tiff', supportsAlpha: true,  supportsQuality: false },
    { id: ExportFormat.BTF,  label: 'BTF 项目', ext: '.btf', supportsAlpha: true, supportsQuality: false },
  ]

  build() {
    Column({ space: 0 }) {
      // 标题栏
      Row() {
        Text('导出图像')
          .fontSize(18)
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
      .height(56)
      .padding({ left: 24, right: 16 })
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      Row({ space: 0 }) {
        // 格式选择（左侧）
        Column() {
          Text('格式').fontSize(11).fontColor('#FF6B6B8A').padding({ left: 12, top: 12, bottom: 8 })
          ForEach(this._formats, (fmt: FormatInfo) => {
            Row() {
              Text(fmt.label)
                .fontSize(13)
                .fontColor(this.activeFormat === fmt.id ? '#FFFFFFFF' : '#FF6B6B8A')
                .fontWeight(this.activeFormat === fmt.id ? FontWeight.Medium : FontWeight.Normal)
                .layoutWeight(1)
              if (this.activeFormat === fmt.id) {
                Row().width(3).height(16).borderRadius(1.5).backgroundColor('#FF6C63FF')
              }
            }
            .width('100%')
            .height(40)
            .padding({ left: 12, right: 12 })
            .backgroundColor(this.activeFormat === fmt.id ? '#FF1E1E2E' : '#00000000')
            .onClick(() => {
              this.activeFormat = fmt.id
              if (fmt.id === ExportFormat.JPEG) {
                this.includeAlpha = false
              }
            })
          }, (f: FormatInfo) => f.id)
        }
        .width(120)
        .height('100%')
        .backgroundColor('#FF060610')
        .border({ width: { right: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

        // 右侧设置
        Scroll() {
          Column({ space: 16 }) {
            // 预览
            Column({ space: 8 }) {
              // 输出尺寸预览
              Row({ space: 8 }) {
                Column() {
                  Stack() {
                    Row()
                      .width(this._prevW())
                      .height(this._prevH())
                      .backgroundColor('#FF252535')
                      .borderRadius(4)
                  }
                  .width(80)
                  .height(60)
                  .alignContent(Alignment.Center)
                }

                Column({ space: 4 }) {
                  Row({ space: 4 }) {
                    Text('尺寸:').fontSize(12).fontColor('#FF6B6B8A')
                    Text(`${Math.round(this.canvasWidth * this.exportScale)} × ${Math.round(this.canvasHeight * this.exportScale)} px`)
                      .fontSize(12).fontColor('#FFFFFFFF')
                  }
                  Row({ space: 4 }) {
                    Text('格式:').fontSize(12).fontColor('#FF6B6B8A')
                    Text(this._currentFmt()?.label ?? '')
                      .fontSize(12).fontColor('#FFFFFFFF')
                  }
                  Row({ space: 4 }) {
                    Text('估算:').fontSize(12).fontColor('#FF6B6B8A')
                    Text(this._estimateSize())
                      .fontSize(12).fontColor('#FFFFFFFF')
                  }
                }
                .alignItems(HorizontalAlign.Start)
              }
            }
            .padding({ left: 16, right: 16, top: 16 })

            // 文件名
            Column({ space: 4 }) {
              Text('文件名').fontSize(12).fontColor('#FF6B6B8A').padding({ left: 16 })
              Row() {
                TextInput({ text: this.fileName })
                  .fontSize(14)
                  .fontColor('#FFFFFFFF')
                  .backgroundColor('#FF1E1E2E')
                  .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
                  .borderRadius(8)
                  .height(40)
                  .layoutWeight(1)
                  .onChange((v: string) => { this.fileName = v })
                Text(this._currentFmt()?.ext ?? '.png')
                  .fontSize(13).fontColor('#FF6B6B8A').margin({ left: 4 })
              }
              .padding({ left: 16, right: 16 })
            }

            // 缩放倍率
            Column({ space: 4 }) {
              Row() {
                Text('导出倍率').fontSize(12).fontColor('#FF6B6B8A').layoutWeight(1)
                ForEach([1, 2, 3, 4], (s: number) => {
                  Text(`${s}×`)
                    .fontSize(12)
                    .fontColor(this.exportScale === s ? '#FF6C63FF' : '#FF6B6B8A')
                    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                    .backgroundColor(this.exportScale === s ? '#FF2A2A50' : '#FF1E1E2E')
                    .borderRadius(6)
                    .border({
                      width: 1,
                      color: this.exportScale === s ? '#FF6C63FF' : '#FF2A2A3A',
                      style: BorderStyle.Solid,
                    })
                    .onClick(() => { this.exportScale = s })
                }, (s: number) => s.toString())
              }
              .padding({ left: 16, right: 16 })
            }

            // 品质（仅 JPEG/WebP/HEIF）
            if (this._currentFmt()?.supportsQuality ?? false) {
              GlowSlider({
                value: this.quality,
                min: 1, max: 100, step: 1,
                label: '品质',
                glowColor: '#FF6C63FF',
                onChange: (v) => { this.quality = v }
              })
              .padding({ left: 16, right: 16 })
            }

            // Alpha 通道（PNG/WebP/HEIF/TIFF）
            if (this._currentFmt()?.supportsAlpha ?? false) {
              Row() {
                Column({ space: 2 }) {
                  Text('包含透明通道 (Alpha)').fontSize(13).fontColor('#FFB0B0C8')
                  Text('关闭后透明区域将以白色填充').fontSize(11).fontColor('#FF6B6B8A')
                }
                .layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: this.includeAlpha })
                  .onChange((v) => { this.includeAlpha = v })
                  .width(44).height(24)
              }
              .padding({ left: 16, right: 16 })
            }

            // 裁剪透明区域
            Row() {
              Column({ space: 2 }) {
                Text('裁剪透明边缘').fontSize(13).fontColor('#FFB0B0C8')
                Text('自动裁剪四边的透明区域').fontSize(11).fontColor('#FF6B6B8A')
              }
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.trimTransparent })
                .onChange((v) => { this.trimTransparent = v })
                .width(44).height(24)
            }
            .padding({ left: 16, right: 16 })

            // DPI
            Column({ space: 4 }) {
              Text('分辨率 (DPI)').fontSize(12).fontColor('#FF6B6B8A').padding({ left: 16 })
              Row({ space: 8 }) {
                ForEach([72, 96, 150, 300, 600], (d: number) => {
                  Text(`${d}`)
                    .fontSize(12)
                    .fontColor(this.dpi === d ? '#FF6C63FF' : '#FF6B6B8A')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor(this.dpi === d ? '#FF2A2A50' : '#FF1E1E2E')
                    .borderRadius(6)
                    .border({
                      width: 1,
                      color: this.dpi === d ? '#FF6C63FF' : '#FF2A2A3A',
                      style: BorderStyle.Solid,
                    })
                    .onClick(() => { this.dpi = d })
                }, (d: number) => d.toString())
              }
              .padding({ left: 16, right: 16 })
            }
          }
          .padding({ bottom: 16 })
        }
        .layoutWeight(1)
        .height('100%')
      }
      .layoutWeight(1)

      // 底部按钮
      Row({ space: 12 }) {
        GlowButton({ label: '取消', outlined: true, onPressed: () => { this.controller.close() } })
        GlowButton({
          label: '导出',
          glowColor: '#FFFF6B9D',
          onPressed: () => {
            const config: ExportConfig = {
              format: this.activeFormat,
              quality: this.quality,
              scale: this.exportScale,
              includeAlpha: this.includeAlpha,
              colorSpace: ColorSpace.SRGB,
              dpi: this.dpi,
              trimTransparent: this.trimTransparent,
            }
            this.onExport(config, this.fileName)
            this.controller.close()
          }
        })
      }
      .width('100%')
      .height(64)
      .padding({ left: 24, right: 24 })
      .justifyContent(FlexAlign.End)
      .alignItems(VerticalAlign.Center)
      .border({ width: { top: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
    }
    .constraintSize({ maxWidth: 560, minWidth: 320 })
    .width('92%')
    .height(500)
    .backgroundColor('#FF080812')
    .borderRadius(20)
    .border({ width: 1.5, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 40, color: '#996C63FF', offsetX: 0, offsetY: 0 })
    .clip(true)
  }

  private _currentFmt() {
    return this._formats.find(f => f.id === this.activeFormat) ?? null
  }

  private _prevW(): number {
    const ratio = this.canvasWidth / this.canvasHeight
    return ratio >= 1 ? 60 : Math.round(60 * ratio)
  }

  private _prevH(): number {
    const ratio = this.canvasWidth / this.canvasHeight
    return ratio < 1 ? 60 : Math.round(60 / ratio)
  }

  private _estimateSize(): string {
    const w = Math.round(this.canvasWidth * this.exportScale)
    const h = Math.round(this.canvasHeight * this.exportScale)
    let bytes = w * h * 4
    if (this.activeFormat === ExportFormat.JPEG || this.activeFormat === ExportFormat.WEBP) {
      bytes = Math.round(bytes * (this.quality / 100) * 0.15)
    } else if (this.activeFormat === ExportFormat.PNG) {
      bytes = Math.round(bytes * 0.4)
    }
    if (bytes < 1024 * 1024) return `~${(bytes / 1024).toFixed(0)} KB`
    return `~${(bytes / 1024 / 1024).toFixed(1)} MB`
  }
}
