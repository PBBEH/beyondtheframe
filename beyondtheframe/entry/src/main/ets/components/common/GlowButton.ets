/**
 * GlowButton.ets
 * 发光效果按钮 - HarmonyOS Glow Effect UI
 * Beyond the Frame v1.0.0
 */

@Component
export struct GlowButton {
  @Prop label: string = ''
  @Prop icon: Resource | null = null
  @Prop glowColor: string = '#FF6C63FF'
  @Prop disabled: boolean = false
  @Prop small: boolean = false
  @Prop outlined: boolean = false
  @Prop danger: boolean = false
  @State pressed: boolean = false
  @State hovered: boolean = false
  onPressed: () => void = () => {}

  build() {
    Stack() {
      // 发光光晕（仅激活/悬停时）
      if (!this.disabled && (this.hovered || this.pressed)) {
        Row()
          .width('100%').height('100%')
          .borderRadius(this.small ? 8 : 12)
          .backgroundColor(this.danger ? '#20FF4444' : this.outlined ? '#10' + this.glowColor.substring(3) : '#20' + this.glowColor.substring(3))
          .shadow({
            radius: this.pressed ? 8 : 16,
            color: this.danger ? '#60FF4444' : this.glowColor + '80',
            offsetX: 0,
            offsetY: 0,
          })
      }

      // 按钮主体
      Row({ space: 6 }) {
        if (this.icon !== null) {
          Image(this.icon!)
            .width(this.small ? 14 : 16)
            .height(this.small ? 14 : 16)
            .fillColor(this.disabled ? '#FF404060' : '#FFFFFFFF')
        }
        if (this.label.length > 0) {
          Text(this.label)
            .fontSize(this.small ? 12 : 14)
            .fontColor(this.disabled ? '#FF404060' : '#FFFFFFFF')
            .fontWeight(FontWeight.Medium)
        }
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .height(this.small ? 32 : 40)
    .padding({
      left: this.small ? 12 : 16,
      right: this.small ? 12 : 16,
      top: this.small ? 6 : 8,
      bottom: this.small ? 6 : 8,
    })
    .backgroundColor(
      this.disabled ? '#FF1A1A2A' :
      this.outlined ? '#00000000' :
      this.danger ? (this.pressed ? '#FFCC0000' : '#FFFF4444') :
      (this.pressed ? '#FF4A42CC' : this.glowColor)
    )
    .borderRadius(this.small ? 8 : 12)
    .border(this.outlined ? {
      width: 1.5,
      color: this.disabled ? '#FF2A2A3A' : this.danger ? '#FFFF4444' : this.glowColor,
      style: BorderStyle.Solid,
    } : { width: 0 })
    .shadow(!this.disabled && !this.outlined ? {
      radius: this.pressed ? 6 : 10,
      color: this.danger ? '#60FF4444' : this.glowColor + '60',
      offsetX: 0,
      offsetY: 0,
    } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
    .scale({ x: this.pressed ? 0.96 : 1.0, y: this.pressed ? 0.96 : 1.0 })
    .animation({
      duration: 100,
      curve: Curve.EaseOut,
      iterations: 1,
    })
    .gesture(
      GestureGroup(GestureMode.Parallel,
        TapGesture({ count: 1 })
          .onAction(() => {
            if (!this.disabled) {
              this.onPressed()
            }
          }),
        LongPressGesture({ duration: 50 })
          .onAction((event: GestureEvent) => {
            this.pressed = true
          })
          .onActionEnd(() => {
            this.pressed = false
          })
      )
    )
    .onTouch((event: TouchEvent) => {
      if (this.disabled) return
      if (event.type === TouchType.Down) {
        this.pressed = true
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false
      }
    })
    .opacity(this.disabled ? 0.4 : 1.0)
  }
}

// ─── 图标按钮 ─────────────────────────────────────────────────────────────────
@Component
export struct IconButton {
  @Prop icon: Resource | null = null
  @Prop label: string = ''
  @Prop btnSize: number = 40
  @Prop iconSize: number = 20
  @Prop active: boolean = false
  @Prop activeColor: string = '#FF6C63FF'
  @Prop disabled: boolean = false
  @Prop showLabel: boolean = false
  @State pressed: boolean = false
  onPressed: () => void = () => {}

  build() {
    Column({ space: 2 }) {
      Stack() {
        // 激活背景光晕
        if (this.active || this.pressed) {
          Circle()
            .width(this.btnSize)
            .height(this.btnSize)
            .fill(this.active ? this.activeColor + '30' : '#FFFFFF15')
            .shadow(this.active ? {
              radius: 10,
              color: this.activeColor + '60',
              offsetX: 0,
              offsetY: 0,
            } : {
              radius: 0,
              color: '#00000000',
              offsetX: 0,
              offsetY: 0,
            })
        }

        Column() {
          if (this.icon !== null) {
            Image(this.icon!)
              .width(this.iconSize)
              .height(this.iconSize)
              .fillColor(
                this.disabled ? '#FF404060' :
                this.active ? this.activeColor :
                this.pressed ? '#FFFFFFFF' :
                '#FFB0B0C8'
              )
          }
        }
        .width(this.btnSize)
        .height(this.btnSize)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
      .width(this.btnSize)
      .height(this.btnSize)
      .borderRadius(this.btnSize / 2)

      if (this.showLabel && this.label.length > 0) {
        Text(this.label)
          .fontSize(9)
          .fontColor(this.active ? this.activeColor : '#FF6B6B8A')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(this.btnSize + 8)
          .textAlign(TextAlign.Center)
      }
    }
    .alignItems(HorizontalAlign.Center)
    .scale({ x: this.pressed ? 0.92 : 1.0, y: this.pressed ? 0.92 : 1.0 })
    .animation({ duration: 80, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (this.disabled) return
      if (event.type === TouchType.Down) {
        this.pressed = true
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false
        if (event.type === TouchType.Up) {
          this.onPressed()
        }
      }
    })
    .opacity(this.disabled ? 0.4 : 1.0)
  }
}
