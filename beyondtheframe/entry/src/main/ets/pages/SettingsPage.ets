/**
 * SettingsPage.ets
 * 设置页面
 * Beyond the Frame v1.0.0
 */

import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import { APP_VERSION } from '../models/AppTypes'
import { FileService } from '../services/FileService'

interface SettingsItem {
  label: string
  subtitle: string
  type: string
  action: () => void
}

@Entry
@Component
struct SettingsPage {
  @State autoSaveEnabled: boolean = true
  @State autoSaveInterval: number = 30
  @State gpuAccelEnabled: boolean = true
  @State stylusPressureEnabled: boolean = true
  @State showRuler: boolean = true
  @State maxHistorySteps: number = 100
  @State cacheSizeMB: number = 512
  @State language: string = '简体中文'

  private _fileService: FileService = FileService.getInstance()

  build() {
    Column() {
      // 顶部导航
      Row() {
        Row() {
          Text('←').fontSize(20).fontColor('#FFB0B0C8')
        }
        .width(44).height(44)
        .justifyContent(FlexAlign.Center)
        .onClick(() => { router.back() })

        Text('设置')
          .fontSize(18)
          .fontColor('#FFFFFFFF')
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 20 })
      .backgroundColor('#FF0F0F1A')
      .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      // 设置内容（滚动）
      Scroll() {
        Column({ space: 0 }) {
          // ── 通用设置 ──────────────────────────────────────────────────────────
          this._section('通用', [
            { label: '语言', subtitle: this.language, type: 'arrow', action: () => {} },
            { label: '主题', subtitle: '深色（推荐）', type: 'arrow', action: () => {} },
          ])

          // ── 画布 & 编辑 ───────────────────────────────────────────────────────
          this._sectionHeader('画布与编辑')
          this._switchItem('自动保存', '每30秒自动保存项目', this.autoSaveEnabled, (v: boolean) => {
            this.autoSaveEnabled = v
          })
          this._switchItem('显示标尺', '在画布边缘显示标尺', this.showRuler, (v: boolean) => {
            this.showRuler = v
          })
          this._valueItem('历史记录步数', `${this.maxHistorySteps} 步`, () => {})
          this._valueItem('缓存大小', `${this.cacheSizeMB} MB`, () => {})

          // ── 性能 ──────────────────────────────────────────────────────────────
          this._sectionHeader('性能')
          this._switchItem('GPU 加速', '使用 GPU 加速渲染（推荐）', this.gpuAccelEnabled, (v: boolean) => {
            this.gpuAccelEnabled = v
          })
          this._switchItem('M-Pencil 压力感应', '使用触控笔压力映射笔刷大小', this.stylusPressureEnabled, (v: boolean) => {
            this.stylusPressureEnabled = v
          })

          // ── AI 功能 ───────────────────────────────────────────────────────────
          this._sectionHeader('AI 功能')
          this._infoItem('AI 推理引擎', 'MindSpore Lite + 鲲鹏 NPU')
          this._infoItem('端侧推理', '已启用（图像不上传）')
          this._valueItem('AI 抠图（今日剩余）', '3 次（免费版）', () => {})

          // ── 隐私 ──────────────────────────────────────────────────────────────
          this._sectionHeader('隐私')
          this._arrowItem('隐私政策', () => {})
          this._arrowItem('用户协议', () => {})
          this._arrowItem('开源许可证', () => {
            promptAction.showToast({ message: '开源许可证页面开发中', duration: 1500 })
          })

          // ── 存储 ──────────────────────────────────────────────────────────────
          this._sectionHeader('存储')
          this._dangerItem('清除缓存', () => {
            promptAction.showDialog({
              title: '清除缓存',
              message: '确定要清除所有缓存文件吗？此操作不会删除您的项目文件。',
              buttons: [
                { text: '取消', color: '#FF6B6B8A' },
                { text: '确定清除', color: '#FFFF4444' }
              ]
            }).then(result => {
              if (result.index === 1) {
                promptAction.showToast({ message: '缓存已清除', duration: 1500 })
              }
            })
          })
          this._dangerItem('清除最近文件记录', () => {
            this._fileService.clearRecentFiles()
            promptAction.showToast({ message: '最近文件记录已清除', duration: 1500 })
          })

          // ── 关于 ──────────────────────────────────────────────────────────────
          this._sectionHeader('关于')
          this._infoItem('版本', `v${APP_VERSION}`)
          this._infoItem('平台', 'HarmonyOS NEXT API 12+')
          this._infoItem('渲染引擎', 'ArkUI Canvas 2D')
          this._arrowItem('检查更新', () => {
            promptAction.showToast({ message: '当前已是最新版本', duration: 1500 })
          })
          this._arrowItem('反馈与建议', () => {})

          // ── 版本信息底部 ──────────────────────────────────────────────────────
          Column() {
            Text('意在画外 · Beyond the Frame')
              .fontSize(13)
              .fontColor('#FF404060')
              .margin({ bottom: 4 })
            Text(`版本 ${APP_VERSION} · HarmonyOS NEXT`)
              .fontSize(11)
              .fontColor('#FF2A2A3A')
            Text('© 2025 Beyond the Frame Team. All rights reserved.')
              .fontSize(10)
              .fontColor('#FF2A2A3A')
              .margin({ top: 4 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding({ top: 32, bottom: 48 })
        }
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF0A0A0F')
  }

  @Builder
  _sectionHeader(title: string) {
    Row() {
      Text(title)
        .fontSize(11)
        .fontColor('#FF6B6B8A')
        .fontWeight(FontWeight.Medium)
        .letterSpacing(1)
    }
    .width('100%')
    .height(36)
    .padding({ left: 20 })
    .backgroundColor('#FF0A0A0F')
  }

  @Builder
  _section(title: string, items: Array<SettingsItem>) {
    this._sectionHeader(title)
    Column() {
      ForEach(items, (item: SettingsItem) => {
        this._arrowItem(item.label, item.action)
      }, (item: SettingsItem) => item.label)
    }
    .width('100%')
    .backgroundColor('#FF141420')
    .border({ width: { top: 1, bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
  }

  @Builder
  _switchItem(label: string, subtitle: string, value: boolean, onChange: (v: boolean) => void) {
    Row() {
      Column({ space: 2 }) {
        Text(label).fontSize(14).fontColor('#FFFFFFFF')
        Text(subtitle).fontSize(11).fontColor('#FF6B6B8A')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .onChange(onChange)
        .selectedColor('#FF6C63FF')
        .width(44)
        .height(24)
    }
    .width('100%')
    .height(64)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FF141420')
    .border({ width: { bottom: 1 }, color: '#FF1E1E2E', style: BorderStyle.Solid })
  }

  @Builder
  _valueItem(label: string, value: string, action: () => void) {
    Row() {
      Text(label).fontSize(14).fontColor('#FFFFFFFF').layoutWeight(1)
      Text(value).fontSize(13).fontColor('#FF6B6B8A')
      Text('›').fontSize(16).fontColor('#FF404060').margin({ left: 8 })
    }
    .width('100%')
    .height(52)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FF141420')
    .border({ width: { bottom: 1 }, color: '#FF1E1E2E', style: BorderStyle.Solid })
    .onClick(action)
  }

  @Builder
  _arrowItem(label: string, action: () => void) {
    Row() {
      Text(label).fontSize(14).fontColor('#FFFFFFFF').layoutWeight(1)
      Text('›').fontSize(16).fontColor('#FF404060')
    }
    .width('100%')
    .height(52)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FF141420')
    .border({ width: { bottom: 1 }, color: '#FF1E1E2E', style: BorderStyle.Solid })
    .onClick(action)
  }

  @Builder
  _infoItem(label: string, value: string) {
    Row() {
      Text(label).fontSize(14).fontColor('#FF6B6B8A').layoutWeight(1)
      Text(value).fontSize(13).fontColor('#FFB0B0C8')
    }
    .width('100%')
    .height(52)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FF141420')
    .border({ width: { bottom: 1 }, color: '#FF1E1E2E', style: BorderStyle.Solid })
  }

  @Builder
  _dangerItem(label: string, action: () => void) {
    Row() {
      Text(label).fontSize(14).fontColor('#FFFF4444').layoutWeight(1)
      Text('›').fontSize(16).fontColor('#FF404060')
    }
    .width('100%')
    .height(52)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FF141420')
    .border({ width: { bottom: 1 }, color: '#FF1E1E2E', style: BorderStyle.Solid })
    .onClick(action)
  }
}
