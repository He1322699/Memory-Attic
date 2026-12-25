import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { GameState } from '../model/GameTypes';

/**
 * 数据持久化工具类（单例）
 * 用 @ohos.data.preferences 把整份 GameState 序列化成 JSON 存盘，
 * App 冷启动时再读回来 → 满足作业「关闭并重新启动后数据仍可恢复」的硬性要求。
 */
export class PreferenceUtil {
  private static instance: PreferenceUtil | null = null;
  private pref: preferences.Preferences | null = null;
  private readonly STORE_NAME: string = 'attic_save';
  private readonly SAVE_KEY: string = 'game_state';

  static getInstance(): PreferenceUtil {
    if (PreferenceUtil.instance === null) {
      PreferenceUtil.instance = new PreferenceUtil();
    }
    return PreferenceUtil.instance;
  }

  /** 必须在 EntryAbility 启动时调用一次 */
  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.pref !== null) {
      return;
    }
    this.pref = await preferences.getPreferences(context, { name: this.STORE_NAME });
  }

  isReady(): boolean {
    return this.pref !== null;
  }

  /** 存档：写入并 flush 落盘（不 flush 只在内存里，杀进程会丢） */
  async save(state: GameState): Promise<void> {
    if (this.pref === null) {
      return;
    }
    await this.pref.put(this.SAVE_KEY, state.toJson());
    await this.pref.flush();
  }

  /** 读档：没有存档时返回全新状态 */
  async load(): Promise<GameState> {
    if (this.pref === null) {
      return new GameState();
    }
    const text: string = await this.pref.get(this.SAVE_KEY, '') as string;
    return GameState.fromJson(text);
  }

  /** 清空存档（重新开始时用） */
  async clear(): Promise<void> {
    if (this.pref === null) {
      return;
    }
    await this.pref.delete(this.SAVE_KEY);
    await this.pref.flush();
  }
}
