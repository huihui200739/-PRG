/**
 * Design Token 体系 — 浅色活力风 + 多层次强调色
 * v6.0 桥接层：所有 Token 委托到 DesignTokens，保证现有页面编译不报错。
 * 后续组件统一阶段逐页切换后删除本文件。
 */

import { Colors, Radius, FontSize, Spacing, Shadow, Duration } from './DesignTokens';

export class AppTheme {
  // ─── 背景色 ───
  static readonly BG_PRIMARY: string = Colors.PAGE_BG;
  static readonly BG_SECONDARY: string = Colors.SURFACE_BG;
  static readonly BG_CARD: string = Colors.SURFACE_BG;

  static readonly BG_COSMIC_START: string = Colors.PAGE_BG;
  static readonly BG_COSMIC_END: string = Colors.SURFACE_BG;

  static readonly HOME_BG_START: string = Colors.PAGE_BG;
  static readonly HOME_BG_END: string = Colors.SURFACE_BG;

  // ─── 品牌色 ───
  static readonly BRAND_PURPLE: string = Colors.BRAND_PRIMARY;
  static readonly BRAND_PURPLE_DIM: string = Colors.BRAND_PRIMARY_DIM;
  static readonly BRAND_INDIGO: string = Colors.BRAND_SECONDARY;
  static readonly BRAND_INDIGO_DIM: string = Colors.BRAND_SECONDARY_DIM;

  // ─── 功能强调色 ───
  static readonly ACCENT_MINT: string = Colors.HEAL;
  static readonly ACCENT_MINT_DIM: string = Colors.HEAL_DIM;
  static readonly ACCENT_AMBER: string = Colors.REWARD;
  static readonly ACCENT_AMBER_DIM: string = Colors.REWARD_DIM;
  static readonly ACCENT_RED: string = Colors.DANGER;
  static readonly ACCENT_RED_DIM: string = Colors.DANGER_DIM;
  static readonly ACCENT_PINK: string = Colors.CHARM;
  static readonly ACCENT_PINK_DIM: string = Colors.CHARM_DIM;

  // ─── 兼容旧引用 ───
  static readonly BRAND_TEAL: string = Colors.HEAL;
  static readonly BRAND_TEAL_DIM: string = Colors.HEAL_DIM;
  static readonly ACCENT_GREEN: string = Colors.HEAL;
  static readonly ACCENT_CYAN: string = Colors.BRAND_SECONDARY;
  static readonly ACCENT_CYAN_DIM: string = Colors.BRAND_SECONDARY_DIM;
  static readonly ACCENT_PURPLE: string = Colors.BRAND_PRIMARY;
  static readonly ACCENT_PURPLE_DIM: string = Colors.BRAND_PRIMARY_DIM;
  static readonly ACCENT_BLUE: string = Colors.BRAND_PRIMARY;
  static readonly ACCENT_BLUE_DIM: string = Colors.BRAND_PRIMARY_DIM;
  static readonly BG_DEEP: string = Colors.PAGE_BG;

  // ─── 卡片 ───
  static readonly CARD_SHADOW: string = '0 4px 12px rgba(124,90,232,0.05)';
  static readonly CARD_BORDER: string = Colors.BORDER;

  static readonly GLASS_DARK: string = Colors.SURFACE_BG;
  static readonly GLASS_DARK_MEDIUM: string = '#F8FAFC';
  static readonly GLASS_LIGHT: string = Colors.SURFACE_BG;
  static readonly GLASS_BORDER: string = Colors.BORDER;
  static readonly GLASS_BORDER_LIGHT: string = Colors.BORDER;

  // ─── 文字色 ───
  static readonly TEXT_PRIMARY: string = Colors.TEXT_PRIMARY;
  static readonly TEXT_SECONDARY: string = Colors.TEXT_SECONDARY;
  static readonly TEXT_MUTED: string = Colors.TEXT_MUTED;
  static readonly TEXT_DIM: string = Colors.TEXT_DISABLED;

  static readonly LIGHT_TEXT: string = Colors.TEXT_PRIMARY;
  static readonly LIGHT_TEXT_SEC: string = Colors.TEXT_SECONDARY;
  static readonly LIGHT_TEXT_MUTED: string = Colors.TEXT_MUTED;

  // ─── 渐变 ───
  static readonly GRADIENT_TAB_START: string = Colors.GRADIENT_BRAND_START;
  static readonly GRADIENT_TAB_END: string = Colors.GRADIENT_BRAND_END;
  static readonly GRADIENT_FAB_START: string = Colors.GRADIENT_BRAND_START;
  static readonly GRADIENT_FAB_END: string = Colors.GRADIENT_BRAND_END;

  // ─── 阴影 ───
  static readonly SHADOW_SOFT: string = '#00000008';

  // ─── 圆角与间距（保持旧值兼容）───
  static readonly RADIUS_SM: number = Radius.SM;
  static readonly RADIUS_MD: number = 12;
  static readonly RADIUS_LG: number = Radius.MD;
  static readonly RADIUS_XL: number = Radius.LG;
  static readonly SPACE_PAGE: number = Spacing.LG;

  // ── 方法委托 ──
  static statBarColor(stat: string): string {
    return Colors.statColor(stat);
  }

  static tagColor(tag: string): string {
    return Colors.tagColor(tag);
  }

  static tagBg(tag: string): string {
    return Colors.tagBg(tag);
  }
}
