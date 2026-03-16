/**
 * MainCanvas.ets
 * 主画布组件 - 手势处理、视口管理、图层渲染
 * Beyond the Frame v1.0.0
 */

import { EditorState } from '../../viewmodel/EditorState'
import { RenderEngine } from '../../services/RenderEngine'
import { VectorEngine, PenToolState } from '../../services/VectorEngine'
import { GradientEngine } from '../../services/GradientEngine'
import { ToolType, HistoryActionType, SymmetryMode, GradientType, ShapeType, LayerType, Point2D, VectorPath, MIN_ZOOM, MAX_ZOOM } from '../../models/AppTypes'
import { BrushPreset } from '../../models/BrushModel'
import { LayerModel } from '../../models/LayerModel'
import {
  drawBrushDab, drawBrushStroke, drawSelectionRect,
  drawSelectionEllipse, drawTransformHandles, drawGrid, drawRuler
} from '../../utils/CanvasUtils'
import { clamp } from '../../utils/MathUtils'
import { rgbaToHex } from '../../utils/ColorUtils'

@Component
export struct MainCanvas {
  @Link editorState: EditorState

  private _renderEngine: RenderEngine = RenderEngine.getInstance()
  private _vectorEngine: VectorEngine = VectorEngine.getInstance()
  private _gradientEngine: GradientEngine = GradientEngine.getInstance()

