# ArkTS语言规范与代码标准

> 来源: https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-get-started
> https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-migration-background

ArkTS是HarmonyOS应用的默认开发语言，在TypeScript（简称TS）生态基础上做了扩展，保持TS的基本风格。通过规范定义，从而强化了开发期的静态检查和分析，提升了程序执行的稳定性和性能。

---

## 主要特性

自API version 10起，ArkTS进一步通过规范强化静态检查和分析，其主要特性及标准TS的差异包括：

### 强制使用静态类型
静态类型是ArkTS最重要的特性之一。如果使用静态类型，那么程序中变量的类型就是确定的。同时，由于所有类型在程序实际运行前都是已知的，编译器可以验证代码的正确性，从而减少运行时的类型检查，有助于性能提升。

### 禁止在运行时改变对象布局
为实现最优性能，ArkTS禁止在程序执行期间更改对象布局。

### 限制运算符语义
为获得更好的性能并鼓励编写清晰的代码，ArkTS限制了部分运算符的语义。例如，一元加法运算符仅能作用于数字，不能用于其他类型变量。

### 不支持Structural typing
对Structural typing的支持需要在语言、编译器和运行时进行大量的考虑和仔细的实现，当前ArkTS不支持该特性。根据实际场景的需求和反馈，后续会重新考虑是否支持Structural typing。

---

## 程序稳定性

动态类型语言如JavaScript（简称JS）虽能提升开发效率，但也容易在运行时引发非预期错误。例如未检查的undefined值可能导致程序崩溃，这类问题若能在开发阶段发现将显著提升稳定性。TypeScript（TS）通过类型标注机制，使编译器能在编译时检测出多数类型错误，但其非强制类型系统仍存在局限。例如未标注类型的变量会阻碍完整编译检查。ArkTS通过强制静态类型系统克服这一缺陷，实施更严格的类型验证机制，从而最大限度减少运行时错误的发生。

### 显式初始化类的属性

ArkTS要求类的所有属性在声明时或者在构造函数中显式地初始化，这和TS中的strictPropertyInitialization检查一致。

**错误示例（非严格模式下的TS代码）：**

```typescript
class Person {
  name: string; // undefined

  setName(n: string): void {
    this.name = n;
  }

  getName(): string {
    // 开发者使用"string"作为返回类型，这隐藏了name可能为"undefined"的事实。
    // 更合适的做法是将返回类型标注为"string | undefined"，以告诉开发者这个API所有可能的返回值的类型。
    return this.name;
  }
}

let buddy = new Person()
// 假设代码中没有对name的赋值，例如没有调用"buddy.setName('John')"
buddy.getName().length; // 运行时异常：name is undefined
```

**正确示例（ArkTS代码）：**

```typescript
class Person {
  name: string = '';

  setName(n: string): void {
    this.name = n;
  }

  // 类型为"string"，不可能为"null"或者"undefined"
  getName(): string {
    return this.name;
  }
}

let buddy = new Person()
// 假设代码中没有对name的赋值，例如没有调用"buddy.setName('John')"
buddy.getName().length; // 0, 没有运行时异常
```

如果name可以是undefined，其类型应在代码中精确标注：

```typescript
class Person {
    name?: string; // 可能为undefined

    setName(n: string): void {
        this.name = n;
    }

    // 编译时错误：name可能为"undefined"，所以不能将这个API的返回类型标注为"string"
    getNameWrong(): string {
        return this.name;
    }

    getName(): string | undefined { // 返回类型匹配name的类型
        return this.name;
    }
}

let buddy = new Person()

// 编译时错误：编译器认为下一行代码有可能访问"undefined"的属性，报错
buddy.getName().length;  // 编译失败

buddy.getName()?.length; // 编译成功，没有运行时错误
```

---

## 程序性能

为了确保程序的正确性，动态类型语言需要在运行时检查对象的类型。例如JavaScript不允许访问undefined的属性。检查一个值是否为undefined的唯一方法是在运行时进行类型检查。所有JavaScript引擎都会执行以下操作：如果一个值不是undefined，则可以访问其属性；如果尝试访问的值是undefined，则会抛出异常。虽然现代JavaScript引擎可以优化这类操作，但仍然存在一些无法消除的运行时检查，这会导致程序变慢。由于TypeScript代码总是先被编译成JavaScript代码，因此在TypeScript中也会遇到相同的问题。ArkTS解决了这个问题。通过启用静态类型检查，ArkTS代码将被编译成方舟字节码文件，而不是JavaScript代码。因此，ArkTS运行速度更快，更容易被进一步优化。

### Null Safety

```typescript
function notify(who: string, what: string) {
  console.info(`Dear ${who}, a message for you: ${what}`);
}

notify('Jack', 'You look great today');
```

在大多数情况下，函数notify会接受两个string类型的变量作为输入，产生一个新的字符串。但是，如果将一些特殊值作为输入，例如notify(null, undefined)，情况会怎么样呢？

