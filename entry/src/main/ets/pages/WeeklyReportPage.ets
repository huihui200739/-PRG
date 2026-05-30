/**
 * 每周战报页面
 * v5.0: 浅色主题翻新
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { DatabaseHelper } from '../data/DatabaseHelper';
import { WeeklySnapshot } from '../model/ActivityLogModel';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { CleanCard } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { ConfirmDialog } from '../components/base/ConfirmDialog';

@Entry
@Component
struct WeeklyReportPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State snapshot: WeeklySnapshot | null = null;
  @State isLoading: boolean = true;
  @State selectedWeek: number = 0;

  private dbHelper: DatabaseHelper | null = null;
  shareDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '分享',
      message: '战报已准备好，可以截图分享给朋友！',
      primaryText: '好的',
      onPrimary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.dbHelper = this.globalState.getDbHelper();
    this.loadReport();
  }

  async loadReport(): Promise<void> {
    if (!this.dbHelper) {
      this.snapshot = this.generateFromState();
      this.isLoading = false;
      return;
    }

    const now = new Date();
    let weekStart = new Date(now);
    weekStart.setDate(now.getDate() - now.getDay() + 1);
    weekStart.setHours(0, 0, 0, 0);

    let weekEnd = new Date(weekStart);
    weekEnd.setDate(weekStart.getDate() + 7);

    weekStart.setDate(weekStart.getDate() + this.selectedWeek * 7);
    weekEnd.setDate(weekEnd.getDate() + this.selectedWeek * 7);

    const snapshot = await this.dbHelper.getWeeklySnapshot(weekStart, weekEnd);
    snapshot.peakDailyStreak = this.globalState.dailyStreak;
    this.snapshot = snapshot;
    this.isLoading = false;
  }

  generateFromState(): WeeklySnapshot {
    return {
      weekStart: '',
      weekEnd: '',
      totalTasksCompleted: this.globalState.totalTasksCompleted,
      totalXpEarned: this.globalState.avatar.exp,
      totalGoldEarned: this.globalState.gold,
      totalFocusMinutes: this.globalState.totalFocusMinutes,
      bossFights: 0,
      bossWins: 0,
      levelsGained: 0,
      perfectDays: 0,
      restDays: 0,
      topStatGains: {},
      peakDailyStreak: this.globalState.dailyStreak
    };
  }

  prevWeek(): void {
    this.selectedWeek -= 1;
    this.isLoading = true;
    this.loadReport();
  }

  nextWeek(): void {
    if (this.selectedWeek < 0) {
      this.selectedWeek += 1;
      this.isLoading = true;
      this.loadReport();
    }
  }

  getWeekLabel(): string {
    if (this.selectedWeek === 0) return '本周';
    if (this.selectedWeek === -1) return '上周';
    return `前${-this.selectedWeek}周`;
  }

  build() {
    Stack() {
      if (this.globalState.focusMode) {
        Column().width('100%').height('100%').backgroundColor('#0A0E17')
      } else {
        CosmicCanvasBackdrop()
      }

      Column() {
        AppTopHeader({ title: '战报', showBack: true })

        if (this.isLoading) {
          Column() {
            LoadingProgress().width(32).height(32).color(AppTheme.BRAND_PURPLE)
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.snapshot) {
          Row() {
            Text('◀')
              .fontSize(16)
              .fontColor(AppTheme.TEXT_MUTED)
              .onClick(() => { this.prevWeek(); })

            Text(this.getWeekLabel())
              .fontSize(16)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
              .margin({ left: 16, right: 16 })

            Text('▶')
              .fontSize(16)
              .fontColor(this.selectedWeek < 0 ? AppTheme.TEXT_MUTED : AppTheme.TEXT_DIM)
              .onClick(() => { this.nextWeek(); })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 16, bottom: 12 })

          Scroll() {
            Column() {
              this.ReportCard(this.snapshot)
              this.StatBreakdown(this.snapshot)

              Button() {
                Text('📛 分享战报')
                  .fontSize(13)
                  .fontColor(Color.White)
              }
              .width('90%')
              .height(44)
              .linearGradient({
                direction: GradientDirection.Right,
                colors: [[AppTheme.BRAND_PURPLE, 0], [AppTheme.BRAND_INDIGO, 1]]
              })
              .borderRadius(12)
              .margin({ top: 16, bottom: 40 })
              .onClick(() => {
                this.shareDialogController.open();
              })
            }
            .width('100%')
            .padding({ left: 14, right: 14 })
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ReportCard(s: WeeklySnapshot) {
    Column() {
      Text('⚔️ 人生RPG 每周战报')
        .fontSize(16)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20 })

      Text(`${s.weekStart} ~ ${s.weekEnd}`)
        .fontSize(11)
        .fontColor(AppTheme.TEXT_MUTED)
        .margin({ top: 4 })

      Column()
        .width('80%')
        .height(1)
        .backgroundColor(AppTheme.CARD_BORDER)
        .margin({ top: 16, bottom: 16 })

      Row() {
        this.BigStat('✅', `${s.totalTasksCompleted}`, '完成任务', AppTheme.ACCENT_MINT)
        this.BigStat('⭐', `${s.totalXpEarned}`, '经验值', AppTheme.BRAND_PURPLE)
        this.BigStat('💰', `${s.totalGoldEarned}`, '金币', AppTheme.ACCENT_AMBER)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)

      Row() {
        this.BigStat('⏱️', `${s.totalFocusMinutes}min`, '专注时长', AppTheme.BRAND_INDIGO)
        this.BigStat('🎳', `${s.bossWins}/${s.bossFights}`, 'Boss战绩', AppTheme.ACCENT_RED)
        this.BigStat('🎵', `${s.perfectDays}`, '完美日', AppTheme.ACCENT_MINT)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ top: 16 })

      Column()
        .width('80%')
        .height(1)
        .backgroundColor(AppTheme.CARD_BORDER)
        .margin({ top: 16, bottom: 12 })

      Row() {
        Column() {
          Text('升级')
            .fontSize(9)
            .fontColor(AppTheme.TEXT_MUTED)
          Text(`+${s.levelsGained}`)
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)

        Column() {
          Text('休息日')
            .fontSize(9)
            .fontColor(AppTheme.TEXT_MUTED)
          Text(`${s.restDays}`)
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)

        Column() {
          Text('最高连击')
            .fontSize(9)
            .fontColor(AppTheme.TEXT_MUTED)
          Text(`${s.peakDailyStreak}`)
            .fontSize(14)
            .fontColor(AppTheme.ACCENT_AMBER)
            .fontWeight(FontWeight.Bold)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .margin({ top: 8, bottom: 8 })

      if (Object.keys(s.topStatGains).length > 0) {
        Column()
          .width('80%')
          .height(1)
          .backgroundColor(AppTheme.CARD_BORDER)
          .margin({ top: 8, bottom: 12 })

        Text('属性提升 TOP3')
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTED)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 8 })

        ForEach(this.topGains(s.topStatGains), (entry: StatEntry) => {
          Row() {
            Text(this.statIcon(entry.key))
              .fontSize(14)
            Text(`${this.statName(entry.key)}`)
              .fontSize(12)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .margin({ left: 6 })
            Blank()
            Text(`+${entry.value}`)
              .fontSize(12)
              .fontColor(AppTheme.ACCENT_MINT)
              .fontWeight(FontWeight.Bold)
          }
          .width('80%')
          .margin({ top: 4 })
        })
      }

      Text(`Lv.${this.globalState.avatar.level} ${this.globalState.avatar.currentTitle} · ${this.globalState.getReputationLabel()}`)
        .fontSize(10)
        .fontColor(AppTheme.TEXT_MUTED)
        .margin({ top: 16, bottom: 20 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
    .shadow({ radius: 6, color: '#00000008', offsetX: 0, offsetY: 2 })
  }

  @Builder
  BigStat(icon: string, value: string, label: string, color: string) {
    Column() {
      Text(icon)
        .fontSize(22)
      Text(value)
        .fontSize(20)
        .fontColor(color)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 4 })
      Text(label)
        .fontSize(9)
        .fontColor(AppTheme.TEXT_MUTED)
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  StatBreakdown(s: WeeklySnapshot) {
    Column() {
      CleanCard({ cardWidth: '100%', paddingSize: 16 }) {
        Column() {
          Text('统计详情')
            .fontSize(13)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 12 })

          this.DetailRow('完成任务', `${s.totalTasksCompleted} 个`)
          this.DetailRow('获得经验', `${s.totalXpEarned} XP`)
          this.DetailRow('获得金币', `${s.totalGoldEarned} G`)
          this.DetailRow('专注时长', `${s.totalFocusMinutes} 分钟`)
          this.DetailRow('完美日', `${s.perfectDays} 天`)
          this.DetailRow('休息日', `${s.restDays} 天`)
          this.DetailRow('Boss挑战', `${s.bossFights} 次 (胜${s.bossWins})`)
          this.DetailRow('等级提升', `${s.levelsGained} 级`)
          this.DetailRow('当前连击', `${this.globalState.dailyStreak} 天`)
        }
        .width('100%')
      }
    }
    .margin({ top: 12 })
  }

  @Builder
  DetailRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(11)
        .fontColor(AppTheme.TEXT_MUTED)
        .layoutWeight(1)
      Text(value)
        .fontSize(11)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .margin({ top: 6 })
  }

  topGains(gains: Record<string, number>): StatEntry[] {
    const entries: StatEntry[] = [];
    const gainEntries: [string, number][] = Object.entries(gains);
    for (let i: number = 0; i < gainEntries.length; i++) {
      if (gainEntries[i][1] > 0) entries.push({ key: gainEntries[i][0], value: gainEntries[i][1] });
    }
    entries.sort((a, b) => b.value - a.value);
    return entries.slice(0, 3);
  }

  statIcon(key: string): string {
    const icons: Record<string, string> = {
      'int': '🧥', 'str': '💭', 'vit': '⚽',
      'soc': '💰', 'luk': '🍁', 'foc': '🎆'
    };
    return icons[key] ?? '📳';
  }

  statName(key: string): string {
    const names: Record<string, string> = {
      'int': '智力', 'str': '体力', 'vit': '活力',
      'soc': '社交', 'luk': '幸运', 'foc': '专注'
    };
    return names[key] ?? key;
  }
}

interface StatEntry {
  key: string;
  value: number;
}
