/**
 * FileService.ets
 * 项目文件 I/O 服务 (.btf 格式)
 * Beyond the Frame v1.0.0
 */

import fileIo from '@ohos.file.fs'
import { ProjectModel, RecentFile, ProjectManifest } from '../models/ProjectModel'
import { LayerModel } from '../models/LayerModel'
import { BTF_VERSION, APP_VERSION } from '../models/AppTypes'

interface BtfLayerEntry {
  id: string
  pixelData: string
  maskData: string
}

interface BtfData {
  btf_version: string
  app_version: string
  manifest: ProjectManifest
  layers: BtfLayerEntry[]
}

interface LoadResult {
  project: ProjectModel | null
  layerPixelData: Map<string, string>
}

const TAG = 'FileService'
const RECENT_FILES_KEY = 'btf_recent_files'
const MAX_RECENT = 20

// ─── BTF 文件格式说明 ─────────────────────────────────────────────────────────
// BTF v1 = JSON 包含:
// {
//   "btf_version": "1",
//   "app_version": "1.0.0",
//   "manifest": { ...ProjectModel.toManifest() },
//   "layers": [
//     { "id": "layer_xxx", "pixelData": "<base64 png>" },
//     ...
//   ]
// }

export class FileService {
  private static _instance: FileService | null = null

  static getInstance(): FileService {
    if (!FileService._instance) {
      FileService._instance = new FileService()
    }
    return FileService._instance
  }

  // ─── 保存项目 ───────────────────────────────────────────────────────────────
  async saveProject(
    project: ProjectModel,
    filePath: string,
    layerPixelData: Map<string, string>  // layerId -> base64 png
  ): Promise<boolean> {
    try {
      const manifest = project.toManifest()
      const layersData: BtfLayerEntry[] = []

      for (const layer of project.layers) {
        const pixelData = layerPixelData.get(layer.id) ?? ''
        const layerEntry: BtfLayerEntry = {
          id: layer.id,
          pixelData: pixelData,
          maskData: '',  // TODO: 蒙版数据
        }
        layersData.push(layerEntry)
      }

      const btfData: BtfData = {
        btf_version: BTF_VERSION,
        app_version: APP_VERSION,
        manifest: manifest,
        layers: layersData,
      }

      const json = JSON.stringify(btfData)
      const file = fileIo.openSync(filePath, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC)
      fileIo.writeSync(file.fd, json)
      fileIo.closeSync(file)

      project.filePath = filePath
      project.markClean()

      await this.addToRecent(project)
      return true
    } catch (err) {
      console.error(TAG, `saveProject failed: ${JSON.stringify(err)}`)
      return false
    }
  }

  // ─── 加载项目 ───────────────────────────────────────────────────────────────
  async loadProject(filePath: string): Promise<LoadResult> {
    const empty: LoadResult = {
      project: null,
      layerPixelData: new Map(),
    }

    try {
      const stat = fileIo.statSync(filePath)
      const file = fileIo.openSync(filePath, fileIo.OpenMode.READ_ONLY)
      const buffer = new ArrayBuffer(stat.size)
      fileIo.readSync(file.fd, buffer)
      fileIo.closeSync(file)

      const uint8 = new Uint8Array(buffer)
      let json = ''
      for (let ci = 0; ci < uint8.length; ci++) {
        json += String.fromCharCode(uint8[ci])
      }
      const parsed = JSON.parse(json) as Record<string, Object>
      const versionStr = (parsed['btf_version'] as Object) as string
      if (versionStr !== BTF_VERSION) {
        console.warn(TAG, `BTF version mismatch: ${versionStr}`)
      }

      const manifest = parsed['manifest'] as Record<string, Object>
      const canvasObj = manifest['canvas'] as Record<string, Object>
      const project = new ProjectModel(
        (canvasObj['width'] as Object) as number,
        (canvasObj['height'] as Object) as number,
        (manifest['name'] as Object) as string
      )
      project.id = (manifest['id'] as Object) as string
      project.filePath = filePath
      project.canvas.dpi = (canvasObj['dpi'] as Object) as number
      project.canvas.backgroundColor = (canvasObj['backgroundColor'] as Object) as string
      project.createdAt = (manifest['createdAt'] as Object) as number
      project.modifiedAt = (manifest['modifiedAt'] as Object) as number
      project.layers = []

      // 还原图层列表
      const layersManifest = manifest['layers'] as Record<string, Object>[]
      for (const lm of layersManifest) {
        const layer = new LayerModel()
        layer.id = (lm['id'] as Object) as string
        layer.name = (lm['name'] as Object) as string
        layer.visible = (lm['visible'] as Object) as boolean
        layer.locked = (lm['locked'] as Object) as boolean
        layer.opacity = (lm['opacity'] as Object) as number
        layer.blendMode = (lm['blendMode'] as Object) as string as import('../models/AppTypes').BlendMode
        layer.clippingMask = (lm['clippingMask'] as Object) as boolean
        layer.translateX = (lm['translateX'] as Object) as number
        layer.translateY = (lm['translateY'] as Object) as number
        layer.pixelDataId = (lm['pixelDataId'] as Object) as string
        project.layers.push(layer)
      }

      project.activeLayerIndex = (manifest['activeLayerIndex'] as Object) as number

      // 提取像素数据
      const layerPixelData: Map<string, string> = new Map()
      const layersArr = parsed['layers'] as Record<string, Object>[]
      for (const ld of layersArr) {
        const ldId = (ld['id'] as Object) as string
        const ldData = (ld['pixelData'] as Object) as string
        layerPixelData.set(ldId, ldData ?? '')
      }

      project.markClean()
      await this.addToRecent(project)

      const result: LoadResult = { project, layerPixelData }
      return result
    } catch (err) {
      console.error(TAG, `loadProject failed: ${JSON.stringify(err)}`)
      return empty
    }
  }

