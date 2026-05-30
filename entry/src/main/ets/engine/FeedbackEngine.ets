/**
 * 微交互反馈引擎 — 8 种核心交互的动效 + 触觉规范
 * v4.1 统一游戏化即时反馈体验
 */

export enum FeedbackType {
  TASK_COMPLETE = 1,
  LEVEL_UP = 2,
  HP_DAMAGE = 3,
  DAILY_CHECKIN = 4,
  QUICK_ADD_OPEN = 5,
  TAB_SWITCH = 6,
  NEGATIVE_HABIT = 7,
  BOSS_BATTLE = 8
}

interface FeedbackSpec {
  name: string;
  duration: number;
  curve: Curve;
  haptic: 'none' | 'light' | 'medium' | 'heavy';
  description: string;
}

export class FeedbackEngine {
  private static specs: Map<FeedbackType, FeedbackSpec> = new Map<FeedbackType, FeedbackSpec>();

  static {
    const s: (type: FeedbackType, spec: FeedbackSpec) => void =
      (t: FeedbackType, sp: FeedbackSpec) => FeedbackEngine.specs.set(t, sp);
    s(FeedbackType.TASK_COMPLETE, {
      name: 'Task Complete',
      duration: 400,
      curve: Curve.EaseOut,
      haptic: 'light',
      description: '缩放弹跳 + 绿色光晕扩散'
    } as FeedbackSpec);
    s(FeedbackType.LEVEL_UP, {
      name: 'Level Up',
      duration: 1200,
      curve: Curve.EaseInOut,
      haptic: 'heavy',
      description: '全屏紫色闪烁 + 缩放脉冲(×3)'
    } as FeedbackSpec);
    s(FeedbackType.HP_DAMAGE, {
      name: 'HP Damage',
      duration: 300,
      curve: Curve.Sharp,
      haptic: 'medium',
      description: '水平抖动(3次) + 红色边缘闪烁'
    } as FeedbackSpec);
    s(FeedbackType.DAILY_CHECKIN, {
      name: 'Daily Check-in',
      duration: 800,
      curve: Curve.EaseOut,
      haptic: 'light',
      description: '金色粒子从顶部飘落'
    } as FeedbackSpec);
    s(FeedbackType.QUICK_ADD_OPEN, {
      name: 'Quick Add Open',
      duration: 250,
      curve: Curve.EaseOut,
      haptic: 'none',
      description: '底部滑入 + 背景模糊加深'
    } as FeedbackSpec);
    s(FeedbackType.TAB_SWITCH, {
      name: 'Tab Switch',
      duration: 200,
      curve: Curve.EaseInOut,
      haptic: 'none',
      description: '图标弹跳 + 颜色渐变过渡'
    } as FeedbackSpec);
    s(FeedbackType.NEGATIVE_HABIT, {
      name: 'Negative Habit',
      duration: 400,
      curve: Curve.Sharp,
      haptic: 'medium',
      description: '红色脉冲(×1) + HP 条闪红'
    } as FeedbackSpec);
    s(FeedbackType.BOSS_BATTLE, {
      name: 'Boss Battle',
      duration: 500,
      curve: Curve.EaseIn,
      haptic: 'heavy',
      description: '全屏缩放暗入 + 边框闪烁'
    } as FeedbackSpec);
  }

  static getSpec(type: FeedbackType): FeedbackSpec | undefined {
    return FeedbackEngine.specs.get(type);
  }

  static getDuration(type: FeedbackType): number {
    return FeedbackEngine.specs.get(type)?.duration ?? 300;
  }

  static getCurve(type: FeedbackType): Curve {
    return FeedbackEngine.specs.get(type)?.curve ?? Curve.EaseOut;
  }

  static getHaptic(type: FeedbackType): string {
    return FeedbackEngine.specs.get(type)?.haptic ?? 'none';
  }

  static play(type: FeedbackType): void {
    const spec = FeedbackEngine.specs.get(type);
    if (!spec) return;

    if (spec.haptic !== 'none') {
      FeedbackEngine.vibrate(spec.haptic);
    }
  }

  private static vibrate(intensity: string): void {
    try {
    } catch (_e) {
    }
  }
}
