/**
 * 本地数据库访问层
 * 使用 ArkData RelationalStore 实现本地持久化
 * v4.0: 新增 app_state 表 + 完整 CRUD 方法
 */

import { relationalStore } from '@kit.ArkData';
import { Context } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Quest, QuestCategory, QuestStatus, Priority, AttributeTag, HabitType } from '../model/TaskModel';
import { ActivityLog, ActivityType, WeeklySnapshot } from '../model/ActivityLogModel';
import { Avatar, AvatarStats } from '../model/AvatarModel';
import { Pet } from '../model/PetModel';
import { Friend, FriendStats } from '../model/FriendModel';
import { GlobalState } from '../viewmodel/GlobalState';

const TAG = 'DatabaseHelper';
const DB_NAME = 'LifeRPG.db';
const DB_VERSION = 5;

const SQL_CREATE_QUESTS = `
  CREATE TABLE IF NOT EXISTS quests (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT DEFAULT '',
    category TEXT DEFAULT 'SideQuest',
    attribute_tags TEXT DEFAULT '[]',
    priority TEXT DEFAULT 'NORMAL',
    xp_reward INTEGER DEFAULT 10,
    deadline INTEGER,
    status TEXT DEFAULT 'TODO',
    focus_minutes INTEGER DEFAULT 0,
    created_at INTEGER NOT NULL,
    completed_at INTEGER,
    parent_quest_id TEXT,
    snooze_count INTEGER DEFAULT 0,
    snoozed_until INTEGER,
    sort_order INTEGER DEFAULT 0,
    habit_type TEXT DEFAULT 'POSITIVE'
  )
`;

const SQL_CREATE_AVATAR = `
  CREATE TABLE IF NOT EXISTS avatar (
    id INTEGER PRIMARY KEY DEFAULT 1,
    level INTEGER DEFAULT 1,
    exp INTEGER DEFAULT 0,
    exp_to_next INTEGER DEFAULT 100,
    stats TEXT DEFAULT '{"int":5,"str":5,"vit":5,"soc":3,"luk":2,"foc":5}',
    hp INTEGER DEFAULT 100,
    max_hp INTEGER DEFAULT 100,
    current_title TEXT DEFAULT '新手冒险者',
    live2d_model_id TEXT DEFAULT 'default_model',
    join_days INTEGER DEFAULT 1,
    nickname TEXT DEFAULT 'Achiever_Zero'
  )
`;

const SQL_CREATE_PET = `
  CREATE TABLE IF NOT EXISTS pet (
    id INTEGER PRIMARY KEY DEFAULT 1,
    name TEXT DEFAULT 'Lumina',
    type TEXT DEFAULT 'CyberFox',
    level INTEGER DEFAULT 1,
    mood INTEGER DEFAULT 50,
    hunger INTEGER DEFAULT 80,
    bond_exp INTEGER DEFAULT 0,
    bond_level INTEGER DEFAULT 1,
    consecutive_checkins INTEGER DEFAULT 0,
    overdue_count INTEGER DEFAULT 0
  )
`;

const SQL_CREATE_CUSTOM_REWARDS = `
  CREATE TABLE IF NOT EXISTS custom_rewards (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    price INTEGER DEFAULT 100,
    wishlisted INTEGER DEFAULT 0,
    discounted INTEGER DEFAULT 0,
    discount_pct INTEGER DEFAULT 0,
    created_at INTEGER NOT NULL
  )`;
const SQL_CREATE_ACTIVITY_LOG = `
  CREATE TABLE IF NOT EXISTS activity_log (
    id TEXT PRIMARY KEY,
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    detail TEXT DEFAULT "",
    xp_amount INTEGER DEFAULT 0,
    gold_amount INTEGER DEFAULT 0,
    stat_key TEXT DEFAULT "",
    stat_amount INTEGER DEFAULT 0,
    task_id TEXT DEFAULT "",
    timestamp INTEGER NOT NULL
  )

`;

const SQL_CREATE_FRIENDS = `
  CREATE TABLE IF NOT EXISTS friends (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    level INTEGER DEFAULT 1,
    stats TEXT DEFAULT '{"int":5,"str":5,"vit":5,"soc":3,"luk":2,"foc":5}',
    liked_today INTEGER DEFAULT 0,
    last_like_date TEXT DEFAULT '',
    created_at INTEGER NOT NULL
  )
`;

