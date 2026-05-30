/**
 * 全局状态管理器
 * 使用 @StorageLink / @StorageProp 实现跨页面状态同步
 * v4.0: 基于 ArkData 持久化层 + mutation 同步到 RDB
 * v4.1: 成就系统 + 奖励解锁 + 营地解锁 + Boss 触发
 */

import { Avatar, AvatarStats } from '../model/AvatarModel';
import { Pet, PetMood } from '../model/PetModel';
import { Quest, QuestCategory, QuestStatus, HabitType, Priority } from '../model/TaskModel';
import { FeedbackEngine, FeedbackType } from '../engine/FeedbackEngine';
import { DatabaseHelper } from '../data/DatabaseHelper';
import { ActivityLog, ActivityType } from '../model/ActivityLogModel';

export interface UndoTarget {
  taskId: string;
  taskStatus: QuestStatus;
  xpGained: number;
  goldGained: number;
  reputationGained: number;
  totalTasksCompletedDelta: number;
  totalFocusMinutesDelta: number;
  statDeltas: Record<string, number>;
  hpDelta: number;
}

export class GlobalState {
  private static instance: GlobalState;
  private dbHelper: DatabaseHelper | null = null;

  // 用户 Avatar
  avatar: Avatar = new Avatar();

  // 宠物
  pet: Pet = new Pet();

  // 任务列表
  tasks: Quest[] = [];

  // 经济系统
  gold: number = 0;
  crystals: number = 0;
  reputation: number = 100;
  themeFragments: number = 0;

  // Boss 战斗状态
  bossActive: boolean = false;
  bossTaskId: string = '';

  // 用户统计
  onboardingStage: number = 1;
  totalTasksCompleted: number = 0;
  totalFocusMinutes: number = 0;
  dailyStreak: number = 0;
  lastCheckinDate: string = '';

  // 营地解锁
  campUnlocked: boolean = false;
  bossUnlocked: boolean = false;
  profileUnlocked: boolean = false;

  // v4.1 新增字段
  focusMode: boolean = false;
  restDayUsed: boolean = false;
  restDayWeek: string = '';
  createdAt: string = '';
  lastUndo: UndoTarget | null = null;

  private constructor() {
    this.createdAt = new Date().toISOString().split('T')[0];
  }

  static getInstance(): GlobalState {
    if (!GlobalState.instance) {
      GlobalState.instance = new GlobalState();
    }
    return GlobalState.instance;
  }

  setDatabaseHelper(db: DatabaseHelper): void {
    this.dbHelper = db;
  }

  getDbHelper(): DatabaseHelper | null {
    return this.dbHelper;
  }

  /** 从 RDB 加载数据，检查是否有老用户 */
  async loadFromDatabase(): Promise<boolean> {
    if (!this.dbHelper) return false;
    return await this.dbHelper.loadAll(this);
  }

  /** 首次启动后回写 RDB */
  async persistAll(): Promise<void> {
    if (!this.dbHelper) return;
    await this.dbHelper.saveAll(this);
  }

  // 新手保护 逻辑

  isNewbieProtected(): boolean {
    if (!this.createdAt) return false;
    const createdAtDate = new Date(this.createdAt);
    const daysSinceCreate = Math.floor((Date.now() - createdAtDate.getTime()) / (1000 * 60 * 60 * 24));
    return daysSinceCreate < 7 && this.avatar.level < 10;
  }

  // 声望等级数据标签

  getReputationLabel(): string {
    if (this.reputation >= 180) return '传说';
    if (this.reputation >= 160) return '卓越';
    if (this.reputation >= 130) return '精英';
    if (this.reputation >= 100) return '稳定';
    return '初出茅庐';
  }

  isLegendary(): boolean {
    return this.reputation >= 180;
  }

  // 完成任务 核心逻辑

