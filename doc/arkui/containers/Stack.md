# Stack 堆叠容器

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-stack-V5
> 参考: https://gitee.com/openharmony/docs/raw/OpenHarmony-5.0.0-Release/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-container-stack.md

## 组件说明

堆叠容器，子组件按照顺序依次入栈，后一个子组件覆盖前一个子组件。

**支持版本：** API version 7+，ArkTS卡片支持从 API version 9 开始，原子化服务支持从 API version 11 开始。

**性能提示：** 嵌套组件过多会导致性能下降，建议使用组件属性或系统接口替代。

## 接口

```ts
Stack(options?: StackOptions)
```

### StackOptions 参数

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| alignContent | Alignment | 否 | 设置子组件在容器内的对齐方式。默认值：Alignment.Center |

## 属性

| 名称 | 参数类型 | 说明 |
|------|----------|------|
| alignContent | Alignment | 设置所有子组件在容器内的对齐方式。与通用属性 align 同时设置时，以 alignContent 为准。默认值：Alignment.Center |

### Alignment 枚举

| 名称 | 说明 |
|------|------|
| TopStart | 顶部左对齐 |
| Top | 顶部居中对齐 |
| TopEnd | 顶部右对齐 |
| Start | 左边居中对齐 |
| Center | 居中对齐（默认值） |
| End | 右边居中对齐 |
| BottomStart | 底部左对齐 |
| Bottom | 底部居中对齐 |
| BottomEnd | 底部右对齐 |

## 子组件

可以包含多个子组件。

## 重要说明

> **修复编译错误提示：** Stack 使用 `alignContent` 属性（Stack专有属性），而通用属性中有 `align` 方法。两者功能相似但不同名，开发时注意区分：
> - Stack 构造参数：`Stack({ alignContent: Alignment.Bottom })`
> - Stack 属性方法：`.alignContent(Alignment.Bottom)`
> - **不要** 混用 `.justifyContent()` — 该属性属于 Column/Row/Flex，Stack 没有此属性

## 示例

```ts
@Entry
@Component
struct StackExample {
  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 底层大组件
      Text('底层组件')
        .width(300)
        .height(300)
        .backgroundColor(Color.Gray)
      // 顶层小组件（叠加在上方）
      Text('顶层组件')
        .width(100)
        .height(100)
        .backgroundColor(Color.Blue)
        .fontColor(Color.White)
    }
    .width(300)
    .height(300)
  }
}
```
