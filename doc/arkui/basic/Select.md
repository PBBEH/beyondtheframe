# Select 下拉选择菜单

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-select-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-basic-components-select.md

## 组件说明

提供下拉选择菜单，可以让用户在多个选项之间选择。

**支持版本：** API version 8+，原子化服务支持从 API version 11 开始。

## 接口

```ts
Select(options: Array<SelectOption>)
```

### SelectOption

| 名称 | 类型 | 必填 | 说明 |
|------|------|------|------|
| value | ResourceStr | 是 | 下拉选项内容 |
| icon | ResourceStr | 否 | 下拉选项图片 |
| symbolIcon | SymbolGlyphModifier | 否 | **API 12+** 下拉选项symbol图片 |

## 属性

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| selected | number \| Resource | 设置下拉按钮本身的初始选项，第一个选项为0，若超出范围则不显示。支持双向绑定 |
| value | ResourceStr | 设置下拉按钮本身的文本内容。支持双向绑定 |
| font | Font | 设置下拉按钮本身的文本样式 |
| fontColor | ResourceColor | 设置下拉按钮本身的文本颜色 |
| selectedOptionBgColor | ResourceColor | 设置下拉菜单选中项的背景色 |
| selectedOptionFont | Font | 设置下拉菜单选中项的文本样式 |
| selectedOptionFontColor | ResourceColor | 设置下拉菜单选中项的文字颜色 |
| optionBgColor | ResourceColor | 设置下拉菜单项的背景色 |
| optionFont | Font | 设置下拉菜单项的文本样式 |
| optionFontColor | ResourceColor | 设置下拉菜单项的文字颜色 |
| space | Length | **API 10+** 设置下拉菜单项与下拉按钮之间的间距 |
| arrowPosition | ArrowPosition | **API 10+** 设置下拉按钮本身文字与箭头的对齐方式 |
| menuAlign | MenuAlignType, offset? | **API 10+** 设置下拉菜单与Select按钮之间的对齐方式 |
| optionWidth | Length \| OptionWidthMode | **API 11+** 设置下拉菜单项的宽度 |
| optionHeight | Length | **API 11+** 设置下拉菜单显示的最大高度 |
| menuBackgroundColor | ResourceColor | **API 11+** 设置下拉菜单的背景色 |
| menuBackgroundBlurStyle | BlurStyle | **API 11+** 设置下拉菜单的背景模糊材质 |
| controlSize | ControlSize | **API 12+** 设置Select组件的尺寸 |
| divider | DividerOptions \| null | **API 12+** 设置分割线样式 |

### ArrowPosition 枚举

| 名称 | 说明 |
|------|------|
| END | 文字在前，箭头在后（默认值） |
| START | 箭头在前，文字在后 |

## 事件

| 名称 | 说明 |
|------|------|
| onSelect(callback: (index: number, value: string) => void) | 下拉菜单选中某一项的回调，index为选中项的索引，value为选中项的值 |

## 示例

```ts
@Entry
@Component
struct SelectExample {
  @State select: number = 2
  private arr: string[] = ['aaa', 'bbb', 'ccc', 'ddd']

  build() {
    Column() {
      Select([
        { value: 'aaa', icon: "/common/public_icon.svg" },
        { value: 'bbb', icon: "/common/public_icon.svg" },
        { value: 'ccc', icon: "/common/public_icon.svg" },
        { value: 'ddd', icon: "/common/public_icon.svg" }
      ])
        .selected(this.select)
        .value('TTTTT')
        .font({ size: 16, weight: 500 })
        .fontColor('#182431')
        .selectedOptionFont({ size: 16, weight: 400 })
        .optionFont({ size: 16, weight: 400 })
        .space(8)
        .arrowPosition(ArrowPosition.END)
        .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
        .onSelect((index: number, value: string) => {
          console.info('Select:' + index)
        })
    }
    .width('100%')
    .padding({ left: 5, right: 5, top: 5, bottom: 5 })
  }
}
```