  // ─── 自动保存（备份） ────────────────────────────────────────────────────────
  async autoSave(
    project: ProjectModel,
    filesDir: string,
    layerPixelData: Map<string, string>
  ): Promise<string> {
    const autoSavePath = `${filesDir}/autosave_${project.id}.btf`
    await this.saveProject(project, autoSavePath, layerPixelData)
    return autoSavePath
  }

  // ─── 最近文件管理 ────────────────────────────────────────────────────────────
  async addToRecent(project: ProjectModel): Promise<void> {
    try {
      const recent = await this.getRecentFiles()
      const filtered = recent.filter(f => f.id !== project.id)
      const entry: RecentFile = {
        id: project.id,
        name: project.name,
        filePath: project.filePath,
        thumbnail: project.thumbnail,
        modifiedAt: project.modifiedAt,
        width: project.canvas.width,
        height: project.canvas.height,
      }
      filtered.unshift(entry)
      const trimmed = filtered.slice(0, MAX_RECENT)
      AppStorage.setOrCreate(RECENT_FILES_KEY, JSON.stringify(trimmed))
    } catch (err) {
      console.error(TAG, `addToRecent failed: ${JSON.stringify(err)}`)
    }
  }

  async getRecentFiles(): Promise<RecentFile[]> {
    try {
      const json = AppStorage.get<string>(RECENT_FILES_KEY) ?? '[]'
      return JSON.parse(json) as RecentFile[]
    } catch {
      return []
    }
  }

  async clearRecentFiles(): Promise<void> {
    AppStorage.setOrCreate(RECENT_FILES_KEY, '[]')
  }

  // ─── 文件是否存在 ────────────────────────────────────────────────────────────
  fileExists(path: string): boolean {
    try {
      fileIo.statSync(path)
      return true
    } catch {
      return false
    }
  }

  // ─── 删除文件 ────────────────────────────────────────────────────────────────
  deleteFile(path: string): boolean {
    try {
      fileIo.unlinkSync(path)
      return true
    } catch (err) {
      console.error(TAG, `deleteFile failed: ${JSON.stringify(err)}`)
      return false
    }
  }

  // ─── 列出目录中的 BTF 文件 ───────────────────────────────────────────────────
  listBtfFiles(dir: string): string[] {
    try {
      const files = fileIo.listFileSync(dir)
      return files.filter(f => f.endsWith('.btf'))
    } catch {
      return []
    }
  }

  // ─── 导出为图像 ──────────────────────────────────────────────────────────────
  async writeImageFile(path: string, data: ArrayBuffer): Promise<boolean> {
    try {
      const file = fileIo.openSync(path, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC)
      fileIo.writeSync(file.fd, data)
      fileIo.closeSync(file)
      return true
    } catch (err) {
      console.error(TAG, `writeImageFile failed: ${JSON.stringify(err)}`)
      return false
    }
  }
}
