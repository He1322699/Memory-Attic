import { promptAction, router } from '@kit.ArkUI';
import { ItemBar } from '../components/ItemBar';
import { DialogueBox } from '../components/DialogueBox';
import { PixelButton } from '../components/PixelButton';
import { PreferenceUtil } from '../common/PreferenceUtil';
import { StoryEngine } from '../common/StoryEngine';
import { GameState, Hotspot, HotspotResult, ItemDef, SceneDef } from '../model/GameTypes';
import { StoryData } from '../model/StoryData';

/**
 * 核心游戏页
 * 课程知识点：
 *   1) Stack 层叠布局 + 绝对定位透明交互区实现「像素图热点」
 *   2) 多场景自由探索（上一层 / 下一层）
 *   3) 条件判断：暗格要用钥匙拖上去才能开；录音机要先拿到青蛙
 *   4) 状态管理 + 持久化：每次状态变化都写 Preferences
 *   5) 手势：PanGesture 实现钥匙拖拽
 */
@Entry
@Component
struct GamePage {
  @State state: GameState = new GameState();
  @State scene: SceneDef = StoryData.sceneById('attic');
  @State dialogue: string = StoryData.OPENING;
  @State detailItem: string = '';
  @State detail: ItemDef = StoryData.itemById('none');
  @State sceneW: number = 360;
  @State sceneH: number = 480;
  @State keyNX: number = 0.78;
  @State keyNY: number = 0.06;
  @State dragging: boolean = false;
  @State frogJump: boolean = false;
  private dragStartNX: number = 0.78;
  private dragStartNY: number = 0.06;
  private jumpTimer: number = -1;

  aboutToAppear(): void {
    this.loadState();
    this.jumpTimer = setInterval(() => {
      this.frogJump = !this.frogJump;
    }, 620);
  }

  aboutToDisappear(): void {
    if (this.jumpTimer >= 0) {
      clearInterval(this.jumpTimer);
    }
  }

  onPageShow(): void {
    this.loadState();
  }

  async loadState(): Promise<void> {
    const saved: GameState = await PreferenceUtil.getInstance().load();
    this.state = saved;
    this.scene = StoryData.sceneById(saved.currentScene);
    if (saved.currentScene !== 'attic') {
      this.dialogue = this.scene.caption;
    } else if (StoryEngine.itemCount(saved) > 0) {
      this.dialogue = `阁楼还是老样子。你已经找到了 ${StoryEngine.itemCount(saved)} 件旧物。`;
    } else {
      this.dialogue = StoryData.OPENING;
    }
  }

  /** 点击热点：交给引擎算结果，页面只负责刷新和存档 */
  handleHotspot(item: Hotspot): void {
    const next: GameState = this.state.copy();
    const result: HotspotResult = StoryEngine.applyHotspot(next, this.scene.id, item.id);
    this.applyResult(next, result);
  }

  /** 统一处理引擎返回：状态、存档、提示、切场景、结局 */
  applyResult(next: GameState, result: HotspotResult): void {
    if (result.changed) {
      this.state = next;
      PreferenceUtil.getInstance().save(next);
    }
    this.dialogue = result.text;
    if (result.toast.length > 0) {
      promptAction.showToast({ message: result.toast, duration: 1500 });
    }
    if (result.endingId.length > 0) {
      this.settleEnding(result.endingId);
      return;
    }
    if (result.navigateTo.length > 0) {
      this.scene = StoryData.sceneById(result.navigateTo);
      this.dialogue = this.scene.caption;
    }
  }

  /** 用钥匙拖到暗格上成功后调用 */
  openHatchByKey(): void {
    const next: GameState = this.state.copy();
    const result: HotspotResult = StoryEngine.openHatchByKey(next);
    this.applyResult(next, result);
  }

  /** 松开手指：判断钥匙有没有落在暗格上 */
  checkKeyDrop(): void {
    const hatch: Hotspot = this.findHotspot('hatch');
    const cx: number = this.keyNX + (32 / this.sceneW);
    const cy: number = this.keyNY + (32 / this.sceneH);
    const onHatch: boolean = cx >= hatch.x && cx <= hatch.x + hatch.w
      && cy >= hatch.y && cy <= hatch.y + hatch.h;
    this.keyNX = 0.78;
    this.keyNY = 0.06;
    if (onHatch) {
      this.openHatchByKey();
    } else {
      promptAction.showToast({ message: '要把钥匙拖到地板暗格上', duration: 1500 });
    }
  }

