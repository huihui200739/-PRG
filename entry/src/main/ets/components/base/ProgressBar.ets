/**
 * ProgressBar — 进度条组件
 * 用于 HP / XP / 属性条 / 任务进度。
 * 支持多色渐变、动画填充、文本标注。
 * v2: 高光条加 clip 防溢出。
 */

import { Colors, Radius, FontSize, FontWeight, Spacing, Duration } from '../../common/constants/DesignTokens';

@Component
export struct ProgressBar {
  @Prop value: number = 0;
  @Prop total: number = 100;
  @Prop barColor: string = Colors.BRAND_PRIMARY;
  @Prop bgColor: string = Colors.DIVIDER;
  @Prop barHeight: number = 6;
  @Prop showLabel: boolean = false;
  @Prop labelPrefix: string = '';
  @Prop animated: boolean = true;
  @State private displayValue: number = 0;

  aboutToAppear(): void {
    this.displayValue = this.value;
  }

  onDidBuild(): void {
    if (this.animated && this.displayValue !== this.value) {
      this.displayValue = this.value;
    }
  }

  private pct(): number {
    if (this.total <= 0) return 0;
    return Math.min(1, Math.max(0, this.displayValue / this.total));
  }

  build() {
    Row() {
      Column() {
        Stack({ alignContent: Alignment.Start }) {
          // 背景轨
          Column()
            .width('100%')
            .height(this.barHeight)
            .backgroundColor(this.bgColor)
            .borderRadius(this.barHeight / 2)

          // 填充条
          Column()
            .width(`${this.pct() * 100}%`)
            .height(this.barHeight)
            .backgroundColor(this.barColor)
            .borderRadius(this.barHeight / 2)
            .animation({
              duration: this.animated ? Duration.SLOW : 0,
              curve: Curve.EaseOut
            })
            .clip(true)

          // 高光 — 裁剪防溢出
          if (this.pct() > 0.3) {
            Column()
              .width(`${(this.pct() - 0.15) * 100}%`)
              .height(this.barHeight * 0.4)
              .backgroundColor('rgba(255,255,255,0.25)')
              .borderRadius(this.barHeight * 0.2)
              .margin({ left: `${this.pct() * 50}%`, top: 1 })
              .animation({
                duration: this.animated ? Duration.SLOW : 0,
                curve: Curve.EaseOut
              })
              .clip(true)
          }
        }
        .width('100%')
      }
      .layoutWeight(1)

      if (this.showLabel) {
        Text(`${this.labelPrefix}${this.displayValue}/${this.total}`)
          .fontSize(FontSize.TINY)
          .fontColor(Colors.TEXT_MUTED)
          .margin({ left: Spacing.SM })
          .fontWeight(FontWeight.MEDIUM)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
}

/**
 * RpgStatBar — RPG 属性条
 * 带属性名标签、颜色自动映射。
 */
@Component
export struct RpgStatBar {
  @Prop label: string = '';
  @Prop value: number = 0;
  @Prop total: number = 100;
  @Prop barColor: string = '';

  private resolveColor(): string {
    if (this.barColor) return this.barColor;
    return Colors.statColor(this.label);
  }

  build() {
    Row() {
      Text(this.label)
        .fontSize(FontSize.SMALL)
        .fontColor(Colors.TEXT_SECONDARY)
        .fontWeight(FontWeight.MEDIUM)
        .width(32)

      ProgressBar({
        value: this.value,
        total: this.total,
        barColor: this.resolveColor(),
        barHeight: 6,
        animated: true
      })

      Text(`${this.value}`)
        .fontSize(FontSize.TINY)
        .fontColor(Colors.TEXT_MUTED)
        .width(24)
        .textAlign(TextAlign.End)
        .margin({ left: Spacing.XS })
    }
    .width('100%')
    .height(24)
    .alignItems(VerticalAlign.Center)
    .margin({ top: Spacing.XS })
  }
}