const SQL_CREATE_APP_STATE = `
  CREATE TABLE IF NOT EXISTS app_state (
    id INTEGER PRIMARY KEY DEFAULT 1,
    gold INTEGER DEFAULT 0,
    crystals INTEGER DEFAULT 0,
    reputation INTEGER DEFAULT 100,
    theme_fragments INTEGER DEFAULT 0,
    total_tasks_completed INTEGER DEFAULT 0,
    total_focus_minutes INTEGER DEFAULT 0,
    daily_streak INTEGER DEFAULT 0,
    last_checkin_date TEXT DEFAULT '',
    onboarding_stage INTEGER DEFAULT 1,
    camp_unlocked INTEGER DEFAULT 0,
    boss_unlocked INTEGER DEFAULT 0,
    profile_unlocked INTEGER DEFAULT 0
  )
`;

/* ── 序列化辅助 ── */

function tagsToJson(tags: AttributeTag[]): string {
  return JSON.stringify(tags);
}

function jsonToTags(json: string): AttributeTag[] {
  try {
    const arr: string[] = JSON.parse(json);
    return arr.map((s) => s as AttributeTag);
  } catch {
    return [];
  }
}

function statsToJson(stats: AvatarStats): string {
  return JSON.stringify(stats);
}

function jsonToStats(json: string): AvatarStats {
  try {
    return JSON.parse(json) as AvatarStats;
  } catch {
    return { int: 5, str: 5, vit: 5, soc: 3, luk: 2, foc: 5 };
  }
}

function toTimestamp(d: Date | null): number | null {
  return d ? d.getTime() : null;
}

function fromTimestamp(ts: number | null): Date | null {
  return ts ? new Date(ts) : null;
}

function boolToInt(b: boolean): number {
  return b ? 1 : 0;
}

/* ── ORM 对象映射 ── */

interface RowData {
  getString(column: string): string;
  getLong(column: string): number;
  getDouble(column: string): number;
  getBlob(column: string): Uint8Array;
  isNull(column: string): boolean;
}

function getStringValue(row: RowData, column: string, defaultValue: string = ''): string {
  try {
    if (row.isNull(column)) {
      return defaultValue;
    }
    return row.getString(column);
  } catch (e) {
    return defaultValue;
  }
}

function getNumberValue(row: RowData, column: string, defaultValue: number = 0): number {
  try {
    if (row.isNull(column)) {
      return defaultValue;
    }
    return row.getLong(column);
  } catch (e) {
    return defaultValue;
  }
}

function getStringFromBucket(bucket: relationalStore.ValuesBucket, column: string, defaultValue: string = ''): string {
  const value = bucket[column];
  if (value === null || value === undefined) {
    return defaultValue;
  }
  if (typeof value === 'string') {
    return value;
  }
  return String(value ?? defaultValue);
}

function getNumberFromBucket(bucket: relationalStore.ValuesBucket, column: string, defaultValue: number = 0): number {
  const value = bucket[column];
  if (value === null || value === undefined) {
    return defaultValue;
  }
  if (typeof value === 'number') {
    return value;
  }
  const num = Number(value);
  return isNaN(num) ? defaultValue : num;
}

function rowToQuest(row: relationalStore.ValuesBucket): Quest {
  const q = new Quest();
  q.id = getStringFromBucket(row, 'id');
  q.title = getStringFromBucket(row, 'title');
  q.description = getStringFromBucket(row, 'description', '');
  q.category = getStringFromBucket(row, 'category', 'SideQuest') as QuestCategory;
  q.attributeTags = jsonToTags(getStringFromBucket(row, 'attribute_tags', '[]'));
  q.priority = getStringFromBucket(row, 'priority', 'NORMAL') as Priority;
  q.xpReward = getNumberFromBucket(row, 'xp_reward', 10);
  q.deadline = fromTimestamp(getNumberFromBucket(row, 'deadline', 0) || null);
  q.status = getStringFromBucket(row, 'status', 'TODO') as QuestStatus;
  q.focusMinutes = getNumberFromBucket(row, 'focus_minutes', 0);
  q.createdAt = new Date(getNumberFromBucket(row, 'created_at', Date.now()));
  q.completedAt = fromTimestamp(getNumberFromBucket(row, 'completed_at', 0) || null);
  q.parentQuestId = getStringFromBucket(row, 'parent_quest_id', '') || null;
  q.snoozeCount = getNumberFromBucket(row, 'snooze_count', 0);
  q.snoozedUntil = fromTimestamp(getNumberFromBucket(row, 'snoozed_until', 0) || null);
  q.sortOrder = getNumberFromBucket(row, 'sort_order', 0);
  q.habitType = getStringFromBucket(row, 'habit_type', 'POSITIVE') as HabitType;
  q.deletedAt = fromTimestamp(getNumberFromBucket(row, 'deleted_at', 0) || null);
  return q;
}

