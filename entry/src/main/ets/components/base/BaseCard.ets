/**
 * BaseCard v4.0 — 静默空气卡
 * dimmed 模式下：无 border、无 blur、超轻阴影。
 * 非 dimmed（Hero）：保留 blur + 玻璃描边。
 */

import { Colors, Radius, Spacing, Duration } from '../../common/constants/DesignTokens';

interface ShadowParams {
  radius: number;
  color: string;
  offsetY: number;
}

@Component
export struct BaseCard {
  @BuilderParam content: () => void = this.defaultBuilder;
  @Prop cardWidth: string | number = '100%';
  @Prop paddingSize: number = Spacing.MD;
  @Prop shadowLevel: 'none' | 'soft' | 'float' = 'soft';
  @Prop radiusLevel: 'sm' | 'md' | 'lg' = 'md';
  @Prop cardOpacity: number = 0.72;
  @Prop dimmed: boolean = false;
  onTap: () => void = () => {};
  @State private pressed: boolean = false;

  @Builder
  defaultBuilder() {}

  private r(): number {
    switch (this.radiusLevel) { case 'sm': return Radius.SM; case 'lg': return Radius.LG; default: return Radius.MD; }
  }

  private s(): ShadowParams {
    if (this.dimmed) {
      return { radius: 14, color: 'rgba(124,90,232,0.04)', offsetY: 4 } as ShadowParams;
    }
    switch (this.shadowLevel) {
      case 'none': return { radius: 0, color: 'transparent', offsetY: 0 } as ShadowParams;
      case 'float': return { radius: 26, color: 'rgba(124,90,232,0.08)', offsetY: 10 } as ShadowParams;
      default: return { radius: 18, color: 'rgba(124,90,232,0.05)', offsetY: 6 } as ShadowParams;
    }
  }

  build() {
    Column() { this.content() }
    .width(this.cardWidth)
    .padding(this.paddingSize)
    .backgroundColor(`rgba(255,255,255,${this.cardOpacity})`)
    .backdropBlur(this.dimmed ? 0 : 14)
    .borderRadius(this.r())
    .border({ width: this.dimmed ? 0 : 1, color: 'rgba(255,255,255,0.35)' })
    .shadow({ radius: this.s().radius, color: this.s().color, offsetX: 0, offsetY: this.s().offsetY })
    .scale({ x: this.pressed ? 0.98 : 1, y: this.pressed ? 0.98 : 1 })
    .animation({ duration: Duration.FAST, curve: Curve.EaseOut })
    .onClick(() => { this.onTap?.(); })
    .onTouch((e: TouchEvent) => { this.pressed = e.type === TouchType.Down; })
  }
}
