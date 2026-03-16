# 页面路由与Navigation导航

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-navigation-navigation
> https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-routing

HarmonyOS提供了两种页面路由机制：Router路由和Navigation导航。鉴于组件导航(Navigation)支持更丰富的动效、一次开发多端部署能力和更灵活的栈操作，推荐使用Navigation。

---

## Router路由

Router路由是HarmonyOS提供的页面路由机制，通过@ohos.router模块提供的方法来操作页面。

### Router基本用法

```typescript
import { router } from '@kit.ArkUI';

// push页面
router.pushUrl({ url: "pages/pageOne", params: null });

// pop页面
this.getUIContext().getRouter().back({ url: "pages/pageOne" });

// replace页面
router.replaceUrl({ url: "pages/pageOne" });

// clear所有页面
this.getUIContext().getRouter().clear();

// 获取页面栈大小
let size = this.getUIContext().getRouter().getLength();

// 获取页面状态
let pageState = this.getUIContext().getRouter().getState();
```

### Router页面生命周期

```typescript
// 页面创建后挂树的回调
aboutToAppear(): void {
}

// 页面销毁前下树的回调
aboutToDisappear(): void {
}

// 页面显示时的回调
onPageShow(): void {
}

// 页面隐藏时的回调
onPageHide(): void {
}
```

---

## Navigation导航

Navigation作为路由容器组件，其内部的页面切换动画本质上属于组件跟组件之间的属性动画，支持更丰富的动效和更灵活的栈操作。

### Navigation基本结构

**导航页（Navbar）：**

```typescript
@Entry
@Component
struct Index {
  pathStack: NavPathStack = new NavPathStack();

  build() {
    Navigation(this.pathStack) {
      Column() {
        Button('Push PageOne')
          .onClick(() => {
            this.pathStack.pushPathByName('pageOne', null);
          })
      }
    }
    .title("Navigation")
    .mode(NavigationMode.Stack)
  }
}
```

**子页（NavDestination）：**

```typescript
@Builder
export function PageOneBuilder() {
  PageOne();
}

@Component
export struct PageOne {
  pathStack: NavPathStack = new NavPathStack();

  build() {
    NavDestination() {
      Column() {
        Button('回到首页')
          .onClick(() => {
            this.pathStack.clear();
          })
      }
    }
    .title('PageOne')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}
```

### 系统路由表配置

```json
// 工程配置文件module.json5中配置 {"routerMap": "$profile:route_map"}
// route_map.json
{
  "routerMap": [
    {
      "name": "pageOne",
      "pageSourceFile": "src/main/ets/pages/PageOne.ets",
      "buildFunction": "PageOneBuilder",
      "data": {
        "description": "this is pageOne"
      }
    }
  ]
}
```

---

## NavPathStack路由操作

```typescript
// push页面
this.pathStack.pushPath({ name: 'pageOne' });

// pop页面
this.pathStack.pop();
this.pathStack.popToIndex(1);
this.pathStack.popToName('pageOne');

// replace页面
this.pathStack.replacePath({ name: 'pageOne' });

// clear所有页面
this.pathStack.clear();

// 获取路由栈大小
let size: number = this.pathStack.size();

// 删除栈中name为PageOne的所有页面
this.pathStack.removeByName("pageOne");

// 删除指定索引的页面
this.pathStack.removeByIndexes([1, 3, 5]);

// 获取栈中所有页面name集合
this.pathStack.getAllPathName();

// 获取索引为1的页面参数
this.pathStack.getParamByIndex(1);

// 获取PageOne页面的参数
this.pathStack.getParamByName("pageOne");

// 获取PageOne页面的索引集合
this.pathStack.getIndexByName("pageOne");
```

---

## 获取NavPathStack的方式

### 方式一：通过@Provide和@Consume传递（有耦合，不推荐）