程序仍会正常运行，输出预期值：Dear null, a message for you: undefined。虽然系统表现一切正常，但值得注意的是，为了保障该场景下程序的正确性，引擎在运行时会持续进行类型检查。

如果可以保证在运行时，只有string类型的值（不会是其他类型的值，例如null或者undefined）可以被传入函数notify呢？在这种情况下，因为可以确保没有其他边界情况，类型检查就是多余的了。在该场景下，这种机制被称为"null-safety"（空安全），其核心目的是确保null不能作为合法的字符串类型值。

```typescript
function notify(who: string, what: string) {
  console.info(`Dear ${who}, a message for you: ${what}`);
}

notify('Jack', 'You look great today');
notify(null, undefined); // 编译时错误
```

TS通过启用编译选项strictNullChecks实现此特性。虽然TS被编译成JS，但因为JS没有这个特性，所以严格null检查仅在编译时起效。从程序稳定性和性能的角度考虑，ArkTS将"null-safety"视为一个重要的特性。因此，ArkTS强制进行严格null检查，在ArkTS中上述代码将会编译失败。作为交换，此类代码为ArkTS引擎提供了更多信息和关于值的类型保证，有助于优化性能。

---

## .ets代码兼容性

在API version 10之前的版本中，ArkTS（以.ets为扩展名的文件）在语法层面完全遵循标准的TypeScript规范。从API version 10 Release起，明确定义ArkTS的语法规则，同时，SDK增加了在编译流程中对.ets文件的ArkTS语法检查，通过编译告警或编译失败提示开发者适配新的ArkTS语法。

根据工程的compatibleSdkVersion，具体策略如下：

- **compatibleSdkVersion >= 10** 为标准模式。在该模式下，所有.ets文件必须严格遵循ArkTS语法规则，任何语法违规工程都会编译不通过，开发者需要修正所有语法问题后才能获得编译通过。
- **compatibleSdkVersion < 10** 为兼容模式。在该模式下，对.ets文件以warning形式提示违反ArkTS语法规则的所有代码。尽管违反ArkTS语法规则的工程在兼容模式下仍可编译成功，但需完全适配ArkTS语法后方可在标准模式下编译成功。

---

## 应用环境限制

1. 强制使用严格模式（use strict）
2. 禁止使用eval()
3. 禁止使用with() {}
4. 禁止以字符串为代码创建函数
5. 禁止循环依赖

**循环依赖示例:**

```typescript
// bar.ets
import {v} from './foo'; // bar.ets依赖foo.ets
export let u = 0;

// foo.ets
import {u} from './bar'; // foo.ets同时又依赖bar.ets
export let v = 0;

// 应用加载失败
```

---

## 模块化运行

### 模块化运行加载流程

ArkTS模块化运行根据ECMAScript模块规范实现，以后序遍历的方式执行模块：从模块图的最左侧子树开始，执行模块，然后执行它们的同级，然后执行它们的父级。此算法递归运行，直至执行到模块图的根。

### ArkTS支持的模块化规范

#### ECMAScript模块

ECMAScript模块（ECMAScript Modules，后文称ES Module）是JavaScript自ECMAScript6.0之后，从标准层面实现的模块功能。其模块功能由两个命令组成：export和import。

#### CommonJS模块

CommonJS模块是JavaScript社区2009年提出的标准，首先在Node.js采用部分标准并实现。CommonJS将每个文件视为一个模块，通过module变量代表当前模块，module.exports即为该模块对外导出的变量。

| 加载类型 | 模块导入 | 模块导出（不能把module.exports与exports混用） |
| --- | --- | --- |
| 变量 | const ohos = require('ohos') | exports.add = add或module.exports.name = name |
| 变量 | const ohos = require('ohos') | module.exports = add |
| 函数 | const ohos = require('ohos')  ohos.fun(); | exports.fun = function foo () {}或module.exports.fun = function foo () {} |

**说明：** CommonJS模块仅适用于第三方包的导出，不支持在工程中创建和使用。

### CommonJS与ES Module支持规格

| 互相引用关系 | ES Module 导出 | CommonJS导出 |
| --- | --- | --- |
| **ES Module 导入** | 支持 | 支持 |
| **CommonJS导入** | 不支持 | 支持 |

---

## ArkTS支持加载的模块类型

### ets/ts/js
加载ets/ts/js模块类型时，需遵循ECMAScript模块规范及CommonJS模块规范。

### JSON文件
JSON（JavaScript Object Notation）是一种轻量级的数据交互格式，采用完全独立于编程语言的文本格式来存储和表示数据。JSON文件只能使用default方式导入：

```typescript
import data from './example.json'
```

### Native模块
Native模块（so）的导入导出与加载ets/ts/js语法规格一致。

**说明：** Native模块不支持在CommonJS模块中导入。

```typescript
// libentry.so对应的index.d.ts
export const add: (a: number, b: number) => number;

// test.ets
import { add } from 'libentry.so'
add(2, 3)
```
