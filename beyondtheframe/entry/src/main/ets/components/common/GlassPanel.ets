/**
 * GlassPanel.ets
 * 玻璃拟态面板容器
 * Beyond the Frame v1.0.0
 */

@Component
export struct GlassPanel {
  @BuilderParam content: () => void = this._defaultContent
  @Prop title: string = ''
  @Prop showHeader: boolean = true
  @Prop collapsible: boolean = false
  @Prop collapsed: boolean = false
  @Prop glowAccent: boolean = false
  @Prop accentColor: string = '#FF6C63FF'
  @State _collapsed: boolean = false
  onCollapseChange: (collapsed: boolean) => void = () => {}

  @Builder _defaultContent() {}

  aboutToAppear(): void {
    this._collapsed = this.collapsed
  }

  build() {
    Column() {
      // 面板头部
      if (this.showHeader && this.title.length > 0) {
        Row() {
          if (this.glowAccent) {
            Row()
              .width(3)
              .height(16)
              .borderRadius(1.5)
              .backgroundColor(this.accentColor)
              .margin({ right: 8 })
          }

          Text(this.title)
            .fontSize(13)
            .fontColor('#FFB0B0C8')
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)

          if (this.collapsible) {
            Text(this._collapsed ? '展开' : '收起')
              .fontSize(11)
              .fontColor('#FF6B6B8A')
              .padding({ left: 8 })
              .onClick(() => {
                this._collapsed = !this._collapsed
                this.onCollapseChange(this._collapsed)
              })
          }
        }
        .width('100%')
        .height(36)
        .padding({ left: 12, right: 12 })
        .backgroundColor('#FF0F0F1E')
        .borderRadius({ topLeft: 10, topRight: 10 })
        .border({
          width: { bottom: 1 },
          color: '#FF1E1E3A',
          style: BorderStyle.Solid,
        })
      }

      // 面板内容
      if (!this._collapsed) {
        Column() {
          this.content()
        }
        .width('100%')
        .padding(12)
        .animation({
          duration: 200,
          curve: Curve.EaseOut,
        })
      }
    }
    .width('100%')
    .backgroundColor('#FF0A0A14')
    .borderRadius(10)
    .border({
      width: 1.5,
      color: this.glowAccent ? this.accentColor + '80' : '#FF2A2A4A',
      style: BorderStyle.Solid,
    })
    .shadow(this.glowAccent ? {
      radius: 20,
      color: this.accentColor + '60',
      offsetX: 0,
      offsetY: 0,
    } : {
      radius: 12,
      color: '#806C63FF',
      offsetX: 0,
      offsetY: 0,
    })
  }
}

// ─── 分隔线 ───────────────────────────────────────────────────────────────────
@Component
export struct LineDivider {
  @Prop vertical: boolean = false
  @Prop color: string = '#FF2A2A3A'
  @Prop thickness: number = 1
  @Prop lineMargin: number = 8

  build() {
    if (this.vertical) {
      Row()
        .width(this.thickness)
        .height('100%')
        .backgroundColor(this.color)
        .margin({ left: this.lineMargin, right: this.lineMargin })
    } else {
      Row()
        .width('100%')
        .height(this.thickness)
        .backgroundColor(this.color)
        .margin({ top: this.lineMargin, bottom: this.lineMargin })
    }
  }
}

// ─── 可折叠区块 ───────────────────────────────────────────────────────────────
@Component
export struct CollapsibleSection {
  @BuilderParam content: () => void = this._defaultContent
  @Prop title: string = ''
  @Prop defaultExpanded: boolean = true
  @State expanded: boolean = true

  @Builder _defaultContent() {}

  aboutToAppear(): void {
    this.expanded = this.defaultExpanded
  }

