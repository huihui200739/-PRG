/**
 * WorldStateEngine — 世界状态驱动引擎
 * 以产品世界观语言驱动 UI。系统语言，非 AI 助手。
 */

export interface WorldState {
  worldTone: 'dawn' | 'zenith' | 'dusk' | 'night';
  focusLevel: number;
  ambientMood: 'focused' | 'creative' | 'restorative';
}

export class WorldStateEngine {
  static getCurrent(): WorldState {
    const h = new Date().getHours();
    if (h >= 6 && h < 12) return { worldTone: 'dawn', focusLevel: 85, ambientMood: 'focused' };
    if (h >= 12 && h < 17) return { worldTone: 'zenith', focusLevel: 70, ambientMood: 'focused' };
    if (h >= 17 && h < 21) return { worldTone: 'dusk', focusLevel: 55, ambientMood: 'creative' };
    return { worldTone: 'night', focusLevel: 40, ambientMood: 'restorative' };
  }

  static statusLabel(w: WorldState): string {
    switch (w.ambientMood) {
      case 'focused': return 'DEEP FOCUS ZONE';
      case 'creative': return 'CREATIVE FLOW';
      case 'restorative': return 'RECOVERY MODE';
    }
  }

  static subtext(w: WorldState, streak: number): string {
    if (w.focusLevel >= 70 && streak >= 3) return `FOCUS STABILITY ↑ · ${streak} 天`;
    if (streak >= 3) return `连续专注：${streak} 天`;
    return '今日世界状态：平稳';
  }

  static insight(w: WorldState, streak: number): string {
    if (streak >= 7 && w.focusLevel > 60) return `MAIN QUEST STABILITY ↑`;
    if (streak >= 3) return `FOCUS WINDOW ACTIVE`;
    if (w.ambientMood === 'focused') return `DEEP FOCUS ZONE`;
    if (w.ambientMood === 'creative') return `CREATIVE FLOW`;
    return `RECOVERY MODE`;
  }
}