  completeTask(task: Quest): void {
    // 虚弱状态降级XP 和奖励
    let xpMultiplier: number = 1.0;
    if (this.avatar.weaknessUntil && new Date() < this.avatar.weaknessUntil) {
      xpMultiplier = 0.7;
    }

    const reward = task.getCompletionReward();
    const adjustedXp: number = Math.floor(reward.xp * xpMultiplier);
    const result = this.avatar.addExp(adjustedXp);

    // 记录属性变化用于撤销
    const statDeltas: Record<string, number> = {};

    // 属性加成：按优先级给不同权重
    let attrBonus: number = 0;
    switch (task.priority) {
      case Priority.HELL:
        attrBonus = 5;
        break;
      case Priority.HIGH:
        attrBonus = 3;
        break;
      case Priority.NORMAL:
        attrBonus = 2;
        break;
      default:
        attrBonus = 1;
        break;
    }

    for (const tag of task.attributeTags) {
      const statKey: string = this.attributeTagToStatKey(tag);
      if (statKey) {
        const gained: number = this.avatar.addStatWithCap(statKey, attrBonus, this.avatar.level);
        if (gained > 0) {
          const currentValue: number = statDeltas[statKey] ?? 0;
          statDeltas[statKey] = currentValue + gained;
        }
      }
    }

    // 虚弱状态下HP恢复减半（3 vs 5）
    const hpHeal: number = this.avatar.weaknessUntil && new Date() < this.avatar.weaknessUntil ? 5 : 3;
    const hpBefore: number = this.avatar.hp;
    this.avatar.heal(hpHeal);
    const hpDelta: number = this.avatar.hp - hpBefore;

    const repGain: number = this.isLegendary() ? 3 : 2;
    this.reputation = Math.min(200, this.reputation + repGain);
    this.gold += reward.gold;
    this.totalTasksCompleted += 1;
    this.pet.addBondExp(5);
    this.pet.dailyCheckin();
    this.totalFocusMinutes += task.focusMinutes;

    // 记录撤销信息
    this.lastUndo = {
      taskId: task.id,
      taskStatus: task.status,
      xpGained: adjustedXp,
      goldGained: reward.gold,
      reputationGained: repGain,
      totalTasksCompletedDelta: 1,
      totalFocusMinutesDelta: task.focusMinutes,
      statDeltas: statDeltas,
      hpDelta: hpDelta
    };

    this.checkUnlocks();
    this.syncToAppStorage();
    if (result.levels > 0) {
      this.logActivity(ActivityType.LEVEL_UP, `升级到 Lv.${this.avatar.level}`, `连续升了${result.levels}级`, adjustedXp);
      FeedbackEngine.play(FeedbackType.LEVEL_UP);
    } else {
      FeedbackEngine.play(FeedbackType.TASK_COMPLETE);
    }

    this.logActivity(ActivityType.TASK_COMPLETE, task.title,
      `+${adjustedXp}XP +${reward.gold}G`, adjustedXp, reward.gold,
      task.attributeTags.length > 0 ? this.attributeTagToStatKey(task.attributeTags[0]) : "",
      attrBonus, task.id);

    this.saveAfterMutation(task);
  }

  undoLastComplete(): boolean {
    if (!this.lastUndo) {
      return false;
    }

    const u: UndoTarget = this.lastUndo;
    const task: Quest | undefined = this.tasks.find((t: Quest) => t.id === u.taskId);
    if (!task) {
      return false;
    }

    // 恢复任务状态
    task.status = u.taskStatus;
    task.completedAt = null;

    // 回退 XP
    this.avatar.exp = Math.max(0, this.avatar.exp - u.xpGained);

    // 回退属性
    for (const key of Object.keys(u.statDeltas)) {
      const delta: number | undefined = u.statDeltas[key];
      if (delta !== undefined) {
        this.avatar.applyStatDelta(key, -delta);
      }
    }

    // 回退 HP
    this.avatar.hp = Math.max(0, this.avatar.hp - u.hpDelta);

    // 回退金币和声望
    this.gold = Math.max(0, this.gold - u.goldGained);
    this.reputation = Math.max(0, this.reputation - u.reputationGained);
    this.totalTasksCompleted -= u.totalTasksCompletedDelta;
    this.totalFocusMinutes -= u.totalFocusMinutesDelta;

    this.lastUndo = null;
    this.logActivity(ActivityType.TASK_UNDO, `撤销: ${task.title}`,
      `- ${u.xpGained}XP -${u.goldGained}G`);
    this.syncToAppStorage();
    this.saveAfterMutation(task);

    return true;
  }

