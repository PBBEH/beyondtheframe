/**
 * FloatingPanel.ets
 * 悬浮面板容器 - 支持拖拽、折叠、玻璃感与光效
 * Beyond the Frame v2.0
 */

@Component
export struct FloatingPanel {
  @BuilderParam content: () => void = this._defaultContent
  @Prop title: string = ''
  @Prop width: number = 280
  @Prop height: number = 360
  @Prop containerW: number = 400
  @Prop containerH: number = 800
  @Prop startX: number = 16
  @Prop startY: number = 80
  @Prop alignRight: boolean = false
  @Prop alignBottom: boolean = false
  @Prop showHeader: boolean = true
  @Prop allowCollapse: boolean = true
  @Prop glowColor: string = '#FF6C63FF'

  @State posX: number = 0
  @State posY: number = 0
  @State collapsed: boolean = false

  private _panStartX: number = 0
  private _panStartY: number = 0
  private _initialized: boolean = false

  @Builder _defaultContent() {}

  private _ensureInitPos(): void {
    if (this._initialized) return
    if (this.containerW <= 0 || this.containerH <= 0) return

    let x = this.startX
    let y = this.startY
    if (this.alignRight) x = this.containerW - this.width - 16
    if (this.alignBottom) y = this.containerH - this.height - 16

    const maxX = Math.max(0, this.containerW - this.width)
    const maxY = Math.max(0, this.containerH - this.height)
    x = Math.max(0, Math.min(maxX, x))
    y = Math.max(0, Math.min(maxY, y))

    this.posX = x
    this.posY = y
    this._initialized = true
  }

  build() {
    this._ensureInitPos()

    Column({ space: 0 }) {
      if (this.showHeader) {
        Row({ space: 8 }) {
          // 拖拽把手
          Column({ space: 3 }) {
            Row().width(16).height(3).borderRadius(2).backgroundColor('#FF404060')
            Row().width(16).height(3).borderRadius(2).backgroundColor('#FF404060')
          }
          .width(24)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)

          Text(this.title)
            .fontSize(12)
            .fontColor('#FFB0B0C8')
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)

          if (this.allowCollapse) {
            Text(this.collapsed ? '▸' : '▾')
              .fontSize(12)
              .fontColor('#FF6B6B8A')
              .width(24)
              .textAlign(TextAlign.Center)
              .onClick(() => {
                this.collapsed = !this.collapsed
              })
          }
        }
        .width('100%')
        .height(32)
        .padding({ left: 8, right: 8 })
        .backgroundColor('#AA0A0A12')
        .border({ width: { bottom: 1 }, color: '#402A2A4A', style: BorderStyle.Solid })
        .gesture(
          PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
            .onActionStart(() => {
              this._panStartX = this.posX
              this._panStartY = this.posY
            })
            .onActionUpdate((event: GestureEvent) => {
              const maxX = Math.max(0, this.containerW - this.width)
              const maxY = Math.max(0, this.containerH - (this.collapsed ? 36 : this.height))
              let nx = this._panStartX + event.offsetX
              let ny = this._panStartY + event.offsetY
              nx = Math.max(0, Math.min(maxX, nx))
              ny = Math.max(0, Math.min(maxY, ny))
              this.posX = nx
              this.posY = ny
            })
        )
      }

      if (!this.collapsed) {
        Column() {
          this.content()
        }
        .width('100%')
        .height(this.height - (this.showHeader ? 32 : 0))
      }
    }
    .width(this.width)
    .height(this.collapsed ? 36 : this.height)
    .backgroundColor('#66000000')
    .borderRadius(14)
    .border({
      width: 1.5,
      color: this.glowColor + '66',
      style: BorderStyle.Solid,
    })
    .shadow({
      radius: 30,
      color: this.glowColor + '55',
      offsetX: 0,
      offsetY: 0,
    })
    .backdropBlur(20)
    .position({ x: this.posX, y: this.posY })
    .zIndex(120)
    .animation({ duration: 180, curve: Curve.EaseOut })
  }
}
