/**
 * Tab Quests - 深空毛玻璃 + 双向滑动操作 + 长按 ActionSheet + 筛选模式 + AI 排序
 * v4.0 P0-4: 智能排序全量重写
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestCategory, QuestStatus, Priority, HabitType, AttributeTag } from '../model/TaskModel';
import { AvatarStats } from '../model/AvatarModel';
import { TagEngine, TagResult } from '../engine/TagEngine';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { GlassCard, GlowStars, GlowPriorityBadge } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { router } from '@kit.ArkUI';
import { FeedbackEngine, FeedbackType } from '../engine/FeedbackEngine';
import { ConfirmDialog } from '../components/base/ConfirmDialog';

enum FilterTab { DAILIES = 0, EPIC = 1, SIDE = 2 }

@Preview
@Component
export struct QuestsPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State currentFilter: number = FilterTab.DAILIES;
  @State showSwipeIndex: number = -1;
  @State swipeDirection: string = 'none';
  @State searchText: string = '';
  @State showFilterBar: boolean = false;
  @State activeFilterTags: string[] = [];
  @State activeFilterDiff: string = '';
  @State selectMode: boolean = false;
  @State selectedIds: Set<string> = new Set();
  @State expandedEpicId: string = '';
  @State isRefreshing: boolean = false;
  @State dialogTitle: string = '';
  @State dialogMessage: string = '';
  @State dialogPrimaryText: string = '确认';
  @State dialogSecondaryText: string = '取消';
  @State actionSheetTask: Quest | null = null;
  @State showActionSheet: boolean = false;
  private onDialogPrimary: () => void = () => {};
  private onDialogSecondary: () => void = () => {};
  private tagEngine: TagEngine = TagEngine.getInstance();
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

  build() {
    Stack() {
      if (this.globalState.focusMode) { Column().width('100%').height('100%').backgroundColor('#0A0E17') } else { CosmicCanvasBackdrop() }
      Column() {
        AppTopHeader()
        this.TitleRow()
        this.SegmentTabs()
        this.SearchBar()
        this.ListArea()
        if (this.selectMode) {
          this.BatchBar()
        }
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
      .padding({ bottom: this.selectMode ? 116 : 64 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  TitleRow() {
    Row() {
      Column() {
        Text('任务')
          .fontSize(22)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Text('规划日程，高效每一天')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_MUTED)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      Blank()
      if (this.selectMode) {
        Button('取消')
          .fontSize(11)
          .fontColor(AppTheme.ACCENT_RED)
          .height(32)
          .padding({ left: 12, right: 12 })
          .backgroundColor('rgba(255,255,255,0.06)')
          .borderRadius(14)
          .onClick(() => {
            this.selectMode = false;
            this.selectedIds.clear();
          })
        Button('回收站')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_MUTED)
          .height(32)
          .padding({ left: 12, right: 12 })
          .backgroundColor('rgba(255,255,255,0.06)')
          .borderRadius(14)
          .margin({ right: 8 })
          .onClick(() => { router.pushUrl({ url: 'pages/RecycleBinPage' }); })

        Button('选择')
          .fontSize(11)
          .fontColor(AppTheme.BRAND_INDIGO)
          .height(32)
          .padding({ left: 12, right: 12 })
          .backgroundColor('rgba(255,255,255,0.06)')
          .borderRadius(14)
          .backdropBlur(12)
          .border({ width: 1, color: 'rgba(232,213,163,0.2)' })
          .onClick(() => { this.selectMode = true; })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 10 })
  }

  @Builder
  BatchBar() {
    Row() {
      Button() {
        Text('批量完成(' + this.selectedIds.size + ')')
          .fontSize(12)
          .fontColor(Color.White)
      }
      .layoutWeight(1)
      .height(40)
      .backgroundColor(AppTheme.ACCENT_MINT)
      .borderRadius(12)
      .onClick(() => {
        for (const id of this.selectedIds) {
          const t = this.globalState.tasks.find(q => q.id === id);
          if (t && t.status !== QuestStatus.DONE) {
            t.status = QuestStatus.DONE;
            t.completedAt = new Date();
            this.globalState.completeTask(t);
          }
        }
        this.selectedIds.clear();
        this.selectMode = false;
      })

      Button() {
        Text('批量删除')
          .fontSize(12)
          .fontColor(AppTheme.ACCENT_RED)
      }
      .layoutWeight(1)
      .height(40)
      .margin({ left: 10 })
      .backgroundColor(AppTheme.BG_PRIMARY)
      .borderRadius(12)
      .border({ width: 1, color: AppTheme.ACCENT_RED + '55' })
      .onClick(() => {
        this.dialogTitle = '批量删除';
        this.dialogMessage = '确定删除选中 ' + this.selectedIds.size + ' 个任务吗？';
        this.onDialogPrimary = () => {
          for (const id of this.selectedIds) {
            const t = this.globalState.tasks.find(q => q.id === id);
            if (t) this.globalState.deleteTask(t);
          }
          this.selectedIds.clear();
          this.selectMode = false;
        };
        this.confirmDialogController.open();
      })
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 8, bottom: 8 })
    .backgroundColor('#FFFFFFF0')
    .backdropBlur(20)
    .border({ width: { top: 1 }, color: AppTheme.CARD_BORDER })
  }

  @Builder
  SegmentTabs() {
    Row() {
      this.SegTab('日常', FilterTab.DAILIES, QuestCategory.DAILY)
      this.SegTab('史诗', FilterTab.EPIC, QuestCategory.EPIC_QUEST)
      this.SegTab('支线', FilterTab.SIDE, QuestCategory.SIDE_QUEST)
    }
    .width('100%')
    .padding({ left: 14, right: 14 })
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  SegTab(label: string, index: number, cat: QuestCategory) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor(this.currentFilter === index ? AppTheme.BRAND_PURPLE : AppTheme.TEXT_DIM)
        .fontWeight(this.currentFilter === index ? FontWeight.Bold : FontWeight.Normal)
      Text(`${this.count(cat)}`)
        .fontSize(18)
        .fontColor(this.currentFilter === index ? AppTheme.BRAND_PURPLE : AppTheme.TEXT_MUTED)
        .fontWeight(this.currentFilter === index ? FontWeight.Bold : FontWeight.Normal)
        .margin({ top: 2 })

      if (this.currentFilter === index) {
        Column()
          .width(24)
          .height(3)
          .backgroundColor(AppTheme.BRAND_PURPLE)
          .borderRadius(2)
          .shadow({ radius: 6, color: '#7C5AE820', offsetX: 0, offsetY: 0 })
          .margin({ top: 8 })
      }
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .backgroundColor(Color.Transparent)
    .onClick(() => {
      this.currentFilter = index;
      this.showSwipeIndex = -1;
    })
  }

  @Builder
  SearchBar() {
    Row() {
      TextInput({ placeholder: '搜索任务...', text: this.searchText })
        .placeholderColor(AppTheme.TEXT_DIM)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .backgroundColor(AppTheme.BG_PRIMARY)
        .layoutWeight(1)
        .height(36)
        .borderRadius(18)
        .padding({ left: 16, right: 16 })
        .caretColor(AppTheme.BRAND_PURPLE)
        .onChange((v: string) => { this.searchText = v; })

      Button() {
        Text('\u{1F50D}').fontSize(18).fontColor(this.showFilterBar ? AppTheme.BRAND_PURPLE : AppTheme.BRAND_INDIGO)
      }
      .width(36).height(36)
      .backgroundColor(AppTheme.BG_PRIMARY)
      .borderRadius(18)
      .margin({ left: 8 })
      .onClick(() => { this.showFilterBar = !this.showFilterBar; })
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 4, bottom: 4 })

    if (this.showFilterBar) {
      Column() {
        Scroll() {
          Row() {
            this.FilterChip('简单', AppTheme.ACCENT_MINT)
            this.FilterChip('普通', AppTheme.BRAND_INDIGO)
            this.FilterChip('困难', AppTheme.ACCENT_RED)
            this.FilterChip('地狱', '#FF0000')
            Text('  |  ').fontSize(9).fontColor(AppTheme.TEXT_DIM)
            this.AttrFilterChip('学习', 'STUDY', AppTheme.ACCENT_MINT)
            this.AttrFilterChip('健身', 'FITNESS', AppTheme.ACCENT_RED)
            this.AttrFilterChip('工作', 'WORK', AppTheme.BRAND_INDIGO)
            this.AttrFilterChip('生活', 'LIFE', AppTheme.ACCENT_MINT)
            this.AttrFilterChip('专注', 'FOC', AppTheme.BRAND_PURPLE)
            this.AttrFilterChip('幸运', 'LUK', AppTheme.ACCENT_AMBER)
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }
      .padding({ left: 14, right: 14, bottom: 6 })
    }
  }

  @Builder
  FilterChip(label: string, color: string) {
    Button() {
      Text(label)
        .fontSize(10)
        .fontColor(this.activeFilterDiff === label ? Color.White : color)
    }
    .height(26)
    .padding({ left: 10, right: 10 })
    .backgroundColor(this.activeFilterDiff === label ? color : AppTheme.BG_PRIMARY)
    .borderRadius(13)
    .border({ width: 1, color: color + '55' })
    .margin({ right: 6 })
    .onClick(() => {
      this.activeFilterDiff = this.activeFilterDiff === label ? '' : label;
    })
  }

  @Builder
  AttrFilterChip(label: string, tag: string, color: string) {
    Button() {
      Text(label)
        .fontSize(10)
        .fontColor(this.activeFilterTags.indexOf(tag) >= 0 ? Color.White : color)
    }
    .height(26)
    .padding({ left: 10, right: 10 })
    .backgroundColor(this.activeFilterTags.indexOf(tag) >= 0 ? color : AppTheme.BG_PRIMARY)
    .borderRadius(13)
    .border({ width: 1, color: color + '55' })
    .margin({ right: 6 })
    .onClick(() => {
      const idx = this.activeFilterTags.indexOf(tag);
      if (idx >= 0) {
        this.activeFilterTags.splice(idx, 1);
        this.activeFilterTags.push(tag);
      }
    })
  }

  @Builder
  ListArea() {
    if (this.filtered().length === 0) {
      Column() {
        this.EmptyState()
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else {
      List({ space: 16 }) {
        ForEach(this.filtered(), (task: Quest, index: number) => {
          ListItem() {
            this.QuestRow(task, index)
          }
        }, (t: Quest) => t.id)
      }
      .layoutWeight(1)
      .width('100%')
      .alignListItem(ListItemAlign.Center)
      .scrollBar(BarState.Off)
      .margin({ top: 20 })
    }
  }

  @Builder
  EmptyState() {
    GlassCard({ variant: 'dark', cardWidth: '88%', paddingSize: 22 }) {
      Column() {
        Text('\u{1F3AD}')
          .fontSize(36)
          .fontColor(AppTheme.BRAND_PURPLE)
          .opacity(0.5)

        Text('暂无任务')
          .fontSize(14)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 10 })

        Text(this.emptyMessage())
          .fontSize(11)
          .fontColor(AppTheme.TEXT_MUTED)
          .textAlign(TextAlign.Center)
          .margin({ top: 8 })
          .maxLines(2)

        Button('+ 新建任务')
          .fontSize(12)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .height(38)
          .padding({ left: 20, right: 20 })
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [[AppTheme.BRAND_PURPLE, 0], ['#9B7CF0', 1]]
          })
          .borderRadius(19)
          .margin({ top: 16 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
  }

  private emptyMessage(): string {
    switch (this.currentFilter) {
      case FilterTab.DAILIES:
        return '今日计划已清空！高效的一天从第一个任务开始';
      case FilterTab.EPIC:
        return '史诗任务需要时间准备，先完成日常积累经验吧';
      case FilterTab.SIDE:
        return '支线任务让生活更丰富，剩余时间做点有趣的事吧';
      default:
        return '没有找到匹配的任务，试试清除筛选或新建一个吧';
    }
  }

  @Builder
  QuestRow(task: Quest, index: number) {
    Stack({ alignContent: Alignment.Start }) {
      if (this.showSwipeIndex === index && this.swipeDirection === 'right') {
        Row() {
          Column() {
            Text('\u2713')
              .fontSize(20)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
            Text('完成')
              .fontSize(9)
              .fontColor(Color.White)
          }
          .width(80)
          .height('100%')
          .backgroundColor(AppTheme.ACCENT_MINT)
          .borderRadius({ topLeft: 14, bottomLeft: 14 })
          .justifyContent(FlexAlign.Center)
          Blank()
        }
        .width('100%')
        .opacity(1)
      }

      Stack({ alignContent: Alignment.End }) {
        Row() {
          Blank()
          Button() {
            Column() {
              Text('\u23F3').fontSize(14).fontColor(AppTheme.BRAND_INDIGO)
              Text('延后').fontSize(8).fontColor(AppTheme.TEXT_SECONDARY)
            }
          }
          .width(70)
          .height('100%')
          .backgroundColor(AppTheme.BG_PRIMARY)
          .borderRadius({ topRight: 14, bottomRight: 14 })
          .border({ width: 1, color: '#6366F125' })
          .onClick(() => {
            this.globalState.snoozeTask(task);
            this.globalState.syncToAppStorage();
            this.showSwipeIndex = -1;
            this.swipeDirection = 'none';
          })

          Button() {
            Column() {
              Text('\u{1F3AF}').fontSize(14).fontColor(AppTheme.BRAND_PURPLE)
              Text('专注').fontSize(8).fontColor(Color.White)
            }
          }
          .width(70)
          .height('100%')
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [[AppTheme.BRAND_PURPLE_DIM, 0], ['#7C5AE818', 1]]
          })
          .borderRadius({ topRight: 14, bottomRight: 14 })
          .border({ width: 1, color: '#7C5AE820' })
          .onClick(() => {
            this.globalState.addFocusMinutes(task, 25);
            this.showSwipeIndex = -1;
            this.swipeDirection = 'none';
            FeedbackEngine.play(FeedbackType.TASK_COMPLETE);
          })
        }
        .opacity(this.showSwipeIndex === index && this.swipeDirection === 'left' ? 1 : 0)
        .width('100%')

        Column() {
          Row() {
            if (this.selectMode) {
              Checkbox()
                .select(this.selectedIds.has(task.id))
                .selectedColor(AppTheme.BRAND_PURPLE)
                .width(20)
                .height(20)
                .onChange((v: boolean) => {
                  if (v) {
                    this.selectedIds.add(task.id);
                  } else {
                    this.selectedIds.delete(task.id);
                  }
                })

              Checkbox()
                .select(task.status === QuestStatus.DONE)
                .selectedColor(AppTheme.BRAND_PURPLE)
                .width(20)
                .height(20)
                .onChange((v: boolean) => {
                  if (v) {
                    if (task.habitType === HabitType.NEGATIVE) {
                      this.dialogTitle = '记录坏习惯';
                      this.dialogMessage = '确认触发"' + task.title + '"的扣血惩罚？将扣除10点生命值';
                      this.onDialogPrimary = () => { this.globalState.triggerNegativeHabit(task); };
                      this.confirmDialogController.open();
                    } else if (task.habitType === HabitType.BIDIRECTIONAL) {
                      this.dialogTitle = '双向习惯';
                      this.dialogMessage = '你今天做得好吗？';
                      this.dialogPrimaryText = '做到了\u2713';
                      this.dialogSecondaryText = '没做到\u2717';
                      this.onDialogPrimary = () => { task.status = QuestStatus.DONE; task.completedAt = new Date(); this.globalState.completeTask(task); };
                      this.onDialogSecondary = () => { this.globalState.triggerNegativeHabit(task); };
                      this.confirmDialogController.open();
                    } else {
                      task.status = QuestStatus.DONE;
                      task.completedAt = new Date();
                      this.globalState.completeTask(task);
                    }
                  }
                })
            }

            Column() {
              Row() {
                Text(this.tagOf(task))
                  .fontSize(8)
                  .fontColor(AppTheme.tagColor(this.tagOf(task)))
                  .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                  .backgroundColor(AppTheme.tagBg(this.tagOf(task)))
                  .borderRadius(4)
                if (task.habitType !== HabitType.POSITIVE) {
                  Text(task.habitType === HabitType.NEGATIVE ? ' - ' : ' \u00B1 ')
                    .fontSize(8)
                    .fontColor(task.habitType === HabitType.NEGATIVE ? AppTheme.ACCENT_RED : AppTheme.BRAND_INDIGO)
                    .margin({ left: 4 })
                }
              }

              Text(task.title)
                .fontSize(14)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Medium)
                .margin({ top: 3 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(task.description)
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTED)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row() {
                if (task.deadline) {
                  Text(this.deadlineLabel(task))
                    .fontSize(9)
                    .fontColor(this.isOverdue(task) ? AppTheme.ACCENT_RED : AppTheme.TEXT_MUTED)
                }
                Text('\u23F1' + task.focusMinutes + ' 分钟')
                  .fontSize(9)
                  .fontColor(AppTheme.TEXT_DIM)
                  .margin({ left: task.deadline ? 8 : 0 })
              }
              .margin({ top: 4 })

              if (task.snoozedUntil) {
                Row() {
                  Text('推迟至' + this.snoozeLabel(task))
                    .fontSize(9)
                    .fontColor(AppTheme.BRAND_INDIGO)
                  Text(' | 恢复')
                    .fontSize(9)
                    .fontColor(AppTheme.ACCENT_MINT)
                    .margin({ left: 6 })
                    .onClick(() => { this.globalState.unsnoozeTask(task); this.globalState.syncToAppStorage(); })
                }
                .margin({ top: 4 })
              }
            }
            .layoutWeight(1)
            .margin({ left: 10 })
            .alignItems(HorizontalAlign.Start)

            Column() {
              Text('难度')
                .fontSize(7)
                .fontColor(AppTheme.TEXT_DIM)
              GlowStars({
                filled: task.priority === Priority.HIGH ? 4 : task.priority === Priority.HELL ? 5 : 3,
                max: 5
              })
              GlowPriorityBadge({ score: this.pri(task.priority) })
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')
        }
        .width('90%')
        .backgroundColor('#FFFFFF')
        .backdropBlur(30)
        .borderRadius(16)
        .border({ width: 1, color: '#E2E8F0' })
        .shadow({ radius: 20, color: '#00000008', offsetY: 5 })
        .padding(16)
        .translate({
          x: this.showSwipeIndex === index
            ? (this.swipeDirection === 'left' ? -142 : this.swipeDirection === 'right' ? 80 : 0)
            : 0
        })
        .animation({ duration: 200, curve: Curve.EaseOut })
        .gesture(
          PanGesture({ direction: PanDirection.Horizontal })
            .onActionEnd((e: GestureEvent) => {
              if (Math.abs(e.offsetX) < 50) {
                this.showSwipeIndex = -1;
                this.swipeDirection = 'none';
                return;
              }
              if (e.offsetX > 50) {
                this.swipeDirection = 'right';
                this.showSwipeIndex = index;
                if (task.habitType === HabitType.POSITIVE) {
                  task.status = QuestStatus.DONE;
                  task.completedAt = new Date();
                  this.globalState.completeTask(task);
                  setTimeout(() => {
                    this.showSwipeIndex = -1;
                    this.swipeDirection = 'none';
                  }, 1500);
                } else if (task.habitType === HabitType.NEGATIVE) {
                  this.globalState.triggerNegativeHabit(task);
                  this.showSwipeIndex = -1;
                  this.swipeDirection = 'none';
                }
              } else if (e.offsetX < -50) {
                this.swipeDirection = 'left';
                this.showSwipeIndex = this.showSwipeIndex === index ? -1 : index;
              }
            })
        )
        .gesture(
          LongPressGesture({ repeat: false, duration: 400 })
            .onAction(() => {
              this.actionSheetTask = task;
              this.showActionSheet = true;
            })
        )
        .gesture(
          PinchGesture({ fingers: 2 })
            .onActionEnd(() => {
              if (task.category === QuestCategory.EPIC_QUEST) {
                this.expandedEpicId = this.expandedEpicId === task.id ? '' : task.id;
              }
            })
        )
        .width('100%')
        .clip(true)
      }

      if (this.showSwipeIndex === index && this.swipeDirection === 'right') {
        Text('\u2713 完成')
          .fontSize(12)
          .fontColor(AppTheme.ACCENT_MINT)
          .fontWeight(FontWeight.Bold)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor(AppTheme.ACCENT_MINT + '22')
          .borderRadius(10)
          .border({ width: 1, color: AppTheme.ACCENT_MINT + '55' })
          .opacity(1)
          .animation({ duration: 200, curve: Curve.EaseOut })
      }
    }

    if (this.expandedEpicId === task.id && task.category === QuestCategory.EPIC_QUEST) {
      this.SubTasksAccordion(task)
    }
  }

  @Builder
  SubTasksAccordion(task: Quest) {
    Column() {
      Text('\u{1F4CB} 史诗子任务（开发中）')
        .fontSize(9)
        .fontColor(AppTheme.TEXT_DIM)
        .margin({ bottom: 8 })

      Text('\u{1F4A1} 提示：长按卡片打开 "快捷操作" 菜单')
        .fontSize(10)
        .fontColor(AppTheme.TEXT_MUTED)
        .padding(10)
        .backgroundColor(AppTheme.BG_PRIMARY)
        .borderRadius(8)
        .width('100%')
    }
    .width('90%')
    .padding({ left: 30, right: 14, top: 8, bottom: 12 })
  }

  @Builder
  ActionSheetOverlay(task: Quest) {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000066')
        .onClick(() => { this.showActionSheet = false; this.actionSheetTask = null; })

      Column() {
        Text(task.title)
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 16, bottom: 16 })

        this.AsItem('\u270F 编辑', AppTheme.BRAND_PURPLE, () => {
          this.dialogTitle = '编辑任务';
          this.dialogMessage = task.title;
          this.onDialogPrimary = () => {};
          this.confirmDialogController.open();
          this.showActionSheet = false;
        })

        this.AsItem('\u26A1 切换优先级 >', AppTheme.BRAND_INDIGO, () => {
          this.dialogTitle = '切换优先级';
          this.dialogMessage = '当前: ' + task.priority;
          this.dialogPrimaryText = '切换';
          this.onDialogPrimary = () => {
            if (task.priority === Priority.NORMAL) task.priority = Priority.HIGH;
            else if (task.priority === Priority.HIGH) task.priority = Priority.HELL;
            else task.priority = Priority.NORMAL;
            task.xpReward = task.estimateXp();
            this.globalState.syncToAppStorage();
          };
          this.confirmDialogController.open();
          this.showActionSheet = false;
        })

        this.AsItem('\u{1F4C2} 切换分类 >', AppTheme.ACCENT_MINT, () => {
          this.dialogTitle = '切换分类';
          this.dialogMessage = '当前: ' + task.category;
          this.dialogPrimaryText = '切换';
          this.onDialogPrimary = () => {
            if (task.category === QuestCategory.DAILY) task.category = QuestCategory.SIDE_QUEST;
            else if (task.category === QuestCategory.SIDE_QUEST) task.category = QuestCategory.EPIC_QUEST;
            else task.category = QuestCategory.DAILY;
            this.globalState.syncToAppStorage();
          };
          this.confirmDialogController.open();
          this.showActionSheet = false;
        })

        this.AsItem('\u{1F5D1} 删除', AppTheme.ACCENT_RED, () => {
          this.dialogTitle = '删除任务';
          this.dialogMessage = '确定删除 \u201C' + task.title + '\u201D吗？删除后在回收站保留24小时。';
          this.onDialogPrimary = () => {
            this.globalState.deleteTask(task);
          };
          this.confirmDialogController.open();
          this.showActionSheet = false;
        })

        Button('取消')
          .fontSize(13)
          .fontColor(AppTheme.TEXT_MUTED)
          .width('100%')
          .height(44)
          .backgroundColor(AppTheme.BG_PRIMARY)
          .borderRadius(12)
          .margin({ top: 10 })
          .onClick(() => { this.showActionSheet = false; this.actionSheetTask = null; })
      }
      .width('88%')
      .padding(18)
      .backgroundColor('#FFFFFFF8')
      .borderRadius(18)
      .backdropBlur(40)
      .border({ width: 1, color: AppTheme.CARD_BORDER })
      .position({ x: '50%', y: '50%' })
      .translate({ x: '-44%', y: '-30%' })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  AsItem(label: string, itemColor: string, onTap: () => void) {
    Button() {
      Text(label)
        .fontSize(14)
        .fontColor(itemColor)
    }
    .width('100%')
    .height(46)
    .backgroundColor(AppTheme.BG_PRIMARY)
    .borderRadius(12)
    .margin({ top: 8 })
    .onClick(onTap)
  }

  private aiReorder(): void {
    this.isRefreshing = true;
    const tasks = this.filtered();
    if (tasks.length <= 1) {
      this.isRefreshing = false;
      return;
    }

    const av = this.globalState.avatar.stats;
    const statAvg = (av.int + av.str + av.vit + av.soc + av.luk + av.foc) / 6;

    tasks.sort((a: Quest, b: Quest) => {
      const aUrgency = a.deadline ? Math.max(0, 100 - this.daysUntil(a.deadline) * 10) : 0;
      const bUrgency = b.deadline ? Math.max(0, 100 - this.daysUntil(b.deadline) * 10) : 0;

      let aWeakness = 0;
      let bWeakness = 0;
      if (a.attributeTags.length > 0) {
        const tagKey = this.attrTagToStatKey(a.attributeTags[0] as string);
        aWeakness = tagKey ? Math.max(0, statAvg - this.getAvatarStatValue(av, tagKey)) : 0;
      }
      if (b.attributeTags.length > 0) {
        const tagKey = this.attrTagToStatKey(b.attributeTags[0] as string);
        bWeakness = tagKey ? Math.max(0, statAvg - this.getAvatarStatValue(av, tagKey)) : 0;
      }

      const aScore = aUrgency * 2 + aWeakness;
      const bScore = bUrgency * 2 + bWeakness;
      return bScore - aScore;
    });

    for (let i = 0; i < tasks.length; i++) {
      tasks[i].sortOrder = i;
    }

    this.globalState.syncToAppStorage();
    this.isRefreshing = false;
  }

  private getAvatarStatValue(stats: AvatarStats, key: string): number {
    switch (key) {
      case 'int': return stats.int;
      case 'str': return stats.str;
      case 'vit': return stats.vit;
      case 'soc': return stats.soc;
      case 'luk': return stats.luk;
      case 'foc': return stats.foc;
      default: return 0;
    }
  }

  private attrTagToStatKey(tag: string): string {
    const map: Record<string, string> = {
      'STUDY': 'int', 'FITNESS': 'str', 'WORK': 'vit',
      'LIFE': 'vit', 'CREATIVE': 'int', 'SOCIAL': 'soc',
      'FOC': 'foc', 'LUK': 'luk'
    };
    return map[tag] ?? '';
  }

  private filtered(): Array<Quest> {
    let targetCat: QuestCategory;
    switch (this.currentFilter) {
      case FilterTab.DAILIES:
        targetCat = QuestCategory.DAILY;
        break;
      case FilterTab.EPIC:
        targetCat = QuestCategory.EPIC_QUEST;
        break;
      case FilterTab.SIDE:
        targetCat = QuestCategory.SIDE_QUEST;
        break;
      default:
        targetCat = QuestCategory.DAILY;
        break;
    }
    return this.globalState.tasks.filter(
      (t: Quest) => t.category === targetCat &&
        t.status !== QuestStatus.DONE &&
        t.status !== QuestStatus.DELETED &&
        !t.title.startsWith('史诗模板')
    ).filter((t: Quest) => {
      if (this.searchText && !t.title.includes(this.searchText)) return false;
      if (this.activeFilterDiff) {
        const dl: Record<string, string> = { '简单': 'NORMAL', '普通': 'NORMAL', '困难': 'HIGH', '地狱': 'HELL' };
        if (t.priority !== (dl[this.activeFilterDiff] as string)) return false;
      }
      if (this.activeFilterTags.length > 0) {
        const hasTag = t.attributeTags.some(tag => this.activeFilterTags.indexOf(tag as string) >= 0);
        if (!hasTag) return false;
      }
      return true;
    }).sort((a: Quest, b: Quest) => a.sortOrder - b.sortOrder);
  }

  private count(cat: QuestCategory): number {
    return this.globalState.tasks.filter(
      (t: Quest) => t.category === cat && t.status !== QuestStatus.DONE && t.status !== QuestStatus.DELETED
    ).length;
  }

  private tagOf(task: Quest): string {
    return task.title.includes('Alex') ? '社交' : (task.attributeTags[0] ?? '生活');
  }

  private pri(p: Priority): string {
    return p === Priority.HIGH ? '4' : p === Priority.HELL ? '5' : '3';
  }

  private snoozeLabel(task: Quest): string {
    if (!task.snoozedUntil) return '';
    const days = this.daysUntil(task.snoozedUntil);
    if (days <= 0) return '已过期';
    if (days === 1) return '明天';
    return days + '天后';
  }

  private deadlineLabel(task: Quest): string {
    if (!task.deadline) return '';
    const days = this.daysUntil(task.deadline);
    if (days < 0) return '\u2757 已过期';
    if (days === 0) return '\uD83D\uDD25 今天';
    if (days === 1) return '\uD83D\uDCC5 明天';
    return '\uD83D\uDCC5 ' + days + '天后截止';
  }

  private isOverdue(task: Quest): boolean {
    return task.deadline ? new Date() > task.deadline : false;
  }

  private daysUntil(date: Date): number {
    const now = new Date();
    const diff = date.getTime() - now.getTime();
    return Math.ceil(diff / (1000 * 60 * 60 * 24));
  }
}
