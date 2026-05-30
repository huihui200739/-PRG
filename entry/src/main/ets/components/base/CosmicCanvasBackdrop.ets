/**
 * CosmicCanvasBackdrop - 浅色星空粒子背景
 * v5.0: 浅色主题，淡色漂浮微点
 */

import { AppTheme } from '../../common/constants/AppTheme';

interface StarParticle {
  x: number;
  y: number;
  vx: number;
  vy: number;
  radius: number;
  opacity: number;
  baseOpacity: number;
  color: string;
  twinkleSpeed: number;
  twinklePhase: number;
}

@Component
export struct CosmicCanvasBackdrop {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private particles: StarParticle[] = [];
  private animTimer: number = 0;
  private canvasWidth: number = 0;
  private canvasHeight: number = 0;
  @State private tick: number = 0;

  aboutToAppear(): void {
    this.initParticles();
    this.startAnimation();
  }

  aboutToDisappear(): void {
    if (this.animTimer) {
      clearInterval(this.animTimer);
    }
  }

  private initParticles(): void {
    const colors: string[] = [AppTheme.BRAND_PURPLE, AppTheme.BRAND_INDIGO, '#06D6A0', '#F59E0B', '#EC4899'];
    this.particles = [];
    for (let i: number = 0; i < 25; i++) {
      this.particles.push({
        x: Math.random() * 400,
        y: Math.random() * 800,
        vx: (Math.random() - 0.5) * 0.25,
        vy: (Math.random() - 0.5) * 0.15 - 0.08,
        radius: Math.random() * 2 + 0.5,
        opacity: 0.04 + Math.random() * 0.12,
        baseOpacity: 0.04 + Math.random() * 0.12,
        color: colors[Math.floor(Math.random() * colors.length)],
        twinkleSpeed: 0.01 + Math.random() * 0.04,
        twinklePhase: Math.random() * Math.PI * 2
      });
    }
  }

  private startAnimation(): void {
    const loop: () => void = () => {
      this.draw();
      this.tick++;
    };
    this.animTimer = setInterval(loop, 16);
  }

  private draw(): void {
    const ctx: CanvasRenderingContext2D = this.context;
    const w: number = this.canvasWidth || 400;
    const h: number = this.canvasHeight || 800;

    ctx.clearRect(0, 0, w, h);

    for (const p of this.particles) {
      p.x += p.vx;
      p.y += p.vy;

      if (p.x < -10) p.x = w + 10;
      if (p.x > w + 10) p.x = -10;
      if (p.y < -10) p.y = h + 10;
      if (p.y > h + 10) p.y = -10;

      const twinkle: number = Math.sin(this.tick * p.twinkleSpeed + p.twinklePhase);
      const alpha: number = p.baseOpacity + twinkle * 0.06;

      ctx.beginPath();
      ctx.arc(p.x, p.y, p.radius, 0, Math.PI * 2);
      ctx.fillStyle = p.color;
      ctx.globalAlpha = Math.max(0.01, Math.min(0.25, alpha));
      ctx.fill();

      if (p.radius > 1.5) {
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.radius * 2.5, 0, Math.PI * 2);
        ctx.globalAlpha = Math.max(0.005, Math.min(0.06, alpha * 0.3));
        ctx.fill();
      }
    }

    ctx.globalAlpha = 1;
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[AppTheme.BG_PRIMARY, 0], [AppTheme.BG_SECONDARY, 0.55], [AppTheme.BG_PRIMARY, 1]]
        })

      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onReady(() => {
        })
        .onAreaChange((oldArea: Area, newArea: Area) => {
          this.canvasWidth = newArea.width as number;
          this.canvasHeight = newArea.height as number;
        })
    }
    .width('100%')
    .height('100%')
  }
}
