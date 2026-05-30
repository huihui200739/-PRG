import os

ipath = r"C:\Users\huihui\Desktop\appcreat\entry\src\main\ets\pages\Index.ets"
ic = open(ipath, "r", encoding="utf-8").read()

old_btn = """  @Builder
  CreateButton() {
    Column({ space: 4 }) {
      Stack() {
        Circle({ width: 56, height: 56 })
          .fill(new LinearGradient(
            [
              { color: '#7C5CE7', offset: 0 },
              { color: '#A855F7', offset: 1 }
            ],
            GradientDirection.BottomRight
          ))
          .shadow({ radius: 16, color: 'rgba(124,92,231,0.45)', offsetX: 0, offsetY: 5 })
          .border({ width: 3, color: Color.White })

        Text('+')
          .fontSize(30)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Light)
          .margin({ bottom: 2 })
      }
      .width(56)
      .height(56)
      .alignContent(Alignment.Center)
      .margin({ top: -20 })
      .onClick(() => {
        this.showQuickAdd = true
        FeedbackEngine.play(FeedbackType.QUICK_ADD_OPEN)
      })

      Text('\u521b\u5efa')
        .fontSize(10)
        .fontColor('#B0A0CC')
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.End)
    .alignItems(HorizontalAlign.Center)
    .padding({ bottom: 8 })
  }"""

new_btn = """  @Builder
  CreateButton() {
    Stack({ alignContent: Alignment.Center }) {
      Circle()
        .width(56)
        .height(56)
        .linearGradient({
          angle: 135,
          colors: [
            ['#C084FC', 0],
            ['#8B5CF6', 1]
          ]
        })
        .shadow({
          radius: 18,
          color: 'rgba(139, 92, 246, 0.18)',
          offsetX: 0,
          offsetY: 6
        })

      Text('+')
        .fontSize(28)
        .fontWeight(300)
        .fontColor('#FFFFFF')
    }
    .width(72)
    .height(72)
    .offset({ y: -18 })
    .onClick(() => {
      this.showQuickAdd = true
      FeedbackEngine.play(FeedbackType.QUICK_ADD_OPEN)
    })
  }"""

ic = ic.replace(old_btn, new_btn)
open(ipath, "w", encoding="utf-8").write(ic)

print("Braces:", ic.count("{"), ic.count("}"))
print("OK replaced:", "angle: 135" in ic)
print("OK gradient:", "#C084FC" in ic)
print("OK shadow 18:", "radius: 18" in ic)
print("OK fontSize 28:", "fontSize(28)" in ic)
print("OK offset -18:", "offset({ y: -18 })" in ic)
print("OK no border:", ".border(" not in ic)
print("OK no old:", "7C5CE7" not in ic)
