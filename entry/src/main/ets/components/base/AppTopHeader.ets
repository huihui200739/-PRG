/**
 * 页面顶栏 — 支持完整模式和子页模式
 * v5.0: 浅色主题
 */

import { GlobalState } from '../../viewmodel/GlobalState';
import { AppTheme } from '../../common/constants/AppTheme';
import { router } from '@kit.ArkUI';

@Component
export struct AppTopHeader {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @Prop title: string = '';
  @Prop showBack: boolean = false;

  build() {
    if (this.title) {
      // 子页精简顶栏
      Row() {
        if (this.showBack) {
          Text('←')
            .fontSize(20)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .padding({ right: 12, top: 4, bottom: 4 })
            .onClick(() => { router.back(); })
        }
        Text(this.title)
          .fontSize(17)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text(`Lv.${this.globalState.avatar.level}`)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTED)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(AppTheme.BG_PRIMARY)
          .borderRadius(10)
          .border({ width: 1, color: AppTheme.CARD_BORDER })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 44, bottom: 8 })
    } else {
      // 完整顶栏
      Row() {
        Row() {
          Image($r('app.media.avatar_boy'))
            .width(40)
            .height(40)
            .borderRadius(20)
            .border({ width: 1.5, color: AppTheme.BRAND_PURPLE })

          Column() {
            Text(this.globalState.avatar.nickname)
              .fontSize(14)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
            Progress({
              value: this.globalState.avatar.exp,
              total: this.globalState.avatar.expToNext,
              type: ProgressType.Linear
            })
              .width(110)
              .height(3)
              .color(AppTheme.BRAND_PURPLE)
              .backgroundColor('#E2E8F0')
              .margin({ top: 6 })
            Text(`Lv.${this.globalState.avatar.level}  ·  ${this.globalState.avatar.exp}/${this.globalState.avatar.expToNext}`)
              .fontSize(9)
              .fontColor(AppTheme.TEXT_MUTED)
              .margin({ top: 4 })
          }
          .margin({ left: 10 })
          .alignItems(HorizontalAlign.Start)
        }

        Blank()

        this.ResChip('◆', this.formatNum(this.globalState.crystals), AppTheme.BRAND_PURPLE)
        this.ResChip('◆', this.formatNum(this.globalState.gold), AppTheme.ACCENT_AMBER)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 44, bottom: 8 })
    }
  }

  @Builder
  ResChip(icon: string, value: string, color: string) {
    Row() {
      Text(icon)
        .fontSize(10)
        .fontColor(color)
      Text(value)
        .fontSize(11)
        .fontColor(color)
        .fontWeight(FontWeight.Bold)
        .margin({ left: 5 })
    }
    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
    .backgroundColor(AppTheme.BG_PRIMARY)
    .borderRadius(14)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
    .margin({ left: 8 })
  }

  private formatNum(n: number): string {
    if (n >= 1000) {
      return `${Math.floor(n / 1000)},${(n % 1000).toString().padStart(3, '0')}`;
    }
    return `${n}`;
  }
}
