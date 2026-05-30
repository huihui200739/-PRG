/**
 * UI 基元 — 浅色活力风 + CleanCard + 泛光指示标
 * v5.0: 全面浅色翻新，GlassCard → CleanCard
 */

import { AppTheme } from '../../common/constants/AppTheme';

@Component
export struct CosmicBackdrop {
  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[AppTheme.BG_PRIMARY, 0], [AppTheme.BG_SECONDARY, 0.55], [AppTheme.BG_PRIMARY, 1]]
        })

      ForEach([8, 22, 38, 55, 71, 85, 15, 33, 48, 62, 78, 92], (x: number, i: number) => {
        Circle()
          .width(2)
          .height(2)
          .fill(i % 3 === 0 ? AppTheme.BRAND_PURPLE : AppTheme.BRAND_INDIGO)
          .opacity(0.06 + (i % 5) * 0.02)
          .position({ x: `${x}%`, y: `${(i * 19 + 7) % 88}%` })
      }, (_: number, i: number) => `cosmic_star_${i}`)
    }
    .width('100%')
    .height('100%')
  }
}

@Component
export struct HomeBackdrop {
  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[AppTheme.BG_PRIMARY, 0], ['#FFFFFF', 0.5], [AppTheme.BG_PRIMARY, 1]]
        })
      // 极淡紫色径向光晕
      Circle()
        .width(300)
        .height(300)
        .radialGradient({
          center: ['50%', '50%'],
          radius: '50%',
          colors: [['rgba(124, 90, 232, 0.04)', 0.0], ['rgba(124, 90, 232, 0.01)', 0.6], ['rgba(255,255,255,0)', 1.0]]
        })
        .position({ x: '50%', y: '15%' })
        .translate({ x: '-50%' })
      // 极淡薄荷径向光晕
      Circle()
        .width(200)
        .height(200)
        .radialGradient({
          center: ['50%', '50%'],
          radius: '50%',
          colors: [['rgba(6, 214, 160, 0.03)', 0.0], ['rgba(6, 214, 160, 0.01)', 0.5], ['rgba(255,255,255,0)', 1.0]]
        })
        .position({ x: '70%', y: '25%' })
    }
    .width('100%')
    .height('100%')
  }
}

@Component
export struct HeroSilhouette {
  @State private glow: number = 0.92;

  aboutToAppear(): void {
    this.glow = 1.05;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Circle()
        .width(200)
        .height(200)
        .fill('#7C5AE808')
      Circle()
        .width(140)
        .height(140)
        .fill('#06D6A008')
        .margin({ top: 20 })

      Column() {
        Circle()
          .width(52)
          .height(52)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [[AppTheme.BRAND_PURPLE, 0], [AppTheme.BRAND_INDIGO, 1]]
          })
          .shadow({ radius: 12, color: '#7C5AE820', offsetX: 0, offsetY: 4 })

        Column()
          .width(72)
          .height(88)
          .borderRadius({ topLeft: 36, topRight: 36, bottomLeft: 12, bottomRight: 12 })
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [['#7C5AE8', 0], ['#8B7CF0', 0.6], ['#E8ECF4', 1]]
          })
          .margin({ top: -8 })
          .shadow({ radius: 16, color: '#00000008', offsetX: 0, offsetY: 6 })

        Row() {
          Column()
            .width(28)
            .height(56)
            .borderRadius(14)
            .linearGradient({
              direction: GradientDirection.Bottom,
              colors: [['#7C5AE860', 0], ['#6366F130', 1]]
            })
            .rotate({ angle: 18 })
          Column()
            .width(28)
            .height(56)
            .borderRadius(14)
            .linearGradient({
              direction: GradientDirection.Bottom,
              colors: [['#7C5AE860', 0], ['#6366F130', 1]]
            })
            .rotate({ angle: -18 })
        }
        .margin({ top: -72 })
        .justifyContent(FlexAlign.SpaceBetween)
        .width(120)
      }
      .scale({ x: this.glow, y: this.glow })
      .animation({
        duration: 3000,
        curve: Curve.EaseInOut,
        iterations: -1,
        playMode: PlayMode.Alternate
      })
    }
    .width('100%')
    .height(300)
  }
}

// ─── CleanCard: GlassCard 替换 ───
@Component
export struct CleanCard {
  @BuilderParam content: () => void = this.defaultContent;
  cardWidth: string | number = '100%';
  paddingSize: number = 16;

  @Builder
  defaultContent() {
  }

  build() {
    Column() {
      this.content()
    }
    .width(this.cardWidth)
    .padding(this.paddingSize)
    .backgroundColor('#FFFFFF')
    .borderRadius(AppTheme.RADIUS_LG)
    .border({ width: 1, color: AppTheme.CARD_BORDER })
    .shadow({
      radius: 6,
      color: '#00000008',
      offsetX: 0,
      offsetY: 2
    })
  }
}

