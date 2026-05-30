/**
 * PerformanceAdaptiveEngine — 性能自适应引擎
 * 三级降级：HIGH / MEDIUM / LOW
 */

export enum PerformanceTier { HIGH = 'high', MEDIUM = 'medium', LOW = 'low' }

export interface PerfLimits {
  maxBlur: number; enableAnimations: boolean;
}

export class PerformanceAdaptiveEngine {
  private static tier: PerformanceTier = PerformanceTier.HIGH;
  private static bg: boolean = false;

  static detect(): PerformanceTier { return PerformanceAdaptiveEngine.tier; }
  static setTier(t: PerformanceTier): void { PerformanceAdaptiveEngine.tier = t; }

  static getLimits(): PerfLimits {
    switch (PerformanceAdaptiveEngine.tier) {
      case PerformanceTier.HIGH: return { maxBlur: 18, enableAnimations: true } as PerfLimits;
      case PerformanceTier.MEDIUM: return { maxBlur: 8, enableAnimations: true } as PerfLimits;
      case PerformanceTier.LOW: return { maxBlur: 0, enableAnimations: false } as PerfLimits;
    }
  }

  static onPageShow(): void { PerformanceAdaptiveEngine.bg = false; }
  static onPageHide(): void { PerformanceAdaptiveEngine.bg = true; }
  static get isActive(): boolean { return !PerformanceAdaptiveEngine.bg; }
}
