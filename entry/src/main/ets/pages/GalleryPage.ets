import { router } from '@kit.ArkUI';
import { PreferenceUtil } from '../common/PreferenceUtil';
import { EndingDef, GameState } from '../model/GameTypes';
import { StoryData } from '../model/StoryData';

/**
 * 回忆图鉴页
 * 展示三个结局的解锁状态，未解锁的只显示达成条件（引导玩家多周目探索）。
 */
@Entry
@Component
struct GalleryPage {
  @State unlocked: string[] = [];
  @State endings: EndingDef[] = StoryData.endings();

  aboutToAppear(): void {
    this.loadUnlocked();
  }

  async loadUnlocked(): Promise<void> {
    const state: GameState = await PreferenceUtil.getInstance().load();
    this.unlocked = state.unlockedEndings.slice(0, state.unlockedEndings.length);
  }

  isUnlocked(id: string): boolean {
    return this.unlocked.indexOf(id) >= 0;
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('‹ 返回')
          .fontSize(16)
          .fontColor('#F5E6C8')
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .onClick(() => {
            router.back();
          })

        Blank()

        Text(`回忆图鉴 ${this.unlocked.length}/${this.endings.length}`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F5E6C8')
          .padding({ right: 16 })
      }
      .width('100%')
      .backgroundColor('#3A2A1E')

      Scroll() {
        Column({ space: 18 }) {
          ForEach(this.endings, (item: EndingDef) => {
            Column({ space: 8 }) {
              Stack({ alignContent: Alignment.Center }) {
                Image(item.image)
                  .width('100%')
                  .aspectRatio(16 / 9)
                  .objectFit(ImageFit.Cover)
                  .interpolation(ImageInterpolation.None)
                  .opacity(this.isUnlocked(item.id) ? 1 : 0.12)

                if (!this.isUnlocked(item.id)) {
                  Text('未解锁')
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#C9B08A')
                }
              }
              .width('100%')
              .border({ width: 3, color: '#6B4A2F' })

              Row() {
                Text(this.isUnlocked(item.id) ? item.title : '？？？')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.isUnlocked(item.id) ? '#FFF3D6' : '#8A7660')
                Blank()
                Text(this.isUnlocked(item.id) ? item.subtitle : '条件未知')
                  .fontSize(12)
                  .fontColor('#C9B08A')
              }
              .width('100%')

              Text(`达成条件：${item.condition}`)
                .width('100%')
                .fontSize(12)
                .fontColor('#A89070')
            }
            .width('100%')
          }, (item: EndingDef) => item.id)

          Text('提示：用「下一层」可以走进暗格与木箱；结局要回到阁楼点「离开阁楼」才会结算。听过录音再离开，会看到不一样的东西。')
            .width('100%')
            .fontSize(12)
            .lineHeight(20)
            .fontColor('#8A7660')
            .padding({ top: 8, bottom: 24 })
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#2B1A10')
  }
}
