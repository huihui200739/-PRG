/**
 * Service Widget 桌面万能卡片
 * 功能定位：4x4 桌面卡片组件
 * 左侧宠物状态，右侧 3-4 个优先任务
 * 核心交互：
 *   - 勾选完成：勾选框 -> 后台同步 -> 卡片刷新
 *   - 点击逾期：点击红色逾期任务 -> 启动进入 Boss 战
 * 动效方案：ArkUI 属性动画为主
 * 体积 < 20KB
 */

import { GlobalState } from '../../viewmodel/GlobalState';
import { Quest, QuestStatus, Priority } from '../../model/TaskModel';
import { PetMood } from '../../model/PetModel';

let storage = new LocalStorage();
@Entry(storage)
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
        // ====== 左侧宠物状态 ======
        Column() {
          Stack() {
            Text(this.getPetEmoji())
              .fontSize(36)
              .scale({
                x: this.isRefreshing ? 1.1 : 1,
                y: this.isRefreshing ? 1.1 : 1
              })
              .animation({ duration: 300, curve: Curve.EaseInOut })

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
              .fontColor('#06D6A0')
              .margin({ top: 2 })
          }
          if (this.reputation < 60) {
            Text(`⚠️ 声誉:${this.reputation}`)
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

        // ====== 右侧优先任务列表 ======
        Column() {
          Text('📋 待办')
            .fontSize(10)
            .fontColor('#8899AA')
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .textAlign(TextAlign.Start)
            .margin({ bottom: 6 })

          List() {
            ForEach(this.getParsedTasks().slice(0, 4), (task: Quest) => {
              ListItem() {
                Row() {
                  Checkbox()
                    .select(task.status === QuestStatus.DONE)
                    .selectedColor('#4A9EFF')
                    .width(18)
                    .height(18)
                    .onChange((value: boolean) => {
                      if (value) this.onTaskComplete(task);
                    })

                  Column() {
                    Text(task.title)
                      .fontSize(10)
                      .fontColor(task.priority === Priority.HELL ? '#FF4444' :
                                  task.priority === Priority.HIGH ? '#FF8888' : '#CCD6E0')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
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
                .onClick(() => {
                  if (task.isOverdue()) this.launchBossBattle(task.id);
                })
              }
            }, (task: Quest) => task.id)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
        .width('65%')
        .padding({ top: 8, bottom: 8 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F0F2F8')
      .borderRadius(16)
      .border({ width: 1, color: '#FFFFFF10' })

      if (this.slashEffect) {
        Text('💥')
          .fontSize(48)
          .scale({ x: 1.5, y: 1.5 })
          .opacity(0)
      }
    }
    .width('100%')
    .height('100%')
  }

  private onTaskComplete(task: Quest): void {
    this.isRefreshing = true;
    this.slashEffect = true;
    // 服务卡片不支持 setTimeout，使用动画完成后重置状态
    // 动画会在 600ms 后自动结束
    task.status = QuestStatus.DONE;
    task.completedAt = new Date();
    postCardAction(this, {
      action: 'message',
      params: { type: 'task_completed', taskId: task.id }
    });
    // 立即重置动画状态
    this.slashEffect = false;
    this.isRefreshing = false;
  }

  private launchBossBattle(taskId: string): void {
    postCardAction(this, {
      action: 'router',
      params: {
        uri: 'pages/Index',
        params: { redirectPage: 'BossBattle', taskId: taskId }
      }
    });
  }

  private getParsedTasks(): Quest[] {
    try { return JSON.parse(this.taskList) as Quest[]; }
    catch (err) { return []; }
  }

  private getPetEmoji(): string {
    if (this.petMood >= 70) return '🐱';
    if (this.petMood >= 40) return '🐶';
    return '🙁';
  }

  private getMoodColor(): string {
    if (this.petMood >= 70) return '#51CF66';
    if (this.petMood >= 40) return '#06D6A0';
    return '#FF6B6B';
  }

  private getMoodText(): string {
    if (this.petMood >= 70) return '😊 开心';
    if (this.petMood >= 40) return '😐 平静';
    return '😔 沮丧';
  }

  private formatDeadline(date: Date): string {
    const d = new Date(date);
    return `${d.getMonth() + 1}/${d.getDate()}`;
  }
}

