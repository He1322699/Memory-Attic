import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { PreferenceUtil } from '../common/PreferenceUtil';
import { GameState } from '../model/GameTypes';

const DOMAIN = 0x0000;
const TAG = 'EntryAbility';

/**
 * 应用入口
 * 关键职责：在加载任何页面之前，先把 Preferences 初始化好并读档，
 * 这样首个页面就能直接拿到上次的进度（满足「重启后数据可恢复」）。
 */
export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate');
    // 先给全局状态一个默认值，避免页面读不到 Key
    AppStorage.setOrCreate('hasKey', false);
    AppStorage.setOrCreate('hasPhoto', false);
    AppStorage.setOrCreate('hasFrog', false);
    AppStorage.setOrCreate('hasSave', false);
    AppStorage.setOrCreate('unlockedCount', 0);
    AppStorage.setOrCreate('lastEndingId', '');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    this.bootstrap(windowStage);
  }

  /** 先初始化持久化并读档，再加载首页，避免竞态 */
  async bootstrap(windowStage: window.WindowStage): Promise<void> {
    try {
      await PreferenceUtil.getInstance().init(this.context);
      const state: GameState = await PreferenceUtil.getInstance().load();
      AppStorage.setOrCreate('hasKey', state.hasKey);
      AppStorage.setOrCreate('hasPhoto', state.hasPhoto);
      AppStorage.setOrCreate('hasFrog', state.hasFrog);
      AppStorage.setOrCreate('unlockedCount', state.unlockedEndings.length);
      AppStorage.setOrCreate('lastEndingId', state.lastEnding);
      const hasProgress: boolean = state.hasKey || state.hasPhoto || state.hasFrog
        || state.unlockedEndings.length > 0;
      AppStorage.setOrCreate('hasSave', hasProgress);
      hilog.info(DOMAIN, TAG, 'save loaded, key=%{public}s photo=%{public}s frog=%{public}s',
        `${state.hasKey}`, `${state.hasPhoto}`, `${state.hasFrog}`);
    } catch (err) {
      // 存档损坏也不能白屏：记录日志后照常进入游戏
      hilog.error(DOMAIN, TAG, 'load save failed: %{public}s', JSON.stringify(err));
    }

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, '%{public}s', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onBackground');
  }
}
