import os

# ==========================================
# 1. Remove BottomNav from HomePage.ets
# ==========================================
hpath = r"C:\Users\huihui\Desktop\appcreat\entry\src\main\ets\pages\HomePage.ets"
hc = open(hpath, "r", encoding="utf-8").read()

# Remove the BottomNav call from build()
hc = hc.replace("\n      this.BottomNav()\n    }\n    .width('100%')\n    .height('100%')\n    .backgroundColor('#F7F5FF')",
                "\n    }\n    .width('100%')\n    .height('100%')\n    .backgroundColor('#F7F5FF')")

# Remove BottomNav @Builder
start = hc.find("  @Builder\n  BottomNav() {")
end = hc.find("\n  private handleComplete", start)
if start >= 0 and end >= 0:
    hc = hc[:start] + hc[end:]

open(hpath, "w", encoding="utf-8").write(hc)
print("HomePage: BottomNav removed")
print("  Braces:", hc.count("{"), hc.count("}"))
print("  Has BottomNav:", "BottomNav" in hc)

# ==========================================
# 2. Redesign Index.ets TabBarBuilder
# ==========================================
ipath = r"C:\Users\huihui\Desktop\appcreat\entry\src\main\ets\pages\Index.ets"
ic = open(ipath, "r", encoding="utf-8").read()

# Remove TabBarBuilder from Column, replace with CapsuleNav in Stack
# First remove TabBarBuilder call from build
ic = ic.replace("          this.TabBarBuilder()\n        }\n        .width('100%')\n        .height('100%')\n        .backgroundColor('#F0EEFF')",
                 "        }\n        .width('100%')\n        .height('100%')\n        .backgroundColor('#F7F5FF')\n\n        this.CapsuleNav()")

# Remove TabBarBuilder, NormalTab, CreateButton builders
start_tab = ic.find("  @Builder\n  TabBarBuilder() {")
end_tab = ic.find("\n}\n", ic.rfind("CreateButton"))
if start_tab >= 0:
    ic = ic[:start_tab] + "\n" + ic[end_tab+3:]

# Add new CapsuleNav
capsule = """  @Builder
  CapsuleNav() {
    Stack() {
      Row() {
        this.NavTab('\u4e16\u754c', 0)
        this.NavTab('\u5192\u9669', 1)

        Column()
          .layoutWeight(1)
          .height('100%')

        this.NavTab('\u6863\u6848', 2)
        this.NavTab('\u8425\u5730', 3)
      }
      .height(72)
      .padding({ left: 24, right: 24 })
      .backgroundColor('rgba(35, 30, 55, 0.78)')
      .backdropBlur(25)
      .borderRadius(32)

      Button() {
        Text('+')
          .fontSize(26)
          .fontColor(Color.White)
          .fontWeight(FontWeight.REGULAR)
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(Color.Transparent)
      .linearGradient({
        angle: 90,
        colors: [['#A78BFA', 0], ['#8B5CF6', 1]]
      })
      .position({ x: '50%', y: 6 })
      .translate({ x: '-50%' })
      .onClick(() => {
        this.showQuickAdd = true
        FeedbackEngine.play(FeedbackType.QUICK_ADD_OPEN)
      })
    }
    .position({ bottom: 0 })
  }

  @Builder
  NavTab(label: string, index: number) {
    Column({ space: 2 }) {
      Text(label)
        .fontSize(11)
        .fontWeight(this.currentTab === index ? 600 : 500)
        .fontColor(this.currentTab === index ? '#8B5CF6' : '#A1A1AA')
    }
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
    .onClick(() => {
      this.currentTab = index
      FeedbackEngine.play(FeedbackType.TAB_SWITCH)
    })
  }"""

# Insert before the closing }
ic = ic[:ic.rfind("\n}")] + "\n" + capsule + "\n}"

open(ipath, "w", encoding="utf-8").write(ic)
print("\nIndex: CapsuleNav added")
print("  Braces:", ic.count("{"), ic.count("}"))
print("  Has CapsuleNav:", "CapsuleNav" in ic)
print("  No TabBarBuilder:", "TabBarBuilder" not in ic)
print("  Stack layout:", "CapsuleNav() {\n    Stack()" in ic)
print("  centerX 50%:", "x: '50%', y: 6" in ic)
print("  btn 48vp:", ".width(48)" in ic)
print("  float 6vp:", "y: 6" in ic)
print("  height 72:", ".height(72)" in ic)
print("  radius 32:", "borderRadius(32)" in ic)
print("  padding 24:", "padding({ left: 24, right: 24 })" in ic)
print("  glass bg:", "rgba(35, 30, 55, 0.78)" in ic)
print("  no btn shadow:", "'rgba(139, 92, 246, 0.3)'" not in ic)
