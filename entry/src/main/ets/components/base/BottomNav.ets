/**
 * BottomNav — 底部导航栏
 * 基于 DesignTokens，支持选中态、徽章提示。
 */

import { Colors, Radius, FontSize, FontWeight, Spacing, Duration } from '../../common/constants/DesignTokens';

export interface NavItem {
  icon: string;
  label: string;
  badge?: number;
}

@Component
export struct BottomNav {
  @Link selectedIndex: number;
  @Prop items: NavItem[] = [];
  @Prop onSelect?: (index: number) => void;

  build() {
    Row() {
      ForEach(this.items, (item: NavItem, index: number) => {
        Column() {
          // 选中指示条
          if (index === this.selectedIndex) {
            Column()
              .width(20)
              .height(3)
              .linearGradient({
                direction: GradientDirection.Right,
                colors: [[Colors.GRADIENT_BRAND_START, 0], [Colors.GRADIENT_BRAND_END, 1]]
              })
              .borderRadius(2)
              .shadow({ radius: 4, color: 'rgba(124,90,232,0.30)', offsetX: 0, offsetY: 0 })
              .transition({ type: TransitionType.Insert, opacity: 0 })
          } else {
            Column()
              .width(20)
              .height(3)
              .backgroundColor(Color.Transparent)
          }

          // 图标 + 徽章
          Stack({ alignContent: Alignment.TopEnd }) {
            Text(item.icon)
              .fontSize(18)
              .fontColor(index === this.selectedIndex ? Colors.BRAND_PRIMARY : Colors.TEXT_MUTED)
              .margin({ top: 6 })
              .animation({ duration: Duration.FAST, curve: Curve.EaseOut })

            if (item.badge && item.badge > 0) {
              Text(`${item.badge > 99 ? '99+' : item.badge}`)
                .fontSize(8)
                .fontColor(Colors.SURFACE_BG)
                .fontWeight(FontWeight.BOLD)
                .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                .backgroundColor(Colors.DANGER)
                .borderRadius(Radius.FULL)
                .position({ x: 10, y: -2 })
            }
          }

          Text(item.label)
            .fontSize(FontSize.TINY)
            .fontColor(index === this.selectedIndex ? Colors.BRAND_PRIMARY : Colors.TEXT_MUTED)
            .fontWeight(index === this.selectedIndex ? FontWeight.SEMI_BOLD : FontWeight.REGULAR)
            .margin({ top: 3 })
            .animation({ duration: Duration.FAST, curve: Curve.EaseOut })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectedIndex = index;
          this.onSelect?.(index);
        })
      }, (item: NavItem, index: number) => `nav_${index}`)
    }
    .width('100%')
    .height(60)
    .backgroundColor(`${Colors.SURFACE_BG}F2`)
    .backdropBlur(20)
    .border({ width: { top: 1 }, color: Colors.BORDER })
  }
}
