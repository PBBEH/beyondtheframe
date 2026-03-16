/**
 * HomePage.ets
 * 主页 - 多端自适应
 * sm(手机): 顶部横向标签导航，无左侧边栏
 * md(平板): 160vp 左侧边栏
 * lg(2合1): 200vp 左侧边栏，更大卡片
 * Beyond the Frame v1.0.0
 */
import router from '@ohos.router'
import mediaquery from '@ohos.mediaquery'
import promptAction from '@ohos.promptAction'
import { getEditorState, EditorState } from '../viewmodel/EditorState'
import { ProjectModel, RecentFile } from '../models/ProjectModel'
import { FileService } from '../services/FileService'
import { NewCanvasDialog } from '../components/dialogs/NewCanvasDialog'
import { RenderEngine } from '../services/RenderEngine'
import { APP_VERSION } from '../models/AppTypes'
import { BP_SM, BP_LG } from '../utils/BreakpointUtil'

export interface TemplateInfo {
  name: string
  w: number
  h: number
}

@Entry
@Component
struct HomePage {
  @State editorState: EditorState = getEditorState()
  @State recentFiles: RecentFile[] = []
  @State activeTab: string = 'recent'
  @State searchQuery: string = ''

  // 断点响应
  @State _bp: string = 'md'
  private _smQuery: mediaquery.MediaQueryListener = mediaquery.matchMediaSync('(width < 600vp)')
  private _lgQuery: mediaquery.MediaQueryListener = mediaquery.matchMediaSync('(min-width: 840vp)')

  private _fileService: FileService = FileService.getInstance()
  private _newCanvasCtrl: CustomDialogController = new CustomDialogController({
    builder: NewCanvasDialog({
      onConfirm: (project: ProjectModel) => { this._openProject(project) }
    }),
    alignment: DialogAlignment.Center,
    customStyle: true,
    maskColor: '#80000000',
  })

  aboutToAppear(): void {
    this._updateBp()
    this._smQuery.on('change', (_: mediaquery.MediaQueryResult) => { this._updateBp() })
    this._lgQuery.on('change', (_: mediaquery.MediaQueryResult) => { this._updateBp() })
    this._loadRecentFiles()
  }

  aboutToDisappear(): void {
    this._smQuery.off('change')
    this._lgQuery.off('change')
  }

  private _updateBp(): void {
    if (this._smQuery.matches) {
      this._bp = BP_SM
    } else if (this._lgQuery.matches) {
      this._bp = BP_LG
    } else {
      this._bp = 'md'
    }
  }

  private async _loadRecentFiles(): Promise<void> {
    const files = await this._fileService.getRecentFiles()
    this.recentFiles = files
    this.editorState.recentFiles = files
  }

  private _openProject(project: ProjectModel): void {
    this.editorState.project = project
    RenderEngine.getInstance().initCanvas(project.canvas.width, project.canvas.height)
    if (project.layers.length > 0) {
      RenderEngine.getInstance().fillLayer(project.layers[0].id, project.canvas.backgroundColor)
    }
    router.pushUrl({ url: 'pages/EditorPage' })
  }

  private _openExistingProject(): void {
    promptAction.showToast({ message: '打开文件功能开发中', duration: 2000 })
  }

  // ─── 卡片尺寸（随断点变化） ────────────────────────────────────────────────
  private _cardW(): number {
    if (this._bp === BP_SM) return 140
    if (this._bp === BP_LG) return 200
    return 180
  }
  private _cardH(): number {
    if (this._bp === BP_SM) return 100
    if (this._bp === BP_LG) return 156
    return 140
  }

