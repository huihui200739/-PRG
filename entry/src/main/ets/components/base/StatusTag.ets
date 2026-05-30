/**
 * StatusTag — 状态标签组件
 * 用于属性标签、优先级提示、状态徽章。
 * 支持自动颜色映射或手动指定。
 * v2: 柔化圆角 XS→SM，加大上下内边距。
 */

import { Colors, Radius, FontSize, FontWeight, Spacing, Duration } from '../../common/constants/DesignTokens';

@Component
export struct StatusTag {
  @Prop label: string = '';
  @Prop tagColor: string = Colors.BRAND_PRIMARY;
  @Prop tagSize: 'sm' | 'md' = 'md';
  @Prop filled: boolean = false;

  private resolveFontSize(): number {
    return this.tagSize === 'sm' ? FontSize.TINY : FontSize.SMALL;
  }

  private resolveHeight(): number {
    return this.tagSize === 'sm' ? 22 : 28;
  }

  private resolvePadding(): number {
    return this.tagSize === 'sm' ? Spacing.XS + 2 : Spacing.SM;
  }

  build() {
    Text(this.label)
      .fontSize(this.resolveFontSize())
      .fontColor(this.filled ? Colors.SURFACE_BG : this.tagColor)
      .fontWeight(FontWeight.MEDIUM)
      .padding({
        left: this.resolvePadding(),
        right: this.resolvePadding(),
        top: 3,
        bottom: 3
      })
      .height(this.resolveHeight())
      .backgroundColor(this.filled ? this.tagColor : `${this.tagColor}1A`)
      .borderRadius(Radius.SM)
      .textAlign(TextAlign.Center)
      .border({
        width: this.filled ? 0 : 1,
        color: `${this.tagColor}30`
      })
  }
}