  // 延迟任务 逻辑

  snoozeTask(task: Quest): void {
    this.reputation = Math.max(0, this.reputation - 3);
    task.snoozeCount += 1;
    task.snoozedUntil = new Date(Date.now() + 24 * 60 * 60 * 1000);
    this.logActivity(ActivityType.TASK_SNOOZE, task.title, "延后24小时");
    this.pet.onOverdue();
    this.lastUndo = null;

    if (this.reputation < 50) {
      this.triggerBossBattle(task.id);
    }
    this.syncToAppStorage();

    this.dbHelper?.updateQuest(task);
    this.saveAppStateAsync();
  }

  /** 取消延迟，恢复原状 */
  unsnoozeTask(task: Quest): void {
    task.snoozeCount = Math.max(0, task.snoozeCount - 1);
    if (task.snoozeCount <= 0) {
      task.snoozedUntil = null;
    }
    this.syncToAppStorage();
    this.dbHelper?.updateQuest(task);
  }

  // 删除和恢复 任务

  deleteTask(task: Quest): void {
    task.status = QuestStatus.DELETED;
    task.deletedAt = new Date();
    this.lastUndo = null;
    this.syncToAppStorage();
    this.dbHelper?.updateQuest(task);
  }

  restoreTask(task: Quest): void {
    task.status = QuestStatus.TODO;
    task.deletedAt = null;
    this.syncToAppStorage();
    this.dbHelper?.updateQuest(task);
  }

  purgeExpiredDeleted(): void {
    const now: number = Date.now();
    const toPurge: Quest[] = this.tasks.filter((t: Quest) =>
      t.status === QuestStatus.DELETED &&
      t.deletedAt !== null &&
      now - t.deletedAt.getTime() > 24 * 60 * 60 * 1000
    );
    for (const t of toPurge) {
      this.dbHelper?.deleteQuest(t.id);
    }
    this.tasks = this.tasks.filter((t: Quest) => !toPurge.includes(t));
  }

  // Boss 战斗 逻辑

  triggerBossBattle(taskId: string): void {
    this.bossActive = true;
    this.bossTaskId = taskId;
  }

  endBossBattle(won: boolean): void {
    this.bossActive = false;
    if (won) {
      this.logActivity(ActivityType.BOSS_WIN, "Boss战胜利", "+20声望 +200金币", 0, 200);
      this.reputation += 20;
      this.gold += 200;
    } else {
      this.logActivity(ActivityType.BOSS_LOSE, "Boss战失败", "继续努力!");
    }
    this.saveAppStateAsync();
  }

  // 每日签到：连击奖励 + 连击中断 逻辑