  build() {
    Column() {
      // 顶部导航栏
      this._buildTopBar()

      // 手机：横向标签导航（替代左侧边栏）
      if (this._bp === BP_SM) {
        this._buildPhoneTabBar()
      }

      // 主内容区
      Row({ space: 0 }) {
        // 左侧边栏：平板/2合1
        if (this._bp !== BP_SM) {
          this._buildLeftSidebar()
        }

        // 内容区
        Column() {
          // 搜索框
          this._buildSearchBar()

          // 内容滚动区
          if (this.activeTab === 'recent') {
            this._buildRecentFiles()
          } else if (this.activeTab === 'templates') {
            this._buildTemplates()
          }
        }
        .layoutWeight(1)
        .height('100%')
        .backgroundColor('#FF0A0A0F')
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF0A0A0F')
  }

  @Builder
  _buildTopBar() {
    Row() {
      // Logo + 应用名
      Row({ space: this._bp === BP_SM ? 8 : 10 }) {
        Stack() {
          Row()
            .width(this._bp === BP_SM ? 30 : 36)
            .height(this._bp === BP_SM ? 30 : 36)
            .borderRadius(8)
            .backgroundColor('#FF141428')
            .border({ width: 1.5, color: '#806C63FF', style: BorderStyle.Solid })
            .shadow({ radius: 8, color: '#406C63FF', offsetX: 0, offsetY: 0 })
          Text('B')
            .fontSize(this._bp === BP_SM ? 15 : 18)
            .fontColor('#FF6C63FF')
            .fontWeight(FontWeight.Bold)
        }

        Column({ space: 1 }) {
          Text('意在画外')
            .fontSize(this._bp === BP_SM ? 15 : 18)
            .fontColor('#FFFFFFFF')
            .fontWeight(FontWeight.Bold)
          if (this._bp !== BP_SM) {
            Text('Beyond the Frame')
              .fontSize(10)
              .fontColor('#FF6C63FF')
              .letterSpacing(1)
          }
        }
        .alignItems(HorizontalAlign.Start)
      }

      Blank()

      // 操作按钮组
      Row({ space: this._bp === BP_SM ? 8 : 12 }) {
        // 打开文件（手机省略文字）
        Row({ space: 6 }) {
          Text('📂').fontSize(this._bp === BP_SM ? 16 : 14)
          if (this._bp !== BP_SM) {
            Text('打开').fontSize(13).fontColor('#FFB0B0C8')
          }
        }
        .height(36)
        .padding({ left: this._bp === BP_SM ? 10 : 14, right: this._bp === BP_SM ? 10 : 14 })
        .backgroundColor('#FF1E1E2E')
        .borderRadius(8)
        .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
        .onClick(() => { this._openExistingProject() })

        // 新建项目
        Row({ space: 6 }) {
          Text('+').fontSize(this._bp === BP_SM ? 16 : 18).fontColor('#FFFFFFFF')
          if (this._bp !== BP_SM) {
            Text('新建项目').fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
          }
        }
        .height(36)
        .padding({ left: this._bp === BP_SM ? 12 : 16, right: this._bp === BP_SM ? 12 : 16 })
        .backgroundColor('#FF6C63FF')
        .borderRadius(8)
        .shadow({ radius: 16, color: '#996C63FF', offsetX: 0, offsetY: 0 })
        .onClick(() => { this._newCanvasCtrl.open() })

        // 设置
        Row() {
          Text('⚙').fontSize(18).fontColor('#FF8888AA')
        }
        .width(36).height(36)
        .justifyContent(FlexAlign.Center)
        .onClick(() => { router.pushUrl({ url: 'pages/SettingsPage' }) })
      }
    }
    .width('100%')
    .height(this._bp === BP_SM ? 52 : 60)
    .padding({ left: this._bp === BP_SM ? 16 : 24, right: this._bp === BP_SM ? 12 : 20 })
    .backgroundColor('#FF0F0F1A')
    .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
  }

  // 手机横向标签栏（替代左侧边栏）
  @Builder
  _buildPhoneTabBar() {
    Row({ space: 0 }) {
      this._phoneTabItem('recent', '📋', '最近')
      this._phoneTabItem('templates', '🎨', '模板')
      this._phoneTabItem('community', '🌐', '社区')
    }
    .width('100%')
    .height(40)
    .backgroundColor('#FF0A0A0F')
    .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
  }

  @Builder
  _phoneTabItem(tab: string, icon: string, label: string) {
    Row({ space: 6 }) {
      Text(icon).fontSize(14)
      Text(label)
        .fontSize(12)
        .fontColor(this.activeTab === tab ? '#FFFFFFFF' : '#FF6B6B8A')
        .fontWeight(this.activeTab === tab ? FontWeight.Medium : FontWeight.Normal)
    }
    .layoutWeight(1)
    .height(40)
    .justifyContent(FlexAlign.Center)
    .border({
      width: { bottom: this.activeTab === tab ? 2 : 0 },
      color: '#FF6C63FF',
      style: BorderStyle.Solid,
    })
    .onClick(() => { this.activeTab = tab })
  }

  @Builder
  _buildLeftSidebar() {
    Column({ space: 4 }) {
      this._sidebarItem('recent', '📋', '最近文件')
      this._sidebarItem('templates', '🎨', '模板库')
      this._sidebarItem('community', '🌐', '社区灵感')

      Blank()

      // 底部：Pro 版升级提示
      Column({ space: 8 }) {
        Row()
          .width('100%').height(1)
          .backgroundColor('#FF2A2A3A')

        Column({ space: 6 }) {
          Text('✦ 升级 Pro')
            .fontSize(13).fontColor('#FFFFD700').fontWeight(FontWeight.Medium)
          Text('解锁所有 AI 功能\n无限制使用')
            .fontSize(11).fontColor('#FF6B6B8A')
          Row()
            .width('100%').height(32)
            .borderRadius(8)
            .backgroundColor('#FF252520')
            .border({ width: 1, color: '#FF4A4A20', style: BorderStyle.Solid })
        }
        .padding({ left: 12, right: 12, top: 12, bottom: 12 })

        Text(`v${APP_VERSION}`)
          .fontSize(10).fontColor('#FF2A2A3A')
          .padding({ bottom: 8 })
      }
    }
    .width(this._bp === BP_LG ? 200 : 160)
    .height('100%')
    .padding({ top: 16 })
    .backgroundColor('#FF060610')
    .border({ width: { right: 1 }, color: '#FF2A2A4A', style: BorderStyle.Solid })
    .shadow({ radius: 12, color: '#606C63FF', offsetX: 2, offsetY: 0 })
  }

  @Builder
  _sidebarItem(tab: string, icon: string, label: string) {
    Row({ space: 10 }) {
      Text(icon).fontSize(this._bp === BP_LG ? 16 : 14)
      Text(label)
        .fontSize(this._bp === BP_LG ? 13 : 12)
        .fontColor(this.activeTab === tab ? '#FFFFFFFF' : '#FF6B6B8A')
        .fontWeight(this.activeTab === tab ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height(this._bp === BP_LG ? 44 : 40)
    .padding({ left: 16, right: 12 })
    .backgroundColor(this.activeTab === tab ? '#FF1E1E2E' : '#00000000')
    .borderRadius({ topRight: 8, bottomRight: 8 })
    .border({
      width: { left: this.activeTab === tab ? 3 : 0 },
      color: '#FF6C63FF',
      style: BorderStyle.Solid,
    })
    .onClick(() => { this.activeTab = tab })
  }

  @Builder
  _buildSearchBar() {
    Row({ space: 8 }) {
      Row({ space: 6 }) {
        Text('🔍').fontSize(this._bp === BP_SM ? 14 : 16)
        TextInput({ placeholder: '搜索文件、模板...', text: this.searchQuery })
          .fontSize(this._bp === BP_SM ? 12 : 13)
          .fontColor('#FFFFFFFF')
          .placeholderColor('#FF6B6B8A')
          .backgroundColor('#00000000')
          .layoutWeight(1)
          .height(this._bp === BP_SM ? 32 : 36)
          .onChange((v: string) => { this.searchQuery = v })
      }
      .layoutWeight(1)
      .height(this._bp === BP_SM ? 36 : 40)
      .padding({ left: 10, right: 10 })
      .backgroundColor('#FF1E1E2E')
      .borderRadius(this._bp === BP_SM ? 8 : 10)
      .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })

      if (this._bp !== BP_SM) {
        Text('排序').fontSize(12).fontColor('#FF6B6B8A')
      }
    }
    .width('100%')
    .height(this._bp === BP_SM ? 48 : 60)
    .padding({ left: this._bp === BP_SM ? 12 : 24, right: this._bp === BP_SM ? 12 : 24 })
    .border({ width: { bottom: 1 }, color: '#FF2A2A3A', style: BorderStyle.Solid })
  }

  @Builder
  _buildRecentFiles() {
    Column() {
      if (this.recentFiles.length === 0) {
        // 空状态
        Column({ space: 16 }) {
          Text('🎨').fontSize(64)
          Text('暂无最近文件').fontSize(16).fontColor('#FF6B6B8A')
          Text('新建一个项目开始创作').fontSize(13).fontColor('#FF404060')

          Row({ space: 6 }) {
            Text('+').fontSize(16).fontColor('#FFFFFFFF')
            Text('新建项目').fontSize(13).fontColor('#FFFFFFFF')
          }
          .height(40)
          .padding({ left: 20, right: 20 })
          .backgroundColor('#FF6C63FF')
          .borderRadius(10)
          .shadow({ radius: 12, color: '#806C63FF', offsetX: 0, offsetY: 0 })
          .onClick(() => { this._newCanvasCtrl.open() })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Row() {
          Text('最近文件')
            .fontSize(this._bp === BP_SM ? 14 : 16).fontColor('#FFFFFFFF').fontWeight(FontWeight.Bold).layoutWeight(1)
          Text('查看全部').fontSize(12).fontColor('#FF6C63FF')
        }
        .padding({
          left: this._bp === BP_SM ? 12 : 24,
          right: this._bp === BP_SM ? 12 : 24,
          top: this._bp === BP_SM ? 12 : 20,
          bottom: this._bp === BP_SM ? 8 : 12
        })

        Scroll() {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceAround }) {
            NewProjectCard({
              cardW: this._cardW(),
              cardH: this._cardH(),
              onTap: () => { this._newCanvasCtrl.open() }
            })

            ForEach(this.recentFiles, (file: RecentFile) => {
              ProjectCard({
                file: file,
                cardW: this._cardW(),
                cardH: this._cardH(),
                onTap: () => { this._openRecentFile(file) },
                onDelete: () => { this._deleteRecentFile(file) }
              })
            }, (file: RecentFile) => file.id)
          }
          .padding({
            left: this._bp === BP_SM ? 6 : 24,
            right: this._bp === BP_SM ? 6 : 24,
            bottom: this._bp === BP_SM ? 16 : 24
          })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  _buildTemplates() {
    Scroll() {
      Column({ space: 24 }) {
        ForEach(['移动端', '社交媒体', '印刷', '桌面'], (category: string) => {
          Column({ space: 12 }) {
            Row() {
              Text(category)
                .fontSize(16).fontColor('#FFFFFFFF').fontWeight(FontWeight.Bold).layoutWeight(1)
              Text('更多').fontSize(12).fontColor('#FF6C63FF')
            }
            .padding({ left: this._bp === BP_SM ? 16 : 24, right: this._bp === BP_SM ? 16 : 24 })

            Scroll() {
              Row({ space: 12 }) {
                ForEach(this._getTemplatesForCategory(category), (t: TemplateInfo) => {
                  Column({ space: 8 }) {
                    Stack() {
                      Row()
                        .width(this._bp === BP_SM ? 108 : 120)
                        .height(t.w >= t.h ? (this._bp === BP_SM ? 70 : 80) : (this._bp === BP_SM ? 108 : 120))
                        .backgroundColor('#FF1E1E2E')
                        .borderRadius(10)
                        .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
                    }

                    Column({ space: 2 }) {
                      Text(t.name).fontSize(12).fontColor('#FFB0B0C8')
                      Text(`${t.w}×${t.h}`).fontSize(10).fontColor('#FF6B6B8A')
                    }
                    .alignItems(HorizontalAlign.Center)
                  }
                  .alignItems(HorizontalAlign.Center)
                  .onClick(() => {
                    const project = new ProjectModel(t.w, t.h, t.name)
                    this._openProject(project)
                  })
                }, (t: TemplateInfo) => t.name)
              }
              .padding({ left: this._bp === BP_SM ? 16 : 24, right: this._bp === BP_SM ? 16 : 24 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
          }
        }, (cat: string) => cat)
      }
      .padding({ top: 20, bottom: 40 })
    }
    .scrollBar(BarState.Off)
    .layoutWeight(1)
  }

  private _openRecentFile(file: RecentFile): void {
    promptAction.showToast({ message: `打开: ${file.name}`, duration: 1500 })
  }

  private _deleteRecentFile(file: RecentFile): void {
    this.recentFiles = this.recentFiles.filter(f => f.id !== file.id)
    this._fileService.clearRecentFiles()
  }

  private _getTemplatesForCategory(cat: string): Array<TemplateInfo> {
    const mobile: TemplateInfo[] = [
      { name: '手机壁纸', w: 1080, h: 2340 },
      { name: 'iPad', w: 2048, h: 2732 },
      { name: 'App 图标', w: 1024, h: 1024 },
    ]
    const social: TemplateInfo[] = [
      { name: '方形帖子', w: 1080, h: 1080 },
      { name: '横幅封面', w: 1920, h: 1080 },
      { name: 'Story', w: 1080, h: 1920 },
    ]
    const print: TemplateInfo[] = [
      { name: 'A4 海报', w: 2480, h: 3508 },
      { name: '名片', w: 1039, h: 591 },
      { name: 'A3 横幅', w: 4961, h: 3508 },
    ]
    const desktop: TemplateInfo[] = [
      { name: '4K 壁纸', w: 3840, h: 2160 },
      { name: '1080p', w: 1920, h: 1080 },
      { name: '2K', w: 2560, h: 1440 },
    ]
    const map: Record<string, TemplateInfo[]> = {
      '移动端': mobile,
      '社交媒体': social,
      '印刷': print,
      '桌面': desktop,
    }
    return map[cat] ?? []
  }
}


// ─── 新建项目卡片 ──────────────────────────────────────────────────────────────
@Component
struct NewProjectCard {
  @Prop cardW: number = 180
  @Prop cardH: number = 140
  onTap: () => void = () => {}
  @State hovered: boolean = false

  build() {
    Column({ space: 8 }) {
      Stack() {
        Row()
          .width(this.cardW)
          .height(this.cardH)
          .borderRadius(12)
          .backgroundColor('#FF141420')
          .border({
            width: 1.5,
            color: this.hovered ? '#FF6C63FF' : '#FF2A2A3A',
            style: BorderStyle.Dashed,
          })
          .shadow(this.hovered ? {
            radius: 20, color: '#996C63FF', offsetX: 0, offsetY: 0,
          } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })

        Column({ space: 8 }) {
          Text('+')
            .fontSize(this.cardH > 120 ? 32 : 24)
            .fontColor(this.hovered ? '#FF6C63FF' : '#FF404060')
            .animation({ duration: 150 })
          Text('新建项目')
            .fontSize(13)
            .fontColor(this.hovered ? '#FF6C63FF' : '#FF6B6B8A')
            .animation({ duration: 150 })
        }
      }
      .width(this.cardW).height(this.cardH)
      .animation({ duration: 150 })
    }
    .width(this.cardW)
    .scale({ x: this.hovered ? 1.02 : 1.0, y: this.hovered ? 1.02 : 1.0 })
    .animation({ duration: 150, curve: Curve.EaseOut })
    .margin({ left: 6, right: 6, bottom: 12 })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) { this.hovered = true }
      else if (event.type === TouchType.Up) { this.hovered = false; this.onTap() }
      else if (event.type === TouchType.Cancel) { this.hovered = false }
    })
  }
}

// ─── 项目卡片 ─────────────────────────────────────────────────────────────────
@Component
struct ProjectCard {
  @Prop file: RecentFile = {
    id: '', name: '', filePath: '', thumbnail: '',
    modifiedAt: 0, width: 0, height: 0
  }
  @Prop cardW: number = 180
  @Prop cardH: number = 140
  @State showMenu: boolean = false
  onTap: () => void = () => {}
  onDelete: () => void = () => {}

  build() {
    Column({ space: 8 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        // 缩略图
        Stack() {
          Row()
            .width(this.cardW).height(this.cardH)
            .borderRadius(12)
            .backgroundColor('#FF1E1E2E')
            .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })

          if (this.file.thumbnail.length > 0) {
            Image(this.file.thumbnail)
              .width(this.cardW).height(this.cardH)
              .objectFit(ImageFit.Cover)
              .borderRadius(12)
          } else {
            Column() {
              Text('🎨').fontSize(32)
              Text(`${this.file.width}×${this.file.height}`)
                .fontSize(11).fontColor('#FF6B6B8A').margin({ top: 4 })
            }
          }
        }
        .width(this.cardW).height(this.cardH)
        .onClick(this.onTap)
        .clip(true)

        // 菜单按钮
        Column() {
          Text('⋯')
            .fontSize(16).fontColor('#FFB0B0C8')
            .width(28).height(28)
            .textAlign(TextAlign.Center)
            .backgroundColor('#A0000000')
            .borderRadius(14)
            .margin({ top: 8, right: 8 })
            .onClick(() => { this.showMenu = !this.showMenu })
        }

        // 菜单
        if (this.showMenu) {
          Column() {
            Text('删除').fontSize(13).fontColor('#FFFF4444')
              .width('100%').height(36).padding({ left: 12, right: 12 })
              .onClick(() => { this.showMenu = false; this.onDelete() })
            Text('重命名').fontSize(13).fontColor('#FFB0B0C8')
              .width('100%').height(36).padding({ left: 12, right: 12 })
              .onClick(() => { this.showMenu = false })
          }
          .width(100)
          .backgroundColor('#FF252535')
          .borderRadius(8)
          .border({ width: 1, color: '#FF2A2A3A', style: BorderStyle.Solid })
          .position({ x: this.cardW - 108, y: 36 })
          .shadow({ radius: 16, color: '#806C63FF', offsetX: 0, offsetY: 2 })
        }
      }

      // 文件信息
      Column({ space: 2 }) {
        Text(this.file.name)
          .fontSize(13).fontColor('#FFFFFFFF').fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .constraintSize({ maxWidth: this.cardW })
        Text(this._formatDate(this.file.modifiedAt))
          .fontSize(11).fontColor('#FF6B6B8A')
      }
      .alignItems(HorizontalAlign.Start)
      .width(this.cardW)
    }
    .width(this.cardW)
    .margin({ left: 6, right: 6, bottom: 12 })
  }

  private _formatDate(timestamp: number): string {
    if (!timestamp) return ''
    const d = new Date(timestamp)
    const now = new Date()
    const diff = now.getTime() - timestamp
    if (diff < 86400000) return `今天 ${d.getHours()}:${d.getMinutes().toString().padStart(2, '0')}`
    if (diff < 172800000) return '昨天'
    return `${d.getMonth() + 1}月${d.getDate()}日`
  }
}
