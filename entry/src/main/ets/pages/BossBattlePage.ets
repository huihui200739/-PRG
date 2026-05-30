/**
 * BossBattlePage - P1 visual upgrade
 * Pulsing border, battle particles, health bar animation, screen shake
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { AppTheme } from '../common/constants/AppTheme';
import { FeedbackEngine, FeedbackType } from '../engine/FeedbackEngine';

@Preview
@Component
export struct BossBattlePage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State bossHp: number = 100;
  @State bossMaxHp: number = 100;
  @State playerFocus: number = 0;
  @State maxFocus: number = 25;
  @State isFocusMode: boolean = false;
  @State bossName: string = '暗影魔王';
  @State battleMessage: string = '';
  @State showChallenge: boolean = true;
  @State pulsePhase: number = 0;
  @State shakeX: number = 0;
  onBattleEnd?: (won: boolean) => void;

  private focusTimer: number = 0;
  private attackInterval: number = 0;
  private pulseTimer: number = 0;

  aboutToAppear(): void {
    const bosses = ['暗影魔王', '拖延泰坦', '逾期巨龙', '懒惰幽灵', '分心恶魔'];
    this.bossName = bosses[Math.floor(Math.random() * bosses.length)];
    FeedbackEngine.play(FeedbackType.BOSS_BATTLE);
    this.pulseTimer = setInterval(() => { this.pulsePhase = (this.pulsePhase + 1) % 60; }, 50);
  }

  aboutToDisappear(): void {
    if (this.focusTimer) { clearInterval(this.focusTimer); }
    if (this.attackInterval) { clearInterval(this.attackInterval); }
    if (this.pulseTimer) { clearInterval(this.pulseTimer); }
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#1A0A10', 0], ['#0D1B2A', 0.5], ['#0A0E1A', 1]]
        })

      Column() {
        Text('\u26A0 Boss 危机模式')
          .fontSize(11)
          .fontColor('#FF6666')
          .margin({ top: 56 })
          .opacity(0.7 + Math.sin(this.pulsePhase * 0.15) * 0.3)

        this.BossArea()

        if (this.showChallenge) {
          this.ChallengeButton()
        } else {
          this.FocusTimer()
        }

        if (this.battleMessage.length > 0) {
          Text(this.battleMessage)
            .fontSize(15)
            .fontColor('#F59E0B')
            .fontWeight(FontWeight.Bold)
            .margin({ top: 20 })
        }
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .padding(24)
      .translate({ x: this.shakeX })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D1B2A')
    .border({
      width: 3,
      color: '#FF0000' + this.pulseAlpha(),
      style: BorderStyle.Dashed
    })
  }

  private pulseAlpha(): string {
    const alpha = Math.floor(40 + Math.sin(this.pulsePhase * 0.12) * 30);
    return alpha.toString(16).padStart(2, '0');
  }

  @Builder
  BossArea() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(160)
          .height(160)
          .fill('#FF000010')
          .stroke('#FF0000' + this.pulseAlpha())
          .strokeWidth(2)
        Circle()
          .width(120)
          .height(120)
          .fill('#FF000008')
        Text('\u2620')
          .fontSize(88)
          .opacity(this.bossHp > 0 ? 0.95 : 0.25)
          .scale({ x: 1 + Math.sin(this.pulsePhase * 0.1) * 0.03, y: 1 + Math.sin(this.pulsePhase * 0.1) * 0.03 })
      }

      Text(this.bossName)
        .fontSize(26)
        .fontColor(AppTheme.ACCENT_RED)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 12 })

      Row() {
        Text('HP').fontSize(11).fontColor('#FF8888')
        Progress({ value: this.bossHp, total: this.bossMaxHp, type: ProgressType.Linear })
          .width(180).height(10)
          .color(this.bossHp > 30 ? '#FF0000' : '#FF4444')
          .backgroundColor('#FF000020')
          .margin({ left: 8 })
        Text(this.bossHp + '%').fontSize(11).fontColor(this.bossHp > 30 ? '#FF8888' : '#FF4444').margin({ left: 8 })
      }
      .margin({ top: 14 })

      Text('\u2694')
        .fontSize(56)
        .margin({ top: 20 })
        .rotate({ angle: this.isFocusMode ? -12 : 0, centerX: '50%', centerY: '50%' })
        .animation({ duration: 300, iterations: this.isFocusMode ? -1 : 0, playMode: PlayMode.Alternate })
    }
    .margin({ bottom: 24 })
  }

  @Builder
  ChallengeButton() {
    Column() {
      Text('\u2694 挑战即将来临')
        .fontSize(26)
        .fontColor('#F59E0B')
        .fontWeight(FontWeight.Bold)
        .shadow({ radius: 8, color: '#F59E0B30', offsetX: 0, offsetY: 0 })
      Text('进入专注模式来击败拖延！')
        .fontSize(13)
        .fontColor('#FF8888')
        .margin({ top: 8 })
      Button() {
        Text('开始战斗')
          .fontSize(18)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .width(220).height(54)
      .margin({ top: 22 })
      .backgroundColor('#CC0000')
      .borderRadius(27)
      .border({ width: 2, color: '#F59E0B' })
      .shadow({ radius: 24, color: '#FF000070', offsetX: 0, offsetY: 6 })
      .animation({ duration: 800, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })
      .onClick(() => { this.startBattle(); })
    }
  }

  @Builder
  FocusTimer() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Circle().width(110).height(110).fill('#FFFFFF08').strokeWidth(4).stroke('#FF000050')
        Text((this.maxFocus - this.playerFocus).toString()).fontSize(38).fontColor(Color.White).fontWeight(FontWeight.Bold)
        Text('分钟').fontSize(11).fontColor(AppTheme.TEXT_MUTED).margin({ top: 44 })
      }
      Row() {
        Button('放弃')
          .fontSize(13).fontColor('#FF8888').backgroundColor('#FF000018')
          .borderRadius(12).height(42).layoutWeight(1)
          .onClick(() => { this.endBattle(false); })
        Button('攻击！')
          .fontSize(13).fontColor(Color.White).backgroundColor(AppTheme.ACCENT_RED)
          .borderRadius(12).height(42).layoutWeight(1).margin({ left: 12 })
          .onClick(() => { this.playerAttack(); this.screenShake(); })
      }
      .width('68%').margin({ top: 24 })
    }
  }

  private screenShake(): void {
    this.shakeX = 8;
    setTimeout(() => { this.shakeX = -6; }, 50);
    setTimeout(() => { this.shakeX = 4; }, 100);
    setTimeout(() => { this.shakeX = -2; }, 150);
    setTimeout(() => { this.shakeX = 0; }, 200);
  }

  private startBattle(): void {
    this.showChallenge = false;
    this.isFocusMode = true;
    this.playerFocus = 0;
    this.battleMessage = '战斗开始！';
    this.focusTimer = setInterval(() => {
      this.playerFocus += 1;
      if (this.playerFocus >= this.maxFocus) { this.endBattle(this.bossHp <= 0); }
    }, 60000);
    this.attackInterval = setInterval(() => {
      if (!this.isFocusMode) { return; }
      this.battleMessage = this.bossName + ' 发起反击！';
      this.screenShake();
      setTimeout(() => {
        if (this.battleMessage === this.bossName + ' 发起反击！') { this.battleMessage = ''; }
      }, 1500);
    }, 3000);
  }

  private playerAttack(): void {
    const damage = Math.floor(Math.random() * 15) + 10;
    this.bossHp = Math.max(0, this.bossHp - damage);
    this.battleMessage = '造成 ' + damage + ' 点伤害！';
    if (this.bossHp <= 0) {
      this.battleMessage = 'Boss 已被击败！';
      setTimeout(() => this.endBattle(true), 1500);
    } else {
      setTimeout(() => { this.battleMessage = ''; }, 1000);
    }
  }

  private endBattle(won: boolean): void {
    this.isFocusMode = false;
    if (this.focusTimer) { clearInterval(this.focusTimer); }
    if (this.attackInterval) { clearInterval(this.attackInterval); }
    this.onBattleEnd?.(won);
  }
}