  private _displayCtxSettings: RenderingContextSettings = new RenderingContextSettings(true)
  private _displayCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this._displayCtxSettings)

  // ─── 绘制状态 ─────────────────────────────────────────────────────────────────
  @State _isDrawing: boolean = false
  private _lastX: number = 0
  private _lastY: number = 0
  private _lastPressure: number = 1.0

  // 选区绘制状态
  private _selStartX: number = 0
  private _selStartY: number = 0

  // 套索路径点
  private _lassoPoints: Point2D[] = []

  // 渐变拖拽
  private _gradientStartX: number = 0
  private _gradientStartY: number = 0
  private _gradientDragging: boolean = false

  // 形状绘制
  private _shapeStartX: number = 0
  private _shapeStartY: number = 0
  private _shapeCurX: number = 0
  private _shapeCurY: number = 0
  private _shapeDrawing: boolean = false

  // 平移手势起始值
  private _panStartX: number = 0
  private _panStartY: number = 0
  private _panViewX: number = 0
  private _panViewY: number = 0

  // 捏合手势起始缩放
  private _pinchStartZoom: number = 1.0

  // 多点触控状态
  private _touchCount: number = 0
  private _touch1X: number = 0
  private _touch1Y: number = 0
  private _touch2X: number = 0
  private _touch2Y: number = 0
  private _pinchStartDist: number = 0
  private _pinchStartZoom2: number = 1.0
  private _pinchStartPanX: number = 0
  private _pinchStartPanY: number = 0
  private _pinchStartMidX: number = 0
  private _pinchStartMidY: number = 0
  private _isNavigating: boolean = false

  // 动画帧（蚂蚁线）
  private _animTimer: number = -1
  private _animTime: number = 0

  // 容器尺寸
  @State _containerW: number = 0
  @State _containerH: number = 0

  // 重绘触发器
  @State _redrawTick: number = 0

  // 长按计时器（用于 ContextBubble）
  private _longPressTimer: number = -1
  onLongPress: (x: number, y: number) => void = () => {}
  onTextPlacement: (x: number, y: number) => void = () => {}

  aboutToAppear(): void {
    // 启动蚂蚁线动画（同时用于刷新显示）
    this._animTimer = setInterval(() => {
      this._animTime++
      if (this.editorState.selection.hasSelection || this._shapeDrawing || this._gradientDragging) {
        this._redrawTick++
        this._render()
      }
    }, 80) as number
  }

  aboutToDisappear(): void {
    if (this._animTimer >= 0) {
      clearInterval(this._animTimer)
    }
    if (this._longPressTimer >= 0) {
      clearTimeout(this._longPressTimer)
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 标尺（水平）
      if (this.editorState.ui.showRuler) {
        Canvas(this._displayCtx)
          .width('100%')
          .height(20)
          .position({ x: 20, y: 0 })
          .onReady(() => {
            drawRuler(
              this._displayCtx, true,
              this._containerW - 20, 20,
              this.editorState.viewport.zoom,
              this.editorState.viewport.panX
            )
          })

        // 标尺（垂直）
        Canvas(this._displayCtx)
          .width(20)
          .height('100%')
          .position({ x: 0, y: 20 })
          .onReady(() => {
            drawRuler(
              this._displayCtx, false,
              this._containerH - 20, 20,
              this.editorState.viewport.zoom,
              this.editorState.viewport.panY
            )
          })
      }

      // 主画布
      Canvas(this._displayCtx)
        .width('100%')
        .height('100%')
        .margin({
          left: this.editorState.ui.showRuler ? 20 : 0,
          top: this.editorState.ui.showRuler ? 20 : 0,
        })
        .onReady(() => {
          this._onCanvasReady()
        })
        .onAreaChange((_, newArea) => {
          this._containerW = newArea.width as number
          this._containerH = newArea.height as number
          this.editorState.viewport.containerWidth = this._containerW
          this.editorState.viewport.containerHeight = this._containerH
          this._initRenderEngine()
          this._render()
        })
        .onTouch((event: TouchEvent) => {
          this._onTouchEvent(event)
        })
        .priorityGesture(
          GestureGroup(GestureMode.Parallel,
            PinchGesture({ fingers: 2, distance: 1 })
              .onActionStart(() => {
                this._isNavigating = true
                this._pinchStartZoom2 = this.editorState.viewport.zoom
                this._pinchStartPanX = this.editorState.viewport.panX
                this._pinchStartPanY = this.editorState.viewport.panY
                if (this._isDrawing) { this._isDrawing = false }
                if (this._longPressTimer >= 0) { clearTimeout(this._longPressTimer); this._longPressTimer = -1 }
              })
              .onActionUpdate((event: GestureEvent) => {
                const newZoom = clamp(this._pinchStartZoom2 * event.scale, MIN_ZOOM, MAX_ZOOM)
                const px = event.pinchCenterX
                const py = event.pinchCenterY
                const startCx = this._containerW / 2 + this._pinchStartPanX
                const startCy = this._containerH / 2 + this._pinchStartPanY
                const canvasX = (px - startCx) / this._pinchStartZoom2
                const canvasY = (py - startCy) / this._pinchStartZoom2
                this.editorState.viewport.zoom = newZoom
                this.editorState.viewport.panX = px - (canvasX * newZoom + this._containerW / 2)
                this.editorState.viewport.panY = py - (canvasY * newZoom + this._containerH / 2)
                this._render()
              })
              .onActionEnd(() => {
                setTimeout(() => { this._isNavigating = false }, 150)
              }),
            PanGesture({ fingers: 2, direction: PanDirection.All, distance: 1 })
              .onActionStart(() => {
                this._pinchStartPanX = this.editorState.viewport.panX
                this._pinchStartPanY = this.editorState.viewport.panY
                this._isNavigating = true
                if (this._isDrawing) { this._isDrawing = false }
                if (this._longPressTimer >= 0) { clearTimeout(this._longPressTimer); this._longPressTimer = -1 }
              })
              .onActionUpdate((event: GestureEvent) => {
                this.editorState.viewport.panX = this._pinchStartPanX + event.offsetX
                this.editorState.viewport.panY = this._pinchStartPanY + event.offsetY
                this._render()
              })
              .onActionEnd(() => {
                setTimeout(() => { this._isNavigating = false }, 150)
              })
          )
        )

      // AI 处理遮罩
      if (this.editorState.ui.isProcessing) {
        Column() {
          LoadingProgress()
            .color('#FF6C63FF')
            .width(48).height(48)
          Text(this.editorState.ui.processingMessage)
            .fontSize(14)
            .fontColor('#FFFFFFFF')
            .margin({ top: 12 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#A0000000')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF000000')
  }

  // ─── 初始化 ─────────────────────────────────────────────────────────────────
  private _onCanvasReady(): void {
    this._initRenderEngine()
    this._render()
  }

  private _initRenderEngine(): void {
    const project = this.editorState.project
    if (!project) return
    const w = project.canvas.width
    const h = project.canvas.height
    this._renderEngine.initCanvas(w, h)

    // 确保各图层画布存在
    for (const layer of project.layers) {
      this._renderEngine.getLayerContext(layer.id)
    }

    // 设置初始视口（适应屏幕）
    if (this.editorState.viewport.zoom === 1.0 && this._containerW > 0) {
      this.editorState.viewport.fitToScreen(w, h)
    }
  }

  // ─── 触摸事件处理（单指绘制 + 多指导航辅助） ────────────────────────────────
  private _onTouchEvent(event: TouchEvent): void {
    const touches = event.touches
    const touchCount = touches.length

    // 更新光标坐标
    if (touchCount > 0) {
      const t = touches[0]
      const pt = this.editorState.viewport.screenToCanvas(t.x, t.y)
      this.editorState.ui.cursorX = pt.x
      this.editorState.ui.cursorY = pt.y
    }

    if (event.type === TouchType.Down) {
      this._touchCount = touchCount

      if (touchCount === 1 && !this._isNavigating) {
        // 单指按下 - 开始绘制
        const t = touches[0]
        this._touch1X = t.x
        this._touch1Y = t.y

        // 长按检测
        if (this._longPressTimer >= 0) {
          clearTimeout(this._longPressTimer)
        }
        this._longPressTimer = setTimeout(() => {
          if (this._touchCount === 1 && !this._isNavigating) {
            this.onLongPress(this._touch1X, this._touch1Y)
          }
          this._longPressTimer = -1
        }, 600) as number

        const pt = this.editorState.viewport.screenToCanvas(t.x, t.y)
        this._handleToolStart(pt.x, pt.y, 1.0)

      } else if (touchCount >= 2) {
        // 双指按下 - 取消绘制，切换到导航模式（由 parallelGesture 处理缩放平移）
        if (this._longPressTimer >= 0) {
          clearTimeout(this._longPressTimer)
          this._longPressTimer = -1
        }
        if (this._isDrawing) {
          this._isDrawing = false
        }
        this._isNavigating = true
        // 同时在 onTouch 中处理作为后备
        const t0 = touches[0]
        const t1 = touches[1]
        this._pinchStartDist = Math.hypot(t1.x - t0.x, t1.y - t0.y)
        this._pinchStartZoom2 = this.editorState.viewport.zoom
        this._pinchStartPanX = this.editorState.viewport.panX
        this._pinchStartPanY = this.editorState.viewport.panY
        this._pinchStartMidX = (t0.x + t1.x) / 2
        this._pinchStartMidY = (t0.y + t1.y) / 2
      }

    } else if (event.type === TouchType.Move) {
      this._touchCount = touchCount

      if (this._longPressTimer >= 0) {
        clearTimeout(this._longPressTimer)
        this._longPressTimer = -1
      }

      if (touchCount === 1 && !this._isNavigating) {
        // 单指移动 - 绘制
        const t = touches[0]
        this._touch1X = t.x
        this._touch1Y = t.y
        const pt = this.editorState.viewport.screenToCanvas(t.x, t.y)
        this._handleToolMove(pt.x, pt.y, 1.0)

      } else if (touchCount >= 2) {
        // 双指移动 - onTouch 后备缩放平移（主要由 parallelGesture 处理）
        if (!this._isNavigating) {
          this._isNavigating = true
          if (this._isDrawing) { this._isDrawing = false }
          const t0 = touches[0]
          const t1 = touches[1]
          this._pinchStartDist = Math.hypot(t1.x - t0.x, t1.y - t0.y)
          this._pinchStartZoom2 = this.editorState.viewport.zoom
          this._pinchStartPanX = this.editorState.viewport.panX
          this._pinchStartPanY = this.editorState.viewport.panY
          this._pinchStartMidX = (t0.x + t1.x) / 2
          this._pinchStartMidY = (t0.y + t1.y) / 2
        }

        const t0 = touches[0]
        const t1 = touches[1]
        const dist = Math.hypot(t1.x - t0.x, t1.y - t0.y)
        const midX = (t0.x + t1.x) / 2
        const midY = (t0.y + t1.y) / 2

        // 缩放
        if (this._pinchStartDist > 5) {
          const newZoom = clamp(this._pinchStartZoom2 * (dist / this._pinchStartDist), MIN_ZOOM, MAX_ZOOM)
          const startCx = this._containerW / 2 + this._pinchStartPanX
          const startCy = this._containerH / 2 + this._pinchStartPanY
          const canvasX = (midX - startCx) / this._pinchStartZoom2
          const canvasY = (midY - startCy) / this._pinchStartZoom2
          this.editorState.viewport.zoom = newZoom
          this.editorState.viewport.panX = midX - (canvasX * newZoom + this._containerW / 2)
          this.editorState.viewport.panY = midY - (canvasY * newZoom + this._containerH / 2)
        }

        this._render()
      }

    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      if (this._longPressTimer >= 0) {
        clearTimeout(this._longPressTimer)
        this._longPressTimer = -1
      }

      this._touchCount = touchCount

      if (touchCount === 0) {
        // 所有手指抬起
        if (this._isDrawing) {
          this._handleToolEnd()
        }
        // 延迟重置导航状态，避免误触
        setTimeout(() => { this._isNavigating = false }, 50)
      } else if (touchCount === 1 && this._isNavigating) {
        // 双指导航后剩一指 - 不立即开始绘制
      }
    }
  }

  // ─── 渲染 ────────────────────────────────────────────────────────────────────
  private _render(): void {
    const ctx = this._displayCtx
    if (!ctx || !this.editorState.project) return

    const project = this.editorState.project
    const vp = this.editorState.viewport
    const cw = project.canvas.width
    const ch = project.canvas.height

    // 清除显示画布
    ctx.clearRect(0, 0, this._containerW, this._containerH)

    ctx.save()

    // 视口变换
    const centerX = this._containerW / 2 + vp.panX
    const centerY = this._containerH / 2 + vp.panY
    ctx.translate(centerX, centerY)

    // 画布旋转
    if (vp.rotation !== 0) {
      ctx.rotate(vp.rotation * Math.PI / 180)
    }
    ctx.scale(vp.zoom, vp.zoom)

    const canvasX = -cw / 2
    const canvasY = -ch / 2

    // 画布阴影
    ctx.shadowColor = '#80000000'
    ctx.shadowBlur = 20 / vp.zoom
    ctx.shadowOffsetX = 0
    ctx.shadowOffsetY = 4 / vp.zoom
    ctx.fillStyle = '#FF000000'
    ctx.fillRect(canvasX, canvasY, cw, ch)
    ctx.shadowColor = '#00000000'
    ctx.shadowBlur = 0

    // 图层合成
    ctx.translate(canvasX, canvasY)
    this._renderEngine.composite(ctx, project.layers, project.canvas.backgroundColor, true)

    // 矢量路径叠加（当前编辑中的路径）
    if (this.editorState.tool.activeTool === ToolType.Pen) {
      const currentPath = this._vectorEngine.currentPath
      if (currentPath) {
        this._vectorEngine.renderPath(ctx, currentPath)
        this._vectorEngine.renderHandles(ctx, currentPath)
        this._vectorEngine.renderPreviewLine(ctx, currentPath)
      }
    }

    // 形状预览（正在拖拽绘制形状时）
    if (this._shapeDrawing) {
      this._renderShapePreview(ctx)
    }

    // 渐变预览
    if (this._gradientDragging) {
      this._gradientEngine.renderPreview(
        ctx,
        this._gradientStartX, this._gradientStartY,
        this._shapeCurX, this._shapeCurY,
        this.editorState.tool.gradientStartColor,
        this.editorState.tool.gradientEndColor
      )
    }

    // 网格
    if (this.editorState.ui.showGrid) {
      drawGrid(ctx, cw, ch, this.editorState.ui.gridSize, 1)
    }

    // 选区蚂蚁线
    if (this.editorState.selection.hasSelection) {
      drawSelectionRect(
        ctx,
        this.editorState.selection.x,
        this.editorState.selection.y,
        this.editorState.selection.width,
        this.editorState.selection.height,
        this._animTime
      )
    }

    // 套索路径预览
    if (this._lassoPoints.length > 1) {
      this._renderLassoPreview(ctx)
    }

    // 变换控制点
    if (this.editorState.transform.active) {
      drawTransformHandles(
        ctx,
        this.editorState.transform.originX,
        this.editorState.transform.originY,
        this.editorState.transform.width,
        this.editorState.transform.height
      )
    }

    ctx.restore()
  }

  // ─── 形状预览 ────────────────────────────────────────────────────────────────
  private _renderShapePreview(ctx: CanvasRenderingContext2D): void {
    const x = Math.min(this._shapeStartX, this._shapeCurX)
    const y = Math.min(this._shapeStartY, this._shapeCurY)
    const w = Math.abs(this._shapeCurX - this._shapeStartX)
    const h = Math.abs(this._shapeCurY - this._shapeStartY)

    ctx.save()
    ctx.strokeStyle = '#AA6C63FF'
    ctx.lineWidth = 1.5
    ctx.setLineDash([5, 4])

    const shape = this.editorState.tool.activeShapeType
    if (shape === 'rectangle') {
      ctx.strokeRect(x, y, w, h)
    } else if (shape === 'ellipse') {
      ctx.beginPath()
      ctx.ellipse(x + w / 2, y + h / 2, w / 2, h / 2, 0, 0, Math.PI * 2)
      ctx.stroke()
    } else if (shape === 'line') {
      ctx.beginPath()
      ctx.moveTo(this._shapeStartX, this._shapeStartY)
      ctx.lineTo(this._shapeCurX, this._shapeCurY)
      ctx.stroke()
    }

    ctx.setLineDash([])
    ctx.restore()
  }

  // ─── 套索路径预览 ────────────────────────────────────────────────────────────
  private _renderLassoPreview(ctx: CanvasRenderingContext2D): void {
    if (this._lassoPoints.length < 2) return
    ctx.save()
    ctx.strokeStyle = '#AA6C63FF'
    ctx.lineWidth = 1.5
    ctx.setLineDash([5, 4])
    ctx.beginPath()
    ctx.moveTo(this._lassoPoints[0].x, this._lassoPoints[0].y)
    for (let i = 1; i < this._lassoPoints.length; i++) {
      ctx.lineTo(this._lassoPoints[i].x, this._lassoPoints[i].y)
    }
    // 闭合预览线回到起点
    ctx.lineTo(this._lassoPoints[0].x, this._lassoPoints[0].y)
    ctx.stroke()
    ctx.setLineDash([])
    ctx.restore()
  }

  // ─── 工具事件处理 ────────────────────────────────────────────────────────────
  private _handleToolStart(canvasX: number, canvasY: number, pressure: number): void {
    const tool = this.editorState.tool.activeTool
    const layer = this.editorState.activeLayer

    this._lastX = canvasX
    this._lastY = canvasY
    this._lastPressure = pressure

    switch (tool) {
      case ToolType.Brush:
        if (!layer || layer.locked) return
        this._isDrawing = true
        this._drawBrushDab(canvasX, canvasY, pressure)
        this._render()
        break

      case ToolType.Eraser:
        if (!layer || layer.locked) return
        this._isDrawing = true
        this._eraseAt(canvasX, canvasY, pressure)
        this._render()
        break

      case ToolType.Clone:
        if (!layer || layer.locked) return
        if (!this.editorState.tool.cloneSourceSet) {
          // Alt + click: 设置仿制源
          this.editorState.tool.cloneSourceX = canvasX
          this.editorState.tool.cloneSourceY = canvasY
          this.editorState.tool.cloneSourceSet = true
        } else {
          this._isDrawing = true
        }
        break

      case ToolType.Smudge:
      case ToolType.Dodge:
      case ToolType.Burn:
        if (!layer || layer.locked) return
        this._isDrawing = true
        this._applyTonalBrush(canvasX, canvasY, pressure, tool)
        this._render()
        break

      case ToolType.SelectRect:
      case ToolType.SelectEllipse:
        this._selStartX = canvasX
        this._selStartY = canvasY
        this.editorState.selection.clear()
        break

      case ToolType.Lasso:
        const p0: Point2D = { x: canvasX, y: canvasY }
        this._lassoPoints = [p0]
        this._isDrawing = true
        break

      case ToolType.MagicWand:
        if (layer) {
          const mask = this._renderEngine.floodFillSelection(
            canvasX, canvasY,
            layer.id,
            this.editorState.tool.magicWandTolerance,
            this.editorState.tool.magicWandContiguous
          )
          // 计算选区包围盒
          this._maskToSelection(mask)
          this.editorState.pushHistory(HistoryActionType.Selection, '魔棒选区')
          this._render()
        }
        break

      case ToolType.Eyedropper:
        this._pickColor(canvasX, canvasY)
        break

      case ToolType.Fill:
        if (!layer || layer.locked) return
        this._fillAt(canvasX, canvasY)
        this.editorState.pushHistory(HistoryActionType.Fill, '填充')
        this._render()
        break

      case ToolType.Gradient:
        if (!layer || layer.locked) return
        this._gradientStartX = canvasX
        this._gradientStartY = canvasY
        this._gradientDragging = true
        this._shapeCurX = canvasX
        this._shapeCurY = canvasY
        break

      case ToolType.Shape:
        if (!layer || layer.locked) return
        this._shapeStartX = canvasX
        this._shapeStartY = canvasY
        this._shapeCurX = canvasX
        this._shapeCurY = canvasY
        this._shapeDrawing = true
        break

      case ToolType.Pen:
        if (this._vectorEngine.penState === PenToolState.Idle) {
          this._vectorEngine.startPath(
            canvasX, canvasY,
            null,
            this.editorState.colors.primaryHex
          )
        } else {
          // 检查是否点击了起始锚点（闭合路径）
          const path = this._vectorEngine.currentPath
          if (path && path.anchors.length > 2) {
            const first = path.anchors[0]
            const dx = canvasX - first.x
            const dy = canvasY - first.y
            if (dx * dx + dy * dy < 100) {
              this._vectorEngine.closePath()
              const finalPath = this._vectorEngine.finishPath()
              if (finalPath && layer) {
                layer.vectorPaths.push(finalPath)
                this._renderEngine.renderVectorPaths(layer.id, layer.vectorPaths, this._vectorEngine)
                this.editorState.pushHistory(HistoryActionType.BrushStroke, '添加矢量路径')
              }
              this._render()
              return
            }
          }
          this._vectorEngine.addAnchor(canvasX, canvasY, canvasX, canvasY, canvasX, canvasY)
        }
        this._render()
        break

      case ToolType.Text:
        this._placeTextAt(canvasX, canvasY)
        break

      case ToolType.Crop:
        this._shapeStartX = canvasX
        this._shapeStartY = canvasY
        this._shapeCurX = canvasX
        this._shapeCurY = canvasY
        this._shapeDrawing = true
        break

      case ToolType.Hand:
        this._panStartX = canvasX
        this._panStartY = canvasY
        this._panViewX = this.editorState.viewport.panX
        this._panViewY = this.editorState.viewport.panY
        break
    }
  }

  private _handleToolMove(canvasX: number, canvasY: number, pressure: number): void {
    const tool = this.editorState.tool.activeTool
    const layer = this.editorState.activeLayer

    switch (tool) {
      case ToolType.Brush:
        if (!this._isDrawing || !layer || layer.locked) return
        this._drawBrushStroke(this._lastX, this._lastY, canvasX, canvasY, pressure)
        this._render()
        break

      case ToolType.Eraser:
        if (!this._isDrawing || !layer || layer.locked) return
        this._eraseStroke(this._lastX, this._lastY, canvasX, canvasY, pressure)
        this._render()
        break

      case ToolType.Clone:
        if (!this._isDrawing || !layer || layer.locked) return
        if (this.editorState.tool.cloneSourceSet) {
          const offsetX = canvasX - this._lastX
          const offsetY = canvasY - this._lastY
          const srcX = this.editorState.tool.cloneSourceX + offsetX
          const srcY = this.editorState.tool.cloneSourceY + offsetY
          this._renderEngine.cloneStamp(
            layer.id, srcX, srcY,
            layer.id, canvasX, canvasY,
            this.editorState.tool.brush.size,
            this.editorState.tool.brush.hardness,
            this.editorState.tool.brush.opacity
          )
          this._render()
        }
        break

      case ToolType.Smudge:
      case ToolType.Dodge:
      case ToolType.Burn:
        if (!this._isDrawing || !layer || layer.locked) return
        this._applyTonalBrush(canvasX, canvasY, pressure, tool)
        this._render()
        break

      case ToolType.SelectRect:
        this.editorState.selection.setRect(
          Math.min(this._selStartX, canvasX),
          Math.min(this._selStartY, canvasY),
          Math.abs(canvasX - this._selStartX),
          Math.abs(canvasY - this._selStartY)
        )
        this._render()
        break

      case ToolType.SelectEllipse:
        this.editorState.selection.setRect(
          Math.min(this._selStartX, canvasX),
          Math.min(this._selStartY, canvasY),
          Math.abs(canvasX - this._selStartX),
          Math.abs(canvasY - this._selStartY)
        )
        this._render()
        break

      case ToolType.Lasso:
        if (!this._isDrawing) return
        // 每隔 4px 采样一点（减少点密度）
        const last = this._lassoPoints[this._lassoPoints.length - 1]
        const dx = canvasX - last.x
        const dy = canvasY - last.y
        if (dx * dx + dy * dy > 16) {
          const lp: Point2D = { x: canvasX, y: canvasY }
          this._lassoPoints.push(lp)
        }
        this._render()
        break

      case ToolType.Gradient:
        if (!this._gradientDragging) return
        this._shapeCurX = canvasX
        this._shapeCurY = canvasY
        this._render()
        break

      case ToolType.Shape:
      case ToolType.Crop:
        if (!this._shapeDrawing) return
        this._shapeCurX = canvasX
        this._shapeCurY = canvasY
        this._render()
        break

      case ToolType.Pen:
        this._vectorEngine.updatePreview(canvasX, canvasY)
        // 如果正在按住拖拽（处理控制柄）
        if (this._isDrawing) {
          this._vectorEngine.dragLastAnchorHandle(canvasX, canvasY)
        }
        this._render()
        break

      case ToolType.Hand:
        // 单指手势时平移
        const dpX = canvasX - this._panStartX
        const dpY = canvasY - this._panStartY
        this.editorState.viewport.panX = this._panViewX + dpX * this.editorState.viewport.zoom
        this.editorState.viewport.panY = this._panViewY + dpY * this.editorState.viewport.zoom
        this._render()
        break
    }

    this._lastX = canvasX
    this._lastY = canvasY
    this._lastPressure = pressure
  }

  private _handleToolEnd(): void {
    const tool = this.editorState.tool.activeTool
    const layer = this.editorState.activeLayer

    if (this._isDrawing) {
      switch (tool) {
        case ToolType.Brush:
          this.editorState.pushHistory(HistoryActionType.BrushStroke, '画笔描边')
          break
        case ToolType.Eraser:
          this.editorState.pushHistory(HistoryActionType.EraseStroke, '橡皮擦')
          break
        case ToolType.Clone:
          this.editorState.pushHistory(HistoryActionType.BrushStroke, '仿制图章')
          break
        case ToolType.Smudge:
        case ToolType.Dodge:
        case ToolType.Burn:
          this.editorState.pushHistory(HistoryActionType.BrushStroke, '色调调整')
          break
        case ToolType.Lasso:
          this._finishLassoSelection()
          break
      }
      this._isDrawing = false
    }

    // 渐变完成
    if (this._gradientDragging && layer && !layer.locked) {
      const gradType: GradientType = this.editorState.tool.gradientType === 'radial'
        ? GradientType.Radial
        : GradientType.Linear
      const layerCtx = this._renderEngine.getLayerContext(layer.id)
      this._gradientEngine.applyGradient(
        layerCtx,
        this._gradientStartX, this._gradientStartY,
        this._shapeCurX, this._shapeCurY,
        this.editorState.tool.gradientStartColor,
        this.editorState.tool.gradientEndColor,
        gradType,
        this._renderEngine.canvasWidth,
        this._renderEngine.canvasHeight,
        1.0
      )
      this.editorState.pushHistory(HistoryActionType.Fill, '渐变填充')
      this._gradientDragging = false
    }

    // 形状绘制完成
    if (this._shapeDrawing && tool === ToolType.Shape && layer && !layer.locked) {
      this._commitShape()
      this._shapeDrawing = false
    }

    // 裁剪完成
    if (this._shapeDrawing && tool === ToolType.Crop) {
      this._applyCrop()
      this._shapeDrawing = false
    }

    // 矩形/椭圆选区完成
    if (tool === ToolType.SelectRect || tool === ToolType.SelectEllipse) {
      this.editorState.pushHistory(HistoryActionType.Selection, '选区')
    }

    this._render()
  }

  // ─── 绘制工具实现 ────────────────────────────────────────────────────────────
  private _drawBrushDab(x: number, y: number, pressure: number): void {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const brush = this.editorState.tool.brush
    const effectiveSize = brush.size * (brush.dynamics.sizeByPressure ? pressure : 1.0)
    const effectiveOpacity = brush.opacity * (brush.dynamics.opacityByPressure ? pressure : 1.0)
    const color = this.editorState.colors.primaryHex

    drawBrushDab(ctx, x, y, effectiveSize, brush.hardness, color, effectiveOpacity * brush.flow)
    this._drawSymmetric(ctx, x, y, effectiveSize, brush.hardness, color, effectiveOpacity * brush.flow, false)
  }

  private _drawBrushStroke(x0: number, y0: number, x1: number, y1: number, pressure: number): void {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const brush = this.editorState.tool.brush
    const effectiveSize = brush.size * (brush.dynamics.sizeByPressure ? pressure : 1.0)
    const effectiveOpacity = brush.opacity * (brush.dynamics.opacityByPressure ? pressure : 1.0)
    const color = this.editorState.colors.primaryHex

    drawBrushStroke(ctx, x0, y0, x1, y1, effectiveSize, brush.hardness, color, effectiveOpacity, brush.flow, brush.spacing)
    this._drawSymmetric(ctx, x1, y1, effectiveSize, brush.hardness, color, effectiveOpacity * brush.flow, true, x0, y0)
  }

  private _eraseAt(x: number, y: number, pressure: number): void {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const size = this.editorState.tool.eraserSize * pressure
    ctx.save()
    ctx.globalCompositeOperation = 'destination-out'
    drawBrushDab(ctx, x, y, size, this.editorState.tool.eraserHardness, '#FF000000', this.editorState.tool.eraserOpacity)
    ctx.restore()
  }

  private _eraseStroke(x0: number, y0: number, x1: number, y1: number, pressure: number): void {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const size = this.editorState.tool.eraserSize * pressure
    ctx.save()
    ctx.globalCompositeOperation = 'destination-out'
    drawBrushStroke(ctx, x0, y0, x1, y1, size, this.editorState.tool.eraserHardness, '#FF000000',
      this.editorState.tool.eraserOpacity, 1.0, 0.1)
    ctx.restore()
  }

  // 减淡/加深/涂抹
  private _applyTonalBrush(x: number, y: number, pressure: number, toolType: ToolType): void {
    const layer = this.editorState.activeLayer
    if (!layer) return
    const ctx = this._renderEngine.getLayerContext(layer.id)
    const size = this.editorState.tool.brush.size
    const r = Math.ceil(size / 2)
    const px = Math.floor(x) - r
    const py = Math.floor(y) - r

    const imageData = ctx.getImageData(px, py, r * 2, r * 2)
    const data = imageData.data
    const strength = pressure * 0.1

    for (let i = 0; i < data.length; i += 4) {
      const dx = ((i / 4) % (r * 2)) - r
      const dy = Math.floor((i / 4) / (r * 2)) - r
      const dist = Math.sqrt(dx * dx + dy * dy)
      const falloff = Math.max(0, 1 - dist / r)

      if (toolType === ToolType.Dodge) {
        // 减淡：增亮
        data[i]     = Math.min(255, data[i]     + 255 * strength * falloff)
        data[i + 1] = Math.min(255, data[i + 1] + 255 * strength * falloff)
        data[i + 2] = Math.min(255, data[i + 2] + 255 * strength * falloff)
      } else if (toolType === ToolType.Burn) {
        // 加深：变暗
        data[i]     = Math.max(0, data[i]     - 255 * strength * falloff)
        data[i + 1] = Math.max(0, data[i + 1] - 255 * strength * falloff)
        data[i + 2] = Math.max(0, data[i + 2] - 255 * strength * falloff)
      } else if (toolType === ToolType.Smudge) {
        // 涂抹：与邻近像素混合
        const blendFactor = strength * falloff * 0.5
        if (i >= 4) {
          data[i]     = Math.round(data[i]     * (1 - blendFactor) + data[i - 4] * blendFactor)
          data[i + 1] = Math.round(data[i + 1] * (1 - blendFactor) + data[i - 3] * blendFactor)
          data[i + 2] = Math.round(data[i + 2] * (1 - blendFactor) + data[i - 2] * blendFactor)
        }
      }
    }

    ctx.putImageData(imageData, px, py)
  }

  private _pickColor(x: number, y: number): void {
    const project = this.editorState.project
    if (!project) return
    const picked = this._renderEngine.pickColor(x, y, project.layers)
    this.editorState.colors.primaryHex = rgbaToHex(picked.r, picked.g, picked.b, picked.a)
  }

  private _fillAt(x: number, y: number): void {
    const layer = this.editorState.activeLayer
    if (!layer) return
    this._renderEngine.fillArea(
      x, y,
      layer.id,
      this.editorState.colors.primaryHex,
      this.editorState.tool.fillTolerance,
      this.editorState.tool.fillContiguous,
      this.editorState.tool.fillAntiAlias
    )
  }

  private _finishLassoSelection(): void {
    if (this._lassoPoints.length < 3) {
      this._lassoPoints = []
      return
    }

    // 计算套索选区的包围盒
    let minX = Infinity, minY = Infinity
    let maxX = -Infinity, maxY = -Infinity
    for (const pt of this._lassoPoints) {
      if (pt.x < minX) minX = pt.x
      if (pt.y < minY) minY = pt.y
      if (pt.x > maxX) maxX = pt.x
      if (pt.y > maxY) maxY = pt.y
    }

    this.editorState.selection.setRect(minX, minY, maxX - minX, maxY - minY)
    // TODO: 实际套索蒙版（多边形光栅化）
    this._lassoPoints = []
    this.editorState.pushHistory(HistoryActionType.Selection, '套索选区')
  }

  private _maskToSelection(mask: Uint8Array): void {
    const w = this._renderEngine.canvasWidth
    const h = this._renderEngine.canvasHeight
    let minX = w, minY = h, maxX = 0, maxY = 0
    let hasPixels = false

    for (let i = 0; i < mask.length; i++) {
      if (mask[i] > 0) {
        const px = i % w
        const py = Math.floor(i / w)
        if (px < minX) minX = px
        if (py < minY) minY = py
        if (px > maxX) maxX = px
        if (py > maxY) maxY = py
        hasPixels = true
      }
    }

    if (hasPixels) {
      this.editorState.selection.setRect(minX, minY, maxX - minX, maxY - minY)
      this.editorState.selection.maskData = mask
    }
  }

  private _commitShape(): void {
    const layer = this.editorState.activeLayer
    if (!layer) return

    const x = Math.min(this._shapeStartX, this._shapeCurX)
    const y = Math.min(this._shapeStartY, this._shapeCurY)
    const w = Math.abs(this._shapeCurX - this._shapeStartX)
    const h = Math.abs(this._shapeCurY - this._shapeStartY)

    if (w < 2 || h < 2) return

    const shape = this.editorState.tool.activeShapeType
    const fillColor = this.editorState.colors.primaryHex
    const strokeColor = this.editorState.colors.secondaryHex

    let vpath: VectorPath | null = null
    if (shape === 'rectangle') {
      vpath = this._vectorEngine.createRectPath(x, y, w, h, fillColor, strokeColor)
    } else if (shape === 'ellipse') {
      vpath = this._vectorEngine.createEllipsePath(x + w / 2, y + h / 2, w / 2, h / 2, fillColor, strokeColor)
    } else {
      // 其他形状：直接在画布上绘制
      const ctx = this._renderEngine.getLayerContext(layer.id)
      ctx.save()
      ctx.fillStyle = fillColor
      ctx.strokeStyle = strokeColor
      ctx.lineWidth = 2
      if (shape === 'line') {
        ctx.beginPath()
        ctx.moveTo(this._shapeStartX, this._shapeStartY)
        ctx.lineTo(this._shapeCurX, this._shapeCurY)
        ctx.stroke()
      }
      ctx.restore()
    }

    if (vpath) {
      layer.vectorPaths.push(vpath)
      this._renderEngine.renderVectorPaths(layer.id, layer.vectorPaths, this._vectorEngine)
    }

    this.editorState.pushHistory(HistoryActionType.BrushStroke, '绘制形状')
  }

  private _applyCrop(): void {
    const project = this.editorState.project
    if (!project) return
    const x = Math.round(Math.min(this._shapeStartX, this._shapeCurX))
    const y = Math.round(Math.min(this._shapeStartY, this._shapeCurY))
    const w = Math.round(Math.abs(this._shapeCurX - this._shapeStartX))
    const h = Math.round(Math.abs(this._shapeCurY - this._shapeStartY))

    if (w < 10 || h < 10) return

    // 对每个图层应用裁剪（先裁剪，再更新画布尺寸）
    for (const layer of project.layers) {
      this._renderEngine.cropLayer(layer.id, x, y, w, h)
    }

    // 更新画布尺寸（不调用 initCanvas，避免清空已裁剪的图层数据）
    project.canvas.width = w
    project.canvas.height = h

    // 直接更新渲染引擎内部尺寸（绕过清空逻辑）
    this._renderEngine.updateCanvasSize(w, h)

    // 重置视口以适应新尺寸
    this.editorState.viewport.fitToScreen(w, h)

    // 裁剪后旧快照尺寸不匹配，重置历史记录
    this.editorState.history.clear()
    this.editorState.pushInitialHistory()
  }

  private _placeTextAt(x: number, y: number): void {
    this.editorState.tool.textEditing = true
    // 通知父组件（EditorPage）显示文字输入界面
    this.onTextPlacement(x, y)
  }

  // ─── 对称绘制 ────────────────────────────────────────────────────────────────
  private _drawSymmetric(
    ctx: OffscreenCanvasRenderingContext2D,
    x: number, y: number, size: number, hardness: number,
    color: string, opacity: number,
    isStroke: boolean, x0?: number, y0?: number
  ): void {
    const mode = this.editorState.tool.symmetryMode
    if (mode === SymmetryMode.None) return

    const cw = this._renderEngine.canvasWidth
    const ch = this._renderEngine.canvasHeight
    const cx = cw / 2
    const cy = ch / 2

    if (mode === SymmetryMode.Horizontal || mode === SymmetryMode.Both) {
      const mx = 2 * cx - x
      if (isStroke && x0 !== undefined && y0 !== undefined) {
        const mx0 = 2 * cx - x0
        drawBrushStroke(ctx, mx0, y0, mx, y, size, hardness, color, opacity, 1.0, 0.1)
      } else {
        drawBrushDab(ctx, mx, y, size, hardness, color, opacity)
      }
    }

    if (mode === SymmetryMode.Vertical || mode === SymmetryMode.Both) {
      const my = 2 * cy - y
      if (isStroke && x0 !== undefined && y0 !== undefined) {
        const my0 = 2 * cy - y0
        drawBrushStroke(ctx, x0, my0, x, my, size, hardness, color, opacity, 1.0, 0.1)
      } else {
        drawBrushDab(ctx, x, my, size, hardness, color, opacity)
      }
    }

    // 四重对称
    if (mode === SymmetryMode.Radial4 || mode === SymmetryMode.Radial8) {
      const steps = mode === SymmetryMode.Radial4 ? 4 : 8
      for (let i = 1; i < steps; i++) {
        const angle = (i / steps) * 2 * Math.PI
        const cosA = Math.cos(angle)
        const sinA = Math.sin(angle)
        const rx = cx + (x - cx) * cosA - (y - cy) * sinA
        const ry = cy + (x - cx) * sinA + (y - cy) * cosA
        drawBrushDab(ctx, rx, ry, size, hardness, color, opacity)
      }
    }
  }

  // 公开方法：强制重渲染
  forceRender(): void {
    this._render()
  }
}
