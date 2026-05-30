/**
 * Service Widget — 桌面万能卡片
 */

import { GlobalState } from '../../entry/src/main/ets/viewmodel/GlobalState';
import { Quest, QuestStatus, Priority } from '../../entry/src/main/ets/model/TaskModel';
import { PetMood } from '../../entry/src/main/ets/model/PetModel';

const CARD_WIDTH = 4;
const CARD_HEIGHT = 2;

@Entry
@Component
struct DeskCard {
  @LocalStorageProp('taskList') taskList: string = '[]';
  @LocalStorageProp('petMood') petMood: number = 50;
  @LocalStorageProp('petName') petName: string = '露米娜';
  @LocalStorageProp('reputation') reputation: number = 100;
  @LocalStorageProp('dailyStreak') dailyStreak: number = 0;
  @State isRefreshing: boolean = false;
  @State slashEffect: boolean = false;

  build() {
    Stack() {
      Row() {
        // ====== 左侧：宠物状态 ======
        Column() {
          Stack() {
            Text(this.getPetEmoji())
              .fontSize(36)
              .scale({
                x: this.isRefreshing ? 1.1 : 1,
                y: this.isRefreshing ? 1.1 : 1
              })
              .animation({
                duration: 300,
                curve: Curve.EaseInOut
              })

            Circle()
              .width(60)
              .height(60)
              .fill(Color.Transparent)
              .strokeWidth(2)
              .stroke(this.getMoodColor())
              .opacity(0.6)
          }

          Text(this.petName)
            .fontSize(11)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 4 })

          Text(this.getMoodText())
            .fontSize(9)
            .fontColor(this.getMoodColor())
            .margin({ top: 2 })

          if (this.dailyStreak >= 3) {
            Text(`🔥 ${this.dailyStreak}天`)
              .fontSize(9)
              .fontColor('#4ECDC4')
              .margin({ top: 2 })
          }

          if (this.reputation < 60) {
            Text(`⚠️ 信誉:${this.reputation}`)
              .fontSize(9)
              .fontColor('#FF4444')
              .margin({ top: 2 })
          }
        }
        .width('28%')
        .justifyContent(FlexAlign.Center)
        .padding(8)

        Divider()
          .vertical(true)
          .strokeWidth(1)
          .color('#FFFFFF15')
          .height('85%')
          .margin({ left: 4, right: 4 })

        // ====== 右侧：优先任务列表 ======
        Column() {
          Text('📋 待办')
            .fontSize(10)
            .fontColor('#8899AA')
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .textAlign(TextAlign.Start)
            .margin({ bottom: 6 })

          List() {
            ForEach(this.getParsedTasks().slice(0, 4), (task: Quest, index: number) => {
              ListItem() {
                Row() {
                  Checkbox()
                    .select(task.status === QuestStatus.DONE)
                    .selectedColor('#7C5AE8')
                    .width(18)
                    .height(18)
                    .onChange((value: boolean) => {
                      if (value) {
                        this.onTaskComplete(task);
                      }
                    })

                  Column() {
                    Text(task.title)
                      .fontSize(10)
                      .fontColor(task.priority === Priority.HELL ? '#FF4444' :
                                  task.priority === Priority.HIGH ? '#FF8888' : '#CCD6E0')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .decoration({
                        type: task.status === QuestStatus.DONE ?
                          TextDecorationType.LineThrough : TextDecorationType.None
                      })

                    if (task.deadline) {
                      Text(this.formatDeadline(task.deadline))
                        .fontSize(8)
                        .fontColor(task.isOverdue() ? '#FF4444' : '#6B7280')
                        .margin({ top: 1 })
                    }
                  }
                  .margin({ left: 8 })
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding({ top: 4, bottom: 4 })
                .gesture(
                  TapGesture()
                    .onAction(() => {
                      if (task.isOverdue()) {
                        this.launchBossBattle(task.id);
                      }
                    })
                )
              }
            }, (task: Quest) => task.id)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .divider({ strokeWidth: 0 })
        }
        .width('65%')
        .padding({ top: 8, bottom: 8 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#0D1B2A')
      .borderRadius(16)
      .border({ width: 1, color: '#FFFFFF10' })

      if (this.slashEffect) {
        Column() {
          Text('⚔️')
            .fontSize(48)
            .scale({ x: 1.5, y: 1.5 })
            .opacity(0)
            .animation({
              duration: 500,
              curve: Curve.EaseOut
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }

  private onTaskComplete(task: Quest): void {
    this.isRefreshing = true;
    this.slashEffect = true;
    setTimeout(() => {
      this.slashEffect = false;
      this.isRefreshing = false;
    }, 600);
    task.status = QuestStatus.DONE;
    task.completedAt = new Date();
    postCardAction(this, {
      action: 'message',
      params: {
        type: 'task_completed',
        taskId: task.id
      }
    });
  }

  private launchBossBattle(taskId: string): void {
    postCardAction(this, {
      action: 'router',
      params: {
        uri: 'pages/Index',
        params: {
          redirectPage: 'BossBattle',
          taskId: taskId
        }
      }
    });
  }

  private getParsedTasks(): Quest[] {
    try {
      return JSON.parse(this.taskList) as Quest[];
    } catch {
      return [];
    }
  }

  private getPetEmoji(): string {
    if (this.petMood >= 70) return '🦊';
    if (this.petMood >= 40) return '🐺';
    return '💤';
  }

  private getMoodColor(): string {
    if (this.petMood >= 70) return '#51CF66';
    if (this.petMood >= 40) return '#4ECDC4';
    return '#FF6B6B';
  }

  private getMoodText(): string {
    if (this.petMood >= 70) return '😊 开心';
    if (this.petMood >= 40) return '😐 普通';
    return '😢 伤心';
  }

  private formatDeadline(date: Date): string {
    const d = new Date(date);
    return `${d.getMonth() + 1}/${d.getDate()}`;
  }
}