  build() {
    Column() {
      // 标题行
      Row() {
        Text(this.expanded ? '▾' : '▸')
          .fontSize(12)
          .fontColor('#FF6B6B8A')
          .margin({ right: 6 })
        Text(this.title)
          .fontSize(12)
          .fontColor('#FFB0B0C8')
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
      }
      .width('100%')
      .height(32)
      .padding({ left: 4, right: 4 })
      .onClick(() => {
        this.expanded = !this.expanded
      })

      // 内容
      if (this.expanded) {
        Column() {
          this.content()
        }
        .width('100%')
      }
    }
    .width('100%')
  }
}

// ─── 标签选择器（水平标签页） ──────────────────────────────────────────────────
@Component
export struct TabSelector {
  @Prop tabs: string[] = []
  @Prop activeTab: number = 0
  @Prop accentColor: string = '#FF6C63FF'
  onTabChange: (index: number) => void = () => {}

  build() {
    Row() {
      ForEach(this.tabs, (tab: string, index: number) => {
        Column() {
          Text(tab)
            .fontSize(12)
            .fontColor(this.activeTab === index ? '#FFFFFFFF' : '#FF6B6B8A')
            .fontWeight(this.activeTab === index ? FontWeight.Medium : FontWeight.Normal)
            .animation({ duration: 150 })
            .padding({ left: 8, right: 8, top: 6, bottom: 6 })

          // 下划线指示器
          Row()
            .width(this.activeTab === index ? '60%' : '0%')
            .height(2)
            .borderRadius(1)
            .backgroundColor(this.accentColor)
            .animation({ duration: 200, curve: Curve.EaseOut })
        }
        .alignItems(HorizontalAlign.Center)
        .layoutWeight(1)
        .onClick(() => {
          this.onTabChange(index)
        })
      }, (tab: string) => tab)
    }
    .width('100%')
    .height(40)
    .backgroundColor('#FF0A0A14')
    .borderRadius({ topLeft: 8, topRight: 8 })
  }
}

// ─── 数字输入框 ───────────────────────────────────────────────────────────────
@Component
export struct NumericInput {
  @Prop value: number = 0
  @Prop min: number = 0
  @Prop max: number = 100
  @Prop step: number = 1
  @Prop suffix: string = ''
  @Prop inputWidth: number = 60
  @Prop label: string = ''
  @State _displayValue: string = '0'
  onChange: (value: number) => void = () => {}

  aboutToAppear(): void {
    this._displayValue = this._format(this.value)
  }

  build() {
    Column({ space: 2 }) {
      if (this.label.length > 0) {
        Text(this.label)
          .fontSize(10)
          .fontColor('#FF6B6B8A')
          .textAlign(TextAlign.Center)
      }

      Row() {
        TextInput({ text: this._displayValue })
          .fontSize(12)
          .fontColor('#FFFFFFFF')
          .backgroundColor('#FF1A1A2A')
          .border({
            width: 1,
            color: '#FF2A2A3A',
            style: BorderStyle.Solid,
          })
          .borderRadius(6)
          .textAlign(TextAlign.Center)
          .type(InputType.Number)
          .width(this.inputWidth - (this.suffix.length > 0 ? 20 : 0))
          .height(28)
          .padding({ left: 4, right: 4 })
          .onChange((val: string) => {
            const num = parseFloat(val)
            if (!isNaN(num)) {
              const clamped = Math.max(this.min, Math.min(this.max, num))
              this.onChange(clamped)
            }
          })
          .onBlur(() => {
            this._displayValue = this._format(this.value)
          })

        if (this.suffix.length > 0) {
          Text(this.suffix)
            .fontSize(10)
            .fontColor('#FF6B6B8A')
            .margin({ left: 2 })
        }
      }
    }
    .width(this.inputWidth + (this.label.length > 0 ? 10 : 0))
    .alignItems(HorizontalAlign.Center)
  }

  private _format(v: number): string {
    if (Number.isInteger(this.step)) return `${Math.round(v)}`
    return v.toFixed(1)
  }
}
