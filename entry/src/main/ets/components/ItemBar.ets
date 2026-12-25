/**
 * 自定义组件：单个道具格
 * 拿到后可以点击放大查看（回调交给父页面处理）。
 */
@Component
export struct ItemSlot {
  @Prop icon: Resource;
  @Prop itemName: string = '';
  @Prop owned: boolean = false;
  @Prop slotId: string = '';
  onSlotTap: (id: string) => void = () => {
  };

  build() {
    Column({ space: 2 }) {
      Image(this.icon)
        .width(30)
        .height(30)
        .interpolation(ImageInterpolation.None)
        .objectFit(ImageFit.Contain)
        .opacity(this.owned ? 1 : 0.2)

      Text(this.owned ? this.itemName : '？？？')
        .fontSize(10)
        .fontColor(this.owned ? '#8B4513' : '#A08B74')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('33%')
    .padding({ top: 2, bottom: 2 })
    .border({ width: this.owned ? 1 : 0, color: '#C9A46A' })
    .onClick(() => {
      if (this.owned) {
        this.onSlotTap(this.slotId);
      }
    })
  }
}

/**
 * 自定义组件：顶部道具栏
 * 展示三件道具的收集状态，拿到的是亮色，没拿到的是暗色。
 */
@Component
export struct ItemBar {
  @Prop hasKey: boolean = false;
  @Prop hasPhoto: boolean = false;
  @Prop hasFrog: boolean = false;
  onItemTap: (id: string) => void = () => {
  };

  build() {
    Row() {
      ItemSlot({
        icon: $r('app.media.icon_key'),
        itemName: '钥匙',
        owned: this.hasKey,
        slotId: 'key',
        onSlotTap: (id: string) => {
          this.onItemTap(id);
        }
      })
      ItemSlot({
        icon: $r('app.media.icon_photo'),
        itemName: '拍立得',
        owned: this.hasPhoto,
        slotId: 'photo',
        onSlotTap: (id: string) => {
          this.onItemTap(id);
        }
      })
      ItemSlot({
        icon: $r('app.media.icon_frog'),
        itemName: '铁皮青蛙',
        owned: this.hasFrog,
        slotId: 'frog',
        onSlotTap: (id: string) => {
          this.onItemTap(id);
        }
      })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .backgroundColor('#F3D9A8')
    .border({ width: { bottom: 3 }, color: '#8B5A2B' })
  }
}
