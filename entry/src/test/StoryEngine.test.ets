import { describe, expect, it } from '@ohos/hypium';
import { StoryEngine } from '../main/ets/common/StoryEngine';
import { StoryData } from '../main/ets/model/StoryData';
import { GameState, HotspotResult } from '../main/ets/model/GameTypes';

/**
 * StoryEngine 单元测试
 * 覆盖作业要求的正常 / 边界 / 异常三类情况，全部是纯逻辑，不依赖 UI。
 */
export default function storyEngineTest() {
  describe('StoryEngineTest', () => {
    // ---------- 正常路径 ----------
    it('正常_点击木箱获得钥匙', 0, () => {
      const state: GameState = new GameState();
      const result = StoryEngine.applyHotspot(state, 'attic', 'chest');
      expect(state.hasKey).assertTrue();
      expect(result.changed).assertTrue();
    });

    it('正常_书架第三层拿到拍立得', 0, () => {
      const state: GameState = new GameState();
      StoryEngine.applyHotspot(state, 'attic', 'shelf3');
      expect(state.hasPhoto).assertTrue();
      expect(state.hasFrog).assertFalse();
    });

    it('正常_只拿钥匙也能拖开暗格', 0, () => {
      const state: GameState = new GameState();
      StoryEngine.applyHotspot(state, 'attic', 'chest');
      expect(StoryEngine.keyReadyToDrag(state)).assertTrue();
      const result: HotspotResult = StoryEngine.openHatchByKey(state);
      expect(result.changed).assertTrue();
      expect(state.hatchOpened).assertTrue();
      expect(result.navigateTo).assertEqual('hatch');
    });

    it('正常_暗格木箱里能拿到铁皮青蛙', 0, () => {
      const state: GameState = new GameState();
      state.hatchOpened = true;
      state.currentScene = 'box_view';
      const result = StoryEngine.applyHotspot(state, 'box_view', 'frog');
      expect(state.hasFrog).assertTrue();
      expect(result.changed).assertTrue();
      expect(result.toast.length > 0).assertTrue();
    });

    it('正常_播放录音只播放不结束', 0, () => {
      const state: GameState = new GameState();
      state.hasFrog = true;
      const result = StoryEngine.applyHotspot(state, 'box_view', 'recorder');
      expect(state.recordingPlayed).assertTrue();
      expect(result.endingId).assertEqual('');
    });

    it('正常_上下楼层可以自由往返', 0, () => {
      const state: GameState = new GameState();
      state.hatchOpened = true;
      const down1 = StoryEngine.navigate(state, 'down');
      expect(down1.navigateTo).assertEqual('hatch');
      const down2 = StoryEngine.navigate(state, 'down');
      expect(down2.navigateTo).assertEqual('box_view');
      expect(state.boxOpened).assertTrue();
      const up1 = StoryEngine.navigate(state, 'up');
      expect(up1.navigateTo).assertEqual('hatch');
      const up2 = StoryEngine.navigate(state, 'up');
      expect(up2.navigateTo).assertEqual('attic');
    });

    it('正常_窗外相框可进入并返回', 0, () => {
      const state: GameState = new GameState();
      const go = StoryEngine.applyHotspot(state, 'attic', 'window');
      expect(go.navigateTo).assertEqual('window_view');
      expect(state.currentScene).assertEqual('window_view');
      const back = StoryEngine.navigate(state, 'up');
      expect(back.navigateTo).assertEqual('attic');
      expect(state.currentScene).assertEqual('attic');
    });

    it('正常_木箱打开后能从暗格进入木箱', 0, () => {
      const state: GameState = new GameState();
      const open = StoryEngine.applyHotspot(state, 'hatch', 'box');
      expect(open.navigateTo).assertEqual('box_view');
      expect(state.boxOpened).assertTrue();
    });

    // ---------- 边界条件 ----------
    it('边界_没有钥匙打不开暗格', 0, () => {
      const state: GameState = new GameState();
      const result = StoryEngine.openHatchByKey(state);
      expect(result.changed).assertFalse();
      expect(state.hatchOpened).assertFalse();
    });

    it('边界_暗格没打开时不能往下走', 0, () => {
      const state: GameState = new GameState();
      const result = StoryEngine.navigate(state, 'down');
      expect(result.navigateTo).assertEqual('');
      expect(state.currentScene).assertEqual('attic');
    });

    it('边界_没有青蛙时录音机不播放', 0, () => {
      const state: GameState = new GameState();
      const result = StoryEngine.applyHotspot(state, 'box_view', 'recorder');
      expect(state.recordingPlayed).assertFalse();
      expect(result.endingId).assertEqual('');
    });

    it('边界_重复点击同一热点不会重复计数', 0, () => {
      const state: GameState = new GameState();
      StoryEngine.applyHotspot(state, 'attic', 'chest');
      const second = StoryEngine.applyHotspot(state, 'attic', 'chest');
      expect(second.changed).assertFalse();
      expect(StoryEngine.itemCount(state)).assertEqual(1);
    });

    it('边界_结局解锁不重复入表', 0, () => {
      const state: GameState = new GameState();
      expect(StoryEngine.unlockEnding(state, 'TRUE')).assertTrue();
      expect(StoryEngine.unlockEnding(state, 'TRUE')).assertFalse();
      expect(state.unlockedEndings.length).assertEqual(1);
    });

    it('边界_离开结局按进度判定', 0, () => {
      const fresh: GameState = new GameState();
      expect(StoryEngine.leaveEnding(fresh)).assertEqual('LEAVE');
      const opened: GameState = new GameState();
      opened.hatchOpened = true;
      expect(StoryEngine.leaveEnding(opened)).assertEqual('NORMAL');
      const heard: GameState = new GameState();
      heard.hatchOpened = true;
      heard.hasFrog = true;
      heard.recordingPlayed = true;
      expect(StoryEngine.leaveEnding(heard)).assertEqual('TRUE');
    });

    // ---------- 探索度 ----------
    it('探索_首次点击记入探索且不重复', 0, () => {
      const state: GameState = new GameState();
      StoryEngine.applyHotspot(state, 'attic', 'beam');
      StoryEngine.applyHotspot(state, 'attic', 'beam');
      expect(state.explored.length).assertEqual(1);
      expect(state.explored[0]).assertEqual('attic:beam');
    });

    it('探索_热点总数不少于 20 个', 0, () => {
      expect(StoryData.totalHotspots() >= 20).assertTrue();
    });

    // ---------- 异常情况 ----------
    it('异常_未知场景或热点不改变状态且不崩溃', 0, () => {
      const state: GameState = new GameState();
      const r1 = StoryEngine.applyHotspot(state, 'no_scene', 'x');
      const r2 = StoryEngine.applyHotspot(state, 'attic', 'not_exist');
      expect(r1.changed).assertFalse();
      expect(r2.changed).assertFalse();
      expect(StoryEngine.itemCount(state)).assertEqual(0);
      expect(state.explored.length).assertEqual(0);
    });

    it('异常_空字符串存档返回全新状态', 0, () => {
      const state: GameState = GameState.fromJson('');
      expect(state.hasKey).assertFalse();
      expect(state.currentScene).assertEqual('attic');
      expect(state.unlockedEndings.length).assertEqual(0);
    });

    it('异常_损坏的JSON不抛异常', 0, () => {
      const state: GameState = GameState.fromJson('{oops not json');
      expect(state.hasKey).assertFalse();
      expect(state.lastEnding).assertEqual('');
    });

    // ---------- 持久化数据往返 ----------
    it('持久化_序列化后能完整还原', 0, () => {
      const origin: GameState = new GameState();
      origin.hasKey = true;
      origin.hasPhoto = true;
      origin.hasFrog = false;
      origin.hatchOpened = true;
      origin.boxOpened = true;
      origin.recordingPlayed = true;
      origin.currentScene = 'box_view';
      origin.explored = ['attic:chest', 'hatch:box'];
      origin.lastEnding = 'NORMAL';
      origin.unlockedEndings = ['NORMAL'];

      const restored: GameState = GameState.fromJson(origin.toJson());
      expect(restored.hasKey).assertTrue();
      expect(restored.hasPhoto).assertTrue();
      expect(restored.hasFrog).assertFalse();
      expect(restored.hatchOpened).assertTrue();
      expect(restored.boxOpened).assertTrue();
      expect(restored.recordingPlayed).assertTrue();
      expect(restored.currentScene).assertEqual('box_view');
      expect(restored.explored.length).assertEqual(2);
      expect(restored.lastEnding).assertEqual('NORMAL');
      expect(restored.unlockedEndings.length).assertEqual(1);
    });

    it('持久化_重置只清本局不影响图鉴', 0, () => {
      const state: GameState = new GameState();
      state.hasKey = true;
      state.recordingPlayed = true;
      state.currentScene = 'box_view';
      state.explored = ['attic:chest'];
      state.unlockedEndings = ['TRUE'];
      state.reset();
      expect(state.hasKey).assertFalse();
      expect(state.recordingPlayed).assertFalse();
      expect(state.currentScene).assertEqual('attic');
      expect(state.explored.length).assertEqual(0);
      expect(state.unlockedEndings.length).assertEqual(1);
    });
  });
}
