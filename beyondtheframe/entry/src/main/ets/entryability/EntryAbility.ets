/**
 * EntryAbility.ets
 * 应用入口 Ability
 * Beyond the Frame v1.0.0
 */

import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'

const DOMAIN = 0x0000
const TAG = 'BeyondTheFrame'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // 强制深色模式（专业图像编辑需要深色环境）
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to set colorMode: %{public}s', JSON.stringify(err))
    }
    hilog.info(DOMAIN, TAG, 'BeyondTheFrame onCreate')
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'BeyondTheFrame onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageCreate')

    // 获取主窗口，设置全屏沉浸式
    windowStage.getMainWindow().then((win) => {
      // 设置窗口为全屏
      try {
        win.setWindowLayoutFullScreen(true)
      } catch (err) {
        hilog.warn(DOMAIN, TAG, 'setWindowLayoutFullScreen failed: %{public}s', JSON.stringify(err))
      }

      // 设置系统栏颜色（深色主题）
      try {
        win.setWindowSystemBarProperties({
          statusBarColor: '#FF0A0A0F',
          navigationBarColor: '#FF0A0A0F',
          statusBarContentColor: '#FFB0B0C8',
          navigationBarContentColor: '#FFB0B0C8',
        })
      } catch (err) {
        hilog.warn(DOMAIN, TAG, 'setWindowSystemBarProperties failed: %{public}s', JSON.stringify(err))
      }
    }).catch((err: Error) => {
      hilog.error(DOMAIN, TAG, 'getMainWindow failed: %{public}s', err.message)
    })

    // 加载首页
    windowStage.loadContent('pages/HomePage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load content. Cause: %{public}s', JSON.stringify(err))
        return
      }
      hilog.info(DOMAIN, TAG, 'Content loaded successfully')
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'App foregrounded')
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'App backgrounded')
    // 应用退到后台时触发自动保存
    // TODO: 通知 EditorPage 保存
  }
}
