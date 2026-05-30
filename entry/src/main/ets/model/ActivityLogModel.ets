/**
 * 活动日志实体模型
 * P2: 用于活动时间线和每周战报的数据基础
 */

export enum ActivityType {
  TASK_COMPLETE = "TASK_COMPLETE",
  TASK_UNDO = "TASK_UNDO",
  TASK_CREATE = "TASK_CREATE",
  TASK_DELETE = "TASK_DELETE",
  TASK_SNOOZE = "TASK_SNOOZE",
  LEVEL_UP = "LEVEL_UP",
  BOSS_WIN = "BOSS_WIN",
  BOSS_LOSE = "BOSS_LOSE",
  HABIT_POSITIVE = "HABIT_POSITIVE",
  HABIT_NEGATIVE = "HABIT_NEGATIVE",
  DAILY_CHECKIN = "DAILY_CHECKIN",
  PERFECT_DAY = "PERFECT_DAY",
  PET_DISPATCH = "PET_DISPATCH",
  WEAKNESS_START = "WEAKNESS_START",
  WEAKNESS_END = "WEAKNESS_END",
  REST_DAY_USED = "REST_DAY_USED",
  ACHIEVEMENT_UNLOCK = "ACHIEVEMENT_UNLOCK",
  CAMP_UNLOCK = "CAMP_UNLOCK",
  BOSS_UNLOCK = "BOSS_UNLOCK",
  REWARD_PURCHASE = "REWARD_PURCHASE"
}

export class ActivityLog {
  id: string = "";
  type: ActivityType = ActivityType.TASK_COMPLETE;
  title: string = "";
  detail: string = "";
  xpAmount: number = 0;
  goldAmount: number = 0;
  statKey: string = "";
  statAmount: number = 0;
  taskId: string = "";
  timestamp: Date = new Date();

  static create(
    type: ActivityType,
    title: string,
    detail: string = "",
    xp: number = 0,
    gold: number = 0,
    statKey: string = "",
    statAmount: number = 0,
    taskId: string = ""
  ): ActivityLog {
    const log = new ActivityLog();
    log.id = `act_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;
    log.type = type;
    log.title = title;
    log.detail = detail;
    log.xpAmount = xp;
    log.goldAmount = gold;
    log.statKey = statKey;
    log.statAmount = statAmount;
    log.taskId = taskId;
    log.timestamp = new Date();
    return log;
  }

  get icon(): string {
    switch (this.type) {
      case ActivityType.TASK_COMPLETE: return "\u2705";
      case ActivityType.TASK_UNDO: return "\u21A9\uFE0F";
      case ActivityType.TASK_CREATE: return "\u2795";
      case ActivityType.TASK_DELETE: return "\uD83D\uDDD1\uFE0F";
      case ActivityType.TASK_SNOOZE: return "\u23F0";
      case ActivityType.LEVEL_UP: return "\u2B06\uFE0F";
      case ActivityType.BOSS_WIN: return "\uD83C\uDFC6";
      case ActivityType.BOSS_LOSE: return "\uD83D\uDC80";
      case ActivityType.HABIT_POSITIVE: return "\uD83C\uDF1F";
      case ActivityType.HABIT_NEGATIVE: return "\u26A0\uFE0F";
      case ActivityType.DAILY_CHECKIN: return "\uD83D\uDCC5";
      case ActivityType.PERFECT_DAY: return "\uD83D\uDC8E";
      case ActivityType.PET_DISPATCH: return "\uD83D\uDC3E";
      case ActivityType.WEAKNESS_START: return "\uD83D\uDC94";
      case ActivityType.WEAKNESS_END: return "\uD83D\uDCAA";
      case ActivityType.REST_DAY_USED: return "\uD83D\uDECC";
      case ActivityType.ACHIEVEMENT_UNLOCK: return "\uD83C\uDFC5";
      case ActivityType.CAMP_UNLOCK: return "\uD83C\uDF2A\uFE0F";
      case ActivityType.BOSS_UNLOCK: return "\uD83D\uDC39";
      case ActivityType.REWARD_PURCHASE: return "\uD83D\uDED2";
      default: return "\uD83D\uDD35";
    }
  }

  get iconColor(): string {
    switch (this.type) {
      case ActivityType.TASK_COMPLETE:
      case ActivityType.PERFECT_DAY:
      case ActivityType.HABIT_POSITIVE: return "#06D6A0";
      case ActivityType.LEVEL_UP:
      case ActivityType.BOSS_WIN:
      case ActivityType.ACHIEVEMENT_UNLOCK: return "#F59E0B";
      case ActivityType.HABIT_NEGATIVE:
      case ActivityType.BOSS_LOSE:
      case ActivityType.WEAKNESS_START: return "#FF6B6B";
      case ActivityType.DAILY_CHECKIN:
      case ActivityType.REST_DAY_USED: return "#7C5AE8";
      case ActivityType.PET_DISPATCH: return "#FF7EB6";
      default: return "#6A7A9A";
    }
  }
}

/** 一周统计快照，用于战报 */
export interface WeeklySnapshot {
  weekStart: string;
  weekEnd: string;
  totalTasksCompleted: number;
  totalXpEarned: number;
  totalGoldEarned: number;
  totalFocusMinutes: number;
  bossFights: number;
  bossWins: number;
  levelsGained: number;
  perfectDays: number;
  restDays: number;
  topStatGains: Record<string, number>;
  peakDailyStreak: number;
}

