import { GameState, HotspotResult } from '../model/GameTypes';
import { StoryData } from '../model/StoryData';

/**
 * 剧情引擎：纯逻辑，不碰 UI、不碰存储。
 * 单独抽出来的好处：
 *   1) 完全可以用单元测试覆盖（正常 / 边界 / 异常）；
 *   2) 页面只负责渲染，便于后续维护；
 *   3) 日后要加新场景只需改 StoryData 和这里的分支。
 */
export class StoryEngine {
  /** 是否已经拿到钥匙、且还没打开暗格（决定是否显示拖拽钥匙） */
  static keyReadyToDrag(state: GameState): boolean {
    return state.hasKey && !state.hatchOpened;
  }

  /** 玩家用钥匙拖到暗格后调用：打开暗格并进入暗格场景 */
  static openHatchByKey(state: GameState): HotspotResult {
    if (!state.hasKey) {
      return new HotspotResult(false, '暗格被木板钉得很紧，用手撬不开。', '', '', '');
    }
    if (state.hatchOpened) {
      return new HotspotResult(false, '暗格已经打开了。', '', 'hatch', '');
    }
    state.hatchOpened = true;
    state.currentScene = 'hatch';
    StoryEngine.markExplored(state, 'attic:hatch');
    return new HotspotResult(true, '钥匙插进锈住的锁孔，轻轻一拧——木板「咔」地弹开了。', '暗格打开了', 'hatch', '');
  }

  /** 已收集道具数量（顶部进度用） */
  static itemCount(state: GameState): number {
    let n: number = 0;
    if (state.hasKey) {
      n++;
    }
    if (state.hasPhoto) {
      n++;
    }
    if (state.hasFrog) {
      n++;
    }
    return n;
  }

  /** 记录一次探索（已探索过则不重复） */
  static markExplored(state: GameState, key: string): boolean {
    if (state.explored.indexOf(key) >= 0) {
      return false;
    }
    const next: string[] = state.explored.slice(0, state.explored.length);
    next.push(key);
    state.explored = next;
    return true;
  }

  /** 解锁一个结局，返回「是否是第一次解锁」 */
  static unlockEnding(state: GameState, endingId: string): boolean {
    if (state.unlockedEndings.indexOf(endingId) >= 0) {
      state.lastEnding = endingId;
      return false;
    }
    const next: string[] = state.unlockedEndings.slice(0, state.unlockedEndings.length);
    next.push(endingId);
    state.unlockedEndings = next;
    state.lastEnding = endingId;
    return true;
  }

  /**
   * 离开阁楼时判定结局。
   * 结局只在玩家主动点「离开阁楼」时结算，探索过程不会中途退出。
   */
  static leaveEnding(state: GameState): string {
    if (state.recordingPlayed) {
      return 'TRUE';
    }
    if (state.hatchOpened) {
      return 'NORMAL';
    }
    return 'LEAVE';
  }

  /** 上一层 / 下一层 的目标场景；空串表示没有路 */
  static navTarget(state: GameState, dir: string): string {
    const cur: string = state.currentScene;
    if (dir === 'up') {
      if (cur === 'window_view' || cur === 'frame_view' || cur === 'hatch') {
        return 'attic';
      }
      if (cur === 'box_view') {
        return 'hatch';
      }
      return '';
    }
    if (dir === 'down') {
      if (cur === 'attic') {
        return state.hatchOpened ? 'hatch' : '';
      }
      if (cur === 'hatch') {
        return 'box_view';
      }
      return '';
    }
    return '';
  }

  /** 通过「上一层 / 下一层」移动 */
  static navigate(state: GameState, dir: string): HotspotResult {
    const target: string = StoryEngine.navTarget(state, dir);
    if (target === '') {
      let msg: string = '这里没有路了。';
      if (dir === 'up') {
        msg = '上面没有路了。';
      }
      if (dir === 'down' && state.currentScene === 'attic') {
        msg = '地板下面黑漆漆的——暗格还没打开。';
      }
      return new HotspotResult(false, msg, msg, '', '');
    }
    state.currentScene = target;
    if (target === 'box_view') {
      state.boxOpened = true;
    }
    let text: string = '你往下走了一层。';
    if (target === 'attic') {
      text = '你回到阁楼。';
    } else if (target === 'hatch') {
      text = dir === 'down' ? '你踩着木梯下到暗格里。' : '你回到暗格里。';
    } else if (target === 'box_view') {
      text = '你凑近木箱，掀开了盖子。';
    }
    return new HotspotResult(true, text, '', target, '');
  }

