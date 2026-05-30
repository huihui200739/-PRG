/**
 * 好友/对手实体模型
 * P2: 本地对手系统，用于社交激励
 */

export class Friend {
  id: string = '';
  name: string = '';
  level: number = 1;
  stats: FriendStats = { int: 5, str: 5, vit: 5, soc: 3, luk: 2, foc: 5 };
  likedToday: boolean = false;
  lastLikeDate: string = '';
  createdAt: Date = new Date();

  static create(name: string, userLevel: number): Friend {
    const f = new Friend();
    f.id = `fr_${Date.now()}_${Math.random().toString(36).slice(2, 6)}`;
    f.name = name;
    f.level = Math.max(1, userLevel + Math.floor(Math.random() * 11) - 5); // +/-5 levels
    f.stats = Friend.generateStats(f.level);
    f.likedToday = false;
    f.lastLikeDate = '';
    f.createdAt = new Date();
    return f;
  }

  static generateStats(level: number): FriendStats {
    const base = level * 2 + 5;
    return {
      int: base + Math.floor(Math.random() * 10),
      str: base + Math.floor(Math.random() * 10),
      vit: base + Math.floor(Math.random() * 10),
      soc: base + Math.floor(Math.random() * 8),
      luk: base + Math.floor(Math.random() * 12),
      foc: base + Math.floor(Math.random() * 8)
    };
  }

  get totalPower(): number {
    return this.stats.int + this.stats.str + this.stats.vit +
           this.stats.soc + this.stats.luk + this.stats.foc;
  }
}

export interface FriendStats {
  int: number;
  str: number;
  vit: number;
  soc: number;
  luk: number;
  foc: number;
}
