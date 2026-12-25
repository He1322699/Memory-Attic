/**
 * 自定义组件：像素风按钮
 * 统一处理「方正外观 + 硬阴影 + 禁用态」，页面里直接用，避免样式重复。
 * 注意：属性名不能叫 enabled（会和 CustomComponent 内置方法冲突），所以用 isEnabled。
 */
@Component
export struct PixelButton {
  @Prop label: string = '';
  @Prop isEnabled: boolean = true;
  @Prop bgColor: string = '#8B5A2B';
  onTap: () => void = () => {
  };

  build() {
    Button(this.label)
      .type(ButtonType.Normal)
      .borderRadius(0)
      .width('100%')
      .height(46)
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor(this.isEnabled ? '#FFF8E7' : '#B9AFA4')
      .backgroundColor(this.isEnabled ? this.bgColor : '#6B6058')
      .border({ width: 3, color: '#2B1A10' })
      .shadow({ radius: 0, color: '#4D1A0E', offsetX: 4, offsetY: 4 })
      .enabled(this.isEnabled)
      .onClick(() => {
        if (this.isEnabled) {
          this.onTap();
        }
      })
  }
}
