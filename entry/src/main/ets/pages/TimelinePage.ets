/**
 * 活动时间线页面
 * v5.0: 浅色主题翻新 + 简洁卡片
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { DatabaseHelper } from '../data/DatabaseHelper';
import { ActivityLog, ActivityType } from '../model/ActivityLogModel';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { CleanCard } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';

interface DayGroup {
  dateLabel: string;
  dayTitle: string;
  logs: ActivityLog[];
}

@Entry
@Component
struct TimelinePage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State logs: ActivityLog[] = [];
  @State dayGroups: DayGroup[] = [];
  @State isLoading: boolean = true;
  @State selectedFilter: string = 'ALL';

  private dbHelper: DatabaseHelper | null = null;

  aboutToAppear(): void {
    this.dbHelper = this.globalState.getDbHelper();
    this.loadLogs();
  }

  async loadLogs(): Promise<void> {
    if (!this.dbHelper) {
      this.isLoading = false;
      return;
    }
    const rawLogs = await this.dbHelper.getActivityLogs(100);
    this.logs = rawLogs;
    this.applyFilter();
    this.isLoading = false;
  }

  applyFilter(): void {
    let filtered = this.logs;
    if (this.selectedFilter !== 'ALL') {
      filtered = this.logs.filter((l: ActivityLog) => l.type === this.selectedFilter);
    }
    const groups: DayGroup[] = [];
    let currentDate = '';
    let currentGroup: DayGroup | null = null;

    for (const log of filtered) {
      const dateKey = log.timestamp.toISOString().split('T')[0];
      if (dateKey !== currentDate) {
        currentGroup = {
          dateLabel: dateKey,
          dayTitle: this.formatDayTitle(log.timestamp),
          logs: []
        };
        groups.push(currentGroup);
        currentDate = dateKey;
      }
      currentGroup!.logs.push(log);
    }

    this.dayGroups = groups;
  }

  formatDayTitle(d: Date): string {
    const now = new Date();
    const today = now.toISOString().split('T')[0];
    const dateKey = d.toISOString().split('T')[0];

    if (dateKey === today) return '今天';
    const yesterday = new Date(Date.now() - 86400000).toISOString().split('T')[0];
    if (dateKey === yesterday) return '昨天';

    const days = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const dayName = days[d.getDay()];
    const m = d.getMonth() + 1;
    const day = d.getDate();
    return `${m}/${day} ${dayName}`;
  }

  formatTime(d: Date): string {
    const h = d.getHours().toString().padStart(2, '0');
    const m = d.getMinutes().toString().padStart(2, '0');
    return `${h}:${m}`;
  }

  build() {
    Stack() {
      if (this.globalState.focusMode) {
        Column().width('100%').height('100%').backgroundColor('#0A0E17')
      } else {
        CosmicCanvasBackdrop()
      }

      Column() {
        AppTopHeader({ title: '时间线', showBack: true })

        // Filter chips
        if (!this.isLoading) {
          Scroll() {
            Row() {
              ForEach(this.filterOptions(), (opt: FilterOption) => {
                Text(opt.label)
                  .fontSize(11)
                  .fontColor(this.selectedFilter === opt.value ? Color.White : AppTheme.TEXT_MUTED)
                  .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                  .backgroundColor(this.selectedFilter === opt.value ? AppTheme.BRAND_PURPLE : AppTheme.BG_PRIMARY)
                  .borderRadius(14)
                  .border({ width: 1, color: this.selectedFilter === opt.value ? AppTheme.BRAND_PURPLE : AppTheme.CARD_BORDER })
                  .margin({ right: 8 })
                  .onClick(() => {
                    this.selectedFilter = opt.value;
                    this.applyFilter();
                  })
              })
            }
            .padding({ left: 14, right: 14 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .height(44)
          .margin({ top: 8, bottom: 4 })
        }

        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(32)
              .height(32)
              .color(AppTheme.BRAND_PURPLE)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.dayGroups.length === 0) {
          Column() {
            Text('📐')
              .fontSize(48)
              .opacity(0.4)
            Text('暂无活动记录')
              .fontSize(14)
              .fontColor(AppTheme.TEXT_MUTED)
              .margin({ top: 12 })
            Text('完成一些任务后再来看看吧')
              .fontSize(11)
              .fontColor(AppTheme.TEXT_DIM)
              .margin({ top: 6 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.dayGroups, (group: DayGroup) => {
              ListItem() {
                this.DaySection(group)
              }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .padding({ left: 14, right: 14, bottom: 40 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  filterOptions(): FilterOption[] {
    return [
      { label: '全部', value: 'ALL' },
      { label: '✅ 完成', value: 'TASK_COMPLETE' },
      { label: '⬆️ 升级', value: 'LEVEL_UP' },
      { label: '📮 签到', value: 'DAILY_CHECKIN' },
      { label: '🎵 完美日', value: 'PERFECT_DAY' },
      { label: '⚠️ 坏习惯', value: 'HABIT_NEGATIVE' },
      { label: '🎳 Boss', value: 'BOSS_WIN' },
      { label: '🐥 宠物', value: 'PET_DISPATCH' }
    ];
  }

  @Builder
  DaySection(group: DayGroup) {
    Column() {
      Row() {
        Text(group.dayTitle)
          .fontSize(14)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text(group.dateLabel)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTED)
      }
      .width('100%')
      .margin({ top: 16, bottom: 8 })

      ForEach(group.logs, (log: ActivityLog) => {
        this.EventItem(log)
      })
    }
    .width('100%')
  }

  @Builder
  EventItem(log: ActivityLog) {
    Row() {
      Column() {
        Text(this.formatTime(log.timestamp))
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTED)
          .width(40)
      }
      .alignItems(HorizontalAlign.Center)

      Column() {
        Column()
          .width(10)
          .height(10)
          .borderRadius(5)
          .backgroundColor(log.iconColor)
        Column()
          .width(2)
          .layoutWeight(1)
          .backgroundColor(`${log.iconColor}18`)
      }
      .alignItems(HorizontalAlign.Center)

      Column() {
        Row() {
          Text(log.icon)
            .fontSize(16)

          Column() {
            Text(log.title)
              .fontSize(13)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .fontWeight(FontWeight.Medium)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            if (log.detail) {
              Text(log.detail)
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTED)
                .margin({ top: 2 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }

            if (log.xpAmount > 0 || log.goldAmount > 0) {
              Row() {
                if (log.xpAmount > 0) {
                  Text(`+${log.xpAmount}XP`)
                    .fontSize(9)
                    .fontColor(AppTheme.BRAND_PURPLE)
                    .fontWeight(FontWeight.Bold)
                }
                if (log.goldAmount > 0) {
                  Text(`  +${log.goldAmount}G`)
                    .fontSize(9)
                    .fontColor(AppTheme.ACCENT_AMBER)
                    .fontWeight(FontWeight.Bold)
                    .margin({ left: 6 })
                }
              }
              .margin({ top: 3 })
            }

            if (log.statKey && log.statAmount > 0) {
              Text(`${this.statLabel(log.statKey)} +${log.statAmount}`)
                .fontSize(9)
                .fontColor(AppTheme.ACCENT_MINT)
                .margin({ top: 2 })
            }
          }
          .layoutWeight(1)
          .margin({ left: 10 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .padding({ left: 10, right: 10, top: 8, bottom: 8 })
      .backgroundColor('#FFFFFF')
      .borderRadius(10)
      .border({ width: 1, color: AppTheme.CARD_BORDER })
    }
    .width('100%')
    .margin({ bottom: 4 })
  }

  statLabel(key: string): string {
    const labels: Record<string, string> = {
      'int': '智力', 'str': '体力', 'vit': '活力',
      'soc': '社交', 'luk': '幸运', 'foc': '专注'
    };
    return labels[key] ?? key;
  }
}

interface FilterOption {
  label: string;
  value: string;
}
