/**
 * DispatchModal - Pet dispatch destination selection + countdown + loot reveal
 * P1: Full pet dispatch flow with 3 destinations
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { AppTheme } from '../common/constants/AppTheme';
import { GlassCard } from '../components/base/UiPrimitives';

interface DispatchDestination {
  id: string;
  name: string;
  description: string;
  icon: string;
  minGold: number;
  maxGold: number;
  fragmentChance: number;
  themeColor: string;
}

@Component
export struct DispatchModal {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State showDestinations: boolean = true;
  @State showCountdown: boolean = false;
  @State showLoot: boolean = false;
  @State selectedDest: DispatchDestination | null = null;
  @State countdownMinutes: number = 25;
  @State countdownSeconds: number = 0;
  @State lootGold: number = 0;
  @State lootFragment: boolean = false;
  @State lootMessage: string = '';
  onClose?: () => void;

  private destinations: DispatchDestination[] = [
    {
      id: 'forest',
      name: '魔法森林',
      description: '充满隐藏宝藏的神秘林地。',
      icon: '\u2728',
      minGold: 50,
      maxGold: 150,
      fragmentChance: 0.4,
      themeColor: AppTheme.ACCENT_MINT
    },
    {
      id: 'ruins',
      name: '废墟矿坑',
      description: '充满稀有矿物和危险的古老洞穴。',
      icon: '\u26cf',
      minGold: 80,
      maxGold: 200,
      fragmentChance: 0.6,
      themeColor: AppTheme.ACCENT_AMBER
    },
    {
      id: 'starport',
      name: '星港',
      description: '交易奇异星际货物的前哨站。',
      icon: '\u2728',
      minGold: 100,
      maxGold: 300,
      fragmentChance: 0.8,
      themeColor: AppTheme.BRAND_PURPLE
    }
  ];

  private countdownTimer: number = 0;

  aboutToDisappear(): void {
    if (this.countdownTimer) {
      clearInterval(this.countdownTimer);
    }
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000040')
        .backdropBlur(30)
        .onClick(() => this.onClose?.())

      if (this.showDestinations) {
        this.DestinationPicker()
      } else if (this.showCountdown) {
        this.CountdownScreen()
      } else if (this.showLoot) {
        this.LootReveal()
      }
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
  }

  @Builder
  DestinationPicker() {
    GlassCard({ variant: 'dark', cardWidth: '90%', paddingSize: 20, blurAmount: 32 }) {
      Column() {
        Text('\u2694 选择目的地')
          .fontSize(16)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .alignSelf(ItemAlign.Start)

        Text('选择派遣宠物前往寻宝的地点。')
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTED)
          .margin({ top: 6, bottom: 16 })
          .alignSelf(ItemAlign.Start)

        ForEach(this.destinations, (dest: DispatchDestination, idx: number) => {
          Column() {
            Row() {
              Text(dest.icon)
                .fontSize(36)
                .width(56)
                .height(56)
                .textAlign(TextAlign.Center)
                .backgroundColor(dest.themeColor + '22')
                .borderRadius(14)
                .border({ width: 1, color: dest.themeColor + '44' })

              Column() {
                Text(dest.name)
                  .fontSize(14)
                  .fontColor(AppTheme.TEXT_PRIMARY)
                  .fontWeight(FontWeight.Bold)
                Text(dest.description)
                  .fontSize(9)
                  .fontColor(AppTheme.TEXT_MUTED)
                  .margin({ top: 2 })
                  .maxLines(2)
                Row() {
                  Text('金币: ' + dest.minGold + '-' + dest.maxGold)
                    .fontSize(9)
                    .fontColor(AppTheme.ACCENT_AMBER)
                  Text('  碎片: ' + Math.floor(dest.fragmentChance * 100) + '%')
                    .fontSize(9)
                    .fontColor(AppTheme.BRAND_PURPLE)
                    .margin({ left: 10 })
                }
                .margin({ top: 4 })
              }
              .layoutWeight(1)
              .margin({ left: 12 })
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(12)
            .border({ width: 1, color: AppTheme.CARD_BORDER })
            .onClick(() => {
              this.selectedDest = dest;
              this.startDispatch();
            })
          }
          .width('100%')
          .margin({ bottom: 10 })
        }, (d: DispatchDestination) => d.id)
      }
      .width('100%')
    }
  }

  @Builder
  CountdownScreen() {
    GlassCard({ variant: 'dark', cardWidth: '80%', paddingSize: 24, blurAmount: 32 }) {
      Column() {
        Text(this.selectedDest?.icon ?? '\u2728')
          .fontSize(48)
        Text(this.selectedDest?.name ?? '')
          .fontSize(16)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 8 })

        Text('宠物正在冒险中...')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_MUTED)
          .margin({ top: 4, bottom: 16 })

        Stack({ alignContent: Alignment.Center }) {
          Circle()
            .width(100)
            .height(100)
            .fill('transparent')
            .stroke(this.selectedDest?.themeColor ?? AppTheme.BRAND_PURPLE)
            .strokeWidth(3)
            .opacity(0.3)
          Text(this.countdownMinutes + ':' + (this.countdownSeconds < 10 ? '0' : '') + this.countdownSeconds)
            .fontSize(26)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
        }
        .margin({ top: 8, bottom: 16 })

        Row() {
          Button('取消')
            .fontSize(12)
            .fontColor(AppTheme.ACCENT_RED)
            .height(36)
            .layoutWeight(1)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(10)
            .onClick(() => {
              clearInterval(this.countdownTimer);
              this.onClose?.();
            })

          Button('提前完成')
            .fontSize(12)
            .fontColor(Color.White)
            .height(36)
            .layoutWeight(2)
            .margin({ left: 10 })
            .backgroundColor(this.selectedDest?.themeColor ?? AppTheme.BRAND_PURPLE)
            .borderRadius(10)
            .onClick(() => {
              this.finishDispatch();
            })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
  }

  @Builder
  LootReveal() {
    GlassCard({ variant: 'dark', cardWidth: '80%', paddingSize: 24, blurAmount: 32 }) {
      Column() {
        Text('\u2606')
          .fontSize(48)
        Text('发现宝藏！')
          .fontSize(18)
          .fontColor(AppTheme.ACCENT_AMBER)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 8 })

        Text(this.lootMessage)
          .fontSize(12)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .textAlign(TextAlign.Center)
          .margin({ top: 4 })

        Row() {
          Text('\u2605')
            .fontSize(20)
          Text(' +' + this.lootGold + ' 金币')
            .fontSize(16)
            .fontColor(AppTheme.ACCENT_AMBER)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 6 })
        }
        .margin({ top: 12 })

        if (this.lootFragment) {
          Row() {
            Text('\u2666')
              .fontSize(18)
              .fontColor(AppTheme.BRAND_PURPLE)
            Text('发现主题碎片！')
              .fontSize(13)
              .fontColor(AppTheme.BRAND_PURPLE)
              .fontWeight(FontWeight.Bold)
              .margin({ left: 6 })
          }
          .margin({ top: 8 })
        }

        Button('收取')
          .fontSize(14)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .height(42)
          .margin({ top: 20 })
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [[AppTheme.BRAND_PURPLE, 0], [AppTheme.ACCENT_AMBER, 1]]
          })
          .borderRadius(12)
          .onClick(() => {
            this.globalState.syncToAppStorage();
            this.onClose?.();
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
  }

  private startDispatch(): void {
    this.showDestinations = false;
    this.showCountdown = true;
    this.countdownMinutes = 25;
    this.countdownSeconds = 0;

    this.countdownTimer = setInterval(() => {
      if (this.countdownSeconds > 0) {
        this.countdownSeconds--;
      } else if (this.countdownMinutes > 0) {
        this.countdownMinutes--;
        this.countdownSeconds = 59;
      } else {
        this.finishDispatch();
      }
    }, 1000);
  }

  private finishDispatch(): void {
    clearInterval(this.countdownTimer);
    this.showCountdown = false;
    this.showLoot = true;

    if (this.selectedDest) {
      const gold = Math.floor(
        this.selectedDest.minGold +
        Math.random() * (this.selectedDest.maxGold - this.selectedDest.minGold)
      );
      this.lootGold = gold;
      this.lootFragment = Math.random() < this.selectedDest.fragmentChance;
      this.lootMessage = '你的宠物从 ' + this.selectedDest.name + ' 凯旋归来！';
      this.globalState.gold += gold;
      if (this.lootFragment) {
        this.globalState.themeFragments += 1;
      }
    }
  }
}
