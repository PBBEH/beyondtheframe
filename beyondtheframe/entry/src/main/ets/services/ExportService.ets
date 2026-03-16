/**
 * ExportService.ets
 * 导出服务 - 支持多格式导出
 * Beyond the Frame v1.0.0
 */

import image from '@ohos.multimedia.image'
import fileIo from '@ohos.file.fs'
import { RenderEngine } from './RenderEngine'
import { FileService } from './FileService'
import { LayerModel } from '../models/LayerModel'
import { ExportFormat, ExportConfig, ColorSpace } from '../models/AppTypes'

const TAG = 'ExportService'

export interface ExportBatchItem {
  config: ExportConfig
  outputPath: string
}

export class ExportService {
  private static _instance: ExportService | null = null
  private _renderEngine: RenderEngine = RenderEngine.getInstance()
  private _fileService: FileService = FileService.getInstance()

  static getInstance(): ExportService {
    if (!ExportService._instance) {
      ExportService._instance = new ExportService()
    }
    return ExportService._instance
  }

  // ─── 合成并导出图像 ──────────────────────────────────────────────────────────
  async exportImage(
    layers: LayerModel[],
    backgroundColor: string,
    config: ExportConfig,
    outputPath: string,
    onProgress?: (progress: number) => void
  ): Promise<boolean> {
    try {
      onProgress?.(0.1)

      // 获取合成 ImageData
      const compositeData = this._renderEngine.exportComposite(layers, backgroundColor)
      if (!compositeData) {
        console.error(TAG, 'exportComposite returned null')
        return false
      }

      onProgress?.(0.3)

      const w = this._renderEngine.canvasWidth
      const h = this._renderEngine.canvasHeight

      // 应用缩放
      let finalData = compositeData
      let finalW = w
      let finalH = h
      if (config.scale !== 1.0) {
        finalW = Math.round(w * config.scale)
        finalH = Math.round(h * config.scale)
        finalData = this._scaleImageData(compositeData, w, h, finalW, finalH)
      }

      onProgress?.(0.5)

      // 创建 PixelMap
      const pixelMapInitOpts: image.InitializationOptions = {
        size: { width: finalW, height: finalH },
        pixelFormat: image.PixelMapFormat.RGBA_8888,
        editable: true,
        alphaType: image.AlphaType.UNPREMUL,
        scaleMode: image.ScaleMode.FIT_TARGET_SIZE,
      }

      const pixelMap = await image.createPixelMap(
        finalData.data.buffer,
        pixelMapInitOpts
      )

      onProgress?.(0.7)

      // 根据格式打包
      const packOpts = this._getPackOpts(config)
      const imagePacker = image.createImagePacker()
      const packedData = await imagePacker.packing(pixelMap, packOpts)
      imagePacker.release()

      onProgress?.(0.9)

      // 写文件
      const success = await this._fileService.writeImageFile(outputPath, packedData)

      pixelMap.release()
      onProgress?.(1.0)

      return success
    } catch (err) {
      console.error(TAG, `exportImage failed: ${JSON.stringify(err)}`)
      return false
    }
  }

  private _getPackOpts(config: ExportConfig): image.PackingOption {
    switch (config.format) {
      case ExportFormat.JPEG:
        return { format: 'image/jpeg', quality: config.quality }
      case ExportFormat.WEBP:
        return { format: 'image/webp', quality: config.quality }
      case ExportFormat.PNG:
      default:
        return { format: 'image/png', quality: 100 }
    }
  }

