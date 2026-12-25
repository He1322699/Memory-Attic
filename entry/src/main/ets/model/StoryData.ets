import { EndingDef, Hotspot, ItemDef, SceneDef } from './GameTypes';

/**
 * 剧情配置表（数据驱动）
 * 热点坐标全部是 0~1 归一化值，与对应场景图的绘制位置一一对应。
 *
 * 场景层级（可用「上一层 / 下一层」自由往返）：
 *   attic（阁楼，最上层）
 *     ├─ window_view（窗外近景，上一层=阁楼）
 *     ├─ frame_view（相框近景，上一层=阁楼）
 *     └─ hatch（暗格）
 *           └─ box_view（木箱内部）
 */
export class StoryData {
  static readonly OPENING: string =
    '午后的阳光从窗缝里斜斜地照进来，阁楼里飘着旧木头和老书的味道。爷爷让你上来整理杂物，可你总觉得，他在藏什么东西。';

  /** 场景 id 列表（不依赖资源，方便逻辑层与测试使用） */
  static sceneIds(): string[] {
    return ['attic', 'window_view', 'frame_view', 'hatch', 'box_view'];
  }

  /** 某个场景里的热点 id 列表（不依赖资源） */
  static hotspotIdsOf(sceneId: string): string[] {
    if (sceneId === 'attic') {
      return ['chest', 'sewing', 'shelf1', 'shelf2', 'shelf3', 'shelf4', 'hatch', 'frame', 'window', 'beam'];
    }
    if (sceneId === 'window_view') {
      return ['tree', 'sun', 'roof', 'chair', 'path'];
    }
    if (sceneId === 'frame_view') {
      return ['photo', 'corner', 'bottom'];
    }
    if (sceneId === 'hatch') {
      return ['box', 'marks', 'flashlight', 'cobweb'];
    }
    if (sceneId === 'box_view') {
      return ['frog', 'recorder', 'note', 'inner'];
    }
    return [];
  }

  /** 全部可交互点数量（探索度用） */
  static totalHotspots(): number {
    const ids: string[] = StoryData.sceneIds();
    let total: number = 0;
    for (let i = 0; i < ids.length; i++) {
      total += StoryData.hotspotIdsOf(ids[i]).length;
    }
    return total;
  }

  /** 全部场景 */
  static scenes(): SceneDef[] {
    const list: SceneDef[] = [];
    list.push(new SceneDef('attic', '阁楼', $r('app.media.scene_attic'), StoryData.OPENING,
      StoryData.atticHotspots()));
    list.push(new SceneDef('window_view', '窗外', $r('app.media.view_window'),
      '窗外的老槐树还在。树下那把竹椅，爷爷坐了很多年。', StoryData.windowHotspots()));
    list.push(new SceneDef('frame_view', '相框', $r('app.media.view_frame'),
      '相框里是一张褪色的合影——年轻时的爷爷，就站在这扇窗前。', StoryData.frameHotspots()));
    list.push(new SceneDef('hatch', '暗格', $r('app.media.scene_hatch'),
      '暗格里比想象中深。借着光，你看见一个盖着旧布的木箱，墙角还有别的东西。', StoryData.hatchHotspots()));
    list.push(new SceneDef('box_view', '木箱', $r('app.media.scene_box'),
      '盒子里躺着一只铁皮青蛙，旁边还有一台旧录音机。', StoryData.boxHotspots()));
    return list;
  }

  static sceneById(id: string): SceneDef {
    const all: SceneDef[] = StoryData.scenes();
    for (let i = 0; i < all.length; i++) {
      if (all[i].id === id) {
        return all[i];
      }
    }
    return all[0];
  }

  /** 阁楼全景的热点 */
  static atticHotspots(): Hotspot[] {
    const list: Hotspot[] = [];
    list.push(new Hotspot('chest', 0.044, 0.633, 0.245, 0.192, '旧木箱'));
    list.push(new Hotspot('sewing', 0.300, 0.580, 0.344, 0.155, '缝纫机'));
    list.push(new Hotspot('shelf1', 0.644, 0.396, 0.334, 0.091, '书架第一层'));
    list.push(new Hotspot('shelf2', 0.644, 0.512, 0.334, 0.092, '书架第二层'));
    list.push(new Hotspot('shelf3', 0.644, 0.629, 0.334, 0.092, '书架第三层'));
    list.push(new Hotspot('shelf4', 0.644, 0.745, 0.334, 0.065, '书架第四层'));
    list.push(new Hotspot('hatch', 0.311, 0.850, 0.289, 0.142, '地板暗格'));
    list.push(new Hotspot('frame', 0.528, 0.179, 0.200, 0.184, '墙上的相框'));
    list.push(new Hotspot('window', 0.061, 0.104, 0.389, 0.375, '窗户'));
    list.push(new Hotspot('beam', 0.0, 0.0, 1.0, 0.070, '屋顶横梁'));
    return list;
  }

