# Beyond the Frame / 意在画外

> HarmonyOS NEXT 专业级图像创作工具

一款面向创作者的全功能图像编辑应用，基于 HarmonyOS NEXT (ArkTS/ArkUI) 构建，支持手机、平板、桌面三端自适应布局。

---

## 功能亮点

### 22 种专业工具
- **绘画**: 画笔、橡皮、钢笔、渐变、填充、仿制、修复、混合、涂抹
- **选区**: 矩形选区、椭圆选区、套索、魔棒
- **变换**: 移动、自由变换、裁剪、缩放、抓手
- **其他**: 吸管取色、文字、形状

### 图层系统
- 多图层管理，支持拖拽排序
- 16 种混合模式（正片叠底、滤色、叠加、柔光等）
- 图层不透明度、可见性、锁定控制

### 色彩与调整
- HSV 色轮 + 精确数值输入
- 12 种调整类型：亮度/对比度、曲线、色阶、HSL、色彩平衡、自然饱和度、曝光、渐变映射等

### AI 智能功能
- 智能抠图与主体识别
- 智能填充与图像超分
- 构图建议与配色推荐
- 人像美化

### 多格式导出
PNG / JPEG / WebP / HEIF / TIFF / BMP / SVG / PDF / BTF (原生工程格式)

---

## 响应式设计

| 设备 | 断点 | 布局特点 |
|------|------|----------|
| 手机 | < 600vp | 底部水平工具条 (8 核心工具) + 底部抽屉面板 |
| 平板 | 600-840vp | 垂直浮动工具栏 (18 工具) + 侧边面板 |
| 桌面 | >= 840vp | 完整工具栏 + 多面板自由浮动布局 |

---

## UI 设计语言

- 纯黑背景 + 紫色辉光主题色 (`#6C63FF`)
- 毛玻璃悬浮面板 (backdrop blur + glow shadow)
- 所有浮动面板支持拖拽、吸附边缘
- 流畅的状态转场动画

---

## 技术栈

- **平台**: HarmonyOS NEXT (API 12+)
- **语言**: ArkTS
- **UI 框架**: ArkUI (声明式)
- **架构**: Stage 模型
- **画布引擎**: CanvasRenderingContext2D + 视口变换 + 图层合成
- **手势**: 双指缩放/平移、拖拽、长按上下文菜单

## 项目结构

```
entry/src/main/ets/
├── pages/              # 页面 (Splash/Home/Editor/Settings)
├── components/
│   ├── canvas/         # 画布渲染引擎
│   ├── common/         # 通用组件 (GlowButton, GlassPanel, ColorWheel)
│   ├── dialogs/        # 对话框 (新建画布, 导出)
│   ├── panels/         # 功能面板 (图层/颜色/画笔/滤镜/AI/调整/历史)
│   └── toolbar/        # 工具栏 (浮动工具栏/上下文气泡/HUD)
├── models/             # 数据模型 (项目/图层/画笔/历史)
├── viewmodel/          # 编辑器状态管理
├── services/           # 服务 (渲染/导出/AI/矢量/渐变)
└── utils/              # 工具函数 (断点/画布/颜色/数学)
```

## 构建

需要 [DevEco Studio](https://developer.huawei.com/consumer/cn/deveco-studio/) 5.0+

```bash
hvigorw --mode module -p module=entry@default assembleHap
```

---

## License

MIT
