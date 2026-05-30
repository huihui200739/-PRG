/**
 * Tab 今日 — 效率型用户主界面
 * v4.0: 替代 Quick Add Tab，显示今日 Daily + AI 推荐代办 + 倒计时
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestCategory, QuestStatus, Priority, HabitType } from '../model/TaskModel';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { GlassCard, GlowStars, GlowPriorityBadge } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { FeedbackEngine, FeedbackType } from '../engine/FeedbackEngine';
import { ConfirmDialog } from '../components/base/ConfirmDialog';

@Preview
@Component
export struct TodayPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State showUndoToast: boolean = false;
  @State undoTimeout: number = 0;
  @State dialogTitle: string = '';
  @State dialogMessage: string = '';
  @State dialogPrimaryText: string = '确认';
  @State dialogSecondaryText: string = '取消';
  private onDialogPrimary: () => void = () => {};
  private onDialogSecondary: () => void = () => {};
  confirmDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: this.dialogTitle,
      message: this.dialogMessage,
      primaryText: this.dialogPrimaryText,
      secondaryText: this.dialogSecondaryText,
      onPrimary: this.onDialogPrimary,
      onSecondary: this.onDialogSecondary
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.globalState.dailyCheckin();
  }

  build() {
    Stack() {
      if (this.globalState.focusMode) { Column().width('100%').height('100%').backgroundColor('#0A0E17') } else { CosmicCanvasBackdrop() }

      Column() {
        AppTopHeader()

        this.DateRow()
        this.ReputationRow()

        if (this.todayTasks().length === 0) {
          this.EmptyToday()
        } else {
          List({ space: 10 }) {
            ForEach(this.todayTasks(), (task: Quest, index: number) => {
              ListItem() {
                this.TodayTaskCard(task, index)
              }
            }, (t: Quest) => t.id)
          }
          .layoutWeight(1)
          .width('100%')
          .scrollBar(BarState.Off)
          .padding({ left: 14, right: 14, top: 8 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: 64 })

      if (this.showUndoToast) {
        this.UndoToast()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  DateRow() {
    Row() {
      Text(this.dateLabel())
        .fontSize(18)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
      Blank()
      Text(this.globalState.dailyStreak + ' 天连续')
        .fontSize(11)
        .fontColor(AppTheme.BRAND_INDIGO)
        .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        .backgroundColor(AppTheme.BG_PRIMARY)
        .borderRadius(10)
        .border({ width: 1, color: AppTheme.CARD_BORDER })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 4, bottom: 8 })
  }

  @Builder
  ReputationRow() {
    Row() {
      Text(this.globalState.getReputationLabel())
        .fontSize(10)
        .fontColor(this.globalState.isLegendary() ? AppTheme.ACCENT_AMBER : AppTheme.ACCENT_MINT)
        .fontWeight(FontWeight.Bold)
      Text(' ' + this.globalState.reputation + '/200')
        .fontSize(9)
        .fontColor(AppTheme.TEXT_MUTED)
        .margin({ left: 4 })
      Blank()
      if (this.globalState.focusMode) {
        Button() {
          Text('专注中')
            .fontSize(9)
            .fontColor('#1E293B')
            .fontWeight(FontWeight.Bold)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor(AppTheme.ACCENT_MINT)
            .borderRadius(6)
        }
        .height(24)
        .backgroundColor(Color.Transparent)
        .margin({ right: 8 })
        .onClick(() => {
          this.globalState.focusMode = false;
          this.globalState.syncToAppStorage();
        })
      } else {
        Button() {
          Text('专注')
            .fontSize(9)
            .fontColor(AppTheme.TEXT_MUTED)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        }
        .height(24)
        .backgroundColor(AppTheme.BG_PRIMARY)
        .borderRadius(6)
        .border({ width: 1, color: AppTheme.CARD_BORDER })
        .margin({ right: 8 })
        .onClick(() => {
          this.globalState.focusMode = true;
          this.globalState.syncToAppStorage();
        })
      }
      if (this.globalState.isNewbieProtected()) {
        Text('新手保护')
          .fontSize(9)
          .fontColor(AppTheme.ACCENT_MINT)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor(AppTheme.ACCENT_MINT + '22')
          .borderRadius(6)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 4 })
  }

  @Builder
  EmptyToday() {
    Column() {
      GlassCard({ variant: 'dark', cardWidth: '88%', paddingSize: 22 }) {
        Column() {
          Text(' 🌈 ')
            .fontSize(36)
            .fontColor(AppTheme.BRAND_PURPLE)
            .opacity(0.5)
          Text('今天还没有任务哦')
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 10 })
          Text('点击下方 + 开始你的第一天吧')
            .fontSize(11)
            .fontColor(AppTheme.TEXT_MUTED)
            .textAlign(TextAlign.Center)
            .margin({ top: 6 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  UndoToast() {
    Column() {
      GlassCard({ variant: 'dark', cardWidth: '88%', paddingSize: 12 }) {
        Row() {
          Text('今日已完成')
            .fontSize(12)
            .fontColor(AppTheme.ACCENT_MINT)
            .layoutWeight(1)
          Button('撤销')
            .fontSize(12)
            .fontColor(AppTheme.BRAND_PURPLE)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.globalState.undoLastComplete();
              this.showUndoToast = false;
              if (this.undoTimeout) clearTimeout(this.undoTimeout);
            })
        }
        .width('100%')
      }
    }
    .position({ x: '50%', y: '90%' })
    .translate({ x: '-44%' })
  }

  @Builder
  TodayTaskCard(task: Quest, index: number) {
    Column() {
      Row() {
        Checkbox()
          .selectedColor(AppTheme.BRAND_PURPLE)
          .width(20)
          .height(20)
          .onChange((v: boolean) => {
            if (v) {
              if (task.habitType === HabitType.NEGATIVE) {
                this.globalState.triggerNegativeHabit(task);
              } else if (task.habitType === HabitType.BIDIRECTIONAL) {
                this.dialogTitle = '双向习惯';
                this.dialogMessage = '今天做得好吗?';
                this.dialogPrimaryText = '做到了✓';
                this.dialogSecondaryText = '没做到✗';
                this.onDialogPrimary = () => { task.status = QuestStatus.DONE; task.completedAt = new Date(); this.globalState.completeTask(task); };
                this.onDialogSecondary = () => { this.globalState.triggerNegativeHabit(task); };
                this.confirmDialogController.open();
              } else {
                task.status = QuestStatus.DONE;
                task.completedAt = new Date();
                this.globalState.completeTask(task);
                this.showUndoToast = true;
                this.undoTimeout = setTimeout(() => { this.showUndoToast = false; }, 8000);
              }
            }
          })

        Column() {
          Text(task.title)
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          if (task.description) {
            Text(task.description)
              .fontSize(10)
              .fontColor(AppTheme.TEXT_MUTED)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 2 })
          }

          Row() {
            if (task.attributeTags.length > 0) {
              Text(this.tagLabel(task.attributeTags[0]))
                .fontSize(8)
                .fontColor(AppTheme.tagColor(this.tagLabel(task.attributeTags[0])))
                .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                .backgroundColor(AppTheme.tagBg(this.tagLabel(task.attributeTags[0])))
                .borderRadius(4)
            }
            if (task.focusMinutes > 0) {
              Text(' ⏱' + task.focusMinutes + '分')
                .fontSize(9)
                .fontColor(AppTheme.TEXT_DIM)
                .margin({ left: 6 })
            }
          }
          .margin({ top: 4 })
        }
        .layoutWeight(1)
        .margin({ left: 10 })
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(this.diffLabel(task.priority))
            .fontSize(9)
            .fontColor(this.diffColor(task.priority))
          Text('+' + task.xpReward + ' XP')
            .fontSize(8)
            .fontColor(AppTheme.BRAND_PURPLE)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
    }
    .width('100%')
    .backgroundColor(AppTheme.BG_PRIMARY)
    .borderRadius(12)
    .padding(14)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
  }

  private todayTasks(): Quest[] {
    const daily: Quest[] = this.globalState.tasks.filter(
      (t: Quest) => t.category === QuestCategory.DAILY && t.status !== QuestStatus.DONE && t.status !== QuestStatus.DELETED
    );
    const other: Quest[] = this.globalState.tasks.filter(
      (t: Quest) => t.category !== QuestCategory.DAILY && t.status !== QuestStatus.DONE && t.status !== QuestStatus.DELETED
    );
    return [...daily, ...other].sort((a: Quest, b: Quest) => a.sortOrder - b.sortOrder).slice(0, 8);
  }

  private dateLabel(): string {
    const d: Date = new Date();
    const weekdays: string[] = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    return (d.getMonth() + 1) + '月' + d.getDate() + '日 · ' + weekdays[d.getDay()];
  }

  private diffLabel(p: Priority): string {
    if (p === Priority.HELL) return '地狱';
    if (p === Priority.HIGH) return '困难';
    return '普通';
  }

  private diffColor(p: Priority): string {
    if (p === Priority.HELL) return AppTheme.ACCENT_RED;
    if (p === Priority.HIGH) return AppTheme.BRAND_INDIGO;
    return AppTheme.ACCENT_MINT;
  }

  private tagLabel(tag: string): string {
    const map: Record<string, string> = {
      'STUDY': '学习', 'FITNESS': '健身', 'WORK': '工作',
      'LIFE': '生活', 'CREATIVE': '创意', 'SOCIAL': '社交',
      'FOC': '专注', 'LUK': '幸运'
    };
    return map[tag] ?? '生活';
  }
}