function questToBucket(q: Quest): relationalStore.ValuesBucket {
  return {
    id: q.id,
    title: q.title,
    description: q.description,
    category: q.category as string,
    attribute_tags: tagsToJson(q.attributeTags),
    priority: q.priority as string,
    xp_reward: q.xpReward,
    deadline: toTimestamp(q.deadline),
    status: q.status as string,
    focus_minutes: q.focusMinutes,
    created_at: q.createdAt.getTime(),
    completed_at: toTimestamp(q.completedAt),
    parent_quest_id: q.parentQuestId,
    snooze_count: q.snoozeCount,
    snoozed_until: toTimestamp(q.snoozedUntil),
    sort_order: q.sortOrder,
    habit_type: q.habitType as string,
    deleted_at: toTimestamp(q.deletedAt)
  };
}

function rowToAvatar(row: relationalStore.ValuesBucket): Avatar {
  const a = new Avatar();
  a.level = getNumberFromBucket(row, 'level', 1);
  a.exp = getNumberFromBucket(row, 'exp', 0);
  a.expToNext = getNumberFromBucket(row, 'exp_to_next', 100);
  a.stats = jsonToStats(getStringFromBucket(row, 'stats', '{}'));
  a.hp = getNumberFromBucket(row, 'hp', 100);
  a.maxHp = getNumberFromBucket(row, 'max_hp', 100);
  a.currentTitle = getStringFromBucket(row, 'current_title', '新手冒险者');
  a.live2dModelId = getStringFromBucket(row, 'live2d_model_id', 'default_model');
  a.joinDays = getNumberFromBucket(row, 'join_days', 1);
  a.nickname = getStringFromBucket(row, 'nickname', 'Achiever_Zero');
  a.weaknessUntil = fromTimestamp(getNumberFromBucket(row, 'weakness_until', 0) || null);
  return a;
}

function avatarToBucket(a: Avatar): relationalStore.ValuesBucket {
  return {
    id: 1,
    level: a.level,
    exp: a.exp,
    exp_to_next: a.expToNext,
    stats: statsToJson(a.stats),
    hp: a.hp,
    max_hp: a.maxHp,
    current_title: a.currentTitle,
    live2d_model_id: a.live2dModelId,
    join_days: a.joinDays,
    nickname: a.nickname,
    weakness_until: toTimestamp(a.weaknessUntil)
  };
}

function rowToPet(row: relationalStore.ValuesBucket): Pet {
  const p = new Pet();
  p.name = getStringFromBucket(row, 'name', 'Lumina');
  p.type = getStringFromBucket(row, 'type', 'CyberFox');
  p.level = getNumberFromBucket(row, 'level', 1);
  p.mood = getNumberFromBucket(row, 'mood', 50);
  p.hunger = getNumberFromBucket(row, 'hunger', 80);
  p.bondExp = getNumberFromBucket(row, 'bond_exp', 0);
  p.bondLevel = getNumberFromBucket(row, 'bond_level', 1);
  p.consecutiveCheckins = getNumberFromBucket(row, 'consecutive_checkins', 0);
  p.overdueCount = getNumberFromBucket(row, 'overdue_count', 0);
  return p;
}

function petToBucket(p: Pet): relationalStore.ValuesBucket {
  return {
    id: 1,
    name: p.name,
    type: p.type,
    level: p.level,
    mood: p.mood,
    hunger: p.hunger,
    bond_exp: p.bondExp,
    bond_level: p.bondLevel,
    consecutive_checkins: p.consecutiveCheckins,
    overdue_count: p.overdueCount
  };
}

export interface CustomReward {
  id: string;
  name: string;
  price: number;
  wishlisted: boolean;
  discounted: boolean;
  discountPct: number;
  createdAt: Date;
}

export interface AppStateSnapshot {
  gold: number;
  crystals: number;
  reputation: number;
  themeFragments: number;
  totalTasksCompleted: number;
  totalFocusMinutes: number;
  dailyStreak: number;
  lastCheckinDate: string;
  onboardingStage: number;
  campUnlocked: boolean;
  bossUnlocked: boolean;
  profileUnlocked: boolean;
  focusMode: boolean;
  restDayUsed: boolean;
  restDayWeek: string;
  createdAt: string;
}

