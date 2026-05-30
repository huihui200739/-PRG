/**
 * AI 智能打标签 — 规则引擎 Layer 1
 * 对应开发文档 1.2 节：关键词 + 模式匹配，零延迟
 *
 * 架构：轻量 Trie 树 + 正则匹配，纯本地，延迟 < 5ms
 */

import { AttributeTag, HabitType, Priority, QuestCategory } from '../model/TaskModel';

/** 属性标签词库 */
const ATTRIBUTE_DICT: Record<string, AttributeTag[]> = {
  '学': [AttributeTag.STUDY],
  '复习': [AttributeTag.STUDY],
  '备考': [AttributeTag.STUDY],
  '看书': [AttributeTag.STUDY],
  '课程': [AttributeTag.STUDY],
  '论文': [AttributeTag.STUDY],
  '考试': [AttributeTag.STUDY],
  '阅读': [AttributeTag.STUDY],
  '自学': [AttributeTag.STUDY],
  '健身': [AttributeTag.FITNESS],
  '跑步': [AttributeTag.FITNESS],
  '练腿': [AttributeTag.FITNESS],
  '瑜伽': [AttributeTag.FITNESS],
  '游泳': [AttributeTag.FITNESS],
  '撸铁': [AttributeTag.FITNESS],
  '锻炼': [AttributeTag.FITNESS],
  '运动': [AttributeTag.FITNESS],
  '拉伸': [AttributeTag.FITNESS],
  '周报': [AttributeTag.WORK],
  '方案': [AttributeTag.WORK],
  '会议': [AttributeTag.WORK],
  '到期': [AttributeTag.WORK],
  '汇报': [AttributeTag.WORK],
  '项目': [AttributeTag.WORK],
  '策划': [AttributeTag.WORK],
  '复盘': [AttributeTag.WORK],
  '预算': [AttributeTag.WORK],
  '买菜': [AttributeTag.LIFE],
  '洗衣': [AttributeTag.LIFE],
  '缴费': [AttributeTag.LIFE],
  '取快递': [AttributeTag.LIFE],
  '打扫': [AttributeTag.LIFE],
  '做饭': [AttributeTag.LIFE],
  '理发': [AttributeTag.LIFE],
  '购物': [AttributeTag.LIFE],
  '设计': [AttributeTag.CREATIVE],
  '写作': [AttributeTag.CREATIVE],
  '画画': [AttributeTag.CREATIVE],
  '剪辑': [AttributeTag.CREATIVE],
  '编程': [AttributeTag.CREATIVE],
  '写歌': [AttributeTag.CREATIVE],
  '摄影': [AttributeTag.CREATIVE],
  '番剧': [AttributeTag.FOC],
  '专注': [AttributeTag.FOC],
  '冥想': [AttributeTag.FOC],
  '禅修': [AttributeTag.FOC],
  '正念': [AttributeTag.FOC],
  '深度工作': [AttributeTag.FOC],
  '心流': [AttributeTag.FOC],
  '旅行': [AttributeTag.LUK],
  '探索': [AttributeTag.LUK],
  '新事物': [AttributeTag.LUK],
  '冒险': [AttributeTag.LUK],
  '随机': [AttributeTag.LUK],
  '抽奖': [AttributeTag.LUK],
  '突破舒适区': [AttributeTag.LUK]
};

/** 高优先级关键词 */
const HIGH_PRIORITY_KEYWORDS: string[] = [
  'ddl', 'deadline', '截止', '今天前', '尽快',
  '着急', '加急', '紧急', '马上', '立刻', '立即'
];

/** 负面习惯关键词 */
const NEGATIVE_HABIT_KEYWORDS: string[] = [
  '垃圾食品', '熬夜', '拖延', '刷手机', '抽烟',
  '酗酒', '不运动', '迟到', '发脾气', '暴饮暴食',
  '熬夜', '骂人', '浪费', '冲动消费'
];
const DAILY_KEYWORDS: string[] = ['每天', '每日', '每日打卡', '日常', '例行'];
const EPIC_KEYWORDS: string[] = ['项目', '方案', '策划', '重构', '大版本', '里程碑'];

/** Trie 树节点 */
interface TrieNode {
  children: Map<string, TrieNode>;
  tags: AttributeTag[];
  isEnd: boolean;
}

/** 分析结果接口 */
interface AnalyzeResult {
  attributeTags: AttributeTag[];
  priority: Priority;
  suggestedCategory: QuestCategory;
}

export class RuleEngine {
  private trieRoot: TrieNode;
  private static instance: RuleEngine;

  private constructor() {
    this.trieRoot = { children: new Map(), tags: [], isEnd: false };
    this.buildTrie();
    this.ensureInstance();
  }

  static ensureInstance(): void {
    if (!RuleEngine.instance) {
      RuleEngine.instance = new RuleEngine();
    }
  }

  private ensureInstance(): void {
    RuleEngine.instance = this;
  }