  /** 上一层 / 下一层 */
  goNav(dir: string): void {
    const next: GameState = this.state.copy();
    const result: HotspotResult = StoryEngine.navigate(next, dir);
    if (result.navigateTo.length === 0) {
      promptAction.showToast({ message: result.text, duration: 1500 });
      return;
    }
    this.state = next;
    PreferenceUtil.getInstance().save(next);
    this.scene = StoryData.sceneById(result.navigateTo);
    this.dialogue = result.text;
  }

  canNav(dir: string): boolean {
    return StoryEngine.navTarget(this.state, dir).length > 0;
  }

  /** 离开阁楼：主动退出，按探索进度判定结局 */
  leaveAttic(): void {
    this.settleEnding(StoryEngine.leaveEnding(this.state));
  }

  /** 解锁结局、存盘、跳转结局页 */
  settleEnding(endingId: string): void {
    const next: GameState = this.state.copy();
    StoryEngine.unlockEnding(next, endingId);
    this.state = next;
    PreferenceUtil.getInstance().save(next);
    AppStorage.setOrCreate('lastEndingId', endingId);
    router.pushUrl({ url: 'pages/EndingPage' });
  }

  /** 点击道具栏：放大查看 */
  openDetail(id: string): void {
    this.detailItem = id;
    this.detail = StoryData.itemById(id);
  }

  findHotspot(id: string): Hotspot {
    for (let i = 0; i < this.scene.hotspots.length; i++) {
      if (this.scene.hotspots[i].id === id) {
        return this.scene.hotspots[i];
      }
    }
    return this.scene.hotspots[0];
  }

  isExplored(hotspotId: string): boolean {
    return this.state.explored.indexOf(`${this.scene.id}:${hotspotId}`) >= 0;
  }

  clamp01(v: number): number {
    if (v < 0) {
      return 0;
    }
    if (v > 1) {
      return 1;
    }
    return v;
  }

