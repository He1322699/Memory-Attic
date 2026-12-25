import { router } from '@kit.ArkUI';
import { PixelButton } from '../components/PixelButton';
import { PreferenceUtil } from '../common/PreferenceUtil';
import { StoryEngine } from '../common/StoryEngine';
import { EndingDef, GameState } from '../model/GameTypes';
import { StoryData } from '../model/StoryData';

/**
 * 结局页
 * 由 GamePage 通过 AppStorage 里的 lastEndingId 传参，避免路由参数序列化问题。
 */
@Entry
@Component
struct EndingPage {
  @StorageLink('lastEndingId') endingId: string = 'NORMAL';
  @State ending: EndingDef = StoryData.endingById('NORMAL');
  @State body: string = '';

  aboutToAppear(): void {
    this.ending = StoryData.endingById(this.endingId);
    this.body = StoryEngine.endingText(this.endingId);
  }

  /** 再来一次：保留已解锁的图鉴，只重置本局进度 */
  async playAgain(): Promise<void> {
    const state: GameState = await PreferenceUtil.getInstance().load();
    state.reset();
    await PreferenceUtil.getInstance().save(state);
    AppStorage.setOrCreate('hasKey', false);
    AppStorage.setOrCreate('hasPhoto', false);
    AppStorage.setOrCreate('hasFrog', false);
    router.replaceUrl({ url: 'pages/GamePage' });
  }

  build() {
    Column() {
      Image(this.ending.image)
        .width('100%')
        .aspectRatio(4 / 3)
        .objectFit(ImageFit.Fill)
        .interpolation(ImageInterpolation.None)

      Scroll() {
        Column({ space: 12 }) {
          Text(this.ending.title)
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFF3D6')
            .letterSpacing(2)
            .textShadow({ radius: 0, color: '#2B1A10', offsetX: 3, offsetY: 3 })

          Text(`「${this.ending.subtitle}」`)
            .fontSize(14)
            .fontColor('#E8C48C')

          Divider()
            .strokeWidth(2)
            .color('#6B4A2F')
            .margin({ top: 4, bottom: 4 })

          Text(this.body)
            .fontSize(15)
            .lineHeight(27)
            .fontColor('#F5E6C8')
            .textAlign(TextAlign.Start)

          Column({ space: 12 }) {
            PixelButton({
              label: '再整理一次',
              bgColor: '#B5651D',
              onTap: () => {
                this.playAgain();
              }
            })
            PixelButton({
              label: '回到主菜单',
              bgColor: '#5C4433',
              onTap: () => {
                router.replaceUrl({ url: 'pages/Index' });
              }
            })
          }
          .width('100%')
          .margin({ top: 16, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
      }
      .layoutWeight(1)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#2B1A10')
  }
}
