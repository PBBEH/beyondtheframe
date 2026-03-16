/**
 * EditorPage.ets
 * 主编辑器页面 - 多端自适应布局
 * sm(手机): 画布全屏 + 底部抽屉面板
 * md(平板): 左工具栏 + 右侧可收折面板
 * lg(2合1): 左工具栏宽 + 右侧面板常驻300vp
 * Beyond the Frame v1.0.0
 */

import router from '@ohos.router'
import mediaquery from '@ohos.mediaquery'
import promptAction from '@ohos.promptAction'
import { getEditorState, EditorState } from '../viewmodel/EditorState'
import { ProjectModel } from '../models/ProjectModel'
import { ExportConfig, ExportFormat, HistoryActionType, ToolType } from '../models/AppTypes'
import { LayerModel, createPixelLayer, createTextLayer } from '../models/LayerModel'
import { FileService } from '../services/FileService'
import { ExportService } from '../services/ExportService'
import { RenderEngine } from '../services/RenderEngine'
import { AIService } from '../services/AIService'
import { BP_SM, BP_MD, BP_LG, panelContentWidth } from '../utils/BreakpointUtil'

// 组件导入
import { TopToolbar, ToolOptionsBar, BottomStatusBar } from '../components/toolbar/TopToolbar'
import { LeftToolbar } from '../components/toolbar/LeftToolbar'
import { FloatingToolDock } from '../components/toolbar/FloatingToolDock'
import { BrushHUD } from '../components/toolbar/BrushHUD'
import { ColorWheelHUD } from '../components/toolbar/ColorWheelHUD'
import { LayerQuickPanel } from '../components/toolbar/LayerQuickPanel'
import { ContextBubble } from '../components/toolbar/ContextBubble'
import { MiniHistoryTree } from '../components/toolbar/MiniHistoryTree'
import { MainCanvas } from '../components/canvas/MainCanvas'
import { WorkspaceTabBar } from '../components/toolbar/WorkspaceTabBar'
import { FloatingPanel } from '../components/common/FloatingPanel'
import { LayerPanel } from '../components/panels/LayerPanel'
import { ColorPanel } from '../components/panels/ColorPanel'
import { AdjustmentPanel } from '../components/panels/AdjustmentPanel'
import { BrushPanel } from '../components/panels/BrushPanel'
import { HistoryPanel } from '../components/panels/HistoryPanel'
import { FilterPanel } from '../components/panels/FilterPanel'
import { AIPanel } from '../components/panels/AIPanel'
import { ExportDialog } from '../components/dialogs/ExportDialog'
import { NewCanvasDialog } from '../components/dialogs/NewCanvasDialog'

// ─── 面板标签定义 ──────────────────────────────────────────────────────────────
interface PanelTab {
  id: string
  icon: string
  label: string
}

const RIGHT_PANELS: Array<PanelTab> = [
  { id: 'layers',   icon: '⊟', label: '图层' },
  { id: 'colors',   icon: '◉', label: '颜色' },
  { id: 'adjust',   icon: '◑', label: '调整' },
  { id: 'brushes',  icon: '🖌', label: '笔刷' },
  { id: 'filters',  icon: '✦', label: '滤镜' },
  { id: 'ai',       icon: '🤖', label: 'AI' },
  { id: 'history',  icon: '⟲', label: '历史' },
]

// 手机底部抽屉精简标签（5个）
const PHONE_PANELS: Array<PanelTab> = [
  { id: 'layers',   icon: '⊟', label: '图层' },
  { id: 'colors',   icon: '◉', label: '颜色' },
  { id: 'brushes',  icon: '🖌', label: '笔刷' },
  { id: 'adjust',   icon: '◑', label: '调整' },
  { id: 'more',     icon: '⋯', label: '更多' },
]

// 「更多」子面板
const MORE_PANELS: Array<PanelTab> = [
  { id: 'filters',  icon: '✦', label: '滤镜' },
  { id: 'ai',       icon: '🤖', label: 'AI' },
  { id: 'history',  icon: '⟲', label: '历史' },
]

// 手机底部抽屉高度
const PHONE_DRAWER_COLLAPSED: number = 56   // handle(16) + tabs(40)
const PHONE_DRAWER_HALF: number = 340        // collapsed + content(284)
const PHONE_DRAWER_EXPANDED: number = 372   // legacy compat

@Entry
@Component
struct EditorPage {
  @State editorState: EditorState = getEditorState()
  @State activeRightPanel: string = 'layers'
  @State rightPanelVisible: boolean = true
  @State autoSaveTimer: number = -1

