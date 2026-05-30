/**
 * AiCoreOrb v3.0 — 世界符号
 * 44px，内嵌 Hero Card 右上角。
 * 纯球体 rgba 渐变 + 1px 玻璃边 + 超慢旋转。
 * 无 glow / 无 shadow / 无 blur。
 */

import { Colors, Duration } from '../../common/constants/DesignTokens';

@Component
export struct AiCoreOrb {
  onTap: () => void = () => {};
  @State private ringRotate: number = 0;
  @State private pressed: boolean = false;

  aboutToAppear(): void { this.ringRotate = 360; }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // 极淡能量环
      Circle().width(52).height(52)
        .fill('none').stroke('rgba(124,90,232,0.04)').strokeWidth(1)
        .rotate({ angle: this.ringRotate, centerX: '50%', centerY: '50%' })
        .animation({ duration: 16000, curve: Curve.Linear, iterations: -1 })

      // 纯球体
      Circle().width(36).height(36)
        .radialGradient({
          center: ['40%', '35%'], radius: '55%',
          colors: [['rgba(255,255,255,0.50)', 0], ['rgba(124,90,232,0.10)', 0.6], ['rgba(124,90,232,0.03)', 1]]
        })
        .border({ width: 1, color: 'rgba(255,255,255,0.40)' })
        .opacity(0.82)

      // 微光点
      Circle().width(5).height(5)
        .fill('rgba(255,255,255,0.50)')
        .position({ x: 10, y: 8 })
    }
    .width(52).height(52)
    .scale({ x: this.pressed ? 0.94 : 1, y: this.pressed ? 0.94 : 1 })
    .animation({ duration: Duration.FAST, curve: Curve.EaseOut })
    .onClick(() => { this.onTap?.(); })
    .onTouch((e: TouchEvent) => { this.pressed = e.type === TouchType.Down; })
  }
}
