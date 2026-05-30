/**
 * 快速新建任务 · 全屏模糊 + 线条麦克风波纹 + 赛博胶囊
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestStatus, HabitType } from '../model/TaskModel';
import { TagEngine } from '../engine/TagEngine';
import { AppTheme } from '../common/constants/AppTheme';
import { CyberCapsule, GlassCard } from '../components/base/UiPrimitives';

@Preview
@Component
export struct QuickAddModal {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State inputText: string = '';
  @State isVoiceMode: boolean = true;
  @State isListening: boolean = false;
  @State selectedHabitType: number = 0;
  @State ring1: number = 1;
  @State ring2: number = 1;
  @State ring3: number = 1;
  @State recentItems: string[] = [];
  onClose?: () => void;

  private tagEngine: TagEngine = TagEngine.getInstance();
  private batchItems: string[] = [];

  aboutToAppear(): void {
    this.ring1 = 1.18;
    this.ring2 = 1.12;
    this.ring3 = 1.06;
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000040')
        .backdropBlur(40)
        .onClick(() => this.onClose?.())

      GlassCard({ variant: 'dark', cardWidth: '92%', paddingSize: 22, blurAmount: 32 }) {
        Column() {
          Row() {
            Text('快速新建')
              .fontSize(13)
              .fontColor(AppTheme.TEXT_MUTED)
              .fontWeight(FontWeight.Bold)
              .layoutWeight(1)
            Button() {
              Text('\u2715').fontSize(14).fontColor(AppTheme.TEXT_DIM)
            }
            .width(30)
            .height(30)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(15)
            .onClick(() => this.onClose?.())
          }
          .width('100%')

          Row() {
            Text('\u270F\uFE0F').fontSize(14).fontColor(AppTheme.BRAND_PURPLE)
            TextInput({ placeholder: '下一个任务是什么？', text: this.inputText })
              .placeholderColor(AppTheme.TEXT_DIM)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .backgroundColor(Color.Transparent)
              .layoutWeight(1)
              .caretColor(AppTheme.BRAND_PURPLE)
              .onChange((v: string) => {
                this.inputText = v;
              })
              .onSubmit(() => {
                const lines = this.inputText.split(/\r?\n/).filter((l: string) => l.trim());
                if (lines.length > 1) {
                  this.batchCreate();
                } else {
                  this.save();
                }
              })
          }
          .width('100%')
          .height(46)
          .padding({ left: 12, right: 12 })
          .margin({ top: 16 })
          .backgroundColor(AppTheme.BG_PRIMARY)
          .borderRadius(12)
          .border({ width: 1, color: AppTheme.CARD_BORDER })

          Row() {
            CyberCapsule({ label: '今天', accentColor: AppTheme.BRAND_PURPLE, onTap: () => { this.inputText = '今天 '; } })
            CyberCapsule({ label: '任务', accentColor: AppTheme.BRAND_INDIGO, onTap: () => {} })
            CyberCapsule({ label: '加班', accentColor: AppTheme.ACCENT_RED, onTap: () => { this.inputText = '加班'; } })
          }
          .margin({ top: 10 })

          Row() {
            this.HabitTypeBtn('+ 正向', 0, AppTheme.ACCENT_MINT)
            this.HabitTypeBtn('- 负向', 1, AppTheme.ACCENT_RED)
            this.HabitTypeBtn('± 双向', 2, AppTheme.BRAND_INDIGO)
          }
          .margin({ top: 8 })

          if (this.isVoiceMode) {
            this.MicRipple()
          }

          Text('AI 建议')
            .fontSize(9)
            .fontColor(AppTheme.TEXT_DIM)
            .alignSelf(ItemAlign.Start)
            .margin({ top: 16, bottom: 8 })

          Row() {
            this.Suggest('复习高数')
            this.Suggest('健身房锻炼')
            this.Suggest('规划周末')
          }

          if (this.recentItems.length > 0) {
            Column() {
              Text('最近保存')
                .fontSize(9)
                .fontColor(AppTheme.TEXT_DIM)
                .alignSelf(ItemAlign.Start)
                .margin({ top: 14, bottom: 6 })
              Row() {
                ForEach(this.recentItems, (item: string, idx: number) => {
                  Text((idx + 1) + '. ' + item)
                    .fontSize(10)
                    .fontColor(AppTheme.ACCENT_MINT)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor(AppTheme.BG_PRIMARY)
                    .borderRadius(8)
                    .border({ width: 1, color: AppTheme.ACCENT_MINT + '33' })
                    .margin({ right: 8 })
                }, (item: string) => item)
              }
            }
            .width('100%')
          }

          if (this.batchCount() > 1) {
            Row() {
              Button('单条保存')
                .fontSize(11)
                .fontColor(AppTheme.TEXT_MUTED)
                .layoutWeight(1)
                .height(42)
                .backgroundColor(AppTheme.BG_PRIMARY)
                .borderRadius(12)
                .onClick(() => this.save())
              Button('保存全部(' + this.batchCount() + ')')
                .fontSize(13)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
                .layoutWeight(2)
                .height(42)
                .margin({ left: 10 })
                .linearGradient({
                  direction: GradientDirection.Right,
                  colors: [[AppTheme.BRAND_INDIGO, 0], [AppTheme.ACCENT_AMBER, 1]]
                })
                .borderRadius(12)
                .shadow({ radius: 16, color: '#F59E0B30', offsetX: 0, offsetY: 4 })
                .onClick(() => this.batchCreate())
            }
            .width('100%')
            .margin({ top: 18 })
          } else {
            Row() {
              Button('键盘输入')
                .fontSize(11)
                .fontColor(AppTheme.TEXT_MUTED)
                .layoutWeight(1)
                .height(42)
                .backgroundColor(AppTheme.BG_PRIMARY)
                .borderRadius(12)
                .onClick(() => {
                  this.isVoiceMode = false;
                })
              Button('保存任务')
                .fontSize(13)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
                .layoutWeight(2)
                .height(42)
                .margin({ left: 10 })
                .linearGradient({
                  direction: GradientDirection.Right,
                  colors: [[AppTheme.GRADIENT_FAB_START, 0], [AppTheme.GRADIENT_FAB_END, 1]]
                })
                .borderRadius(12)
                .shadow({ radius: 16, color: '#7C5AE820', offsetX: 0, offsetY: 4 })
                .onClick(() => this.save())
            }
            .width('100%')
            .margin({ top: 18 })
          }
        }
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
  }

  @Builder
  MicRipple() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(130)
          .height(130)
          .fill(Color.Transparent)
          .stroke('#7C5AE820')
          .strokeWidth(1)
          .scale({ x: this.ring1, y: this.ring1 })
          .animation({ duration: 2000, iterations: -1, playMode: PlayMode.Alternate, curve: Curve.EaseOut })
        Circle()
          .width(100)
          .height(100)
          .fill(Color.Transparent)
          .stroke('#7C5AE835')
          .strokeWidth(1)
          .scale({ x: this.ring2, y: this.ring2 })
          .animation({ duration: 1800, iterations: -1, playMode: PlayMode.Alternate, curve: Curve.EaseOut })
        Circle()
          .width(72)
          .height(72)
          .fill('#7C5AE808')
          .stroke(AppTheme.BRAND_PURPLE)
          .strokeWidth(1.5)
          .scale({ x: this.ring3, y: this.ring3 })
          .animation({ duration: 1600, iterations: -1, playMode: PlayMode.Alternate, curve: Curve.EaseOut })

        Column() {
          Column()
            .width(4)
            .height(14)
            .backgroundColor(AppTheme.BRAND_PURPLE)
            .borderRadius(2)
          Row() {
            Column().width(4).height(8).backgroundColor(AppTheme.BRAND_PURPLE).borderRadius(2)
            Column().width(4).height(8).backgroundColor(AppTheme.BRAND_PURPLE).borderRadius(2).margin({ left: 5 })
          }
          .margin({ top: 4 })
          Column()
            .width(10)
            .height(4)
            .backgroundColor(AppTheme.BRAND_PURPLE)
            .borderRadius(2)
            .margin({ top: 4 })
        }
        .opacity(this.isListening ? 1 : 0.85)
      }
      .width(130)
      .height(130)
      .margin({ top: 16 })
      .onClick(() => {
        this.isListening = !this.isListening;
      })

      Text(this.isListening ? '聆听中...' : '点击说话')
        .fontSize(10)
        .fontColor(AppTheme.TEXT_MUTED)
        .margin({ top: 8 })

      Stack() {
        this.Orb('智力 +5', AppTheme.ACCENT_MINT, -68, -12)
        this.Orb('活力 +3', AppTheme.ACCENT_RED, 68, -12)
        this.Orb('专注 +2', AppTheme.BRAND_PURPLE, -58, 42)
        this.Orb('幸运 +1', AppTheme.BRAND_INDIGO, 58, 42)
      }
      .width('100%')
      .height(88)
    }
  }

  @Builder
  Orb(label: string, orbColor: string, x: number, y: number) {
    Text(label)
      .fontSize(9)
      .fontColor(orbColor)
      .padding({ left: 7, right: 7, top: 4, bottom: 4 })
      .backgroundColor(AppTheme.BG_PRIMARY)
      .borderRadius(8)
      .border({ width: 1, color: `${orbColor}44` })
      .position({ x: '50%', y: '50%' })
      .translate({ x, y })
  }

  @Builder
  Suggest(text: string) {
    Button() {
      Text(text).fontSize(10).fontColor(AppTheme.TEXT_SECONDARY)
    }
    .height(30)
    .padding({ left: 12, right: 12 })
    .backgroundColor(AppTheme.BG_PRIMARY)
    .borderRadius(14)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
    .margin({ right: 8 })
    .onClick(() => {
      this.inputText = text;
    })
  }

  @Builder
  HabitTypeBtn(label: string, index: number, btnColor: string) {
    Button() {
      Text(label)
        .fontSize(10)
        .fontColor(this.selectedHabitType === index ? Color.White : btnColor)
        .fontWeight(this.selectedHabitType === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .height(26)
    .padding({ left: 10, right: 10 })
    .backgroundColor(this.selectedHabitType === index ? btnColor : AppTheme.BG_PRIMARY)
    .borderRadius(13)
    .border({ width: 1, color: `${btnColor}55` })
    .margin({ right: 6 })
    .onClick(() => {
      this.selectedHabitType = index;
    })
  }

  private batchCount(): number {
    return this.inputText.split(/\r?\n/).filter((l: string) => l.trim()).length;
  }

  private async save(): Promise<void> {
    if (!this.inputText.trim()) {
      return;
    }
    const r = await this.tagEngine.analyze(this.inputText, false);
    const q = new Quest();
    q.id = this.uuid();
    q.title = this.inputText.trim();
    q.category = r.suggestedCategory;
    q.attributeTags = r.attributeTags;
    q.priority = r.priority;
    q.xpReward = q.estimateXp();
    q.status = QuestStatus.TODO;
    q.createdAt = new Date();
    q.sortOrder = this.globalState.tasks.length;
    q.habitType = this.selectedHabitType === 1 ? HabitType.NEGATIVE :
      this.selectedHabitType === 2 ? HabitType.BIDIRECTIONAL : HabitType.POSITIVE;
    if (q.habitType === HabitType.NEGATIVE) {
      q.xpReward = 0;
    }
    this.globalState.tasks.push(q);
    this.globalState.syncToAppStorage();

    this.recentItems.unshift(this.inputText.trim());
    if (this.recentItems.length > 3) this.recentItems = this.recentItems.slice(0, 3);

    this.inputText = '';
  }

  private async batchCreate(): Promise<void> {
    const lines = this.inputText.split(/\r?\n/).filter((l: string) => l.trim());
    if (lines.length <= 1) return;
    for (const line of lines) {
      const r = await this.tagEngine.analyze(line, false);
      const q = new Quest();
      q.id = this.uuid();
      q.title = line.trim();
      q.category = r.suggestedCategory;
      q.attributeTags = r.attributeTags;
      q.priority = r.priority;
      q.xpReward = q.estimateXp();
      q.status = QuestStatus.TODO;
      q.createdAt = new Date();
      q.sortOrder = this.globalState.tasks.length;
      q.habitType = this.selectedHabitType === 1 ? HabitType.NEGATIVE :
        this.selectedHabitType === 2 ? HabitType.BIDIRECTIONAL : HabitType.POSITIVE;
      if (q.habitType === HabitType.NEGATIVE) {
        q.xpReward = 0;
      }
      this.globalState.tasks.push(q);
    }
    this.globalState.syncToAppStorage();
    this.recentItems.unshift(lines.length + '条任务');
    if (this.recentItems.length > 3) this.recentItems = this.recentItems.slice(0, 3);
    this.inputText = '';
    this.batchItems = [];
  }

  private uuid(): string {
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c: string): string => {
      const r: number = Math.random() * 16 | 0;
      return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
    });
  }
}
