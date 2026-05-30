/**
 * HomePage v11.0 — 日系轻RPG UI
 * 页面骨架：城堡背景 → Scroll主内容 → 悬浮底部导航
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestStatus, Priority, HabitType } from '../model/TaskModel';
import { Colors, FontSize, FontWeight, Spacing, Duration } from '../common/constants/DesignTokens';
import { WorldStateEngine, WorldState } from '../common/engine/WorldStateEngine';
import { ConfirmDialog } from '../components/base/ConfirmDialog';

@Preview
@Component
export struct HomePage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State dialogTitle: string = '';
  @State dialogMessage: string = '';
  @State dialogPrimaryText: string = '确认';
  @State dialogSecondaryText: string = '取消';
  private onDialogPrimary: () => void = () => {};
  private onDialogSecondary: () => void = () => {};
  confirmDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: this.dialogTitle, message: this.dialogMessage,
      primaryText: this.dialogPrimaryText, secondaryText: this.dialogSecondaryText,
      onPrimary: this.onDialogPrimary, onSecondary: this.onDialogSecondary
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center,
    customStyle: true
  });

  private worldState: WorldState = WorldStateEngine.getCurrent();

  aboutToAppear(): void {
    this.globalState.dailyCheckin();
  }

  private mainQuest(): Quest | null {
    return this.globalState.tasks
      .filter(t => t.status !== QuestStatus.DONE && t.status !== QuestStatus.DELETED)
      .sort((a, b) => { const o: Record<string, number> = { 'HELL': 0, 'HIGH': 1, 'NORMAL': 2 }; return (o[a.priority] ?? 2) - (o[b.priority] ?? 2); })[0] ?? null;
  }

  private activeQuestCount(): number {
    return this.globalState.tasks.filter(t => t.status !== QuestStatus.DONE && t.status !== QuestStatus.DELETED).length;
  }

  private todayDone(): number {
    return this.globalState.tasks.filter(t => t.status === QuestStatus.DONE).length;
  }

  private todayTotal(): number {
    return this.activeQuestCount() + this.todayDone();
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Image($r('app.media.bg_castle'))
        .width('100%')
        .height(450)
        .objectFit(ImageFit.Cover)

      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            ['rgba(247, 245, 255, 0)', 0.3],
            ['#F7F5FF', 0.6],
            ['#FFFFFF', 1]
          ]
        })

      Scroll() {
        Column({ space: 17 }) {
          Row() {
            Row({ space: 8 }) {
              Circle()
                .width(44).height(44)
                .fill(Color.Transparent)
                .stroke('#7B61FF')
                .strokeWidth(1.5)
                .backgroundImage($r('app.media.avatar_boy'))
                .backgroundImageSize(ImageSize.Cover)
              Column({ space: 2 }) {
                Text('成就者_零')
                  .fontSize(16).fontWeight(600).fontColor('#2B2340')
                Text('Lv.24 · 卓越')
                  .fontSize(11).fontColor('#8E85AA')
              }.alignItems(HorizontalAlign.Start)
            }
            Row({ space: 10 }) {
              Row({ space: 4 }) {
                Text('金币').fontSize(14).fontColor('#8E85AA')
                Text('8620').fontSize(14).fontWeight(600).fontColor('#8E85AA')
              }
              Row({ space: 4 }) {
                Text('连击').fontSize(14).fontColor('#FE5F55')
                Text('128天').fontSize(14).fontWeight(600).fontColor('#FE5F55')
              }
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Stack({ alignContent: Alignment.BottomEnd }) {
            Row() {
              Column({ space: 10 }) {
                Text('完成高质量的产品方案设计')
                  .fontSize(22).fontWeight(800).fontColor('#2B2340')
                  .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).lineHeight(30)
                Row({ space: 8 }) {
                  Text('工作')
                    .fontSize(12).fontColor('#7B61FF')
                    .backgroundColor('rgba(240, 233, 255, 0.8)')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .borderRadius(6)
                  Text('专注')
                    .fontSize(12).fontColor('#7B61FF')
                    .backgroundColor('rgba(240, 233, 255, 0.8)')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .borderRadius(6)
                }
                Blank()
                Text('经验 120  金币 88')
                  .fontSize(14).fontColor('#8E85AA').fontWeight(600).margin({ bottom: 20 })
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start).height('100%')

              Image($r('app.media.icon_badge'))
                .width(110).height(110)
                .objectFit(ImageFit.Contain)
                .margin({ top: -30 })
            }
            .width('100%').height('100%').padding(20)

            Button('开始任务')
              .width(120).height(44)
              .fontSize(16).fontWeight(600).fontColor(Color.White)
              .backgroundColor(Color.Transparent)
              .linearGradient({
                angle: 90,
                colors: [['#B084FF', 0], ['#7B61FF', 1]]
              })
              .shadow({ radius: 16, color: 'rgba(123, 97, 255, 0.3)', offsetX: 0, offsetY: 6 })
              .position({ right: 20, bottom: 20 })
              .onClick(() => {
                const mq = this.mainQuest();
                if (mq) this.handleComplete(mq);
              })
          }
          .width('100%')
          .height(220)
          .backgroundColor('rgba(255, 255, 255, 0.72)')
          .backdropBlur(30)
          .borderRadius(28)
          .shadow({ radius: 24, color: 'rgba(140, 120, 255, 0.08)', offsetX: 0, offsetY: 8 })

          Row({ space: 16 }) {
            Stack({ alignContent: Alignment.Bottom }) {
              Column({ space: 8 }) {
                Row({ space: 6 }) {
                  Text('✨').fontSize(16)
                  Text('AI 今日建议').fontSize(14).fontWeight(600).fontColor('#2B2340')
                }
                Text('你最近在「专注」维度进步很大！今天适合攻克较难的算法题，会有意想不到的收获。')
                  .fontSize(12).fontColor('#8E85AA').lineHeight(18)
                  .maxLines(3).textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%').height('100%')
              .padding({ left: 16, right: 16, top: 16, bottom: 40 })
              .alignItems(HorizontalAlign.Start)

              Image($r('app.media.icon_robot'))
                .width(70).height(70)
                .position({ left: -10, bottom: -10 })

              Button('查看详情')
                .height(28).fontSize(12)
                .fontColor('#7B61FF')
                .backgroundColor('rgba(240, 233, 255, 0.8)')
                .position({ right: 12, bottom: 12 })
            }
            .layoutWeight(1).height(150)
            .backgroundColor('rgba(255, 255, 255, 0.72)')
            .backdropBlur(30).borderRadius(28)
            .shadow({ radius: 24, color: 'rgba(140, 120, 255, 0.08)', offsetX: 0, offsetY: 8 })

            Column({ space: 14 }) {
              Row({ space: 6 }) {
                Text('✨').fontSize(16)
                Text('今日推荐').fontSize(14).fontWeight(600).fontColor('#2B2340')
              }
              Row({ space: 10 }) {
                Column().width(36).height(36).backgroundColor('#F0E9FF').borderRadius(10)
                Column({ space: 4 }) {
                  Text('ACM 算法打卡')
                    .fontSize(13).fontWeight(600).fontColor('#2B2340')
                  Text('智力提升 · 40分钟')
                    .fontSize(11).fontColor('#8E85AA')
                }.alignItems(HorizontalAlign.Start)
              }
              Row({ space: 10 }) {
                Column().width(36).height(36).backgroundColor('#F0E9FF').borderRadius(10)
                Column({ space: 4 }) {
                  Text('鸿蒙架构原理')
                    .fontSize(13).fontWeight(600).fontColor('#2B2340')
                  Text('阅读 · 20分钟')
                    .fontSize(11).fontColor('#8E85AA')
                }.alignItems(HorizontalAlign.Start)
              }
            }
            .layoutWeight(1).height(150).padding(16)
            .alignItems(HorizontalAlign.Start)
            .backgroundColor('rgba(255, 255, 255, 0.72)')
            .backdropBlur(30).borderRadius(28)
            .shadow({ radius: 24, color: 'rgba(140, 120, 255, 0.08)', offsetX: 0, offsetY: 8 })
          }
          .width('100%')

          this.GrowthOverview()

        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 40, bottom: 100 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F5FF')
  }

  @Builder
  GrowthOverview() {
    Column({ space: 12 }) {
      Row() {
        Text('成长概览').fontSize(16).fontWeight(600).fontColor('#2B2340')
        Blank()
        Text('查看详情 >').fontSize(12).fontColor('#7B61FF')
      }
      .width('100%')

      Row() {
        Column() {
          Stack({ alignContent: Alignment.Center }) {
            Circle().width(70).height(70).fill(Color.Transparent).stroke('#F0E9FF').strokeWidth(6)
            Text('64%').fontSize(18).fontWeight(600).fontColor('#B084FF')
          }
          Text('Lv.28').fontSize(14).fontColor('#2B2340').fontWeight(600).margin({ top: 8 })
          Text('新锐冒险者').fontSize(12).fontColor('#7B61FF').margin({ top: 4 })
        }
        .width('35%').padding(16)

        Column() {
          this.RadarChart()
        }
        .width('65%')
      }
      .width('100%')
      .backgroundColor('rgba(255, 255, 255, 0.72)')
      .backdropBlur(30)
      .borderRadius(28)
      .shadow({ radius: 24, color: 'rgba(140, 120, 255, 0.08)', offsetX: 0, offsetY: 8 })
    }
    .width('100%')
  }

  @Builder
  RadarChart() {
    Stack() {
      Polygon()
        .points([[60, 15], [95, 35], [95, 75], [60, 95], [25, 75], [25, 35]])
        .fill(Color.Transparent)
        .stroke('rgba(142, 133, 170, 0.2)')
        .strokeWidth(1)
        .width(100).height(100)

      Polygon()
        .points([[60, 30], [85, 45], [75, 80], [60, 85], [40, 70], [45, 50]])
        .fill('rgba(176, 132, 255, 0.35)')
        .stroke('#7B61FF')
        .strokeWidth(1.5)
        .width(100).height(100)

      Text('智力').fontSize(10).fontColor('#8E85AA').position({ x: 50, y: 0 })
      Text('体力').fontSize(10).fontColor('#8E85AA').position({ x: 100, y: 30 })
      Text('活力').fontSize(10).fontColor('#8E85AA').position({ x: 100, y: 75 })
      Text('专注').fontSize(10).fontColor('#8E85AA').position({ x: 50, y: 100 })
      Text('幸运').fontSize(10).fontColor('#8E85AA').position({ x: 2, y: 75 })
      Text('社交').fontSize(10).fontColor('#8E85AA').position({ x: 2, y: 30 })
    }
    .width(130).height(115)
    .margin({ left: 15, right: 10 })
  }

  @Builder
  InlineTag(label: string) {
    Text(label)
      .fontSize(10).fontColor('#7B61FF')
      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      .backgroundColor('rgba(240, 233, 255, 0.8)')
      .borderRadius(4)
      .margin({ right: 6 })
  }


  private handleComplete(task: Quest): void {
    if (task.habitType === HabitType.NEGATIVE) {
      this.dialogTitle = '记录坏习惯';
      this.dialogMessage = '确认触发"' + task.title + '"的扣血惩罚？';
      this.onDialogPrimary = () => { this.globalState.triggerNegativeHabit(task); };
      this.confirmDialogController.open();
    } else if (task.habitType === HabitType.BIDIRECTIONAL) {
      this.dialogTitle = '双向习惯';
      this.dialogMessage = '今天做得好吗？';
      this.dialogPrimaryText = '做到了';
      this.onDialogPrimary = () => { task.status = QuestStatus.DONE; task.completedAt = new Date(); this.globalState.completeTask(task); };
      this.confirmDialogController.open();
    } else {
      task.status = QuestStatus.DONE;
      task.completedAt = new Date();
      this.globalState.completeTask(task);
    }
  }

  private tagText(tag: string): string {
    const m: Record<string, string> = {
      'STUDY': '学习', 'FITNESS': '健身', 'WORK': '工作',
      'LIFE': '生活', 'CREATIVE': '创意', 'SOCIAL': '社交',
      'FOC': '专注', 'LUK': '幸运'
    };
    return m[tag] ?? '生活';
  }
}