  build() {
    Stack() {
      Column() {
        // 顶部：道具状态栏 + 场景/探索进度
        ItemBar({
          hasKey: this.state.hasKey,
          hasPhoto: this.state.hasPhoto,
          hasFrog: this.state.hasFrog,
          onItemTap: (id: string) => {
            this.openDetail(id);
          }
        })

        Text(this.hintText())
          .width('100%')
          .fontSize(10)
          .fontColor('#7A5A38')
          .backgroundColor('#EAD3A6')
          .padding({ top: 6, bottom: 6, left: 10, right: 10 })
          .textAlign(TextAlign.Center)
          .maxLines(2)

        // 场景：像素底图 + 当前场景的热点 + 可拖拽的钥匙
        Stack({ alignContent: Alignment.TopStart }) {
          Image(this.scene.image)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Fill)
            .interpolation(ImageInterpolation.None)

          ForEach(this.scene.hotspots, (item: Hotspot) => {
            Stack({ alignContent: Alignment.TopEnd }) {
              // 还没探索过的热点，右上角给一个小黄点提示
              if (!this.isExplored(item.id)) {
                Circle()
                  .width(8)
                  .height(8)
                  .fill('#FFE08A')
                  .opacity(0.85)
                  .margin(3)
              }
            }
            .width(`${item.w * 100}%`)
            .height(`${item.h * 100}%`)
            .backgroundColor(Color.Transparent)
            .borderRadius(0)
            .position({ x: `${item.x * 100}%`, y: `${item.y * 100}%` })
            .onClick(() => {
              this.handleHotspot(item);
            })
          }, (item: Hotspot) => `${this.scene.id}-${item.id}`)

          // 钥匙拖拽：拿到钥匙且还没开暗格时出现在场景右上角
          if (this.scene.id === 'attic' && StoryEngine.keyReadyToDrag(this.state)) {
            Stack() {
              Image($r('app.media.icon_key'))
                .width(56)
                .height(56)
                .interpolation(ImageInterpolation.None)
                .objectFit(ImageFit.Contain)
            }
            .width(64)
            .height(64)
            .backgroundColor('#2B1A1066')
            .border({ width: 2, color: '#C9A46A' })
            .position({ x: this.keyNX * this.sceneW, y: this.keyNY * this.sceneH })
            .zIndex(10)
            .scale({ x: this.dragging ? 1.18 : 1, y: this.dragging ? 1.18 : 1 })
            .animation({ duration: 120, curve: Curve.EaseOut })
            .gesture(
              PanGesture({ distance: 1 })
                .onActionStart((event: GestureEvent) => {
                  this.dragging = true;
                  this.dragStartNX = this.keyNX;
                  this.dragStartNY = this.keyNY;
                })
                .onActionUpdate((event: GestureEvent) => {
                  this.keyNX = this.clamp01(this.dragStartNX + event.offsetX / this.sceneW);
                  this.keyNY = this.clamp01(this.dragStartNY + event.offsetY / this.sceneH);
                })
                .onActionEnd((event: GestureEvent) => {
                  this.dragging = false;
                  this.checkKeyDrop();
                })
            )
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#2B1A10')
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.sceneW = Number(newValue.width);
          this.sceneH = Number(newValue.height);
        })

        // 底部：对话框 + 楼层导航 + 主动离开
        Column({ space: 8 }) {
          DialogueBox({ text: this.dialogue })

          Row({ space: 10 }) {
            Column() {
              PixelButton({
                label: '▲ 上一层',
                isEnabled: this.canNav('up'),
                bgColor: '#8B5A2B',
                onTap: () => {
                  this.goNav('up');
                }
              })
            }.layoutWeight(1)

            Column() {
              PixelButton({
                label: '▼ 下一层',
                isEnabled: this.canNav('down'),
                bgColor: '#8B5A2B',
                onTap: () => {
                  this.goNav('down');
                }
              })
            }.layoutWeight(1)
          }
          .width('100%')

          if (this.scene.id === 'attic') {
            PixelButton({
              label: '离开阁楼',
              bgColor: '#6B6058',
              onTap: () => {
                this.leaveAttic();
              }
            })
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 10 })
        .backgroundColor('#F0DEBE')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F0DEBE')

      // 道具放大查看浮层
      if (this.detailItem !== '') {
        Column() {
          Column({ space: 14 }) {
            Text(this.detail.name)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFF3D6')

            if (this.detailItem === 'frog') {
              Image($r('app.media.icon_frog'))
                .width(170)
                .height(170)
                .interpolation(ImageInterpolation.None)
                .objectFit(ImageFit.Contain)
                .translate({ y: this.frogJump ? -36 : 0 })
                .scale({
                  x: this.frogJump ? 1.06 : 1,
                  y: this.frogJump ? 0.94 : 1
                })
                .animation({ duration: 300, curve: Curve.EaseInOut })
            } else if (this.detailItem === 'photo') {
              Image($r('app.media.view_photo'))
                .width('78%')
                .objectFit(ImageFit.Contain)
                .interpolation(ImageInterpolation.None)
                .border({ width: 3, color: '#8B5A2B' })
            } else {
              Image($r('app.media.icon_key'))
                .width(150)
                .height(150)
                .interpolation(ImageInterpolation.None)
                .objectFit(ImageFit.Contain)
            }

            Text(this.detail.desc)
              .fontSize(14)
              .lineHeight(24)
              .fontColor('#E8D7B8')
              .textAlign(TextAlign.Center)

            PixelButton({
              label: '收起',
              bgColor: '#8B5A2B',
              onTap: () => {
                this.detailItem = '';
              }
            })
              .width('70%')
          }
          .width('86%')
          .padding(20)
          .backgroundColor('#2B1A10')
          .border({ width: 3, color: '#8B5A2B' })
          .shadow({ radius: 0, color: '#00000099', offsetX: 6, offsetY: 6 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#000000B3')
      }
    }
    .width('100%')
    .height('100%')
  }

  hintText(): string {
    let hint: string = `${this.scene.title} · 道具 ${StoryEngine.itemCount(this.state)}/3 · 探索 `
      + `${this.state.explored.length}/${StoryData.totalHotspots()}`;
    if (this.scene.id === 'attic' && StoryEngine.keyReadyToDrag(this.state)) {
      hint = hint + ' · 把钥匙拖到暗格上';
    }
    return hint;
  }
}
