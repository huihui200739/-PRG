/**
 * 回收站 — 已删除任务暂存
 * v5.0: 浅色主题翻新
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestStatus } from '../model/TaskModel';
import { AppTheme } from '../common/constants/AppTheme';
import { CleanCard } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { ConfirmDialog } from '../components/base/ConfirmDialog';
import { router } from '@kit.ArkUI';

@Entry
@Preview
@Component
struct RecycleBinPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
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

  build() {
    Stack() {
      CosmicCanvasBackdrop()

      Column() {
        this.Header()
        this.Content()
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: 64 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  Header() {
    Row() {
      Button() {
        Text('← 返回').fontSize(14).fontColor(AppTheme.BRAND_PURPLE)
      }
      .backgroundColor(Color.Transparent)
      .onClick(() => { router.back(); })
      Blank()
      Text('回收站')
        .fontSize(18)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
      Blank()

      if (this.deletedTasks().length > 0) {
        Button() {
          Text('清空').fontSize(12).fontColor(AppTheme.ACCENT_RED)
        }
        .height(30)
        .padding({ left: 12, right: 12 })
        .backgroundColor(AppTheme.ACCENT_RED_DIM)
        .borderRadius(14)
        .border({ width: 1, color: AppTheme.ACCENT_RED + '55' })
        .onClick(() => {
          this.dialogTitle = '清空回收站';
          this.dialogMessage = '确认清空回收站吗？共 ' + this.deletedTasks().length + ' 个任务，此操作不可恢复！';
          this.onDialogPrimary = () => {
            for (const t of this.deletedTasks()) {
              this.globalState.tasks = this.globalState.tasks.filter(q => q.id !== t.id);
            }
            this.globalState.syncToAppStorage();
          };
          this.confirmDialogController.open();
        })
      } else {
        Row().width(60)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 12 })
  }

  @Builder
  Content() {
    if (this.deletedTasks().length === 0) {
      Column() {
        CleanCard({ cardWidth: '88%', paddingSize: 22 }) {
          Column() {
            Text('🗑️')
              .fontSize(36)
              .fontColor(AppTheme.BRAND_PURPLE)
              .opacity(0.5)
            Text('回收站为空')
              .fontSize(14)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 10 })
            Text('删除的任务会暂时保留在这里，24 小时之后将自动彻底删除')
              .fontSize(11)
              .fontColor(AppTheme.TEXT_MUTED)
              .textAlign(TextAlign.Center)
              .margin({ top: 8 })
              .maxLines(2)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else {
      List({ space: 12 }) {
        ForEach(this.deletedTasks(), (task: Quest) => {
          ListItem() {
            this.RecycleItem(task)
          }
        }, (t: Quest) => t.id)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .padding({ left: 14, right: 14, top: 8 })
    }
  }

  @Builder
  RecycleItem(task: Quest) {
    Column() {
      Row() {
        Column() {
          Text(task.title)
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Row() {
            Text(this.timeLeft(task))
              .fontSize(9)
              .fontColor(AppTheme.ACCENT_RED)
            Text(' 后自动删除')
              .fontSize(9)
              .fontColor(AppTheme.TEXT_MUTED)
              .margin({ left: 4 })
          }
          .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Button() {
          Text('恢复')
            .fontSize(11)
            .fontColor(AppTheme.ACCENT_MINT)
        }
        .height(30)
        .padding({ left: 12, right: 12 })
        .backgroundColor(AppTheme.ACCENT_MINT_DIM)
        .borderRadius(8)
        .border({ width: 1, color: AppTheme.ACCENT_MINT + '44' })
        .margin({ right: 8 })
        .onClick(() => {
          this.globalState.restoreTask(task);
          this.globalState.syncToAppStorage();
        })

        Button() {
          Text('永久删除')
            .fontSize(11)
            .fontColor(AppTheme.ACCENT_RED)
        }
        .height(30)
        .padding({ left: 12, right: 12 })
        .backgroundColor(AppTheme.ACCENT_RED_DIM)
        .borderRadius(8)
        .border({ width: 1, color: AppTheme.ACCENT_RED + '44' })
        .onClick(() => {
          this.dialogTitle = '永久删除';
          this.dialogMessage = '确认永久删除"' + task.title + '"？此操作不可恢复！';
          this.onDialogPrimary = () => {
            this.globalState.tasks = this.globalState.tasks.filter(q => q.id !== task.id);
            this.globalState.syncToAppStorage();
          };
          this.confirmDialogController.open();
        })
      }
      .width('100%')
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .padding(14)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
    .shadow({ radius: 2, color: '#00000006', offsetX: 0, offsetY: 1 })
  }

  private deletedTasks(): Quest[] {
    return this.globalState.tasks.filter(
      (t: Quest) => t.status === QuestStatus.DELETED
    ).sort((a, b) => {
      const aTime = a.deletedAt ? a.deletedAt.getTime() : 0;
      const bTime = b.deletedAt ? b.deletedAt.getTime() : 0;
      return bTime - aTime;
    });
  }

  private timeLeft(task: Quest): string {
    if (!task.deletedAt) return '未知';
    const elapsed = Date.now() - task.deletedAt.getTime();
    const remaining = 24 * 60 * 60 * 1000 - elapsed;
    if (remaining <= 0) return '已过期';
    const hours = Math.floor(remaining / (60 * 60 * 1000));
    const minutes = Math.floor((remaining % (60 * 60 * 1000)) / (60 * 1000));
    if (hours > 0) return hours + '小时' + (minutes > 0 ? minutes + '分' : '');
    return minutes + '分钟';
  }
}
