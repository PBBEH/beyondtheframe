/**
 * SplashPage.ets
 * 启动画面 - HarmonyOS Glow Effect 开场动画
 * Beyond the Frame v1.0.0
 */

import router from '@ohos.router'
import { APP_VERSION } from '../models/AppTypes'
import { initEditorState } from '../viewmodel/EditorState'
import { AIService } from '../services/AIService'

@Entry
@Component
struct SplashPage {
  @State logoOpacity: number = 0
  @State logoScale: number = 0.7
  @State titleOpacity: number = 0
  @State taglineOpacity: number = 0
  @State glowOpacity: number = 0
  @State progressWidth: number = 0
  @State loadingText: string = '初始化...'

  private _ctxSettings: RenderingContextSettings = new RenderingContextSettings(true)
  private _glowCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this._ctxSettings)

  aboutToAppear(): void {
    // 初始化全局编辑器状态
    initEditorState()
    this._startAnimation()
  }

  private _startAnimation(): void {
    // 阶段1：logo 淡入 + 缩放
    setTimeout(() => {
      animateTo({
        duration: 600,
        curve: Curve.EaseOut,
        onFinish: () => {
          // 阶段2：标题淡入
          animateTo({ duration: 400, curve: Curve.EaseOut }, () => {
            this.titleOpacity = 1
          })
          setTimeout(() => {
            // 阶段3：标语淡入
            animateTo({ duration: 400, curve: Curve.EaseOut }, () => {
              this.taglineOpacity = 1
            })
            // 阶段4：开始加载
            setTimeout(() => { this._startLoading() }, 300)
          }, 200)
        }
      }, () => {
        this.logoOpacity = 1
        this.logoScale = 1.0
        this.glowOpacity = 0.6
      })
    }, 200)
  }

  private _startLoading(): void {
    const steps: Array<[string, number]> = [
      ['正在加载渲染引擎...', 200],
      ['正在初始化颜色系统...', 150],
      ['正在加载笔刷库...', 200],
      ['正在准备 AI 模型...', 300],
      ['准备就绪！', 100],
    ]

    let delay = 0
    steps.forEach((step: [string, number], idx: number) => {
      const msg = step[0]
      const wait = step[1]
      delay += wait
      setTimeout(() => {
        this.loadingText = msg
        animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
          this.progressWidth = ((idx + 1) / steps.length) * 100
        })
        if (idx === steps.length - 1) {
          // 加载完成，跳转首页
          setTimeout(() => {
            animateTo({ duration: 500, curve: Curve.EaseIn }, () => {
              this.logoOpacity = 0
              this.titleOpacity = 0
              this.taglineOpacity = 0
            })
            setTimeout(() => {
              router.replaceUrl({ url: 'pages/HomePage' })
            }, 500)
          }, 400)
        }
      }, delay)
    })

    // 异步加载 AI 模型
    AIService.getInstance().loadModels()
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // 深空背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#FF0A0A0F')

      // 光晕背景效果
      Canvas(this._glowCtx)
        .width('100%')
        .height('100%')
        .opacity(this.glowOpacity)
        .animation({ duration: 800, curve: Curve.EaseOut })
        .onReady(() => { this._drawGlow() })

      // 主内容
      Column({ space: 0 }) {
        // Logo 图形
        Stack() {
          // 外层光晕
          Circle()
            .width(160)
            .height(160)
            .fill('#00000000')
            .border({ width: 1, color: '#306C63FF', style: BorderStyle.Solid })
            .shadow({ radius: 40, color: '#406C63FF', offsetX: 0, offsetY: 0 })

          Circle()
            .width(130)
            .height(130)
            .fill('#00000000')
            .border({ width: 1.5, color: '#506C63FF', style: BorderStyle.Solid })

          // 中心图标：框外之意（简化：渐变圆 + 开放的框）
          Column() {
            // 简化 Logo：BTF 首字母艺术化
            Text('B')
              .fontSize(52)
              .fontColor('#00000000')
              .fontWeight(FontWeight.Bold)

            // 用 Canvas 绘制真正的 Logo
          }
          .width(100)
          .height(100)
          .backgroundColor('#FF141428')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .border({ width: 2, color: '#806C63FF', style: BorderStyle.Solid })
          .shadow({ radius: 20, color: '#606C63FF', offsetX: 0, offsetY: 0 })

          // Logo 核心图形
          Column({ space: 4 }) {
            // 上方断裂框 + 溢出图像的概念
            Row({ space: 2 }) {
              Row().width(16).height(3).backgroundColor('#FF6C63FF').borderRadius(1.5)
              Row().width(6).height(3).backgroundColor('#FF6C63FF').opacity(0.4).borderRadius(1.5)
            }
            .alignItems(VerticalAlign.Center)

            Row({ space: 8 }) {
              Column() {
                Row().width(3).height(24).backgroundColor('#FF6C63FF').borderRadius(1.5)
              }
              Column({ space: 3 }) {
                // 图像内容（渐变色块）
                Row().width(32).height(8).borderRadius(2)
                  .linearGradient({ direction: GradientDirection.Right, colors: [['#FF6C63FF', 0], ['#FFFF6B9D', 1]] })
                Row().width(24).height(8).borderRadius(2)
                  .linearGradient({ direction: GradientDirection.Right, colors: [['#FFFF6B9D', 0], ['#FF00D4FF', 1]] })
                Row().width(28).height(8).borderRadius(2)
                  .linearGradient({ direction: GradientDirection.Right, colors: [['#FF00D4FF', 0], ['#FF6C63FF', 1]] })
              }
              Column() {
                Row().width(3).height(24).backgroundColor('#FF6C63FF').opacity(0.3).borderRadius(1.5)
              }
            }

            Row({ space: 2 }) {
              Row().width(6).height(3).backgroundColor('#FF6C63FF').opacity(0.4).borderRadius(1.5)
              Row().width(16).height(3).backgroundColor('#FFFF6B9D').borderRadius(1.5)
            }
            .alignItems(VerticalAlign.Center)
          }
          .position({ x: 18, y: 18 })
        }
        .width(160)
        .height(160)
        .opacity(this.logoOpacity)
        .scale({ x: this.logoScale, y: this.logoScale })
        .animation({ duration: 600, curve: Curve.EaseOut })
        .margin({ bottom: 32 })

        // 应用名称
        Text('意在画外')
          .fontSize(36)
          .fontColor('#FFFFFFFF')
          .fontWeight(FontWeight.Bold)
          .letterSpacing(8)
          .opacity(this.titleOpacity)
          .animation({ duration: 400, curve: Curve.EaseOut })

        Text('Beyond the Frame')
          .fontSize(14)
          .fontColor('#FF6C63FF')
          .letterSpacing(4)
          .margin({ top: 6, bottom: 4 })
          .opacity(this.titleOpacity)
          .animation({ duration: 400, curve: Curve.EaseOut })

        // 标语
        Text('专业图像创作平台 for HarmonyOS NEXT')
          .fontSize(13)
          .fontColor('#FF6B6B8A')
          .margin({ top: 4, bottom: 48 })
          .opacity(this.taglineOpacity)
          .animation({ duration: 400, curve: Curve.EaseOut })

        // 进度条
        Column({ space: 8 }) {
          // 进度条容器
          Stack({ alignContent: Alignment.Start }) {
            // 背景轨道
            Row()
              .width(240)
              .height(2)
              .borderRadius(1)
              .backgroundColor('#FF2A2A3A')

            // 进度填充
            Row()
              .width(`${this.progressWidth * 2.4}px`)
              .height(2)
              .borderRadius(1)
              .linearGradient({
                direction: GradientDirection.Right,
                colors: [['#FF6C63FF', 0], ['#FFFF6B9D', 0.5], ['#FF00D4FF', 1]]
              })
              .shadow({ radius: 4, color: '#806C63FF', offsetX: 0, offsetY: 0 })
              .animation({ duration: 300, curve: Curve.EaseOut })
          }
          .width(240)
          .height(2)

          // 加载文字
          Text(this.loadingText)
            .fontSize(11)
            .fontColor('#FF404060')
            .opacity(this.taglineOpacity)
        }
        .opacity(this.taglineOpacity)
        .animation({ duration: 400, curve: Curve.EaseOut })
      }
      .alignItems(HorizontalAlign.Center)

      // 版本号（右下角）
      Text(`v${APP_VERSION}`)
        .fontSize(11)
        .fontColor('#FF2A2A3A')
        .position({ x: '90%', y: '94%' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF0A0A0F')
  }

  private _drawGlow(): void {
    const ctx = this._glowCtx
    const w = 400
    const h = 800
    ctx.clearRect(0, 0, w, h)

    // 紫色光晕（左上）
    const g1 = ctx.createRadialGradient(w * 0.2, h * 0.25, 0, w * 0.2, h * 0.25, 200)
    g1.addColorStop(0, '#306C63FF')
    g1.addColorStop(1, '#000000')
    ctx.fillStyle = g1
    ctx.fillRect(0, 0, w, h)

    // 粉色光晕（右下）
    const g2 = ctx.createRadialGradient(w * 0.8, h * 0.75, 0, w * 0.8, h * 0.75, 180)
    g2.addColorStop(0, '#30FF6B9D')
    g2.addColorStop(1, '#000000')
    ctx.fillStyle = g2
    ctx.fillRect(0, 0, w, h)

    // 青色光晕（中心）
    const g3 = ctx.createRadialGradient(w * 0.5, h * 0.4, 0, w * 0.5, h * 0.4, 120)
    g3.addColorStop(0, '#1500D4FF')
    g3.addColorStop(1, '#000000')
    ctx.fillStyle = g3
    ctx.fillRect(0, 0, w, h)
  }
}