  // ─── 简单双线性缩放 ──────────────────────────────────────────────────────────
  private _scaleImageData(
    src: ImageData, srcW: number, srcH: number,
    dstW: number, dstH: number
  ): ImageData {
    const dst = new ImageData(dstW, dstH)
    const dstData = dst.data
    const srcData = src.data
    const scaleX = srcW / dstW
    const scaleY = srcH / dstH

    for (let y = 0; y < dstH; y++) {
      for (let x = 0; x < dstW; x++) {
        const sx = Math.min(Math.floor(x * scaleX), srcW - 1)
        const sy = Math.min(Math.floor(y * scaleY), srcH - 1)
        const srcIdx = (sy * srcW + sx) * 4
        const dstIdx = (y * dstW + x) * 4
        dstData[dstIdx] = srcData[srcIdx]
        dstData[dstIdx + 1] = srcData[srcIdx + 1]
        dstData[dstIdx + 2] = srcData[srcIdx + 2]
        dstData[dstIdx + 3] = srcData[srcIdx + 3]
      }
    }

    return dst
  }

  // ─── 批量导出 ────────────────────────────────────────────────────────────────
  async batchExport(
    layers: LayerModel[],
    backgroundColor: string,
    configs: Array<ExportBatchItem>,
    onProgress?: (done: number, total: number) => void
  ): Promise<boolean[]> {
    const results: boolean[] = []
    for (let i = 0; i < configs.length; i++) {
      const batchItem = configs[i]
      const ok = await this.exportImage(layers, backgroundColor, batchItem.config, batchItem.outputPath)
      results.push(ok)
      onProgress?.(i + 1, configs.length)
    }
    return results
  }

  // ─── 生成缩略图（内部用，返回 raw RGBA base64） ──────────────────────────────
  generateThumbnail(
    layers: LayerModel[],
    backgroundColor: string,
    maxSize: number = 300
  ): string {
    const compositeData = this._renderEngine.exportComposite(layers, backgroundColor)
    if (!compositeData) return ''

    const srcW = this._renderEngine.canvasWidth
    const srcH = this._renderEngine.canvasHeight
    if (srcW === 0 || srcH === 0) return ''

    // 计算缩放比例
    const scale = Math.min(maxSize / srcW, maxSize / srcH, 1.0)
    const dstW = Math.max(1, Math.round(srcW * scale))
    const dstH = Math.max(1, Math.round(srcH * scale))

    const scaled = this._scaleImageData(compositeData, srcW, srcH, dstW, dstH)

    // 编码为 base64（手动实现，兼容 ArkTS）
    const bytes = new Uint8Array(scaled.data.buffer)
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    let result = `data:image/rgba;width=${dstW};height=${dstH};base64,`
    const len = bytes.length
    for (let i = 0; i < len; i += 3) {
      const b0 = bytes[i]
      const b1 = i + 1 < len ? bytes[i + 1] : 0
      const b2 = i + 2 < len ? bytes[i + 2] : 0
      result += chars.charAt(b0 >> 2)
      result += chars.charAt(((b0 & 3) << 4) | (b1 >> 4))
      result += i + 1 < len ? chars.charAt(((b1 & 15) << 2) | (b2 >> 6)) : '='
      result += i + 2 < len ? chars.charAt(b2 & 63) : '='
    }
    return result
  }

  // ─── 分享图像 ────────────────────────────────────────────────────────────────
  async shareImage(imagePath: string): Promise<boolean> {
    // HarmonyOS ShareKit 需要 UIAbility context，当前版本暂不支持
    console.info(TAG, `shareImage: ${imagePath} (not yet implemented)`)
    return false
  }

  // ─── 保存到相册（保存到应用文件目录） ──────────────────────────────────────
  async saveToGallery(layers: LayerModel[], backgroundColor: string, fileName: string): Promise<boolean> {
    try {
      const tmpPath = `/data/storage/el2/base/files/${fileName}_gallery.png`
      const config: ExportConfig = {
        format: ExportFormat.PNG,
        quality: 100,
        scale: 1.0,
        includeAlpha: true,
        colorSpace: ColorSpace.SRGB,
        dpi: 96,
        trimTransparent: false,
      }
      const ok = await this.exportImage(layers, backgroundColor, config, tmpPath)
      if (!ok) return false
      console.info(TAG, `saveToGallery: saved to ${tmpPath}`)
      return true
    } catch (err) {
      console.error(TAG, `saveToGallery failed: ${JSON.stringify(err)}`)
      return false
    }
  }
}