  /**
   * 处理一次热点点击（对外入口）。
   * 除了业务逻辑结果外，还会把热点记入「已探索」，用于探索度统计。
   */
  static applyHotspot(state: GameState, sceneId: string, hotspotId: string): HotspotResult {
    const known: boolean = StoryData.hotspotIdsOf(sceneId).indexOf(hotspotId) >= 0;
    const key: string = `${sceneId}:${hotspotId}`;
    const firstTime: boolean = state.explored.indexOf(key) < 0;
    const result: HotspotResult = StoryEngine.dispatch(state, sceneId, hotspotId);
    if (known && firstTime) {
      StoryEngine.markExplored(state, key);
      result.changed = true;
    }
    return result;
  }

  /** 具体分支：由 applyHotspot 调用 */
  static dispatch(state: GameState, sceneId: string, hotspotId: string): HotspotResult {
    // ---------------- 阁楼 ----------------
    if (sceneId === 'attic') {
      if (hotspotId === 'chest') {
        if (!state.hasKey) {
          state.hasKey = true;
          return new HotspotResult(true,
            '你打开旧木箱，箱底压着一把生锈的小钥匙，钥匙柄上还系着一小截红绳。',
            '获得道具：生锈的小钥匙', '', '');
        }
        return new HotspotResult(false, '木箱里只剩下木屑和灰尘了。', '', '', '');
      }
      if (hotspotId === 'sewing') {
        return new HotspotResult(false,
          '缝纫机的抽屉是空的。爷爷以前总把铁皮青蛙放在这儿，现在不知道被收去哪儿了。', '', '', '');
      }
      if (hotspotId === 'shelf1') {
        return new HotspotResult(false, '《现代汉语词典》里夹着一张超市小票，日期是去年冬天。', '', '', '');
      }
      if (hotspotId === 'shelf2') {
        return new HotspotResult(false, '一本老相册，最后一页被撕掉了。', '', '', '');
      }
      if (hotspotId === 'shelf3') {
        if (!state.hasPhoto) {
          state.hasPhoto = true;
          return new HotspotResult(true,
            '你从这一层的书缝里抽出一张泛黄的拍立得——照片上是小时候的你和爷爷，背景就是这间阁楼。',
            '获得道具：泛黄的拍立得', '', '');
        }
        return new HotspotResult(false, '这一层都是旧课本，没什么特别的了。', '', '', '');
      }
      if (hotspotId === 'shelf4') {
        return new HotspotResult(false, '《西游记》连环画，边角都卷了。爷爷以前总念给你听。', '', '', '');
      }
      if (hotspotId === 'frame') {
        state.currentScene = 'frame_view';
        return new HotspotResult(true, '你凑近墙上的相框……', '', 'frame_view', '');
      }
      if (hotspotId === 'window') {
        state.currentScene = 'window_view';
        return new HotspotResult(true, '你推开窗，探出头去……', '', 'window_view', '');
      }
      if (hotspotId === 'hatch') {
        if (!state.hasKey) {
          return new HotspotResult(false,
            '几块木板把暗格钉住了，缝隙里透出土腥味——也许需要一把钥匙。', '', '', '');
        }
        if (!state.hatchOpened) {
          return new HotspotResult(false, '手里有钥匙。把钥匙拖到暗格上试试。', '', '', '');
        }
        state.currentScene = 'hatch';
        return new HotspotResult(true, '你掀开木板，暗格里比想象中深。', '', 'hatch', '');
      }
      if (hotspotId === 'beam') {
        return new HotspotResult(false, '横梁上积了厚厚一层灰，像很多年没人碰过。', '', '', '');
      }
      return new HotspotResult(false, '这里什么也没有。', '', '', '');
    }

    // ---------------- 窗外 ----------------
    if (sceneId === 'window_view') {
      if (hotspotId === 'tree') {
        return new HotspotResult(false, '老槐树比你记忆里更高了，枝桠快探到屋檐上。', '', '', '');
      }
      if (hotspotId === 'sun') {
        return new HotspotResult(false, '太阳一点点往屋檐下坠，把整条巷子染成橘色。', '', '', '');
      }
      if (hotspotId === 'roof') {
        return new HotspotResult(false, '对面人家的屋顶上晾着几串辣椒。', '', '', '');
      }
      if (hotspotId === 'chair') {
        return new HotspotResult(false, '竹椅的扶手被磨得发亮，像是有人天天坐在那儿。', '', '', '');
      }
      if (hotspotId === 'path') {
        return new HotspotResult(false, '门口那条石板路，被踩得发亮。', '', '', '');
      }
      return new HotspotResult(false, '窗外很安静。', '', '', '');
    }

    // ---------------- 相框 ----------------
    if (sceneId === 'frame_view') {
      if (hotspotId === 'photo') {
        return new HotspotResult(false,
          '照片背面压着一行小字：「等你长大，替爷爷看看这扇窗。」', '', '', '');
      }
      if (hotspotId === 'corner') {
        return new HotspotResult(false, '相框的木角磨得发亮，像是被摸了很多年。', '', '', '');
      }
      if (hotspotId === 'bottom') {
        return new HotspotResult(false, '相框下沿刻着一行小字：「给孙子」。', '', '', '');
      }
      return new HotspotResult(false, '一张旧照片。', '', '', '');
    }

    // ---------------- 暗格 ----------------
    if (sceneId === 'hatch') {
      if (hotspotId === 'box') {
        if (!state.boxOpened) {
          state.boxOpened = true;
        }
        state.currentScene = 'box_view';
        return new HotspotResult(true, '你掀开旧布，木箱的盖子一掀就开。', '', 'box_view', '');
      }
      if (hotspotId === 'marks') {
        return new HotspotResult(false, '墙上刻着一排身高线，最高的一道旁边写着「2003」。', '', '', '');
      }
      if (hotspotId === 'flashlight') {
        return new HotspotResult(false, '一只旧手电筒，怎么按都不亮。', '', '', '');
      }
      if (hotspotId === 'cobweb') {
        return new HotspotResult(false, '角落结着厚厚的蛛网，看来很久没人下来过了。', '', '', '');
      }
      return new HotspotResult(false, '暗格不大，只放得下这一个箱子。', '', '', '');
    }

    // ---------------- 木箱内部 ----------------
    if (sceneId === 'box_view') {
      if (hotspotId === 'frog') {
        if (!state.hasFrog) {
          state.hasFrog = true;
          return new HotspotResult(true,
            '你捏了捏青蛙的肚子，发条「咔」地响了一声——它跳了一下。',
            '获得道具：铁皮青蛙', '', '');
        }
        return new HotspotResult(false, '铁皮青蛙已经被你拿在手里了。', '', '', '');
      }
      if (hotspotId === 'recorder') {
        if (!state.hasFrog) {
          return new HotspotResult(false, '录音机的按键没有反应。旁边有个空凹槽，像是少了点什么。', '', '', '');
        }
        if (!state.recordingPlayed) {
          state.recordingPlayed = true;
          return new HotspotResult(true,
            '你按下播放键，磁带缓缓地转了起来——\n\n'
              + '「等你听见这段话，爷爷大概已经在楼下了。别难过呀——'
              + '你小时候说过，想像这只青蛙一样，一蹦一蹦地往前跳。爷爷一直记得。」',
            '听完了爷爷的录音', '', '');
        }
        return new HotspotResult(false,
          '录音又放了一遍：「……像这只青蛙一样，一蹦一蹦地往前跳……」', '', '', '');
      }
      if (hotspotId === 'note') {
        return new HotspotResult(false, '纸条上写着：「青蛙留给我孙子。」', '', '', '');
      }
      if (hotspotId === 'inner') {
        return new HotspotResult(false, '盒盖内侧有一行铅笔字：「1998.6.1」。', '', '', '');
      }
      return new HotspotResult(false, '盒底只有些旧棉絮。', '', '', '');
    }

    // 异常输入：未知场景 / 未知热点都不改变状态，也不崩溃
    return new HotspotResult(false, '这里什么也没有。', '', '', '');
  }

  /** 结局页要显示的正文 */
  static endingText(endingId: string): string {
    if (endingId === 'TRUE') {
      return '录音机「嘶」地转了两圈，传出爷爷有点沙哑的声音：\n\n'
        + '「等你听见这段话，爷爷大概已经在楼下了。别难过呀——'
        + '你小时候说过，想像这只青蛙一样，一蹦一蹦地往前跳。'
        + '爷爷一直记得。」\n\n'
        + '窗外的阳光移到地板上，铁皮青蛙停在你手心里，还在轻轻地晃。';
    }
    if (endingId === 'NORMAL') {
      return '你打开过地板暗格，也看见了里面的木箱，可最后还是把木板轻轻盖了回去。\n\n'
        + '窗台上压着一张纸条：「阁楼里的东西，等你下次再来翻。」\n\n'
        + '有些东西，留到下次再说吧。';
    }
    return '你把找到的旧物放回原处，下了楼。\n\n'
      + '有些东西不看也没关系，反正它们一直在这儿。';
  }
}
