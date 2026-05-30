/**
 * AI 智能打标 — 编排器
 * 对应开发文档 1.2 节：双层打标引擎调度中心
 *
 * 架构：
 *   Layer 1: RuleEngine（规则引擎，主力，< 5ms）
 *   Layer 2: 端侧小模型（预留接口，< 50ms）
 *   Layer 3: 云端标注（预留接口，200-500ms）
 */

import { AttributeTag, Priority, QuestCategory } from '../model/TaskModel';
import { RuleEngine } from './RuleEngine';

export interface TagResult {
  attributeTags: AttributeTag[];
  priority: Priority;
  suggestedCategory: QuestCategory;
  engineLayer: number; // 1=规则引擎, 2=端侧模型, 3=云端
  confidence: number;  // 0-1
}

export class TagEngine {
  private ruleEngine: RuleEngine;
  private static instance: TagEngine;

  private constructor() {
    this.ruleEngine = RuleEngine.getInstance();
  }

  static getInstance(): TagEngine {
    if (!TagEngine.instance) {
      RuleEngine.ensureInstance();
      TagEngine.instance = new TagEngine();
    }
    return TagEngine.instance;
  }

  /**
   * 主入口：分析任务标题
   * 默认走 Layer 1 规则引擎，Layer 2/3 作为渐进增强
   */
  async analyze(title: string, useModel: boolean = false): Promise<TagResult> {
    // Layer 1: 规则引擎（主力，零延迟）
    const ruleResult = this.ruleEngine.analyze(title);

    const result: TagResult = {
      attributeTags: ruleResult.attributeTags,
      priority: ruleResult.priority,
      suggestedCategory: ruleResult.suggestedCategory,
      engineLayer: 1,
      confidence: 0.75
    };

    // Layer 2: 端侧模型（预留接口）
    if (useModel) {
      // TODO: 集成 MindSpore Lite 或 TensorFlow Lite Micro
      // const modelResult = await this.localModelInference(title);
      // if (modelResult.confidence > result.confidence) { ... }
    }

    return result;
  }

  /**
   * 预留：AI 润色 — 云端细粒度意图理解
   * 对应文档 Layer 3：上传到华为云 ModelArts
   */
  async aiPolish(title: string): Promise<string> {
    // TODO: 接入华为云 ModelArts API
    // 返回结构化任务描述
    return `[AI润色] ${title}`;
  }

  /**
   * 预留：端侧模型推理接口
   */
  private async localModelInference(title: string): Promise<TagResult | null> {
    // TODO: 加载预置模型（< 10MB），执行文本分类推理
    return null;
  }
}
