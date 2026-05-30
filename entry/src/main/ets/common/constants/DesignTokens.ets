/**
 * 人生RPG — Design Token 体系 v6.1
 * 轻科技 + 治愈感 + RPG成长
 * 所有 Token 使用 static readonly，全局可直接引用，禁止硬编码颜色。
 */

export class Colors {
  // ── 背景层 ──
  static readonly PAGE_BG: string = '#F2F3F8';
  static readonly SURFACE_BG: string = '#FFFFFF';

  // ── 品牌层 ──
  static readonly BRAND_PRIMARY: string = '#7C5AE8';
  static readonly BRAND_PRIMARY_DIM: string = '#7C5AE81A';
  static readonly BRAND_SECONDARY: string = '#6366F1';
  static readonly BRAND_SECONDARY_DIM: string = '#6366F11A';

  // ── 功能色（RPG 语义）──
  static readonly HEAL: string = '#10B981';
  static readonly HEAL_DIM: string = '#10B9811A';
  static readonly REWARD: string = '#F59E0B';
  static readonly REWARD_DIM: string = '#F59E0B1A';
  static readonly DANGER: string = '#EF4444';
  static readonly DANGER_DIM: string = '#EF44441A';
  static readonly CHARM: string = '#EC4899';
  static readonly CHARM_DIM: string = '#EC48991A';

  // ── 六维属性色 ──
  static readonly STAT_INT: string = Colors.BRAND_SECONDARY;
  static readonly STAT_STR: string = Colors.DANGER;
  static readonly STAT_VIT: string = Colors.HEAL;
  static readonly STAT_SOC: string = Colors.CHARM;
  static readonly STAT_LUK: string = Colors.REWARD;
  static readonly STAT_FOC: string = Colors.BRAND_PRIMARY;

  /** 根据属性名返回对应颜色 */
  static statColor(stat: string): string {
    const map: Record<string, string> = {
      '智力': Colors.STAT_INT, 'INT': Colors.STAT_INT,
      '体力': Colors.STAT_STR, 'STR': Colors.STAT_STR,
      '活力': Colors.STAT_VIT, 'VIT': Colors.STAT_VIT,
      '社交': Colors.STAT_SOC, 'SOC': Colors.STAT_SOC,
      '幸运': Colors.STAT_LUK, 'LUK': Colors.STAT_LUK,
      '专注': Colors.STAT_FOC, 'FOC': Colors.STAT_FOC,
    };
    return map[stat] ?? Colors.BRAND_PRIMARY;
  }

  /** 根据标签名返回对应颜色 */
  static tagColor(tag: string): string {
    const map: Record<string, string> = {
      '学习': Colors.STAT_INT, 'STUDY': Colors.STAT_INT,
      '健身': Colors.STAT_STR, 'FITNESS': Colors.STAT_STR,
      '工作': Colors.REWARD, 'WORK': Colors.REWARD,
      '生活': Colors.HEAL, 'LIFE': Colors.HEAL,
      '创意': Colors.BRAND_PRIMARY, 'CREATIVE': Colors.BRAND_PRIMARY,
      '社交': Colors.STAT_SOC, 'SOCIAL': Colors.STAT_SOC,
      '专注': Colors.STAT_FOC,
      '幸运': Colors.STAT_LUK,
    };
    return map[tag] ?? Colors.TEXT_MUTED;
  }

  /** tagColor 的透明底版本 */
  static tagBg(tag: string): string {
    return `${Colors.tagColor(tag)}1A`;
  }

  // ── 文字层 ──
  static readonly TEXT_PRIMARY: string = '#1E293B';
  static readonly TEXT_SECONDARY: string = '#64748B';
  static readonly TEXT_MUTED: string = '#94A3B8';
  static readonly TEXT_DISABLED: string = '#CBD5E1';

  // ── 边框与分割 ──
  static readonly BORDER: string = '#E2E8F0';
  static readonly DIVIDER: string = '#F1F5F9';

  // ── 渐变预设 ──
  static readonly GRADIENT_BRAND_START: string = Colors.BRAND_PRIMARY;
  static readonly GRADIENT_BRAND_END: string = Colors.BRAND_SECONDARY;
  static readonly GRADIENT_HEAL_START: string = Colors.HEAL;
  static readonly GRADIENT_HEAL_END: string = Colors.BRAND_SECONDARY;
  static readonly GRADIENT_GOLD_START: string = Colors.REWARD;
  static readonly GRADIENT_GOLD_END: string = '#FCD34D';
}

export class Radius {
  /** 标签、徽章 */
  static readonly XS: number = 4;
  /** 小卡片、输入框 */
  static readonly SM: number = 10;
  /** 卡片主圆角 */
  static readonly MD: number = 16;
  /** 大卡片、对话框 */
  static readonly LG: number = 24;
  /** 浮动按钮、胶囊容器 */
  static readonly XL: number = 32;
  /** 头像、圆形元素 */
  static readonly FULL: number = 999;
}

export class FontSize {
  static readonly DISPLAY: number = 28;
  static readonly TITLE1: number = 22;
  static readonly TITLE2: number = 18;
  static readonly BODY_LG: number = 16;
  static readonly BODY: number = 14;
  static readonly CAPTION: number = 12;
  static readonly SMALL: number = 10;
  static readonly TINY: number = 8;
}

export class FontWeight {
  static readonly BOLD: number = 700;
  static readonly SEMI_BOLD: number = 600;
  static readonly MEDIUM: number = 500;
  static readonly REGULAR: number = 400;
}

export class Spacing {
  static readonly XS: number = 4;
  static readonly SM: number = 8;
  static readonly MD: number = 12;
  static readonly LG: number = 16;
  static readonly XL: number = 20;
  static readonly XXL: number = 24;
  static readonly XXXL: number = 32;
}

export class Shadow {
  /** 轻薄卡片 — 微紫底 */
  static readonly SOFT: string = '0 4px 12px rgba(124,90,232,0.05)';
  /** 悬浮卡片 — 漂浮紫 */
  static readonly MEDIUM: string = '0 8px 24px rgba(124,90,232,0.08)';
  /** FAB / 对话框 — 强漂浮 */
  static readonly FLOAT: string = '0 12px 32px rgba(124,90,232,0.12)';
  /** 品牌紫泛光 */
  static readonly GLOW_PURPLE: string = '0 0 24px rgba(124,90,232,0.15)';
  /** 琥珀金泛光 */
  static readonly GLOW_AMBER: string = '0 0 20px rgba(245,158,11,0.18)';
}

export class Duration {
  static readonly INSTANT: number = 100;
  static readonly FAST: number = 200;
  static readonly NORMAL: number = 300;
  static readonly SLOW: number = 500;
  static readonly BREATHING: number = 3000;
}