  // 断点响应
  @State _bp: string = BP_MD
  private _smQuery: mediaquery.MediaQueryListener = mediaquery.matchMediaSync('(width < 600vp)')
  private _lgQuery: mediaquery.MediaQueryListener = mediaquery.matchMediaSync('(min-width: 840vp)')

  // 手机底部抽屉
  @State _phoneDrawerOpen: boolean = false
  @State _phoneMoreExpanded: boolean = false  // 「更多」子菜单展开
  @State _phoneMorePanel: string = 'filters'  // 更多中选中的面板

  // 浮层显示控制
  @State showBrushHUD: boolean = true
  @State showColorHUD: boolean = true
  @State showLayerQuick: boolean = true
  @State showHistoryTree: boolean = false
  @State showFloatingDock: boolean = true

  // 容器尺寸（传给悬浮组件）
  @State _containerW: number = 0
  @State _containerH: number = 0

  // ContextBubble 状态
  @State _bubbleVisible: boolean = false
  @State _bubblePosX: number = 100
  @State _bubblePosY: number = 100

  // 文字输入对话框
  @State showTextInput: boolean = false
  @State textInputContent: string = ''

  private _fileService: FileService = FileService.getInstance()
  private _exportService: ExportService = ExportService.getInstance()
  private _renderEngine: RenderEngine = RenderEngine.getInstance()
  private _aiService: AIService = AIService.getInstance()

  private _exportDialogCtrl: CustomDialogController = new CustomDialogController({
    builder: ExportDialog({
      canvasWidth: this.editorState.project?.canvas.width ?? 1920,
      canvasHeight: this.editorState.project?.canvas.height ?? 1080,
      onExport: (config: ExportConfig, fileName: string) => {
        this._doExport(config, fileName)
      }
    }),
    alignment: DialogAlignment.Center,
    customStyle: true,
    maskColor: '#80000000',
  })

  private _newCanvasDialogCtrl: CustomDialogController = new CustomDialogController({
    builder: NewCanvasDialog({
      onConfirm: (project: ProjectModel) => {
        this.editorState.project = project
        this._renderEngine.initCanvas(project.canvas.width, project.canvas.height)
        if (project.layers.length > 0) {
          this._renderEngine.fillLayer(project.layers[0].id, project.canvas.backgroundColor)
        }
      }
    }),
    alignment: DialogAlignment.Center,
    customStyle: true,
    maskColor: '#80000000',
  })

  aboutToAppear(): void {
    // 初始化断点
    this._updateBp()
    this._smQuery.on('change', (_: mediaquery.MediaQueryResult) => { this._updateBp() })
    this._lgQuery.on('change', (_: mediaquery.MediaQueryResult) => { this._updateBp() })

    // 如果没有项目，创建默认项目
    if (!this.editorState.project) {
      const project = new ProjectModel(1920, 1080, '未命名')
      this.editorState.project = project
      this._renderEngine.initCanvas(1920, 1080)
      this._renderEngine.fillLayer(project.layers[0].id, '#FFFFFFFF')
      this.editorState.pushInitialHistory()
    }

    this._startAutoSave()
    this._aiService.loadModels()
  }

  aboutToDisappear(): void {
    if (this.autoSaveTimer >= 0) {
      clearInterval(this.autoSaveTimer)
    }
    this._smQuery.off('change')
    this._lgQuery.off('change')
  }

  private _updateBp(): void {
    if (this._smQuery.matches) {
      this._bp = BP_SM
    } else if (this._lgQuery.matches) {
      this._bp = BP_LG
    } else {
      this._bp = BP_MD
    }
  }

  private _startAutoSave(): void {
    this.autoSaveTimer = setInterval(async () => {
      if (this.editorState.project?.isDirty) {
        await this._autoSave()
      }
    }, 30000) as number
  }

  private async _autoSave(): Promise<void> {
    const project = this.editorState.project
    if (!project) return
    const layerPixelData: Map<string, string> = new Map()
    for (const layer of project.layers) {
      const data = this._renderEngine.serializeLayerToBase64(layer.id)
      if (data) layerPixelData.set(layer.id, data)
    }
    const filesDir = '/data/storage/el2/base/files'
    await this._fileService.autoSave(project, filesDir, layerPixelData)
  }