  /** 窗外近景的热点 */
  static windowHotspots(): Hotspot[] {
    const list: Hotspot[] = [];
    list.push(new Hotspot('tree', 0.02, 0.12, 0.46, 0.44, '老槐树'));
    list.push(new Hotspot('sun', 0.58, 0.54, 0.32, 0.24, '太阳'));
    list.push(new Hotspot('roof', 0.02, 0.78, 0.44, 0.10, '屋顶'));
    list.push(new Hotspot('chair', 0.46, 0.80, 0.26, 0.16, '竹椅'));
    list.push(new Hotspot('path', 0.0, 0.90, 0.46, 0.09, '小路'));
    return list;
  }

  /** 相框近景的热点 */
  static frameHotspots(): Hotspot[] {
    const list: Hotspot[] = [];
    list.push(new Hotspot('photo', 0.20, 0.19, 0.60, 0.63, '旧照片'));
    list.push(new Hotspot('corner', 0.02, 0.04, 0.18, 0.18, '相框一角'));
    list.push(new Hotspot('bottom', 0.0, 0.88, 1.0, 0.08, '相框下沿'));
    return list;
  }

  /** 暗格内部的热点 */
  static hatchHotspots(): Hotspot[] {
    const list: Hotspot[] = [];
    list.push(new Hotspot('box', 0.22, 0.42, 0.57, 0.45, '木箱'));
    list.push(new Hotspot('marks', 0.04, 0.29, 0.16, 0.14, '墙上的刻痕'));
    list.push(new Hotspot('flashlight', 0.04, 0.875, 0.22, 0.10, '旧手电筒'));
    list.push(new Hotspot('cobweb', 0.0, 0.0, 0.20, 0.16, '蛛网'));
    return list;
  }

  /** 木箱内部的热点 */
  static boxHotspots(): Hotspot[] {
    const list: Hotspot[] = [];
    list.push(new Hotspot('frog', 0.21, 0.33, 0.31, 0.45, '铁皮青蛙'));
    list.push(new Hotspot('recorder', 0.55, 0.40, 0.32, 0.36, '录音机'));
    list.push(new Hotspot('note', 0.33, 0.73, 0.32, 0.12, '纸条'));
    list.push(new Hotspot('inner', 0.15, 0.12, 0.60, 0.14, '盒盖内侧'));
    return list;
  }

  /** 全部结局（回忆图鉴按这个顺序展示） */
  static endings(): EndingDef[] {
    const list: EndingDef[] = [];
    list.push(new EndingDef('NORMAL', '普通回忆结局', '窗台上的纸条',
      $r('app.media.ending_normal'), '打开过暗格，但没听完录音就离开阁楼'));
    list.push(new EndingDef('TRUE', '隐藏真结局', '爷爷的录音',
      $r('app.media.ending_true'), '在木箱里找到铁皮青蛙，播放录音后再离开阁楼'));
    list.push(new EndingDef('LEAVE', '离开结局', '下次再来',
      $r('app.media.ending_leave'), '没打开地板暗格就离开阁楼'));
    return list;
  }

  static endingById(id: string): EndingDef {
    const all: EndingDef[] = StoryData.endings();
    for (let i = 0; i < all.length; i++) {
      if (all[i].id === id) {
        return all[i];
      }
    }
    return all[0];
  }

  /** 道具（点击道具栏放大查看） */
  static itemById(id: string): ItemDef {
    if (id === 'key') {
      return new ItemDef('key', '生锈的小钥匙', '钥匙柄上系着一小截红绳。\n应该能打开阁楼地板上的暗格。',
        $r('app.media.icon_key'));
    }
    if (id === 'photo') {
      return new ItemDef('photo', '泛黄的拍立得', '照片上是小时候的你和爷爷，背景就是这间阁楼。\n背面写着：1998，阁楼。',
        $r('app.media.view_photo'));
    }
    if (id === 'frog') {
      return new ItemDef('frog', '铁皮青蛙', '上紧发条就会一蹦一蹦往前跳。\n爷爷以前总把它放在缝纫机旁边。',
        $r('app.media.icon_frog'));
    }
    return new ItemDef('none', '', '', $r('app.media.icon_key'));
  }
}
