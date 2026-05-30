/**
 * Tab 营地 • 营地背景 + 毛玻璃小卡片网格
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { PetMood } from '../model/PetModel';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { GlassCard } from '../components/base/UiPrimitives';
import { DispatchModal } from './DispatchModal';

@Preview
@Component
export struct CampPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State showResult: boolean = false;
  @State showDispatchModal: boolean = false;
  @State msg: string = '';

  build() {
    Stack() {
      Image($r('app.media.bg_camp'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      Circle()
        .width(140)
        .height(140)
        .fill('#06D6A008')
        .position({ x: '50%', y: '40%' })
        .translate({ x: '-50%' })

      Column() {
        AppTopHeader()

        Row() {
          GlassCard({ variant: 'dark', cardWidth: '56%', paddingSize: 14 }) {
            this.PetPanel()
          }
          Column() {
            this.MenuItem('宠物信息', AppTheme.BRAND_PURPLE)
            this.MenuItem('宠物技能', AppTheme.ACCENT_MINT)
            this.MenuItem('宠物装备', AppTheme.BRAND_INDIGO)
            this.MenuItem('回忆', '#EC4899', true)
          }
          .layoutWeight(1)
          .margin({ left: 8 })
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .padding({ left: 14, right: 14 })

        Blank()

        Row() {
          GlassCard({ variant: 'dark', cardWidth: '48%', paddingSize: 14 }) {
            Column() {
              Text(this.dialogue())
                .fontSize(11)
                .fontColor(AppTheme.TEXT_SECONDARY)
                .textAlign(TextAlign.Center)
              Row() {
                Text(`羁绊 Lv.${this.globalState.pet.bondLevel}`)
                  .fontSize(9)
                  .fontColor(AppTheme.BRAND_INDIGO)
                Progress({
                  value: this.globalState.pet.bondExp,
                  total: 500,
                  type: ProgressType.Linear
                })
                  .width(80)
                  .height(3)
                  .color(AppTheme.BRAND_INDIGO)
                  .backgroundColor('#F1F5F9')
                  .margin({ left: 6 })
              }
              .margin({ top: 10 })
            }
          }

          GlassCard({ variant: 'dark', cardWidth: '48%', paddingSize: 14 }) {
            Column() {
              Text('◆')
                .fontSize(26)
                .fontColor(AppTheme.BRAND_PURPLE)
                .shadow({ radius: 10, color: '#7C5AE815', offsetX: 0, offsetY: 0 })
              Text('外出探险')
                .fontSize(14)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .fontWeight(FontWeight.Bold)
                .margin({ top: 4 })
              Text('开启一段冒险')
                .fontSize(9)
                .fontColor(AppTheme.TEXT_MUTED)
                .margin({ top: 2 })
              Button('出发探索')
                .fontSize(12)
                .fontColor(Color.White)
                .width('100%')
                .height(36)
                .margin({ top: 10 })
                .linearGradient({
                  direction: GradientDirection.Right,
                  colors: [[AppTheme.BRAND_PURPLE, 0], [AppTheme.BRAND_INDIGO, 1]]
                })
                .borderRadius(10)
                .onClick(() => { this.showDispatchModal = true; })
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 14, right: 14 })
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 10 })

        this.BonusGrid()
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: 96 })

      if (this.showResult) {
        GlassCard({ variant: 'dark', cardWidth: '70%', paddingSize: 18 }) {
          Column() {
            Text(this.msg).fontSize(13).fontColor(AppTheme.TEXT_SECONDARY).textAlign(TextAlign.Center)
            Button('好的').margin({ top: 10 }).onClick(() => { this.showResult = false; })
          }
        }
      }

      if (this.showDispatchModal) {
        DispatchModal({ onClose: () => { this.showDispatchModal = false; } })
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  PetPanel() {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Image($r('app.media.pet_fox'))
            .width(44)
            .height(44)
            .borderRadius(22)
            .border({ width: 2, color: this.petBorderColor() })
            .opacity(this.petOpacity())
          Circle()
            .width(52)
            .height(52)
            .fill(this.petGlowColor())
            .opacity(0.3)
            .position({ x: -4, y: -4 })
        }
        Column() {
          Text(this.globalState.pet.name)
            .fontSize(15)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
          Text(`${this.globalState.pet.type} · Lv.${this.globalState.pet.level}`)
            .fontSize(10)
            .fontColor(AppTheme.TEXT_MUTED)
            .margin({ top: 2 })
        }
        .margin({ left: 8 })
        .alignItems(HorizontalAlign.Start)
      }
      this.Bar('心情', this.globalState.pet.mood, this.moodBarColor())
      this.Bar('饱腹', this.globalState.pet.hunger, AppTheme.BRAND_INDIGO)
    }
  }

  private petBorderColor(): string {
    const s = this.globalState.pet.getMoodState();
    if (s === PetMood.HAPPY) return AppTheme.BRAND_INDIGO;
    if (s === PetMood.SAD) return AppTheme.TEXT_MUTED;
    if (s === PetMood.WEAK) return AppTheme.ACCENT_RED;
    return AppTheme.BRAND_PURPLE;
  }

  private petGlowColor(): string {
    const s = this.globalState.pet.getMoodState();
    if (s === PetMood.HAPPY) return `${AppTheme.BRAND_INDIGO}30`;
    if (s === PetMood.SAD) return '#94A3B820';
    if (s === PetMood.WEAK) return '#EF444420';
    return '#7C5AE815';
  }

  private petOpacity(): number {
    const s = this.globalState.pet.getMoodState();
    if (s === PetMood.WEAK) return 0.6;
    return 1;
  }

  private moodBarColor(): string {
    const s = this.globalState.pet.getMoodState();
    if (s === PetMood.HAPPY) return AppTheme.BRAND_INDIGO;
    if (s === PetMood.SAD) return AppTheme.TEXT_MUTED;
    if (s === PetMood.WEAK) return AppTheme.ACCENT_RED;
    return AppTheme.ACCENT_MINT;
  }

  @Builder
  Bar(label: string, v: number, color: string) {
    Row() {
      Text(label).fontSize(9).fontColor(AppTheme.TEXT_DIM).width(52)
      Progress({ value: v, total: 100, type: ProgressType.Linear })
        .layoutWeight(1)
        .height(4)
        .color(color)
        .backgroundColor('#F1F5F9')
      Text(`${v}`)
        .fontSize(8)
        .fontColor(color)
        .margin({ left: 4 })
    }
    .margin({ top: 8 })
  }

  @Builder
  MenuItem(label: string, color: string, dot: boolean = false) {
    Row() {
      Text('●')
        .fontSize(12)
        .fontColor(color)
      Text(label)
        .fontSize(10)
        .fontColor(AppTheme.TEXT_SECONDARY)
        .margin({ left: 4 })
      if (dot) {
        Circle().width(5).height(5).fill(AppTheme.ACCENT_RED).margin({ left: 6 })
      }
    }
    .padding({ left: 10, right: 10, top: 7, bottom: 7 })
    .backgroundColor(AppTheme.BG_PRIMARY)
    .borderRadius(8)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
    .margin({ bottom: 5 })
  }

  @Builder
  BonusGrid() {
    Column() {
      Text('今日加成')
        .fontSize(9)
        .fontColor(AppTheme.TEXT_DIM)
        .alignSelf(ItemAlign.Start)
        .margin({ left: 4, bottom: 8 })

      Row() {
        this.BonusCell('专注', '+15%', AppTheme.BRAND_PURPLE, '◆')
        this.BonusCell('经验', '+10%', AppTheme.BRAND_INDIGO, '✓')
      }
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        this.BonusCell('奖励', '+20%', AppTheme.BRAND_INDIGO, '◆')
        this.BonusCell('羁绊', '+5%', '#EC4899', '♥')
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 14, right: 14 })
  }

  @Builder
  BonusCell(title: string, pct: string, color: string, icon: string) {
    Column() {
      GlassCard({ variant: 'dark', cardWidth: '100%', paddingSize: 10, blurAmount: 16 }) {
        Row() {
          Text(icon)
            .fontSize(14)
            .fontColor(color)
            .shadow({ radius: 6, color: `${color}40`, offsetX: 0, offsetY: 0 })
          Column() {
            Text(title)
              .fontSize(9)
              .fontColor(AppTheme.TEXT_MUTED)
            Text(pct)
              .fontSize(13)
              .fontColor(color)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 2 })
          }
          .margin({ left: 8 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
      }
    }
    .layoutWeight(1)
    .margin({ left: 4, right: 4 })
  }

  private dispatch(): void {
    const ok = this.globalState.dispatchPet(25);
    this.msg = ok ? '宠物外出探险成功！' : '暂时无法外出。';
    this.showResult = true;
    this.globalState.syncToAppStorage();
    setTimeout(() => { this.showResult = false; }, 2200);
  }

  private dialogue(): string {
    const s = this.globalState.pet.getMoodState();
    if (s === PetMood.HAPPY) {
      return '露米娜今天看起来很开心！✨';
    }
    if (s === PetMood.SAD) {
      return '露米娜需要你的陪伴...';
    }
    if (s === PetMood.WEAK) {
      return '⚠️ 需要照顾 - 完成任务来恢复！';
    }
    return '准备好新的冒险了。';
  }
}