  private async _saveProject(): Promise<void> {
    const project = this.editorState.project
    if (!project) return
    if (!project.filePath) {
      promptAction.showToast({ message: '保存功能开发中', duration: 2000 })
      return
    }
    this.editorState.startProcessing('保存中...')
    const layerPixelData: Map<string, string> = new Map()
    for (const layer of project.layers) {
      const data = this._renderEngine.serializeLayerToBase64(layer.id)
      if (data) layerPixelData.set(layer.id, data)
    }
    const ok = await this._fileService.saveProject(project, project.filePath, layerPixelData)
    this.editorState.stopProcessing()
    promptAction.showToast({ message: ok ? '保存成功' : '保存失败', duration: 2000 })
  }

  private async _loadProject(filePath: string): Promise<void> {
    this.editorState.startProcessing('加载中...')
    const result = await this._fileService.loadProject(filePath)
    if (!result.project) {
      this.editorState.stopProcessing()
      promptAction.showToast({ message: '加载失败', duration: 2000 })
      return
    }
    const project = result.project
    this._renderEngine.initCanvas(project.canvas.width, project.canvas.height)
    for (const layer of project.layers) {
      const data = result.layerPixelData.get(layer.id) ?? ''
      if (data) {
        this._renderEngine.deserializeLayerFromBase64(
          layer.id, data, project.canvas.width, project.canvas.height
        )
      }
    }
    this.editorState.project = project
    this.editorState.history.clear()
    this.editorState.pushInitialHistory()
    this.editorState.stopProcessing()
    promptAction.showToast({ message: '加载成功', duration: 1500 })
  }

  private async _doExport(config: ExportConfig, fileName: string): Promise<void> {
    const project = this.editorState.project
    if (!project) return
    this.editorState.startProcessing('导出中...')
    const outputPath = `/data/storage/el2/base/files/${fileName}.${config.format}`
    const ok = await this._exportService.exportImage(
      project.layers,
      project.canvas.backgroundColor,
      config,
      outputPath,
      (progress) => {
        this.editorState.ui.processingMessage = `导出中... ${Math.round(progress * 100)}%`
      }
    )
    this.editorState.stopProcessing()
    promptAction.showToast({
      message: ok ? `导出成功: ${fileName}.${config.format}` : '导出失败，请检查存储权限',
      duration: 3000
    })
  }

  private _handleLongPress(screenX: number, screenY: number): void {
    this._bubblePosX = screenX
    this._bubblePosY = screenY
    this._bubbleVisible = true
  }

  private _toggleFloatingHUDs(): void {
    const anyVisible = this.showBrushHUD || this.showColorHUD || this.showLayerQuick
    this.showBrushHUD = !anyVisible
    this.showColorHUD = !anyVisible
    this.showLayerQuick = !anyVisible
  }

  // ─── 主布局入口 ────────────────────────────────────────────────────────────────
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        // ── 顶部工具栏 ───────────────────────────────────────────────────────
        if (this._bp === BP_SM) {
          this._buildPhoneTopBar()
        } else {
          TopToolbar({
            editorState: $editorState,
            onSave: () => { this._saveProject() },
            onExport: () => { this._exportDialogCtrl.open() },
            onNewCanvas: () => { this._newCanvasDialogCtrl.open() }
          })
          ToolOptionsBar({ editorState: $editorState })
        }

