/**
 * BreakpointUtil.ets
 * 多端断点系统 - 自动识别设备类型并响应窗口尺寸变化
 * sm = 手机 (<600vp), md = 平板 (600-840vp), lg = 2合1/桌面 (>=840vp)
 * Beyond the Frame v1.0.0
 */

export const BP_SM: string = 'sm'  // 手机竖屏
export const BP_MD: string = 'md'  // 平板 / 折叠屏展开 / 手机横屏
export const BP_LG: string = 'lg'  // 2合1 / 桌面 / 大屏平板

/** 右侧面板内容宽度（不含标签栏） */
export function panelContentWidth(bp: string): number {
  if (bp === BP_LG) return 300
  return 260
}

/** 左侧工具栏宽度（手机返回0） */
export function leftToolW(bp: string): number {
  if (bp === BP_SM) return 0
  if (bp === BP_LG) return 52
  return 44
}

/** 顶部工具栏高度 */
export function topBarH(bp: string): number {
  return bp === BP_SM ? 44 : 60
}

/** 是否手机断点 */
export function isPhone(bp: string): boolean {
  return bp === BP_SM
}

/** 手机浮动工具栏高度 */
export const PHONE_TOOL_STRIP_H: number = 48

/** 手机底部抽屉收起高度 */
export const PHONE_DRAWER_COLLAPSED_H: number = 56

/** 手机底部抽屉半屏高度 */
export const PHONE_DRAWER_HALF_H: number = 340