```typescript
// Navigation根容器
@Entry
@Component
struct Index {
  @Provide('pathStack') pathStack: NavPathStack = new NavPathStack();

  build() {
    Navigation(this.pathStack) {
      // ...
    }
  }
}

// Navigation子页面
@Component
export struct PageOne {
  @Consume('pathStack') pathStack: NavPathStack;

  build() {
    NavDestination() {
      // ...
    }
  }
}
```

### 方式二：子页面通过OnReady回调获取（推荐）

```typescript
@Component
export struct PageOne {
  pathStack: NavPathStack = new NavPathStack();

  build() {
    NavDestination() {
      // ...
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}
```

### 方式三：通过全局AppStorage接口设置获取

```typescript
@Entry
@Component
struct Index {
  pathStack: NavPathStack = new NavPathStack();

  aboutToAppear(): void {
    AppStorage.setOrCreate("PathStack", this.pathStack);
  }

  build() {
    Navigation(this.pathStack) {
      // ...
    }
  }
}

// Navigation子页面
@Component
export struct PageOne {
  pathStack: NavPathStack = AppStorage.get("PathStack") as NavPathStack;

  build() {
    NavDestination() {
      // ...
    }
  }
}
```

---

## Navigation页面生命周期

```typescript
@Component
struct PageOne {
  build() {
    NavDestination() {
      // ...
    }
    .onWillAppear(() => {
      // 页面即将显示
    })
    .onAppear(() => {
      // 页面显示
    })
    .onWillShow(() => {
      // 页面即将展示
    })
    .onShown(() => {
      // 页面已展示
    })
    .onWillHide(() => {
      // 页面即将隐藏
    })
    .onHidden(() => {
      // 页面已隐藏
    })
    .onWillDisappear(() => {
      // 页面即将消失
    })
    .onDisAppear(() => {
      // 页面已消失
    })
  }
}
```

---

## 跨包路由

### Router跨包路由

通过命名路由的方式实现跨包跳转：

```typescript
// 共享包中的页面
@Entry({ routeName: 'myPage' })
@Component
export struct MyComponent {
  build() {
    // ...
  }
}

// 跳转到共享包中的页面
import('library/src/main/ets/pages/routerToNavigation/router/Index');

this.getUIContext().getRouter().pushNamedRoute({
  name: 'myPage',
  params: {
    data1: 'message'
  }
});
```

### Navigation跨包路由

```typescript
// 从HSP（HAR）中完成自定义组件开发
@Component
export struct PageInHSP {
  build() {
    NavDestination() {
      // ...
    }
  }
}

// 在HSP（HAR）的Index.ets中导出组件
export { PageInHSP } from "./src/main/ets/pages/PageInHSP"

// 在mainPage中导入自定义组件
import { PageInHSP } from 'library/src/main/ets/pages/PageInHSP'

@Entry
@Component
struct mainPage {
  pageStack: NavPathStack = new NavPathStack();

  @Builder pageMap(name: string) {
    if (name === 'PageInHSP') {
      PageInHSP();
    }
  }

  build() {
    Navigation(this.pageStack) {
      Button("Push HSP Page")
        .onClick(() => {
          this.pageStack.pushPath({ name: "PageInHSP" });
        })
    }
    .navDestination(this.pageMap)
  }
}
```

---

## Router与Navigation对比

| 特性 | Router | Navigation |
| --- | --- | --- |
| 页面结构 | @Entry修饰的Component | Navigation + NavDestination |
| 路由操作 | router模块方法 | NavPathStack方法 |
| 转场动画 | pageTransition() | customNavContentTransition |
| 共享元素转场 | sharedTransition | geometryTransition |
| 跨包路由 | 命名路由 | 默认支持 |
| 动态路由 | 支持 | 支持（系统路由表） |
| 栈操作 | 基本操作 | 更灵活的栈操作 |

**推荐使用Navigation**，因为它支持更丰富的动效、一次开发多端部署能力和更灵活的栈操作。