  dailyCheckin(): void {
    const today: string = new Date().toISOString().split('T')[0];
    if (this.lastCheckinDate === today) {
      return;
    }

    const yesterday: string = new Date(Date.now() - 86400000).toISOString().split('T')[0];
    const currentWeek: string = this.getWeekKey(new Date());

    // 清理过期已删除任务
    this.purgeExpiredDeleted();

    // 检查虚弱状态是否到期
    if (this.avatar.weaknessUntil && new Date() >= this.avatar.weaknessUntil) {
      this.avatar.weaknessUntil = null;
    }

    // 连击中断：每周首次未签到时自动休息日（防断连击）
    if (this.lastCheckinDate !== yesterday) {
      if (this.restDayWeek !== currentWeek && !this.restDayUsed) {
        // 首次触发 -> 自动休息日，保持连续
        this.restDayUsed = true;
        this.restDayWeek = currentWeek;
        this.lastCheckinDate = today;
        this.avatar.joinDays += 1;
        this.pet.dailyCheckin();
        this.logActivity(ActivityType.REST_DAY_USED, "休息日", "连击冻结保护");
        this.reputation = Math.min(200, this.reputation + 1);
        this.syncToAppStorage();
        this.dbHelper?.saveAvatar(this.avatar);
        this.dbHelper?.savePet(this.pet);
        this.saveAppStateAsync();
        return;
      }
      // 连续2天未签到 -> 重置连击
      this.dailyStreak = 0;
    }

    // 新一周重置休息日缓冲标记
    if (this.restDayWeek !== currentWeek) {
      this.restDayUsed = false;
      this.restDayWeek = currentWeek;
    }

    this.lastCheckinDate = today;
    this.dailyStreak += 1;
    this.logActivity(ActivityType.DAILY_CHECKIN, `签到第${this.dailyStreak}天`, `+${10 * this.dailyStreak}金币`);
    this.avatar.joinDays += 1;
    this.pet.dailyCheckin();
    this.gold += 10 * this.dailyStreak;
    this.reputation = Math.min(200, this.reputation + 1);

    // 完美日：所有 Daily 全部完成时 +50 XP
    if (this.isPerfectDay()) {
      const levelResult = this.avatar.addExp(50);
      if (levelResult.levels > 0) {
        FeedbackEngine.play(FeedbackType.LEVEL_UP);
      }
    }

    this.checkUnlocks();
    this.syncToAppStorage();

    this.dbHelper?.saveAvatar(this.avatar);
    this.dbHelper?.savePet(this.pet);
    this.saveAppStateAsync();
  }

  private isPerfectDay(): boolean {
    const today: string = new Date().toISOString().split('T')[0];
    const dailyTasks: Quest[] = this.tasks.filter((t: Quest) => t.category === QuestCategory.DAILY);
    if (dailyTasks.length === 0) {
      return false;
    }
    return dailyTasks.every((t: Quest) => t.status === QuestStatus.DONE);
  }

  private getWeekKey(inputDate: Date): string {
    const d: Date = new Date(inputDate);
    d.setHours(0, 0, 0, 0);
    d.setDate(d.getDate() - d.getDay() + 1); // Monday
    return d.toISOString().split('T')[0];
  }

  // 成就解锁 检查
  private checkUnlocks(): void {
    if (Boolean(!this.campUnlocked) && this.totalTasksCompleted >= 3) {
      this.campUnlocked = true;
      this.onboardingStage = 2;
      this.logActivity(ActivityType.CAMP_UNLOCK, "营地解锁", "完成3个任务");
    }

    if (!this.bossUnlocked &&
        (this.totalFocusMinutes >= 60 ||
         this.tasks.filter((t: Quest) => t.category === QuestCategory.EPIC_QUEST).length > 0)) {
      this.bossUnlocked = true;
      this.profileUnlocked = true;
      this.onboardingStage = 3;
      this.logActivity(ActivityType.BOSS_UNLOCK, "Boss战解锁", "准备迎接挑战!");
    }
  }

  // 负面习惯：扣血 + 直接扣属性
  triggerNegativeHabit(task: Quest): void {
    if (this.isNewbieProtected()) {
      const cappedDmg: number = Math.max(5, Math.floor(this.avatar.hp * 0.3));
      this.avatar.takeDamage(cappedDmg);
    } else {
      this.avatar.takeDamage(10);
    }

    this.reputation = Math.max(0, this.reputation - 3);
    this.pet.onOverdue();
    this.lastUndo = null;

    // HP 归零 -> 进入虚弱状态
    if (this.avatar.hp <= 0) {
      this.avatar.weaknessUntil = new Date(Date.now() + 12 * 60 * 60 * 1000);
      this.reputation = Math.max(0, this.reputation - 10);
    }

    this.syncToAppStorage();
    this.logActivity(ActivityType.HABIT_NEGATIVE, task.title, "HP-10 声望-3");
    FeedbackEngine.play(FeedbackType.NEGATIVE_HABIT);
    FeedbackEngine.play(FeedbackType.HP_DAMAGE);

    this.dbHelper?.saveAvatar(this.avatar);
    this.saveAppStateAsync();
  }

