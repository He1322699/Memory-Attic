import { promptAction, router } from '@kit.ArkUI';
import { PixelButton } from '../components/PixelButton';
import { PreferenceUtil } from '../common/PreferenceUtil';
import { GameState } from '../model/GameTypes';

/**
 * 主菜单页
 * 页面导航入口：开始整理 → GamePage，回忆图鉴 → GalleryPage
 */
@Entry
@Component
struct Index {
  @StorageLink('hasSave') hasSave: boolean = false;
  @StorageLink('unlockedCount') unlockedCount: number = 0;

  aboutToAppear(): void {
    // 进入主菜单时刷新一次存档概览（从图鉴返回时也能看到最新进度）
    this.refreshSummary();
  }

  async refreshSummary(): Promise<void> {
    const state: GameState = await PreferenceUtil.getInstance().load();
    AppStorage.setOrCreate('unlockedCount', state.unlockedEndings.length);
    const hasProgress: boolean = state.hasKey || state.hasPhoto || state.hasFrog
      || state.unlockedEndings.length > 0;
    AppStorage.setOrCreate('hasSave', hasProgress);
  }

  async startNewGame(): Promise<void> {
    // 只重置本局进度，保留已解锁的回忆图鉴
    const state: GameState = await PreferenceUtil.getInstance().load();
    state.reset();
    await PreferenceUtil.getInstance().save(state);
    AppStorage.setOrCreate('hasKey', false);
    AppStorage.setOrCreate('hasPhoto', false);
    AppStorage.setOrCreate('hasFrog', false);
    AppStorage.setOrCreate('unlockedCount', state.unlockedEndings.length);
    AppStorage.setOrCreate('hasSave', state.unlockedEndings.length > 0);
    router.pushUrl({ url: 'pages/GamePage' });
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // 背景：黄昏阁楼窗
      Image($r('app.media.menu_bg'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .interpolation(ImageInterpolation.None)

      Column({ space: 0 }) {
        // 顶部标题牌匾：给文字垫一层深色，避免压在窗棂上看不清
        Column({ space: 8 }) {
          Text('拾忆阁楼')
            .fontSize(44)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFF3D6')
            .letterSpacing(6)
            .textShadow({ radius: 0, color: '#2B1A10', offsetX: 4, offsetY: 4 })

          Text('— 一个关于旧物与回忆的像素故事 —')
            .fontSize(12)
            .fontColor('#E8C48C')
        }
        .width('100%')
        .padding({ top: 56, bottom: 24 })
        .backgroundColor('#2B1A10B3')

        Blank()

        // 主按钮区
        Column({ space: 14 }) {
          PixelButton({
            label: '开始整理',
            bgColor: '#B5651D',
            onTap: () => {
              this.startNewGame();
            }
          })

          PixelButton({
            label: this.hasSave ? '继续上次' : '继续上次（暂无存档）',
            isEnabled: this.hasSave,
            bgColor: '#8B5A2B',
            onTap: () => {
              router.pushUrl({ url: 'pages/GamePage' });
            }
          })

          PixelButton({
            label: `回忆图鉴（${this.unlockedCount}/3）`,
            bgColor: '#6B4A2F',
            onTap: () => {
              router.pushUrl({ url: 'pages/GalleryPage' });
            }
          })

          PixelButton({
            label: '关于',
            bgColor: '#5C4433',
            onTap: () => {
              promptAction.showToast({
                message: '拾忆阁楼 v1.0 · 移动应用开发基础期末大作业',
                duration: 2500
              });
            }
          })
        }
        .width('76%')
        .margin({ bottom: 40 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1E140C')
  }
}