        // ── 编辑主区 ─────────────────────────────────────────────────────────
        Row({ space: 0 }) {
          // 画布区域
          Stack({ alignContent: Alignment.TopStart }) {
            MainCanvas({
              editorState: $editorState,
              onLongPress: (x: number, y: number) => { this._handleLongPress(x, y) },
              onTextPlacement: (_x: number, _y: number) => { this.showTextInput = true }
            })
              .width('100%')
              .height('100%')

            // 左侧工具区（悬浮可拖拽）
            if (this._bp !== BP_SM) {
              LeftToolbar({
                editorState: $editorState,
                floating: true,
                containerW: this._containerW,
                containerH: this._containerH,
                startX: 12,
                startY: 72,
              })
              .zIndex(120)
            }

            // FloatingToolDock：手机始终显示（替代左工具栏），平板可切换
            if (this.showFloatingDock || this._bp === BP_SM) {
              FloatingToolDock({
                editorState: $editorState,
                containerW: this._containerW,
                containerH: this._containerH,
              })
                .shadow({ radius: 20, color: '#606C63FF', offsetX: 0, offsetY: 0 })
            }

            // BrushHUD：手机隐藏（通过底部抽屉笔刷面板访问）
            if (this._bp !== BP_SM && this.showBrushHUD && (
              this.editorState.tool.activeTool === ToolType.Brush ||
              this.editorState.tool.activeTool === ToolType.Eraser ||
              this.editorState.tool.activeTool === ToolType.Clone ||
              this.editorState.tool.activeTool === ToolType.Heal ||
              this.editorState.tool.activeTool === ToolType.Smudge ||
              this.editorState.tool.activeTool === ToolType.Dodge ||
              this.editorState.tool.activeTool === ToolType.Burn
            )) {
              BrushHUD({
                editorState: $editorState,
                containerW: this._containerW,
                containerH: this._containerH,
              })
                .shadow({ radius: 24, color: '#806C63FF', offsetX: 0, offsetY: 0 })
            }

            // ColorWheelHUD：手机隐藏（通过底部抽屉颜色面板访问）
            if (this.showColorHUD && this._bp !== BP_SM) {
              ColorWheelHUD({
                editorState: $editorState,
                containerW: this._containerW,
                containerH: this._containerH,
              })
                .shadow({ radius: 24, color: '#806C63FF', offsetX: 0, offsetY: 0 })
            }

            // LayerQuickPanel：手机隐藏（通过底部抽屉图层面板访问）
            if (this._bp !== BP_SM && this.showLayerQuick) {
              LayerQuickPanel({
                editorState: $editorState,
                containerW: this._containerW,
                containerH: this._containerH,
              })
                .shadow({ radius: 20, color: '#806C63FF', offsetX: 0, offsetY: 0 })
            }

            // MiniHistoryTree：手机隐藏（通过底部抽屉历史面板访问）
            if (this._bp !== BP_SM && this.showHistoryTree) {
              MiniHistoryTree({
                editorState: $editorState,
                containerW: this._containerW,
                containerH: this._containerH,
              })
                .shadow({ radius: 20, color: '#806C63FF', offsetX: 0, offsetY: 0 })
            }

            // 右侧面板切换器（悬浮）
            if (this._bp !== BP_SM) {
              FloatingPanel({
                title: '',
                width: 64,
                height: Math.max(220, Math.min(this._containerH - 200, 420)),
                containerW: this._containerW,
                containerH: this._containerH,
                startX: Math.max(16, this._containerW - 64 - 16 - 320),
                startY: 160,
                showHeader: false,
                allowCollapse: false,
                glowColor: '#FF3A3A6A',
                content: () => {
                  Column({ space: 2 }) {
                    ForEach(RIGHT_PANELS, (panel: PanelTab) => {
                      Column({ space: 2 }) {
                        Text(panel.icon)
                          .fontSize(16)
                          .fontColor(this.activeRightPanel === panel.id ? '#FF6C63FF' : '#FF8888AA')
                        Text(panel.label)
                          .fontSize(8)
                          .fontColor(this.activeRightPanel === panel.id ? '#FF6C63FF' : '#FF6B6B8A')
                      }
                      .width(52)
                      .height(50)
                      .justifyContent(FlexAlign.Center)
                      .alignItems(HorizontalAlign.Center)
                      .backgroundColor(this.activeRightPanel === panel.id ? '#FF1E1E3A' : '#00000000')
                      .borderRadius(10)
                      .onClick(() => {
                        if (this.activeRightPanel === panel.id && this.rightPanelVisible) {
                          this.rightPanelVisible = false
                        } else {
                          this.activeRightPanel = panel.id
                          this.rightPanelVisible = true
                        }
                      })
                    }, (p: PanelTab) => p.id)
                  }
                  .width('100%')
                  .padding({ top: 6, bottom: 6 })
                }
              })
            }

            // 右侧功能面板（悬浮可拖拽）
            if (this._bp !== BP_SM && this.rightPanelVisible) {
              if (this.activeRightPanel === 'layers') {
                FloatingPanel({
                  title: '图层',
                  width: 300,
                  height: Math.max(320, Math.min(this._containerH - 120, 640)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 80,
                  content: () => { LayerPanel({ editorState: $editorState }) }
                })
              } else if (this.activeRightPanel === 'colors') {
                FloatingPanel({
                  title: '颜色',
                  width: 280,
                  height: Math.max(280, Math.min(this._containerH - 140, 520)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 90,
                  content: () => { ColorPanel({ editorState: $editorState }) }
                })
              } else if (this.activeRightPanel === 'adjust') {
                FloatingPanel({
                  title: '调整',
                  width: 300,
                  height: Math.max(320, Math.min(this._containerH - 120, 640)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 96,
                  content: () => { AdjustmentPanel({ editorState: $editorState }) }
                })
              } else if (this.activeRightPanel === 'brushes') {
                FloatingPanel({
                  title: '笔刷',
                  width: 280,
                  height: Math.max(300, Math.min(this._containerH - 140, 560)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 100,
                  content: () => { BrushPanel({ editorState: $editorState }) }
                })
              } else if (this.activeRightPanel === 'filters') {
                FloatingPanel({
                  title: '滤镜',
                  width: 300,
                  height: Math.max(300, Math.min(this._containerH - 140, 560)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 104,
                  content: () => { FilterPanel({ editorState: $editorState }) }
                })
              } else if (this.activeRightPanel === 'ai') {
                FloatingPanel({
                  title: 'AI',
                  width: 320,
                  height: Math.max(320, Math.min(this._containerH - 120, 660)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 92,
                  content: () => { AIPanel({ editorState: $editorState }) }
                })
              } else if (this.activeRightPanel === 'history') {
                FloatingPanel({
                  title: '历史',
                  width: 280,
                  height: Math.max(260, Math.min(this._containerH - 180, 520)),
                  containerW: this._containerW,
                  containerH: this._containerH,
                  alignRight: true,
                  startY: 120,
                  content: () => { HistoryPanel({ editorState: $editorState }) }
                })
              }
            }

            // ContextBubble
            if (this._bubbleVisible) {
              ContextBubble({
                editorState: $editorState,
                visible: $_bubbleVisible,
                posX: this._bubblePosX,
                posY: this._bubblePosY,
                containerW: this._containerW,
                containerH: this._containerH,
              })
              .position({ x: 0, y: 0 })
              .zIndex(200)
            }

            // 文字输入对话框
            if (this.showTextInput) {
              this._buildTextInputOverlay()
            }
          }
          .layoutWeight(1)
          .height('100%')
          .backgroundColor('#FF000000')
          .onAreaChange((_, area) => {
            this._containerW = area.width as number
            this._containerH = area.height as number
          })
        }
        .layoutWeight(1)

        // 底部状态栏：平板/2合1
        if (this._bp !== BP_SM) {
          BottomStatusBar({ editorState: $editorState })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FF000000')

      // 悬浮工作区标签栏（手机隐藏 - 由底部工具条+抽屉替代）
      if (this._bp !== BP_SM) {
        WorkspaceTabBar({
          editorState: $editorState,
          containerW: this._containerW,
          containerH: this._containerH,
          onTabChange: (tabId: string) => {
            const tabPanelMap: Record<string, string> = {
              'draw': 'brushes',
              'select': 'layers',
              'vector': 'layers',
              'text': 'layers',
              'adjust': 'adjust',
              'mask': 'layers',
            }
            const mapped = tabPanelMap[tabId]
            if (mapped) {
              this.activeRightPanel = mapped
              this.rightPanelVisible = true
            }
          }
        })
      }

      // 全局处理中遮罩
      if (this.editorState.ui.isProcessing) {
        Column() {
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
              .color('#FF6C63FF')
            Text(this.editorState.ui.processingMessage)
              .fontSize(13)
              .fontColor('#FFB0B0C8')
              .margin({ top: 12 })
          }
          .padding(32)
          .backgroundColor('#DD000000')
          .borderRadius(16)
          .border({ width: 1, color: '#FF2A2A4A', style: BorderStyle.Solid })
          .shadow({ radius: 32, color: '#806C63FF', offsetX: 0, offsetY: 0 })
          .backdropBlur(20)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#60000000')
        .zIndex(500)
      }

      // ── 手机底部抽屉：叠加在画布上 ──────────────────────────────────────
      if (this._bp === BP_SM) {
        this._buildPhoneBottomDrawer()
      }
    }
    .width('100%')
    .height('100%')
  }

  // ─── 手机顶部紧凑工具栏 ────────────────────────────────────────────────────
  @Builder
  _buildPhoneTopBar() {
    Row({ space: 0 }) {
      // 返回按钮
      Text('←')
        .fontSize(22)
        .fontColor('#FF8888AA')
        .width(40).height(44)
        .textAlign(TextAlign.Center)
        .onClick(() => { router.back() })

      // 项目名
      Text(this.editorState.project?.name ?? '未命名')
        .fontSize(14)
        .fontColor('#FFFFFFFF')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .padding({ left: 4 })

      // 撤销
      Text('↩')
        .fontSize(20)
        .fontColor(this.editorState.history.canUndo ? '#FF6C63FF' : '#FF3A3A5A')
        .width(40).height(44)
        .textAlign(TextAlign.Center)
        .opacity(this.editorState.history.canUndo ? 1.0 : 0.35)
        .onClick(() => { this.editorState.undo() })

      // 重做
      Text('↪')
        .fontSize(20)
        .fontColor(this.editorState.history.canRedo ? '#FF6C63FF' : '#FF3A3A5A')
        .width(40).height(44)
        .textAlign(TextAlign.Center)
        .opacity(this.editorState.history.canRedo ? 1.0 : 0.35)
        .onClick(() => { this.editorState.redo() })

      // 更多菜单（保存/导出）
      Text('⋯')
        .fontSize(20)
        .fontColor('#FF8888AA')
        .width(44).height(44)
        .textAlign(TextAlign.Center)
        .onClick(() => { this._saveProject() })
    }
    .width('100%')
    .height(44)
    .backgroundColor('#F0000000')
    .border({ width: { bottom: 1 }, color: '#FF2A2A4A', style: BorderStyle.Solid })
    .shadow({ radius: 12, color: '#406C63FF', offsetX: 0, offsetY: 2 })
  }

  // ─── 手机底部抽屉面板（叠加层） ───────────────────────────────────────────
  @Builder
  _buildPhoneBottomDrawer() {
    Column() {
      // 拖拽把手
      Row() {
        Row()
          .width(36).height(4)
          .borderRadius(2)
          .backgroundColor('#FF4A4A6A')
      }
      .width('100%')
      .height(16)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this._phoneDrawerOpen = !this._phoneDrawerOpen
        if (!this._phoneDrawerOpen) {
          this._phoneMoreExpanded = false
        }
      })

      // 横向标签栏（5个精简标签）
      Row({ space: 0 }) {
        ForEach(PHONE_PANELS, (panel: PanelTab) => {
          Column({ space: 2 }) {
            Text(panel.icon)
              .fontSize(this._isPhonePanelActive(panel.id) ? 18 : 16)
              .fontColor(this._isPhonePanelActive(panel.id) ? '#FF6C63FF' : '#FF8888AA')
              .animation({ duration: 120 })
            Text(panel.label)
              .fontSize(9)
              .fontColor(this._isPhonePanelActive(panel.id) ? '#FF6C63FF' : '#FF6B6B8A')
              .animation({ duration: 120 })
          }
          .layoutWeight(1)
          .height(40)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor(
            this._isPhonePanelActive(panel.id) ? '#FF1A1A2E' : '#00000000'
          )
          .shadow(this._isPhonePanelActive(panel.id) ? {
            radius: 10, color: '#606C63FF', offsetX: 0, offsetY: 0,
          } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
          .animation({ duration: 150 })
          .onClick(() => {
            if (panel.id === 'more') {
              if (this._phoneMoreExpanded && this._phoneDrawerOpen) {
                this._phoneDrawerOpen = false
                this._phoneMoreExpanded = false
              } else {
                this._phoneMoreExpanded = true
                this.activeRightPanel = this._phoneMorePanel
                this._phoneDrawerOpen = true
              }
            } else {
              this._phoneMoreExpanded = false
              if (this.activeRightPanel === panel.id && this._phoneDrawerOpen) {
                this._phoneDrawerOpen = false
              } else {
                this.activeRightPanel = panel.id
                this._phoneDrawerOpen = true
              }
            }
          })
        }, (p: PanelTab) => p.id)
      }
      .width('100%')
      .height(40)
      .border({ width: { top: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

      // 「更多」子标签栏
      if (this._phoneDrawerOpen && this._phoneMoreExpanded) {
        Row({ space: 0 }) {
          ForEach(MORE_PANELS, (panel: PanelTab) => {
            Row({ space: 4 }) {
              Text(panel.icon)
                .fontSize(14)
                .fontColor(this.activeRightPanel === panel.id ? '#FF6C63FF' : '#FF8888AA')
              Text(panel.label)
                .fontSize(11)
                .fontColor(this.activeRightPanel === panel.id ? '#FF6C63FF' : '#FF6B6B8A')
                .fontWeight(this.activeRightPanel === panel.id ? FontWeight.Medium : FontWeight.Normal)
            }
            .layoutWeight(1)
            .height(32)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.activeRightPanel === panel.id ? '#FF1A1A2E' : '#00000000')
            .borderRadius(6)
            .onClick(() => {
              this.activeRightPanel = panel.id
              this._phoneMorePanel = panel.id
            })
          }, (p: PanelTab) => p.id)
        }
        .width('100%')
        .height(36)
        .padding({ left: 8, right: 8 })
        .backgroundColor('#FF0A0A14')
        .border({ width: { top: 1 }, color: '#FF1E1E2A', style: BorderStyle.Solid })
      }

      // 面板内容区（展开时显示）
      if (this._phoneDrawerOpen) {
        Scroll() {
          Column() {
            if (this.activeRightPanel === 'layers') {
              LayerPanel({ editorState: $editorState })
            } else if (this.activeRightPanel === 'colors') {
              ColorPanel({ editorState: $editorState })
            } else if (this.activeRightPanel === 'adjust') {
              AdjustmentPanel({ editorState: $editorState })
            } else if (this.activeRightPanel === 'brushes') {
              BrushPanel({ editorState: $editorState })
            } else if (this.activeRightPanel === 'filters') {
              FilterPanel({ editorState: $editorState })
            } else if (this.activeRightPanel === 'ai') {
              AIPanel({ editorState: $editorState })
            } else if (this.activeRightPanel === 'history') {
              HistoryPanel({ editorState: $editorState })
            }
          }
        }
        .height(this._phoneMoreExpanded ? 248 : 284)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .backgroundColor('#FF060610')
    .borderRadius({ topLeft: 16, topRight: 16 })
    .border({ width: { top: 1.5 }, color: '#FF3A3A6A', style: BorderStyle.Solid })
    .shadow({ radius: 36, color: '#996C63FF', offsetX: 0, offsetY: -4 })
    .position({ x: 0, y: '100%' })
    .translate({ y: this._phoneDrawerOpen ? -PHONE_DRAWER_HALF : -PHONE_DRAWER_COLLAPSED })
    .animation({ duration: 220, curve: Curve.EaseOut })
    .zIndex(100)
  }

  private _isPhonePanelActive(panelId: string): boolean {
    if (!this._phoneDrawerOpen) return false
    if (panelId === 'more') return this._phoneMoreExpanded
    return this.activeRightPanel === panelId && !this._phoneMoreExpanded
  }

  // ─── 平板/2合1 右侧面板 ───────────────────────────────────────────────────
  @Builder
  _buildSidePanel() {
    if (this.rightPanelVisible || this._bp === BP_LG) {
      Row({ space: 0 }) {
        // 纵向标签切换栏
        Column({ space: 0 }) {
          ForEach(RIGHT_PANELS, (panel: PanelTab) => {
            Column({ space: 2 }) {
              Text(panel.icon)
                .fontSize(16)
                .fontColor(this.activeRightPanel === panel.id ? '#FF6C63FF' : '#FF8888AA')
                .animation({ duration: 150 })
              Text(panel.label)
                .fontSize(9)
                .fontColor(this.activeRightPanel === panel.id ? '#FF6C63FF' : '#FF6B6B8A')
                .animation({ duration: 150 })
            }
            .width(44)
            .height(this._bp === BP_LG ? 56 : 52)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor(this.activeRightPanel === panel.id ? '#FF1E1E3A' : '#00000000')
            .borderRadius({ topLeft: 8, bottomLeft: 8 })
            .shadow(this.activeRightPanel === panel.id ? {
              radius: 10, color: '#606C63FF', offsetX: 0, offsetY: 0,
            } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
            .onClick(() => {
              if (this.activeRightPanel === panel.id && this._bp !== BP_LG) {
                this.rightPanelVisible = false
              } else {
                this.activeRightPanel = panel.id
                this.rightPanelVisible = true
              }
            })
          }, (p: PanelTab) => p.id)

          Blank()

          // 浮层切换
          Column({ space: 2 }) {
            Text('⬡').fontSize(14).fontColor('#FF6B6B8A')
            Text('浮层').fontSize(9).fontColor('#FF6B6B8A')
          }
          .width(44).height(44)
          .justifyContent(FlexAlign.Center)
          .onClick(() => { this._toggleFloatingHUDs() })

          // 收起按钮（2合1不显示：面板常驻）
          if (this._bp !== BP_LG) {
            Column() {
              Text('›').fontSize(18).fontColor('#FF6B6B8A')
            }
            .width(44).height(36)
            .justifyContent(FlexAlign.Center)
            .onClick(() => { this.rightPanelVisible = false })
          }
        }
        .width(44)
        .height('100%')
        .backgroundColor('#FF050505')
        .border({ width: { right: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })

        // 面板内容
        Column() {
          if (this.activeRightPanel === 'layers') {
            LayerPanel({ editorState: $editorState })
          } else if (this.activeRightPanel === 'colors') {
            ColorPanel({ editorState: $editorState })
          } else if (this.activeRightPanel === 'adjust') {
            AdjustmentPanel({ editorState: $editorState })
          } else if (this.activeRightPanel === 'brushes') {
            BrushPanel({ editorState: $editorState })
          } else if (this.activeRightPanel === 'filters') {
            FilterPanel({ editorState: $editorState })
          } else if (this.activeRightPanel === 'ai') {
            AIPanel({ editorState: $editorState })
          } else if (this.activeRightPanel === 'history') {
            HistoryPanel({ editorState: $editorState })
          }
        }
        .width(panelContentWidth(this._bp))
        .height('100%')
        .backgroundColor('#FF080810')
      }
      .shadow({ radius: 16, color: '#406C63FF', offsetX: -2, offsetY: 0 })
      .animation({ duration: 200, curve: Curve.EaseOut })
    } else {
      // 收起时的展开条
      Column() {
        Text('‹').fontSize(18).fontColor('#FF6B6B8A')
      }
      .width(20)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#FF050505')
      .border({ width: { left: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
      .onClick(() => { this.rightPanelVisible = true })
    }
  }

  // ─── 文字输入浮层 ──────────────────────────────────────────────────────────
  @Builder
  _buildTextInputOverlay() {
    Column({ space: 16 }) {
      Text('添加文字').fontSize(16).fontColor('#FFFFFFFF').fontWeight(FontWeight.Bold)

      TextArea({ placeholder: '输入文字...', text: this.textInputContent })
        .fontSize(16)
        .fontColor('#FFFFFFFF')
        .backgroundColor('#FF1A1A2A')
        .border({ width: 1, color: '#FF6C63FF', style: BorderStyle.Solid })
        .borderRadius(8)
        .width('100%')
        .height(120)
        .padding(12)
        .onChange((v: string) => { this.textInputContent = v })

      Row({ space: 12 }) {
        Row() {
          Text('取消').fontSize(13).fontColor('#FFB0B0C8')
        }
        .layoutWeight(1).height(40)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FF1E1E2E')
        .borderRadius(8)
        .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
        .onClick(() => {
          this.showTextInput = false
          this.textInputContent = ''
        })

        Row() {
          Text('添加').fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
        }
        .layoutWeight(1).height(40)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FF6C63FF')
        .borderRadius(8)
        .shadow({ radius: 8, color: '#806C63FF', offsetX: 0, offsetY: 0 })
        .onClick(() => {
          if (this.textInputContent.trim().length > 0) {
            this._addTextLayer(this.textInputContent)
          }
          this.showTextInput = false
          this.textInputContent = ''
        })
      }
      .width('100%')
    }
    .width(this._bp === BP_SM ? '85%' : 320)
    .padding(24)
    .backgroundColor('#FF141420')
    .borderRadius(16)
    .border({ width: 1, color: '#FF2A2A4A', style: BorderStyle.Solid })
    .shadow({ radius: 24, color: '#80000020', offsetX: 0, offsetY: 8 })
    .position({ x: this._containerW / 2 - (this._bp === BP_SM ? this._containerW * 0.425 : 160),
                y: this._containerH / 2 - 120 })
    .zIndex(300)
  }

  private _addTextLayer(content: string): void {
    const project = this.editorState.project
    if (!project) return
    const layer = createTextLayer(content)
    const ctx = this._renderEngine.getLayerContext(layer.id)
    if (layer.textProps) {
      const tp = layer.textProps
      ctx.font = `${tp.fontWeight === FontWeight.Bold ? 'bold' : 'normal'} ${tp.fontSize}px ${tp.fontFamily}`
      ctx.fillStyle = tp.color
      ctx.textAlign = 'left'
      ctx.textBaseline = 'top'
      if (tp.shadowBlur > 0) {
        ctx.shadowColor = tp.shadowColor
        ctx.shadowBlur = tp.shadowBlur
        ctx.shadowOffsetX = tp.shadowOffsetX
        ctx.shadowOffsetY = tp.shadowOffsetY
      }
      ctx.fillText(content, 50, 50, project.canvas.width - 100)
    }
    project.layers.unshift(layer)
    project.activeLayerIndex = 0
    this.editorState.pushHistory(HistoryActionType.TextEdit, '添加文字')
    promptAction.showToast({ message: '文字图层已添加', duration: 1500 })
  }
}
