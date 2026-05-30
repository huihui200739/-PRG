/**
 * Task / Quest 实体模型
 * 对应开发文档 1.3.1 节定义 */

export enum QuestCategory {
  DAILY = 'Daily',
  EPIC_QUEST = 'EpicQuest',
  SIDE_QUEST = 'SideQuest'
}

export enum AttributeTag {
  STUDY = 'STUDY',
  FITNESS = 'FITNESS',
  WORK = 'WORK',
  LIFE = 'LIFE',
  CREATIVE = 'CREATIVE',
  SOCIAL = 'SOCIAL',
  FOC = 'FOC',
  LUK = 'LUK'
}

export enum HabitType {
  POSITIVE = 'POSITIVE',
  NEGATIVE = 'NEGATIVE',
  BIDIRECTIONAL = 'BIDIRECTIONAL'
}

export enum Priority {
  NORMAL = 'NORMAL',
  HIGH = 'HIGH',
  HELL = 'HELL'
}

export enum QuestStatus {
  TODO = 'TODO',
  IN_PROGRESS = 'IN_PROGRESS',
  DONE = 'DONE',
  OVERDUE = 'OVERDUE',
  ABANDONED = 'ABANDONED',
  DELETED = 'DELETED'
}

export interface CompletionReward {
  xp: number;
  gold: number;
}

export class Quest {
  id: string = '';
  title: string = '';
  description: string = '';
  category: QuestCategory = QuestCategory.SIDE_QUEST;
  attributeTags: AttributeTag[] = [];
  priority: Priority = Priority.NORMAL;
  xpReward: number = 10;
  deadline: Date | null = null;
  status: QuestStatus = QuestStatus.TODO;
  focusMinutes: number = 0;
  createdAt: Date = new Date();
  completedAt: Date | null = null;
  parentQuestId: string | null = null;
  snoozeCount: number = 0;
  snoozedUntil: Date | null = null;
  deletedAt: Date | null = null;
  sortOrder: number = 0;
  habitType: HabitType = HabitType.POSITIVE;

  /** 根据标题估算 XP 奖励 */
  estimateXp(): number {
    switch (this.priority) {
      case Priority.HELL: return 60 + Math.floor(this.focusMinutes / 25) * 25;
      case Priority.HIGH: return 40 + Math.floor(this.focusMinutes / 25) * 18;
      default: return 25 + Math.floor(this.focusMinutes / 25) * 12;
    }
  }

  /** 检查是否逾期 */
  isOverdue(): boolean {
    if (!this.deadline) return false;
    return new Date() > this.deadline && this.status === QuestStatus.TODO;
  }

  /** 计算完成奖励 */
  getCompletionReward(): CompletionReward {
    const xp = this.xpReward;
    let gold = 20;
    if (this.priority === Priority.HELL) gold = 100;
    else if (this.priority === Priority.HIGH) gold = 50;
    const reward: CompletionReward = { xp, gold };
    return reward;
  }
}