  static getInstance(): RuleEngine {
    return RuleEngine.instance;
  }

  /** 构建 Trie 树 */
  private buildTrie(): void {
    const entries = Object.entries(ATTRIBUTE_DICT);
    for (let i: number = 0; i < entries.length; i++) {
      const keyword: string = entries[i][0] as string;
      const tags: AttributeTag[] = entries[i][1] as AttributeTag[];
      this.insertKeyword(keyword, tags);
    }
  }

  private insertKeyword(keyword: string, tags: AttributeTag[]): void {
    let node: TrieNode = this.trieRoot;
    for (const char of keyword) {
      if (!node.children.has(char)) {
        node.children.set(char, { children: new Map(), tags: [], isEnd: false });
      }
      node = node.children.get(char)!;
    }
    node.isEnd = true;
    node.tags = tags;
  }

  /**
   * 主入口：分析任务标题，返回标签结果
   * 延迟 < 5ms
   */
  analyze(title: string): AnalyzeResult {
    const lowerTitle: string = title.toLowerCase();

    // 1. 属性标签匹配（Trie 树）
    const tags: AttributeTag[] = this.matchAttributes(lowerTitle);

    // 2. 优先级识别
    const priority: Priority = this.detectPriority(lowerTitle);

    // 3. 分类识别
    const category: QuestCategory = this.detectCategory(lowerTitle);

    return {
      attributeTags: tags,
      priority: priority,
      suggestedCategory: category
    };
  }

  /** Trie 树匹配属性标签 */
  private matchAttributes(text: string): AttributeTag[] {
    const matchedTags: Set<AttributeTag> = new Set<AttributeTag>();

    for (let i: number = 0; i < text.length; i++) {
      let node: TrieNode = this.trieRoot;
      for (let j: number = i; j < text.length; j++) {
        const char: string = text[j];
        if (!node.children.has(char)) break;
        node = node.children.get(char)!;
        if (node.isEnd) {
          node.tags.forEach((tag: AttributeTag) => matchedTags.add(tag));
        }
      }
    }

    // 去重
    const result: AttributeTag[] = Array.from(matchedTags);
    if (result.length === 0) {
      result.push(AttributeTag.LIFE);
    }
    return result;
  }

  /** 优先级检测 */
  private detectPriority(text: string): Priority {
    for (const kw of HIGH_PRIORITY_KEYWORDS) {
      if (text.includes(kw)) return Priority.HIGH;
    }

    // 正则匹配日期短语（如 "5月10日前"）
    if (/\d+月\d+日[前后底]/.test(text)) return Priority.HIGH;
    if (/\d+\/\d+\s*ddl/i.test(text)) return Priority.HIGH;

    return Priority.NORMAL;
  }

  /** 分类检测 */
  private detectCategory(text: string): QuestCategory {
    for (const kw of DAILY_KEYWORDS) {
      if (text.includes(kw)) return QuestCategory.DAILY;
    }
    for (const kw of EPIC_KEYWORDS) {
      if (text.includes(kw)) return QuestCategory.EPIC_QUEST;
    }
    return QuestCategory.SIDE_QUEST;
  }

  /** 检测是否为负面习惯 */
  detectNegativeHabit(title: string): boolean {
    for (const kw of NEGATIVE_HABIT_KEYWORDS) {
      if (title.includes(kw)) return true;
    }
    return false;
  }

  parseTimeExpression(title: string): Date | null {
    const now: Date = new Date();
    let target: Date = new Date(now);
    let matched: boolean = false;

    if (/明天/.test(title)) {
      target.setDate(target.getDate() + 1);
      matched = true;
    }
    if (/后天/.test(title)) {
      target.setDate(target.getDate() + 2);
      matched = true;
    }
    if (/下周/.test(title)) {
      target.setDate(target.getDate() + 7);
      matched = true;
    }
    const timeMatch: RegExpMatchArray | null = title.match(/(早上|下午|晚上|凌晨)?\s*(\d+)[点时:]/);
    if (timeMatch) {
      let hour: number = parseInt(timeMatch[2]);
      const period: string = timeMatch[1];
      if (period === '下午' && hour < 12) hour += 12;
      if (period === '晚上' && hour < 20) hour += 12;
      target.setHours(hour, 0, 0, 0);
      matched = true;
    }
    const dateMatch: RegExpMatchArray | null = title.match(/(\d+)[月\-\/](\d+)[日]?/);
    if (dateMatch) {
      const month: number = parseInt(dateMatch[1]);
      const day: number = parseInt(dateMatch[2]);
      target.setMonth(month - 1, day);
      matched = true;
    }
    return matched ? target : null;
  }

  detectRepeatPattern(title: string): string {
    if (/每天|每日|每天打卡/.test(title)) return 'daily';
    if (/每周/.test(title)) return 'weekly';
    if (/每月/.test(title)) return 'monthly';
    return 'none';
  }
}
