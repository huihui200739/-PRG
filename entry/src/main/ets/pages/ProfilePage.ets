/**
 * Tab 我的 — 仪表盘重构
 * v5.0: 浅色主题 + 信息面板流
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { CleanCard, TrophyGlyph } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { router } from '@kit.ArkUI';
import { RadarChart } from '../components/business/RadarChart';

@Preview
@Component
export struct ProfilePage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();

  build() {
    Stack() {
      if (this.globalState.focusMode) { Column().width('100%').height('100%').backgroundColor('#0A0E17') } else { CosmicCanvasBackdrop() }

      Scroll() {
        Column() {
          AppTopHeader()
          this.PlayerCard()
          this.RadarSection()
          this.StatsGrid()
          this.QuickLinks()
          this.Achievements()
        }
        .width('100%')
        .padding({ bottom: 100 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  PlayerCard() {
    Column() {
      CleanCard({ cardWidth: '100%', paddingSize: 20 }) {
        Row() {
          Stack({ alignContent: Alignment.BottomEnd }) {
            Image($r('app.media.avatar_boy'))
              .width(80)
              .height(80)
              .borderRadius(40)
              .border({ width: 3, color: AppTheme.BRAND_PURPLE })

            Text('99')
              .fontSize(10)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
              .width(24)
              .height(24)
              .textAlign(TextAlign.Center)
              .backgroundColor(AppTheme.BRAND_PURPLE)
              .borderRadius(8)
              .border({ width: 2, color: '#FFFFFF' })
              .margin({ right: -2, bottom: -2 })
          }

          Column() {
            Text(this.globalState.avatar.nickname)
              .fontSize(20)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Text(this.globalState.avatar.currentTitle)
              .fontSize(12)
              .fontColor(Color.White)
              .padding({ left: 12, right: 12, top: 4, bottom: 4 })
              .linearGradient({
                direction: GradientDirection.Right,
                colors: [[AppTheme.BRAND_PURPLE, 0], [AppTheme.BRAND_INDIGO, 1]]
              })
              .borderRadius(8)
              .margin({ top: 8 })

            Row() {
              Text(this.globalState.getReputationLabel())
                .fontSize(11)
                .fontColor(this.globalState.reputation >= 180 ? AppTheme.ACCENT_AMBER : AppTheme.ACCENT_MINT)
                .fontWeight(FontWeight.Bold)
              Text(' ' + this.globalState.reputation + '/200')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTED)
                .margin({ left: 4 })
            }
            .margin({ top: 8 })

            Text('#AZ-2024-0001')
              .fontSize(10)
              .fontColor(AppTheme.TEXT_MUTED)
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .margin({ left: 16 })
          .alignItems(HorizontalAlign.Start)

          // 右侧统计摘要
          Column() {
            this.RightStat('加入', '2024.01')
            this.RightStat('活跃', '365天')
            this.RightStat('成就', '286/300')
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')

        // 声望进度条
        Row() {
          Progress({
            value: this.globalState.reputation,
            total: 200,
            type: ProgressType.Linear
          })
            .layoutWeight(1)
            .height(6)
            .color(this.globalState.reputation >= 180 ? AppTheme.ACCENT_AMBER : AppTheme.ACCENT_MINT)
            .backgroundColor('#F1F5F9')
        }
        .width('100%')
        .margin({ top: 14 })
      }
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 4 })
  }

  @Builder
  RightStat(k: string, v: string) {
    Column() {
      Text(k)
        .fontSize(9)
        .fontColor(AppTheme.TEXT_MUTED)
      Text(v)
        .fontSize(11)
        .fontColor(AppTheme.TEXT_SECONDARY)
        .fontWeight(FontWeight.Medium)
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.End)
    .margin({ top: 4 })
  }

  @Builder
  RadarSection() {
    Column() {
      CleanCard({ cardWidth: '100%', paddingSize: 16 }) {
        Column() {
          Text('属性雷达')
            .fontSize(13)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          RadarChart({ stats: this.globalState.avatar.stats })
        }
        .width('100%')
        .height(240)
      }
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12 })
  }

  @Builder
  StatsGrid() {
    Column() {
      Text('数据概览')
        .fontSize(13)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ left: 14, top: 12, bottom: 8 })

      Row() {
        Column() { this.StatCell('📋', '1,248', '任务总数', AppTheme.BRAND_INDIGO) }.layoutWeight(1).margin({ right: 4 })
        Column() { this.StatCell('⏱️', '523h', '专注时长', AppTheme.BRAND_PURPLE) }.layoutWeight(1).margin({ left: 4, right: 4 })
        Column() { this.StatCell('💎', '325K', '经验值', AppTheme.ACCENT_AMBER) }.layoutWeight(1).margin({ left: 4 })
      }
      .width('100%')
      .padding({ left: 14, right: 14 })

      Row() {
        Column() { this.StatCell('✅', '98.7%', '完成率', AppTheme.ACCENT_MINT) }.layoutWeight(1).margin({ right: 4 })
        Column() { this.StatCell('🔥', '128次', '连击', AppTheme.ACCENT_RED) }.layoutWeight(1).margin({ left: 4, right: 4 })
        Column() { this.StatCell('⭐', 'Lv.99', '等级', AppTheme.BRAND_PURPLE) }.layoutWeight(1).margin({ left: 4 })
      }
      .width('100%')
      .padding({ left: 14, right: 14 })
      .margin({ top: 8 })
    }
    .width('100%')
  }

  @Builder
  StatCell(icon: string, value: string, label: string, color: string) {
    CleanCard({ cardWidth: '100%', paddingSize: 12 }) {
      Column() {
        Text(icon)
          .fontSize(22)
        Text(value)
          .fontSize(15)
          .fontColor(color)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 4 })
        Text(label)
          .fontSize(9)
          .fontColor(AppTheme.TEXT_MUTED)
          .margin({ top: 2 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
  }

  @Builder
  QuickLinks() {
    Column() {
      Text('快捷入口')
        .fontSize(13)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ left: 14, top: 16, bottom: 8 })

      Row() {
        this.LinkItem('🏆', '奖杯架', AppTheme.ACCENT_AMBER, () => { router.pushUrl({ url: 'pages/RewardShopPage' }); })
        this.LinkItem('📜', '时间线', AppTheme.BRAND_INDIGO, () => { router.pushUrl({ url: 'pages/TimelinePage' }); })
        this.LinkItem('📊', '战报', AppTheme.BRAND_PURPLE, () => { router.pushUrl({ url: 'pages/WeeklyReportPage' }); })
        this.LinkItem('🗑️', '回收站', AppTheme.ACCENT_RED, () => { router.pushUrl({ url: 'pages/RecycleBinPage' }); })
      }
      .width('100%')
      .padding({ left: 14, right: 14 })
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
  }

  @Builder
  LinkItem(icon: string, label: string, color: string, onTap: () => void) {
    Column() {
      CleanCard({ cardWidth: 72, paddingSize: 12 }) {
        Column() {
          Text(icon)
            .fontSize(24)
          Text(label)
            .fontSize(10)
            .fontColor(AppTheme.TEXT_SECONDARY)
            .margin({ top: 6 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .onClick(onTap)
      }
    }
  }

  @Builder
  Achievements() {
    Column() {
      Row() {
        Text('最近成就')
          .fontSize(13)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('查看全部 >')
          .fontSize(11)
          .fontColor(AppTheme.BRAND_PURPLE)
          .onClick(() => { router.pushUrl({ url: 'pages/TimelinePage' }); })
      }
      .width('100%')
      .padding({ left: 14, right: 14 })
      .margin({ top: 16, bottom: 8 })

      Scroll() {
        Row() {
          this.Badge('晨间鸟', '连续早起', '05.01', AppTheme.BRAND_PURPLE)
          this.Badge('学霸', '连续学习7天', '05.12', AppTheme.BRAND_INDIGO)
          this.Badge('铁骨', '健身20次', '05.10', AppTheme.ACCENT_MINT)
          this.Badge('连击王', '连续30天', '05.08', AppTheme.ACCENT_RED)
        }
        .padding({ left: 14, right: 14 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
  }

  @Builder
  Badge(title: string, desc: string, date: string, color: string) {
    Column() {
      CleanCard({ cardWidth: 76, paddingSize: 10 }) {
        Column() {
          Column()
            .width(44)
            .height(44)
            .borderRadius(10)
            .backgroundColor(`${color}12`)
            .border({ width: 1, color: `${color}30` })

          Text(title)
            .fontSize(10)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8 })

          Text(desc)
            .fontSize(8)
            .fontColor(AppTheme.TEXT_MUTED)
            .margin({ top: 3 })

          Text(date)
            .fontSize(8)
            .fontColor(color)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
    }
    .margin({ right: 10 })
  }
}
