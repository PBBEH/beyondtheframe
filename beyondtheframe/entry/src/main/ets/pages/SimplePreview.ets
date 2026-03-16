@Entry
@Component
struct SimplePreview {
  @State message: string = 'HarmonyOS 预览测试'
  @State count: number = 0

  build() {
    Column({ space: 20 }) {
      Text(this.message)
        .fontSize(32)
        .fontColor('#FF6C63FF')
        .fontWeight(FontWeight.Bold)
      
      Text(`点击次数: ${this.count}`)
        .fontSize(24)
        .fontColor('#FFFFFFFF')
      
      Button('点击我')
        .width(200)
        .height(60)
        .backgroundColor('#FF6C63FF')
        .borderRadius(30)
        .onClick(() => {
          this.count++
          this.message = `点击了 ${this.count} 次`
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#FF0A0A0F')
  }
}