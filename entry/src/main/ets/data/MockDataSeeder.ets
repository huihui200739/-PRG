/**
 * 演示数据 — 对齐设计稿文案与数值
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestCategory, QuestStatus, Priority, AttributeTag, HabitType } from '../model/TaskModel';

export class MockDataSeeder {
  /** 仅在首次启动（RDB 无数据）时由 Index 调用 */
  static seedIfEmpty(state: GlobalState): void {
    state.tasks = [];

    const samples: Quest[] = [
      MockDataSeeder.makeQuest(
        '深度学习：欧拉计划 #62',
        '完成集合中的50道题目。',
        QuestCategory.DAILY,
        [AttributeTag.STUDY],
        Priority.HIGH,
        90,
        null,
        0
      ),
      MockDataSeeder.makeQuest(
        '晨跑：公园环线',
        '5公里中等配速跑步。',
        QuestCategory.DAILY,
        [AttributeTag.FITNESS],
        Priority.NORMAL,
        45,
        null,
        1
      ),
      MockDataSeeder.makeQuest(
        '与 Alex 通话',
        '讨论新项目的架构方案。',
        QuestCategory.SIDE_QUEST,
        [AttributeTag.CREATIVE],
        Priority.NORMAL,
        30,
        null,
        2
      ),
      MockDataSeeder.makeQuest(
        '采购食材',
        '为晚餐聚会购买食材。',
        QuestCategory.DAILY,
        [AttributeTag.LIFE],
        Priority.NORMAL,
        60,
        null,
        3
      ),
      MockDataSeeder.makeQuest(
        '阅读《代码整洁之道》第4章',
        '重点关注错误处理模式。',
        QuestCategory.EPIC_QUEST,
        [AttributeTag.STUDY],
        Priority.NORMAL,
        45,
        null,
        4
      ),
      MockDataSeeder.makeQuest(
        '史诗：上线副项目',
        '完成更多任务以解锁。',
        QuestCategory.EPIC_QUEST,
        [AttributeTag.WORK],
        Priority.HIGH,
        0,
        null,
        5
      ),
      MockDataSeeder.makeQuest(
        '避免垃圾食品',
        '抵制不健康零食的诱惑。',
        QuestCategory.DAILY,
        [AttributeTag.LIFE],
        Priority.NORMAL,
        0,
        null,
        6,
        HabitType.BIDIRECTIONAL
      ),
      MockDataSeeder.makeQuest(
        '不再深夜打游戏',
        '午夜之后停止游戏。',
        QuestCategory.DAILY,
        [AttributeTag.LIFE],
        Priority.HIGH,
        0,
        null,
        7,
        HabitType.NEGATIVE
      )
    ];

    samples.forEach(q => state.tasks.push(q));

    state.avatar.level = 24;
    state.avatar.exp = 1200;
    state.avatar.expToNext = 2277;
    state.avatar.stats = { int: 87, str: 71, vit: 65, soc: 58, luk: 42, foc: 72 };
    state.avatar.hp = 120;
    state.avatar.maxHp = 170;
    state.avatar.currentTitle = '现实征服者';
    state.avatar.nickname = '成就者_零';
    state.gold = 8620;
    state.crystals = 12450;
    state.pet.name = 'Lumina';
    state.pet.type = 'Cyber Fox';
    state.pet.level = 18;
    state.pet.mood = 85;
    state.pet.hunger = 80;
    state.pet.bondLevel = 4;
    state.pet.bondExp = 320;
    state.totalTasksCompleted = 1248;
    state.totalFocusMinutes = 523 * 60;
    state.dailyStreak = 128;
    state.reputation = 175;
    state.createdAt = '2025-06-01';
    state.campUnlocked = true;
    state.profileUnlocked = true;
    state.syncToAppStorage();
  }

  private static makeQuest(
    title: string,
    description: string,
    category: QuestCategory,
    tags: AttributeTag[],
    priority: Priority,
    focusMinutes: number,
    deadline: Date | null,
    sortOrder: number,
    habitType: HabitType = HabitType.POSITIVE
  ): Quest {
    const q = new Quest();
    q.id = MockDataSeeder.uuid();
    q.title = title;
    q.description = description;
    q.category = category;
    q.attributeTags = tags;
    q.priority = priority;
    q.focusMinutes = focusMinutes;
    q.deadline = deadline;
    q.status = QuestStatus.TODO;
    q.xpReward = q.estimateXp();
    q.createdAt = new Date();
    q.sortOrder = sortOrder;
    q.habitType = habitType;
    return q;
  }

  private static uuid(): string {
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
      const r = Math.random() * 16 | 0;
      const v = c === 'x' ? r : (r & 0x3 | 0x8);
      return v.toString(16);
    });
  }
}
