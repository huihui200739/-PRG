/**
 * MotionPresets v3.0 — 精简动效预设
 * v9.0: 只保留 breathing + 入场 + 按钮反馈。
 */

import { Duration } from '../constants/DesignTokens';

export interface MotionAnimParam {
  duration: number;
  curve: Curve | string;
  delay?: number;
  iterations?: number;
  playMode?: PlayMode;
}

export class MotionPresets {
  static pageEnter(delay: number = 0): MotionAnimParam {
    return { duration: 400, curve: Curve.EaseOut, delay } as MotionAnimParam;
  }

  static floatingGlow(range: number = 0.04): MotionAnimParam {
    return { duration: 5000, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate } as MotionAnimParam;
  }

  static slowRotate(): MotionAnimParam {
    return { duration: 16000, curve: Curve.Linear, iterations: -1 } as MotionAnimParam;
  }

  static buttonPress(): MotionAnimParam {
    return { duration: 120, curve: Curve.EaseOut } as MotionAnimParam;
  }
}