function appStateToBucket(s: AppStateSnapshot): relationalStore.ValuesBucket {
  return {
    id: 1,
    gold: s.gold,
    crystals: s.crystals,
    reputation: s.reputation,
    theme_fragments: s.themeFragments,
    total_tasks_completed: s.totalTasksCompleted,
    total_focus_minutes: s.totalFocusMinutes,
    daily_streak: s.dailyStreak,
    last_checkin_date: s.lastCheckinDate,
    onboarding_stage: s.onboardingStage,
    camp_unlocked: boolToInt(s.campUnlocked),
    boss_unlocked: boolToInt(s.bossUnlocked),
    profile_unlocked: boolToInt(s.profileUnlocked),
    focus_mode: boolToInt(s.focusMode),
    rest_day_used: boolToInt(s.restDayUsed),
    rest_day_week: s.restDayWeek,
    created_at: s.createdAt
  };
}

function rowToAppState(row: relationalStore.ValuesBucket): AppStateSnapshot {
  return {
    gold: getNumberFromBucket(row, 'gold', 0),
    crystals: getNumberFromBucket(row, 'crystals', 0),
    reputation: getNumberFromBucket(row, 'reputation', 100),
    themeFragments: getNumberFromBucket(row, 'theme_fragments', 0),
    totalTasksCompleted: getNumberFromBucket(row, 'total_tasks_completed', 0),
    totalFocusMinutes: getNumberFromBucket(row, 'total_focus_minutes', 0),
    dailyStreak: getNumberFromBucket(row, 'daily_streak', 0),
    lastCheckinDate: getStringFromBucket(row, 'last_checkin_date', ''),
    onboardingStage: getNumberFromBucket(row, 'onboarding_stage', 1),
    campUnlocked: getNumberFromBucket(row, 'camp_unlocked', 0) === 1,
    bossUnlocked: getNumberFromBucket(row, 'boss_unlocked', 0) === 1,
    profileUnlocked: getNumberFromBucket(row, 'profile_unlocked', 0) === 1,
    focusMode: getNumberFromBucket(row, 'focus_mode', 0) === 1,
    restDayUsed: getNumberFromBucket(row, 'rest_day_used', 0) === 1,
    restDayWeek: getStringFromBucket(row, 'rest_day_week', ''),
    createdAt: getStringFromBucket(row, 'created_at', '')
  };
}

export class DatabaseHelper {
  private store: relationalStore.RdbStore | null = null;
  private static instance: DatabaseHelper;

  private constructor() {}

  static getInstance(context: Context): DatabaseHelper {
    if (!DatabaseHelper.instance) {
      DatabaseHelper.instance = new DatabaseHelper();
      DatabaseHelper.instance.init(context);
    }
    return DatabaseHelper.instance;
  }

