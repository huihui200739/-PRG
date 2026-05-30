/**
 * Avatar 数字分身实体模型
 * 对应开发文档 1.3.2 节定义 */

export interface AvatarStats {
  int: number;
  str: number;
  vit: number;
  soc: number;
  luk: number;
  foc: number;
}

export interface Equipment {
  id: string;
  name: string;
  icon: string;
  enhancementLevel: number;
  slot: 'weapon' | 'armor';
  rarity: 'common' | 'rare' | 'epic' | 'legendary';
}

export interface ExpResult {
  leveled: boolean;
  levels: number;
}

interface TitleEntry {
  level: number;
  title: string;
}

export class Avatar {
  level: number = 1;
  exp: number = 0;
  expToNext: number = 100;
  stats: AvatarStats = { int: 5, str: 5, vit: 5, soc: 3, luk: 2, foc: 5 };
  hp: number = 100;
  maxHp: number = 100;
  equippedWeapon: Equipment | null = null;
  equippedArmor: Equipment | null = null;
  currentTitle: string = '新手冒险者';
  live2dModelId: string = 'default_model';
  weaknessUntil: Date | null = null;
  joinDays: number = 1;
  nickname: string = 'Achiever_Zero';

  addExp(amount: number): ExpResult {
    this.exp += amount;
    let levels: number = 0;
    while (this.exp >= this.expToNext) {
      this.exp -= this.expToNext;
      this.levelUp();
      levels += 1;
    }
    const result: ExpResult = { leveled: levels > 0, levels: levels };
    return result;
  }

  private levelUp(): void {
    this.level += 1;
    this.expToNext = Avatar.expForLevel(this.level);

    const newStats: AvatarStats = {
      int: this.stats.int + 1,
      str: this.stats.str + 1,
      vit: this.stats.vit + 1,
      soc: this.stats.soc + (this.level % 5 === 0 ? 1 : 0),
      luk: this.stats.luk + (this.level % 5 === 0 ? 1 : 0),
      foc: this.stats.foc + 1
    };
    this.stats = newStats;

    this.maxHp += 10;
    this.hp = this.maxHp;
    this.updateTitle();
  }

  private updateTitle(): void {
    const titles: TitleEntry[] = [
      { level: 1, title: '新手冒险者' },
      { level: 10, title: '见习勇者' },
      { level: 25, title: '王国骑士' },
      { level: 50, title: '圣殿英雄' },
      { level: 75, title: '传奇领主' },
      { level: 99, title: '现实征服者' }
    ];
    for (let i: number = titles.length - 1; i >= 0; i--) {
      if (this.level >= titles[i].level) {
        this.currentTitle = titles[i].title;
        break;
      }
    }
  }

  takeDamage(amount: number): void {
    this.hp = Math.max(0, this.hp - amount);
  }

  heal(amount: number): void {
    this.hp = Math.min(this.maxHp, this.hp + amount);
  }

  equip(item: Equipment): void {
    if (item.slot === 'weapon') {
      this.equippedWeapon = item;
      this.stats.str += item.enhancementLevel;
    } else {
      this.equippedArmor = item;
      this.stats.vit += item.enhancementLevel;
    }
  }

  static expForLevel(level: number): number {
    return Math.max(100, Math.floor(50 * Math.pow(level, 1.2)));
  }

  static capForLevel(level: number): number {
    return level * 3 + 15;
  }

  isStatCapped(stat: string): boolean {
    const cap = Avatar.capForLevel(this.level);
    const val: number = this.getStatValue(stat);
    return val >= cap;
  }

  private getStatValue(key: string): number {
    switch (key) {
      case 'int': return this.stats.int;
      case 'str': return this.stats.str;
      case 'vit': return this.stats.vit;
      case 'soc': return this.stats.soc;
      case 'luk': return this.stats.luk;
      case 'foc': return this.stats.foc;
      default: return 0;
    }
  }

  addStatWithCap(statKey: string, amount: number, level: number): number {
    const cap = Avatar.capForLevel(level);
    const current = this.getStatValue(statKey);
    const actualGain = Math.min(amount, Math.max(0, cap - current));
    if (actualGain > 0) {
      this.applyStatDelta(statKey, actualGain);
    }
    return actualGain;
  }

  applyStatDelta(key: string, delta: number): void {
    switch (key) {
      case 'int': this.stats.int += delta; break;
      case 'str': this.stats.str += delta; break;
      case 'vit': this.stats.vit += delta; break;
      case 'soc': this.stats.soc += delta; break;
      case 'luk': this.stats.luk += delta; break;
      case 'foc': this.stats.foc += delta; break;
      default: break;
    }
  }
}
