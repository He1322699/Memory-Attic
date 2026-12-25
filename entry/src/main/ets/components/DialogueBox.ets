/**
 * 自定义组件：像素对话框
 * 统一正文排版，保证长文本也能自动换行、不撑破版面。
 */
@Component
export struct DialogueBox {
  @Prop text: string = '';

  build() {
    Text(this.text)
      .width('100%')
      .constraintSize({ minHeight: 96 })
      .fontSize(15)
      .lineHeight(25)
      .fontColor('#3B2410')
      .padding(14)
      .textAlign(TextAlign.Start)
      .backgroundColor('#FFF7E2')
      .border({ width: 3, color: '#8B5A2B' })
      .borderRadius(0)
      .shadow({ radius: 0, color: '#00000040', offsetX: 4, offsetY: 4 })
  }
}