  completeBidirectionalHabit(task: Quest, didGood: boolean): void {
    if (didGood) {
      this.completeTask(task);
    } else {
      this.triggerNegativeHabit(task);
    }
  }

  /* 活动日志记录 */
  private logActivity(
    type: ActivityType,
    title: string,
    detail: string = "",
    xp: number = 0,
    gold: number = 0,
    statKey: string = "",
    statAmount: number = 0,
    taskId: string = ""
  ): void {
    const log: ActivityLog = ActivityLog.create(type, title, detail, xp, gold, statKey, statAmount, taskId);
    this.dbHelper?.insertActivityLog(log);
  }

  // 同步到 AppStorage

  syncToAppStorage(): void {
    AppStorage.setOrCreate('globalState', this);
    AppStorage.setOrCreate('campUnlocked', this.campUnlocked);
    AppStorage.setOrCreate('profileUnlocked', this.profileUnlocked);
    AppStorage.setOrCreate('bossUnlocked', this.bossUnlocked);
    AppStorage.setOrCreate('bossActive', this.bossActive);
  }

  // 专注时长 逻辑

  addFocusMinutes(task: Quest, minutes: number): void {
    task.focusMinutes += minutes;
    this.totalFocusMinutes += minutes;
    this.syncToAppStorage();
    this.dbHelper?.updateQuest(task);
    this.saveAppStateAsync();
  }

  // 宠物派遣 逻辑

  dispatchPet(focusMinutes: number): boolean {
    if (!this.pet.canDispatch(focusMinutes)) {
      return false;
    }

    const dispatchResult = this.pet.dispatch(focusMinutes);
    this.logActivity(ActivityType.PET_DISPATCH, `宠物外派 ${focusMinutes}分钟`, `+${dispatchResult.gold}金币`, 0, dispatchResult.gold);
    this.gold += dispatchResult.gold;
    if (dispatchResult.item === 'theme_fragment') {
      this.themeFragments += 1;
    }

    this.dbHelper?.savePet(this.pet);
    this.saveAppStateAsync();
    return true;
  }

  // 属性标签 AttributeTag 到 AvatarStats key 映射

  private attributeTagToStatKey(tag: string): string {
    const map: Record<string, string> = {
      'STUDY': 'int',
      'FITNESS': 'str',
      'WORK': 'vit',
      'LIFE': 'vit',
      'CREATIVE': 'int',
      'SOCIAL': 'soc',
      'FOC': 'foc',
      'LUK': 'luk'
    };
    return map[tag] ?? '';
  }

  /* 私有方法：异步持久化 */

  private saveAfterMutation(task: Quest): void {
    this.dbHelper?.updateQuest(task);
    this.dbHelper?.saveAvatar(this.avatar);
    this.dbHelper?.savePet(this.pet);
    this.saveAppStateAsync();
  }

  private saveAppStateAsync(): void {
    this.dbHelper?.saveAppState({
      gold: this.gold,
      crystals: this.crystals,
      reputation: this.reputation,
      themeFragments: this.themeFragments,
      totalTasksCompleted: this.totalTasksCompleted,
      totalFocusMinutes: this.totalFocusMinutes,
      dailyStreak: this.dailyStreak,
      lastCheckinDate: this.lastCheckinDate,
      onboardingStage: this.onboardingStage,
      campUnlocked: this.campUnlocked,
      bossUnlocked: this.bossUnlocked,
      profileUnlocked: this.profileUnlocked,
      focusMode: this.focusMode,
      restDayUsed: this.restDayUsed,
      restDayWeek: this.restDayWeek,
      createdAt: this.createdAt
    });
  }
}
