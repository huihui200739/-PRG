/**
 * BaseButton v3.0 — 标准按钮
 * v9.0: lg size height 52, padding +4
 */

import { Colors, Radius, FontSize, FontWeight, Spacing, Duration } from '../../common/constants/DesignTokens';

@Component
export struct BaseButton {
  @Prop label: string = '';
  @Prop variant: 'primary' | 'secondary' | 'outline' | 'ghost' = 'primary';
  @Prop buttonSize: 'sm' | 'md' | 'lg' = 'md';
  @Prop disabled: boolean = false;
  @Prop loading: boolean = false;
  @Prop fullWidth: boolean = true;
  onTap: () => void = () => {};
  @BuilderParam icon?: () => void;

  private h(): number { switch (this.buttonSize) { case 'sm': return 32; case 'lg': return 52; default: return 40; } }
  private f(): number { switch (this.buttonSize) { case 'sm': return FontSize.SMALL; case 'lg': return FontSize.BODY_LG; default: return FontSize.BODY; } }
  private p(): number { switch (this.buttonSize) { case 'sm': return Spacing.SM; case 'lg': return Spacing.LG + 4; default: return Spacing.MD; } }

  private bg(pressed: boolean): string {
    if (this.disabled) return Colors.TEXT_DISABLED;
    switch (this.variant) {
      case 'primary': return pressed ? Colors.BRAND_PRIMARY_DIM : Colors.BRAND_PRIMARY;
      case 'secondary': return pressed ? Colors.BRAND_SECONDARY_DIM : Colors.BRAND_SECONDARY;
      case 'outline': case 'ghost': return 'transparent';
      default: return Colors.BRAND_PRIMARY;
    }
  }

  private fg(): string {
    if (this.disabled) return Colors.SURFACE_BG;
    switch (this.variant) {
      case 'primary': case 'secondary': return Colors.SURFACE_BG;
      case 'outline': return Colors.BRAND_PRIMARY;
      case 'ghost': return Colors.BRAND_PRIMARY;
      default: return Colors.SURFACE_BG;
    }
  }

  private bd(): BorderOptions | undefined {
    if (this.variant === 'outline') {
      return { width: 1, color: this.disabled ? Colors.TEXT_DISABLED : Colors.BRAND_PRIMARY, style: BorderStyle.Solid };
    }
    return undefined;
  }

  build() {
    Button() {
      Row() {
        if (this.loading) { LoadingProgress().width(16).height(16).color(this.fg()) }
        if (this.icon && !this.loading) { this.icon() }
        if (this.label) {
          Text(this.label).fontSize(this.f()).fontColor(this.fg()).fontWeight(this.buttonSize === 'lg' ? 600 : FontWeight.SEMI_BOLD)
            .margin({ left: (this.icon && !this.loading) ? Spacing.XS : 0 })
        }
      }.justifyContent(FlexAlign.Center).width('100%')
    }
    .width(this.fullWidth ? '100%' : undefined).height(this.h())
    .padding({ left: this.p(), right: this.p() })
    .backgroundColor(this.bg(false)).borderRadius(Radius.XL).border(this.bd())
    .enabled(!this.disabled && !this.loading)
    .onClick(() => { this.onTap?.(); })
    .stateStyles({
      pressed: {
        .backgroundColor(this.bg(true))
        .scale({ x: 0.96, y: 0.96 })
      },
      disabled: {
        .opacity(0.4)
      }
    })
    .animation({ duration: Duration.FAST, curve: Curve.EaseOut })
  }
}