  private async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    try {
      this.store = await relationalStore.getRdbStore(context, config);
      if (this.store.version < DB_VERSION) {
        await this.migrate(this.store.version);
      }
      await this.createTables();
      hilog.info(0x0000, TAG, 'Database initialized successfully');
    } catch (err) {
      hilog.error(0x0000, TAG, `Database init failed: ${JSON.stringify(err)}`);
    }
  }

  private async migrate(oldVersion: number): Promise<void> {
    if (!this.store) return;
    try {
      if (oldVersion < 3) {
        await this.store.executeSql(SQL_CREATE_APP_STATE);
      }
      if (oldVersion < 4) {
        await this.store.executeSql("ALTER TABLE avatar ADD COLUMN weakness_until INTEGER;");
        await this.store.executeSql("ALTER TABLE app_state ADD COLUMN focus_mode INTEGER DEFAULT 0;");
        await this.store.executeSql("ALTER TABLE app_state ADD COLUMN rest_day_used INTEGER DEFAULT 0;");
        await this.store.executeSql("ALTER TABLE app_state ADD COLUMN rest_day_week TEXT DEFAULT '';");
        await this.store.executeSql("ALTER TABLE app_state ADD COLUMN created_at TEXT DEFAULT '';");
        await this.store.executeSql("ALTER TABLE quests ADD COLUMN deleted_at INTEGER;");
        await this.store.executeSql("ALTER TABLE quests ADD COLUMN snoozed_until INTEGER;");
      if (oldVersion < 5) {
        await this.store.executeSql(SQL_CREATE_ACTIVITY_LOG);
      }
        await this.store.executeSql(SQL_CREATE_FRIENDS);
      }
      this.store.version = DB_VERSION;
      hilog.info(0x0000, TAG, `DB migrated from v${oldVersion} to v${DB_VERSION}`);
    } catch (err) {
      hilog.error(0x0000, TAG, `Migration failed: ${JSON.stringify(err)}`);
    }
  }

  private async createTables(): Promise<void> {
    if (!this.store) return;
    try {
      await this.store.executeSql(SQL_CREATE_QUESTS);
      await this.store.executeSql(SQL_CREATE_AVATAR);
      await this.store.executeSql(SQL_CREATE_PET);
      await this.store.executeSql(SQL_CREATE_APP_STATE);
      await this.store.executeSql(SQL_CREATE_CUSTOM_REWARDS);
    } catch (err) {
      hilog.error(0x0000, TAG, `Create tables failed: ${JSON.stringify(err)}`);
    }
  }

  getStore(): relationalStore.RdbStore | null {
    return this.store;
  }

  /* ── Quests CRUD ── */

  async insertQuest(q: Quest): Promise<void> {
    if (!this.store) return;
    try {
      await this.store.insert('quests', questToBucket(q));
    } catch (err) {
      hilog.error(0x0000, TAG, `insertQuest failed: ${JSON.stringify(err)}`);
    }
  }

  async updateQuest(q: Quest): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('quests');
      predicates.equalTo('id', q.id);
      await this.store.update(questToBucket(q), predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `updateQuest failed: ${JSON.stringify(err)}`);
    }
  }

  async deleteQuest(id: string): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('quests');
      predicates.equalTo('id', id);
      await this.store.delete(predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `deleteQuest failed: ${JSON.stringify(err)}`);
    }
  }

  async getAllQuests(): Promise<Quest[]> {
    if (!this.store) return [];
    try {
      const predicates = new relationalStore.RdbPredicates('quests');
      const result = await this.store.query(predicates);
      const quests: Quest[] = [];
      while (result.goToNextRow()) {
        quests.push(rowToQuest(result.getRow()));
      }
      result.close();
      return quests;
    } catch (err) {
      hilog.error(0x0000, TAG, `getAllQuests failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  async getQuestById(id: string): Promise<Quest | null> {
    if (!this.store) return null;
    try {
      const predicates = new relationalStore.RdbPredicates('quests');
      predicates.equalTo('id', id);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        const q = rowToQuest(result.getRow());
        result.close();
        return q;
      }
      result.close();
      return null;
    } catch (err) {
      hilog.error(0x0000, TAG, `getQuestById failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  async saveAllQuests(quests: Quest[]): Promise<void> {
    if (!this.store) return;
    try {
      await this.store.executeSql('DELETE FROM quests');
      for (const q of quests) {
        await this.store.insert('quests', questToBucket(q));
      }
    } catch (err) {
      hilog.error(0x0000, TAG, `saveAllQuests failed: ${JSON.stringify(err)}`);
    }
  }

  /* ── Avatar CRUD ── */

  async saveAvatar(a: Avatar): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('avatar');
      predicates.equalTo('id', 1);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        result.close();
        await this.store.update(avatarToBucket(a), predicates);
      } else {
        result.close();
        await this.store.insert('avatar', avatarToBucket(a));
      }
    } catch (err) {
      hilog.error(0x0000, TAG, `saveAvatar failed: ${JSON.stringify(err)}`);
    }
  }

  async loadAvatar(): Promise<Avatar | null> {
    if (!this.store) return null;
    try {
      const predicates = new relationalStore.RdbPredicates('avatar');
      predicates.equalTo('id', 1);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        const a = rowToAvatar(result.getRow());
        result.close();
        return a;
      }
      result.close();
      return null;
    } catch (err) {
      hilog.error(0x0000, TAG, `loadAvatar failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  /* ── Pet CRUD ── */

  async savePet(p: Pet): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('pet');
      predicates.equalTo('id', 1);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        result.close();
        await this.store.update(petToBucket(p), predicates);
      } else {
        result.close();
        await this.store.insert('pet', petToBucket(p));
      }
    } catch (err) {
      hilog.error(0x0000, TAG, `savePet failed: ${JSON.stringify(err)}`);
    }
  }

  async loadPet(): Promise<Pet | null> {
    if (!this.store) return null;
    try {
      const predicates = new relationalStore.RdbPredicates('pet');
      predicates.equalTo('id', 1);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        const p = rowToPet(result.getRow());
        result.close();
        return p;
      }
      result.close();
      return null;
    } catch (err) {
      hilog.error(0x0000, TAG, `loadPet failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  /* ── AppState CRUD ── */

  async saveAppState(s: AppStateSnapshot): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('app_state');
      predicates.equalTo('id', 1);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        result.close();
        await this.store.update(appStateToBucket(s), predicates);
      } else {
        result.close();
        await this.store.insert('app_state', appStateToBucket(s));
      }
    } catch (err) {
      hilog.error(0x0000, TAG, `saveAppState failed: ${JSON.stringify(err)}`);
    }
  }

  async loadAppState(): Promise<AppStateSnapshot | null> {
    if (!this.store) return null;
    try {
      const predicates = new relationalStore.RdbPredicates('app_state');
      predicates.equalTo('id', 1);
      const result = await this.store.query(predicates);
      if (result.goToNextRow()) {
        const s = rowToAppState(result.getRow());
        result.close();
        return s;
      }
      result.close();
      return null;
    } catch (err) {
      hilog.error(0x0000, TAG, `loadAppState failed: ${JSON.stringify(err)}`);
      return null;
    }
  }

  /* ── 批量操作 ── */

  async saveAll(state: GlobalState): Promise<void> {
    await this.saveAllQuests(state.tasks);
    await this.saveAvatar(state.avatar);
    await this.savePet(state.pet);
    await this.saveAppState({
      gold: state.gold,
      crystals: state.crystals,
      reputation: state.reputation,
      themeFragments: state.themeFragments,
      totalTasksCompleted: state.totalTasksCompleted,
      totalFocusMinutes: state.totalFocusMinutes,
      dailyStreak: state.dailyStreak,
      lastCheckinDate: state.lastCheckinDate,
      onboardingStage: state.onboardingStage,
      campUnlocked: state.campUnlocked,
      bossUnlocked: state.bossUnlocked,
      profileUnlocked: state.profileUnlocked,
      focusMode: state.focusMode,
      restDayUsed: state.restDayUsed,
      restDayWeek: state.restDayWeek,
      createdAt: state.createdAt
    });
  }

  /** 加载全部数据到现有 GlobalState 实例。返回 true 表示已有持久化数据 */
  async loadAll(state: GlobalState): Promise<boolean> {
    const avatar = await this.loadAvatar();
    if (!avatar) return false;

    state.avatar = avatar;
    const pet = await this.loadPet();
    if (pet) state.pet = pet;

    const appState = await this.loadAppState();
    if (appState) {
      state.gold = appState.gold;
      state.crystals = appState.crystals;
      state.reputation = appState.reputation;
      state.themeFragments = appState.themeFragments;
      state.totalTasksCompleted = appState.totalTasksCompleted;
      state.totalFocusMinutes = appState.totalFocusMinutes;
      state.dailyStreak = appState.dailyStreak;
      state.lastCheckinDate = appState.lastCheckinDate;
      state.onboardingStage = appState.onboardingStage;
      state.campUnlocked = appState.campUnlocked;
      state.bossUnlocked = appState.bossUnlocked;
      state.profileUnlocked = appState.profileUnlocked;
      state.focusMode = appState.focusMode ?? false;
      state.restDayUsed = appState.restDayUsed ?? false;
      state.restDayWeek = appState.restDayWeek ?? '';
      state.createdAt = appState.createdAt ?? '';
    }

    const quests = await this.getAllQuests();
    state.tasks = quests;

    return true;
  }

  /** 导出加密备份 */
  async exportBackup(): Promise<void> {
    // TODO: 实现 .liferpg_backup 加密导出
    hilog.info(0x0000, TAG, 'Backup export not yet implemented');
  }

  /** 导入备份 */
  async importBackup(path: string): Promise<void> {
    // TODO: 实现备份导入
    hilog.info(0x0000, TAG, 'Backup import not yet implemented');
  }

  /* 自定义奖励 CustomRewards CRUD 操作 */

  async insertCustomReward(r: CustomReward): Promise<void> {
    if (!this.store) return;
    try {
      await this.store.insert('custom_rewards', {
        id: r.id,
        name: r.name,
        price: r.price,
        wishlisted: boolToInt(r.wishlisted),
        discounted: boolToInt(r.discounted),
        discount_pct: r.discountPct,
        created_at: r.createdAt.getTime()
      });
    } catch (err) {
      hilog.error(0x0000, TAG, `insertCustomReward failed: ${JSON.stringify(err)}`);
    }
  }

  async updateCustomReward(r: CustomReward): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('custom_rewards');
      predicates.equalTo('id', r.id);
      await this.store.update({
        id: r.id,
        name: r.name,
        price: r.price,
        wishlisted: boolToInt(r.wishlisted),
        discounted: boolToInt(r.discounted),
        discount_pct: r.discountPct,
        created_at: r.createdAt.getTime()
      }, predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `updateCustomReward failed: ${JSON.stringify(err)}`);
    }
  }

  async deleteCustomReward(id: string): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('custom_rewards');
      predicates.equalTo('id', id);
      await this.store.delete(predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `deleteCustomReward failed: ${JSON.stringify(err)}`);
    }
  }

  async getAllCustomRewards(): Promise<CustomReward[]> {
    if (!this.store) return [];
    try {
      const predicates = new relationalStore.RdbPredicates('custom_rewards');
      const result = await this.store.query(predicates);
      const rewards: CustomReward[] = [];
      while (result.goToNextRow()) {
        const row = result.getRow();
        rewards.push({
          id: getStringFromBucket(row, 'id'),
          name: getStringFromBucket(row, 'name'),
          price: getNumberFromBucket(row, 'price', 100),
          wishlisted: getNumberFromBucket(row, 'wishlisted', 0) === 1,
          discounted: getNumberFromBucket(row, 'discounted', 0) === 1,
          discountPct: getNumberFromBucket(row, 'discount_pct', 0),
          createdAt: new Date(getNumberFromBucket(row, 'created_at', Date.now()))
        });
      }
      result.close();
      return rewards;
    } catch (err) {
      hilog.error(0x0000, TAG, `getAllCustomRewards failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  /* ── ActivityLog CRUD ── */

  async insertActivityLog(log: ActivityLog): Promise<void> {
    if (!this.store) return;
    try {
      await this.store.insert('activity_log', {
        id: log.id,
        type: log.type as string,
        title: log.title,
        detail: log.detail,
        xp_amount: log.xpAmount,
        gold_amount: log.goldAmount,
        stat_key: log.statKey,
        stat_amount: log.statAmount,
        task_id: log.taskId,
        timestamp: log.timestamp.getTime()
      });
    } catch (err) {
      hilog.error(0x0000, TAG, `insertActivityLog failed: ${JSON.stringify(err)}`);
    }
  }

  async getActivityLogs(limit: number = 50): Promise<ActivityLog[]> {
    if (!this.store) return [];
    try {
      const result = await this.store.querySql(
        'SELECT * FROM activity_log ORDER BY timestamp DESC LIMIT ?',
        [limit]
      );
      const logs: ActivityLog[] = [];
      while (result.goToNextRow()) {
        const row = result.getRow();
        const log = new ActivityLog();
        log.id = getStringFromBucket(row, 'id');
        log.type = getStringFromBucket(row, 'type', '') as ActivityType;
        log.title = getStringFromBucket(row, 'title');
        log.detail = getStringFromBucket(row, 'detail', '');
        log.xpAmount = getNumberFromBucket(row, 'xp_amount', 0);
        log.goldAmount = getNumberFromBucket(row, 'gold_amount', 0);
        log.statKey = getStringFromBucket(row, 'stat_key', '');
        log.statAmount = getNumberFromBucket(row, 'stat_amount', 0);
        log.taskId = getStringFromBucket(row, 'task_id', '');
        log.timestamp = new Date(getNumberFromBucket(row, 'timestamp', Date.now()));
        logs.push(log);
      }
      result.close();
      return logs;
    } catch (err) {
      hilog.error(0x0000, TAG, `getActivityLogs failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  /** 获取一周活动统计快照 */
  async getWeeklySnapshot(weekStart: Date, weekEnd: Date): Promise<WeeklySnapshot> {
    const snapshot: WeeklySnapshot = {
      weekStart: weekStart.toISOString().split('T')[0],
      weekEnd: weekEnd.toISOString().split('T')[0],
      totalTasksCompleted: 0,
      totalXpEarned: 0,
      totalGoldEarned: 0,
      totalFocusMinutes: 0,
      bossFights: 0,
      bossWins: 0,
      levelsGained: 0,
      perfectDays: 0,
      restDays: 0,
      topStatGains: {},
      peakDailyStreak: 0
    };

    const logs = await this.getActivityLogsInRange(weekStart, weekEnd);
    const statGains: Record<string, number> = {};

    for (const log of logs) {
      snapshot.totalXpEarned += log.xpAmount;
      snapshot.totalGoldEarned += log.goldAmount;

      switch (log.type) {
        case ActivityType.TASK_COMPLETE:
        case ActivityType.HABIT_POSITIVE:
          snapshot.totalTasksCompleted += 1;
          break;
        case ActivityType.LEVEL_UP:
          snapshot.levelsGained += 1;
          break;
        case ActivityType.BOSS_WIN:
          snapshot.bossWins += 1;
          snapshot.bossFights += 1;
          break;
        case ActivityType.BOSS_LOSE:
          snapshot.bossFights += 1;
          break;
        case ActivityType.PERFECT_DAY:
          snapshot.perfectDays += 1;
          break;
        case ActivityType.REST_DAY_USED:
          snapshot.restDays += 1;
          break;
        default:
          break;
      }

      if (log.statKey && log.statAmount > 0) {
        statGains[log.statKey] = (statGains[log.statKey] ?? 0) + log.statAmount;
      }
    }

    snapshot.topStatGains = statGains;
    return snapshot;
  }

  async getActivityLogsInRange(start: Date, end: Date): Promise<ActivityLog[]> {
    if (!this.store) return [];
    try {
      const startTs = start.getTime();
      const endTs = end.getTime();
      const result = await this.store.querySql(
        'SELECT * FROM activity_log WHERE timestamp >= ? AND timestamp <= ? ORDER BY timestamp DESC',
        [startTs, endTs]
      );
      const logs: ActivityLog[] = [];
      while (result.goToNextRow()) {
        const row = result.getRow();
        const log = new ActivityLog();
        log.id = getStringFromBucket(row, 'id');
        log.type = getStringFromBucket(row, 'type', '') as ActivityType;
        log.title = getStringFromBucket(row, 'title');
        log.detail = getStringFromBucket(row, 'detail', '');
        log.xpAmount = getNumberFromBucket(row, 'xp_amount', 0);
        log.goldAmount = getNumberFromBucket(row, 'gold_amount', 0);
        log.statKey = getStringFromBucket(row, 'stat_key', '');
        log.statAmount = getNumberFromBucket(row, 'stat_amount', 0);
        log.taskId = getStringFromBucket(row, 'task_id', '');
        log.timestamp = new Date(getNumberFromBucket(row, 'timestamp', Date.now()));
        logs.push(log);
      }
      result.close();
      return logs;
    } catch (err) {
      hilog.error(0x0000, TAG, `getActivityLogsInRange failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  async clearOldActivityLogs(beforeDate: Date): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('activity_log');
      predicates.lessThan('timestamp', beforeDate.getTime());
      await this.store.delete(predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `clearOldActivityLogs failed: ${JSON.stringify(err)}`);
    }
  }

  /* ── Friends CRUD ── */

  async insertFriend(f: Friend): Promise<void> {
    if (!this.store) return;
    try {
      await this.store.insert('friends', {
        id: f.id,
        name: f.name,
        level: f.level,
        stats: JSON.stringify(f.stats),
        liked_today: boolToInt(f.likedToday),
        last_like_date: f.lastLikeDate,
        created_at: f.createdAt.getTime()
      });
    } catch (err) {
      hilog.error(0x0000, TAG, `insertFriend failed: ${JSON.stringify(err)}`);
    }
  }

  async updateFriend(f: Friend): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('friends');
      predicates.equalTo('id', f.id);
      await this.store.update({
        id: f.id,
        name: f.name,
        level: f.level,
        stats: JSON.stringify(f.stats),
        liked_today: boolToInt(f.likedToday),
        last_like_date: f.lastLikeDate,
        created_at: f.createdAt.getTime()
      }, predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `updateFriend failed: ${JSON.stringify(err)}`);
    }
  }

  async deleteFriend(id: string): Promise<void> {
    if (!this.store) return;
    try {
      const predicates = new relationalStore.RdbPredicates('friends');
      predicates.equalTo('id', id);
      await this.store.delete(predicates);
    } catch (err) {
      hilog.error(0x0000, TAG, `deleteFriend failed: ${JSON.stringify(err)}`);
    }
  }

  async getAllFriends(): Promise<Friend[]> {
    if (!this.store) return [];
    try {
      const predicates = new relationalStore.RdbPredicates('friends');
      const result = await this.store.query(predicates);
      const friends: Friend[] = [];
      while (result.goToNextRow()) {
        const row = result.getRow();
        const f = new Friend();
        f.id = getStringFromBucket(row, 'id');
        f.name = getStringFromBucket(row, 'name', '');
        f.level = getNumberFromBucket(row, 'level', 1);
        try { f.stats = JSON.parse(getStringFromBucket(row, 'stats', '{}')) as FriendStats; } catch { f.stats = { int:5,str:5,vit:5,soc:3,luk:2,foc:5 }; }
        f.likedToday = getNumberFromBucket(row, 'liked_today', 0) === 1;
        f.lastLikeDate = getStringFromBucket(row, 'last_like_date', '');
        f.createdAt = new Date(getNumberFromBucket(row, 'created_at', Date.now()));
        friends.push(f);
      }
      result.close();
      return friends;
    } catch (err) {
      hilog.error(0x0000, TAG, `getAllFriends failed: ${JSON.stringify(err)}`);
      return [];
    }
  }

  close(): void {
    try {
      this.store?.close();
    } catch (err) {
      hilog.error(0x0000, TAG, `Close store failed: ${JSON.stringify(err)}`);
    }
  }
}
