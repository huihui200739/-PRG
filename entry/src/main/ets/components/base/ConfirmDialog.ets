/**
 * 共享确认对话框 — 全紫玻璃风格
 */

@CustomDialog
export struct ConfirmDialog {
  controller: CustomDialogController;
  title: string = '';
  message: string = '';
  primaryText: string = '\u786e\u8ba4';
  secondaryText: string = '\u53d6\u6d88';
  onPrimary: () => void = () => {};
  onSecondary: () => void = () => {};

  build() {
    Column({ space: 16 }) {
      Text(this.title)
        .fontSize(16)
        .fontWeight(600)
        .fontColor('#2B2340')
        .textAlign(TextAlign.Center)

      Text(this.message)
        .fontSize(13)
        .fontColor('#8E85AA')
        .textAlign(TextAlign.Center)
        .lineHeight(18)

      Row({ space: 12 }) {
        Button(this.secondaryText)
          .height(44)
          .borderRadius(22)
          .fontSize(14)
          .fontColor('#8E85AA')
          .backgroundColor('rgba(240, 233, 255, 0.8)')
          .layoutWeight(1)
          .onClick(() => {
            this.onSecondary();
            this.controller.close();
          })

        Button(this.primaryText)
          .height(44)
          .borderRadius(22)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor(Color.Transparent)
          .linearGradient({
            angle: 90,
            colors: [['#B084FF', 0], ['#7B61FF', 1]]
          })
          .shadow({ radius: 16, color: 'rgba(123, 97, 255, 0.25)', offsetX: 0, offsetY: 6 })
          .layoutWeight(1)
          .onClick(() => {
            this.onPrimary();
            this.controller.close();
          })
      }
      .width('100%')
    }
    .width('85%')
    .padding(20)
    .backgroundColor('rgba(255, 255, 255, 0.72)')
    .backdropBlur(30)
    .borderRadius(28)
    .shadow({ radius: 24, color: 'rgba(140, 120, 255, 0.1)', offsetX: 0, offsetY: 8 })
  }
}
