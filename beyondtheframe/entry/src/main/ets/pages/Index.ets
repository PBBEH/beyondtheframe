@Entry
@Component
struct Index {
  @State message: string = 'HarmonyOS 预览测试页面'
  @State count: number = 0

  build() {
    Column({ space: 20 }) {
      // 应用标题
      Text('🎨 意在画外')
        .fontSize(36)
        .fontColor('#FF6C63FF')
        .fontWeight(FontWeight.Bold)
      
      Text('Beyond the Frame')
        .fontSize(16)
        .fontColor('#FFFF6B9D')
        .margin({ bottom: 40 })
      
      // 状态显示
      Text(this.message)
        .fontSize(20)
        .fontColor('#FFFFFFFF')
      
      Text(`点击次数: ${this.count}`)
        .fontSize(18)
        .fontColor('#FF6B6B8A')
      
      // 测试按钮
      Button('点击测试预览功能')
        .width(280)
        .height(60)
        .backgroundColor('#FF6C63FF')
        .borderRadius(30)
        .fontColor('#FFFFFFFF')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .onClick(() => {
          this.count++
          this.message = `预览正常！点击了 ${this.count} 次`
        })
        .margin({ top: 30 })
      
      // 提示信息
      Text('如果看到此页面，说明预览功能正常')
        .fontSize(14)
        .fontColor('#FF404060')
        .margin({ top: 60 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#FF0A0A0F')
  }
}