// ─── 向后兼容 GlassCard（内部桥接到 CleanCard）───
@Component
export struct GlassCard {
  @BuilderParam content: () => void = this.defaultContent;
  variant?: string;
  cardWidth: string | number = '100%';
  paddingSize: number = 16;
  blurAmount?: number;

  @Builder
  defaultContent() {
  }

  build() {
    CleanCard({ cardWidth: this.cardWidth, paddingSize: this.paddingSize }) {
      this.content()
    }
  }
}

@Component
export struct CyberCapsule {
  label: string = '';
  accentColor: string = AppTheme.BRAND_INDIGO;
  onTap?: () => void;

  build() {
    Button() {
      Text(this.label)
        .fontSize(11)
        .fontColor(this.accentColor)
        .fontWeight(FontWeight.Medium)
    }
    .height(30)
    .padding({ left: 12, right: 12 })
    .backgroundColor(AppTheme.GLASS_DARK)
    .borderRadius(15)
    .border({ width: 1, color: `${this.accentColor}55` })
    .onClick(() => this.onTap?.())
  }
}

@Component
export struct GlowStars {
  filled: number = 3;
  max: number = 5;

  build() {
    Row() {
      ForEach([0, 1, 2, 3, 4], (i: number) => {
        Text(i < this.filled ? '★' : '☆')
          .fontSize(11)
          .fontColor(i < this.filled ? AppTheme.ACCENT_AMBER : AppTheme.TEXT_DIM)
          .margin({ right: 2 })
      }, (i: number) => `star_${i}`)
    }
  }
}

@Component
export struct GlowPriorityBadge {
  score: string = '4';
  build() {
    Column() {
      Text('优先级')
        .fontSize(7)
        .fontColor(AppTheme.TEXT_MUTED)
      Text(this.score)
        .fontSize(18)
        .fontColor(AppTheme.BRAND_INDIGO)
        .fontWeight(FontWeight.Bold)
    }
    .alignItems(HorizontalAlign.Center)
  }
}

@Component
export struct TrophyGlyph {
  variant: number = 0;

  build() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        // 玻璃球体
        Circle()
          .width(26)
          .height(26)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: this.sphereColors()
          })
          .border({ width: 1, color: `${this.highlightColor()}55` })
          .shadow({ radius: 8, color: this.glowColor(), offsetX: 0, offsetY: 0 })

        // 高光点
        Circle()
          .width(6)
          .height(6)
          .fill('#FFFFFF80')
          .position({ x: 8, y: 6 })
      }
      .margin({ top: -6 })

      // 杯颈
      Column()
        .width(6)
        .height(8)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[this.bodyColor(), 0], [this.highlightColor(), 1]]
        })
        .borderRadius(1)

      // 梯形基座
      Column()
        .width(36)
        .height(14)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[this.highlightColor(), 0], [this.bodyColor(), 1]]
        })
        .borderRadius({ topLeft: 6, topRight: 6, bottomLeft: 3, bottomRight: 3 })
        .border({ width: 1, color: `${this.highlightColor()}44` })

      // 基座底部横条
      Column()
        .width(24)
        .height(4)
        .backgroundColor(this.highlightColor())
        .borderRadius(1)
        .opacity(0.5)
        .margin({ top: -1 })

      // 稀有度标签
      Text(this.rarityLabel())
        .fontSize(7)
        .fontColor(this.highlightColor())
        .fontWeight(FontWeight.Bold)
        .margin({ top: 2 })
    }
    .width(52)
    .height(82)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.End)
  }

  private rarityLabel(): string {
    const labels = ['B', 'S', 'G', 'P'];
    return labels[this.variant % labels.length];
  }

  private bodyColor(): string {
    const colors = ['#CD7F32', '#94A3B8', '#F59E0B', '#7C5AE8'];
    return colors[this.variant % colors.length];
  }

  private highlightColor(): string {
    const colors = ['#E8B870', '#CBD5E1', '#FCD34D', '#A78BFA'];
    return colors[this.variant % colors.length];
  }

  private glowColor(): string {
    const colors = ['#CD7F3230', '#94A3B830', '#F59E0B30', '#7C5AE830'];
    return colors[this.variant % colors.length];
  }

  private sphereColors(): Array<[string, number]> {
    const palettes: Array<Array<[string, number]>> = [
      [['#FFFFFF', 0], ['#E8B870', 0.3], ['#CD7F32', 1]],
      [['#FFFFFF', 0], ['#E2E8F0', 0.3], ['#94A3B8', 1]],
      [['#FFFFFF', 0], ['#FDE68A', 0.3], ['#F59E0B', 1]],
      [['#FFFFFF', 0], ['#C4B5FD', 0.3], ['#7C5AE8', 1]]
    ];
    return palettes[this.variant % palettes.length];
  }
}
