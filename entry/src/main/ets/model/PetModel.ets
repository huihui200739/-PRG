/**
 * Pet 共生宠物实体模型
 * 对应开发文档 1.3.3 节定义 — 含完整状态机
 */

export enum PetMood {
  HAPPY = 'HAPPY',
  NORMAL = 'NORMAL',
  SAD = 'SAD',
  WEAK = 'WEAK'
}

export interface DispatchResult {
  gold: number;
  fragment: number;
  item: string;
}

export class Pet {
  name: string = 'Lumina';
  type: string = 'CyberFox';
  level: number = 1;
  mood: number = 50;        // 0-100
  hunger: number = 80;      // 0-100
  bondExp: number = 0;      // 羁绊经验
  bondLevel: number = 1;    // 羁绊等级
  bonusRate: number = 0;    // 外派收益加成率
  dispatchAvailable: boolean = true;
  dispatchCooldown: Date | null = null;
  consecutiveCheckins: number = 0;
  overdueCount: number = 0;

  /** 宠物状态机 */
  getMoodState(): PetMood {
    if (this.overdueCount >= 3) return PetMood.WEAK;
    if (this.consecutiveCheckins >= 3) return PetMood.HAPPY;
    if (this.consecutiveCheckins === 0 && this.overdueCount >= 2) return PetMood.SAD;
    return PetMood.NORMAL;
  }

  /** 每日打卡 */
  dailyCheckin(): void {
    this.consecutiveCheckins += 1;
    this.mood = Math.min(100, this.mood + 10);
    this.hunger = Math.min(100, this.hunger + 5);
    this.calculateBonusRate();
  }

  /** 逾期惩罚 */
  onOverdue(): void {
    this.overdueCount += 1;
    this.consecutiveCheckins = 0;
    this.mood = Math.max(0, this.mood - 15);
    this.calculateBonusRate();
  }

  /** 外派探险 */
  canDispatch(focusMinutes: number): boolean {
    return this.dispatchAvailable && focusMinutes >= 25 && this.getMoodState() !== PetMood.WEAK;
  }

  /** 执行外派 */
  dispatch(focusMinutes: number): DispatchResult {
    const baseGold = 50;
    const bonus = Math.floor(baseGold * this.bonusRate);
    const fragmentChance = Math.random() > 0.6 ? 1 : 0;

    // 消耗专注时长
    const cost = 25;
    const result: DispatchResult = {
      gold: baseGold + bonus,
      fragment: fragmentChance,
      item: fragmentChance > 0 ? 'theme_fragment' : 'none'
    };

    // 冷却
    this.dispatchAvailable = false;
    this.dispatchCooldown = new Date(Date.now() + 2 * 60 * 60 * 1000);
    return result;
  }

  /** 计算外派收益加成 */
  private calculateBonusRate(): void {
    const moodRate = (this.mood / 100) * 0.3;
    const hungerRate = (this.hunger / 100) * 0.1;
    const bondBonus = (this.bondLevel - 1) * 0.05;
    this.bonusRate = moodRate + hungerRate + bondBonus;

    // 状态机额外加成
    const state = this.getMoodState();
    if (state === PetMood.HAPPY) this.bonusRate += 0.2;
    if (state === PetMood.SAD) this.bonusRate -= 0.3;
  }

  /** 增加羁绊经验 */
  addBondExp(amount: number): void {
    this.bondExp += amount;
    const threshold = this.bondLevel * 100;
    if (this.bondExp >= threshold) {
      this.bondExp -= threshold;
      this.bondLevel += 1;
    }
  }
}
