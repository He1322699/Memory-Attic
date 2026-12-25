/**
 * 全局数据模型
 * 说明：本文件只放「数据结构」，不放业务逻辑，符合面向对象与模块化要求。
 */

/** 游戏存档 / 全局状态：所有需要持久化的数据都在这一个对象里 */
export class GameState {
  hasKey: boolean = false;        // 是否拿到生锈的小钥匙
  hasPhoto: boolean = false;      // 是否拿到泛黄的拍立得
  hasFrog: boolean = false;       // 是否拿到铁皮青蛙
  hatchOpened: boolean = false;   // 是否已经打开地板暗格
  boxOpened: boolean = false;     // 是否已经打开暗格里的盒子
  recordingPlayed: boolean = false; // 是否听过木箱里的录音
  currentScene: string = 'attic'; // 当前所在场景（读档时回到这里）
  explored: string[] = [];        // 已探索过的热点（"场景:热点"），用于探索度
  lastEnding: string = '';        // 最近一次达成的结局 id
  unlockedEndings: string[] = []; // 已解锁的结局 id 列表（回忆图鉴用）

  /** 从 JSON 字符串反序列化，字段缺失时用默认值兜底（异常容错） */
  static fromJson(text: string): GameState {
    const state: GameState = new GameState();
    if (text.length === 0) {
      return state;
    }
    try {
      const raw: GameState = JSON.parse(text) as GameState;
      state.hasKey = raw.hasKey === true;
      state.hasPhoto = raw.hasPhoto === true;
      state.hasFrog = raw.hasFrog === true;
      state.hatchOpened = raw.hatchOpened === true;
      state.boxOpened = raw.boxOpened === true;
      state.recordingPlayed = raw.recordingPlayed === true;
      state.currentScene = raw.currentScene === undefined || raw.currentScene === null
        ? 'attic' : `${raw.currentScene}`;
      state.lastEnding = raw.lastEnding === undefined ? '' : raw.lastEnding;
      if (raw.explored !== undefined && raw.explored !== null) {
        state.explored = raw.explored.slice(0, raw.explored.length);
      }
      if (raw.unlockedEndings !== undefined && raw.unlockedEndings !== null) {
        state.unlockedEndings = raw.unlockedEndings.slice(0, raw.unlockedEndings.length);
      }
    } catch (err) {
      // 存档损坏：回到全新状态，保证 App 不崩溃
      return new GameState();
    }
    return state;
  }

  /** 序列化成 JSON 字符串写入 Preferences */
  toJson(): string {
    return JSON.stringify(this);
  }

  /** 深拷贝，避免 UI 直接改到存档对象 */
  copy(): GameState {
    const state: GameState = new GameState();
    state.hasKey = this.hasKey;
    state.hasPhoto = this.hasPhoto;
    state.hasFrog = this.hasFrog;
    state.hatchOpened = this.hatchOpened;
    state.boxOpened = this.boxOpened;
    state.recordingPlayed = this.recordingPlayed;
    state.currentScene = this.currentScene;
    state.explored = this.explored.slice(0, this.explored.length);
    state.lastEnding = this.lastEnding;
    state.unlockedEndings = this.unlockedEndings.slice(0, this.unlockedEndings.length);
    return state;
  }

  /** 重置为全新一局（图鉴解锁记录保留） */
  reset(): void {
    this.hasKey = false;
    this.hasPhoto = false;
    this.hasFrog = false;
    this.hatchOpened = false;
    this.boxOpened = false;
    this.recordingPlayed = false;
    this.currentScene = 'attic';
    this.explored = [];
    this.lastEnding = '';
  }
}

/** 场景上的可点击热点：坐标和尺寸用 0~1 归一化，随屏幕自适应 */
export class Hotspot {
  id: string;
  x: number;
  y: number;
  w: number;
  h: number;
  hint: string;

  constructor(id: string, x: number, y: number, w: number, h: number, hint: string) {
    this.id = id;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.hint = hint;
  }
}

/** 一个场景：一张像素底图 + 一组热点 */
export class SceneDef {
  id: string;
  title: string;
  image: Resource;
  caption: string;
  hotspots: Hotspot[];

  constructor(id: string, title: string, image: Resource, caption: string, hotspots: Hotspot[]) {
    this.id = id;
    this.title = title;
    this.image = image;
    this.caption = caption;
    this.hotspots = hotspots;
  }
}

/** 一次热点点击的结果：由 StoryEngine 返回，页面只负责渲染 */
export class HotspotResult {
  changed: boolean;    // 状态是否发生了变化（决定要不要存档）
  text: string;        // 对话框要显示的文本
  toast: string;       // 轻提示文案，空串表示不提示
  navigateTo: string;  // 要切换到的场景 id，空串表示不切换
  endingId: string;    // 触发的结局 id，空串表示不结束

  constructor(changed: boolean, text: string, toast: string, navigateTo: string, endingId: string) {
    this.changed = changed;
    this.text = text;
    this.toast = toast;
    this.navigateTo = navigateTo;
    this.endingId = endingId;
  }
}

/** 道具定义（道具栏点击放大查看时用） */
export class ItemDef {
  id: string;
  name: string;
  desc: string;
  image: Resource;

  constructor(id: string, name: string, desc: string, image: Resource) {
    this.id = id;
    this.name = name;
    this.desc = desc;
    this.image = image;
  }
}

/** 结局定义 */
export class EndingDef {
  id: string;
  title: string;
  subtitle: string;
  image: Resource;
  condition: string;

  constructor(id: string, title: string, subtitle: string, image: Resource, condition: string) {
    this.id = id;
    this.title = title;
    this.subtitle = subtitle;
    this.image = image;
    this.condition = condition;
  }
}
