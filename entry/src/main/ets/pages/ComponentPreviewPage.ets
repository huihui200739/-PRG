/**
 * ComponentPreviewPage — 组件统一预览页
 * 集中展示所有基础 UI 组件，用于视觉检查。
 * 极简布局，浅色 RPG 世界观。
 * v2: 游戏化标签命名。
 */

import { Colors, Radius, FontSize, FontWeight, Spacing, Shadow, Duration } from '../common/constants/DesignTokens';
import { BaseCard } from '../components/base/BaseCard';
import { BaseButton } from '../components/base/BaseButton';
import { StatusTag } from '../components/base/StatusTag';
import { ProgressBar, RpgStatBar } from '../components/base/ProgressBar';
import { BottomNav, NavItem } from '../components/base/BottomNav';

@Entry
@Component
struct ComponentPreviewPage {
  @State navIndex: number = 0;
  private navItems: NavItem[] = [
    { icon: '🏠', label: '世界' },
    { icon: '⚔️', label: '冒险' },
    { icon: '📜', label: '档案' }
  ];

  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[Colors.PAGE_BG, 0], [Colors.SURFACE_BG, 0.55], [Colors.PAGE_BG, 1]]
        })

      Column() {
        // 顶栏
        Row() {
          Text('组件工坊')
            .fontSize(FontSize.TITLE1)
            .fontColor(Colors.TEXT_PRIMARY)
            .fontWeight(FontWeight.BOLD)
          Blank()
          Text('v6.1')
            .fontSize(FontSize.SMALL)
            .fontColor(Colors.TEXT_MUTED)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(Colors.BRAND_PRIMARY_DIM)
            .borderRadius(Radius.SM)
            .border({ width: 1, color: `${Colors.BRAND_PRIMARY}30` })
        }
        .width('100%')
        .padding({ left: Spacing.LG, right: Spacing.LG, top: 48, bottom: Spacing.SM })

        // 内容
        Scroll() {
          Column() {
            this.SectionTitle('BaseCard · 卡片')
            this.CardShowcase()
            this.SectionTitle('BaseButton · 按钮')
            this.ButtonShowcase()
            this.SectionTitle('StatusTag · 标签')
            this.TagShowcase()
            this.SectionTitle('ProgressBar · 进度条')
            this.ProgressShowcase()
            this.SectionTitle('RpgStatBar · 属性条')
            this.StatBarShowcase()
          }
          .width('100%')
          .padding({ left: Spacing.LG, right: Spacing.LG, bottom: 100 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      // 底部导航预览
      Column() {
        BottomNav({ selectedIndex: this.navIndex, items: this.navItems })
      }
      .width('100%')
      .position({ x: 0, y: '100%' })
      .translate({ y: -60 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  SectionTitle(title: string) {
    Text(title)
      .fontSize(FontSize.CAPTION)
      .fontColor(Colors.TEXT_MUTED)
      .fontWeight(FontWeight.SEMI_BOLD)
      .padding({ top: Spacing.LG, bottom: Spacing.SM })
      .alignSelf(ItemAlign.Start)
  }

  @Builder
  CardShowcase() {
    Row() {
      Column() {
        BaseCard({ shadowLevel: 'soft', cardWidth: '100%', paddingSize: Spacing.MD }) {
          Column() {
            Text('Soft Shadow')
              .fontSize(FontSize.BODY)
              .fontColor(Colors.TEXT_PRIMARY)
              .fontWeight(FontWeight.MEDIUM)
            Text('轻漂浮卡片')
              .fontSize(FontSize.SMALL)
              .fontColor(Colors.TEXT_MUTED)
              .margin({ top: 4 })
          }
        }
      }
      .layoutWeight(1)
      .margin({ right: Spacing.SM })

      Column() {
        BaseCard({ shadowLevel: 'float', cardWidth: '100%', paddingSize: Spacing.MD }) {
          Column() {
            Text('Float Shadow')
              .fontSize(FontSize.BODY)
              .fontColor(Colors.TEXT_PRIMARY)
              .fontWeight(FontWeight.MEDIUM)
            Text('强漂浮卡片')
              .fontSize(FontSize.SMALL)
              .fontColor(Colors.TEXT_MUTED)
              .margin({ top: 4 })
          }
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
  }

  @Builder
  ButtonShowcase() {
    Column() {
      Row() {
        Column() {
          BaseButton({ label: '主按钮', variant: 'primary', fullWidth: true })
        }
        .layoutWeight(1)
        .margin({ right: Spacing.SM })

        Column() {
          BaseButton({ label: '次按钮', variant: 'secondary', fullWidth: true })
        }
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ bottom: Spacing.SM })

      Row() {
        Column() {
          BaseButton({ label: '描边按钮', variant: 'outline', fullWidth: true })
        }
        .layoutWeight(1)
        .margin({ right: Spacing.SM })

        Column() {
          BaseButton({ label: '幽灵按钮', variant: 'ghost', fullWidth: true })
        }
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ bottom: Spacing.SM })

      Row() {
        BaseButton({ label: '禁用态', variant: 'primary', disabled: true, fullWidth: false }).margin({ right: Spacing.SM })
        BaseButton({ label: '小尺寸', variant: 'primary', buttonSize: 'sm', fullWidth: false }).margin({ right: Spacing.SM })
        BaseButton({ label: '大尺寸', variant: 'primary', buttonSize: 'lg', fullWidth: false })
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  TagShowcase() {
    Row() {
      StatusTag({ label: '学习', tagColor: Colors.STAT_INT }).margin({ right: Spacing.SM })
      StatusTag({ label: '健身', tagColor: Colors.STAT_STR }).margin({ right: Spacing.SM })
      StatusTag({ label: '社交', tagColor: Colors.STAT_SOC }).margin({ right: Spacing.SM })
      StatusTag({ label: '困难', tagColor: Colors.DANGER, filled: true }).margin({ right: Spacing.SM })
      StatusTag({ label: '已完成', tagColor: Colors.HEAL }).margin({ right: Spacing.SM })
      StatusTag({ label: '小标签', tagColor: Colors.REWARD, tagSize: 'sm' })
    }
    .width('100%')
  }

  @Builder
  ProgressShowcase() {
    Column() {
      ProgressBar({
        value: 75,
        total: 100,
        barColor: Colors.BRAND_PRIMARY,
        showLabel: true,
        labelPrefix: 'EXP '
      })
      .margin({ bottom: Spacing.SM })

      ProgressBar({
        value: 42,
        total: 60,
        barColor: Colors.DANGER,
        height: 8,
        showLabel: true,
        labelPrefix: 'HP '
      })
      .margin({ bottom: Spacing.SM })

      ProgressBar({
        value: 90,
        total: 100,
        barColor: Colors.HEAL,
        showLabel: false
      })
    }
    .width('100%')
  }

  @Builder
  StatBarShowcase() {
    Column() {
      RpgStatBar({ label: '智力', value: 78 })
      RpgStatBar({ label: '体力', value: 62 })
      RpgStatBar({ label: '活力', value: 45 })
      RpgStatBar({ label: '社交', value: 88 })
      RpgStatBar({ label: '幸运', value: 33 })
      RpgStatBar({ label: '专注', value: 91 })
    }
    .width('100%')
  }
}
