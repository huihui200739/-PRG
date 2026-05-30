import os

ipath = r"C:\Users\huihui\Desktop\appcreat\entry\src\main\ets\pages\Index.ets"

content = """/**
 * Index v9.0 — 深色玻璃胶囊导航
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { MockDataSeeder } from '../data/MockDataSeeder';
import { AppTheme } from '../common/constants/AppTheme';
import { HomePage } from './HomePage';
import { QuestsPage } from './QuestsPage';
import { QuickAddModal } from './QuickAddModal';
import { CampPage } from './CampPage';
import { ProfilePage } from './ProfilePage';
import { BossBattlePage } from './BossBattlePage';
import { FeedbackEngine, FeedbackType } from '../engine/FeedbackEngine';

@Entry
@Component
struct Index {
  @State currentTab: number = 0;
  @State showQuickAdd: boolean = false;
  @State isReady: boolean = false;
  @StorageLink('bossActive') bossActive: boolean = false;
  @StorageLink('launchBossBattle') launchBossBattle: boolean = false;
  @StorageProp('campUnlocked') campUnlocked: boolean = true;
  @StorageProp('profileUnlocked') profileUnlocked: boolean = true;

  private globalState: GlobalState = GlobalState.getInstance();

  async aboutToAppear(): Promise<void> {
    const hasData = await this.globalState.loadFromDatabase();

    if (!hasData) {
      MockDataSeeder.seedIfEmpty(this.globalState);
      await this.globalState.persistAll();
    }

    this.globalState.syncToAppStorage();
    this.isReady = true;

    if (this.launchBossBattle) {
      this.bossActive = true;
      this.launchBossBattle = false;
    }
  }

  build() {
    Stack() {
      if (this.isReady) {
        Column() {
          if (this.currentTab === 0) {
            HomePage()
          } else if (this.currentTab === 1) {
            QuestsPage()
          } else if (this.currentTab === 2) {
            ProfilePage()
          } else {
            CampPage()
          }
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F7F5FF')

        this.CapsuleNav()
      } else {
        Column() {
          Text('\U0001f4a1')
            .fontSize(48)
            .fontColor('#7C5CE7')
            .opacity(0.6)
          Text('\u4eba\u751fRPG')
            .fontSize(16)
            .fontColor(AppTheme.TEXT_SECONDARY)
            .margin({ top: 12 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFFFFF')
      }

      if (this.showQuickAdd) {
        QuickAddModal({ onClose: () => { this.showQuickAdd = false; } })
      }

      if (this.bossActive) {
        BossBattlePage({
          onBattleEnd: (won: boolean) => {
            this.bossActive = false;
            this.globalState.endBossBattle(won);
            this.globalState.syncToAppStorage();
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  CapsuleNav() {
    Stack() {
      Row() {
        this.NavTab('\u4e16\u754c', 0)
        this.NavTab('\u5192\u9669', 1)

        Column()
          .layoutWeight(1)
          .height('100%')

        this.NavTab('\u6863\u6848', 2)
        this.NavTab('\u8425\u5730', 3)
      }
      .height(72)
      .padding({ left: 24, right: 24 })
      .backgroundColor('rgba(35, 30, 55, 0.78)')
      .backdropBlur(25)
      .borderRadius(32)

      Button() {
        Text('+')
          .fontSize(26)
          .fontColor(Color.White)
          .fontWeight(FontWeight.REGULAR)
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(Color.Transparent)
      .linearGradient({
        angle: 90,
        colors: [['#A78BFA', 0], ['#8B5CF6', 1]]
      })
      .position({ x: '50%', y: 6 })
      .translate({ x: '-50%' })
      .onClick(() => {
        this.showQuickAdd = true
        FeedbackEngine.play(FeedbackType.QUICK_ADD_OPEN)
      })
    }
    .position({ bottom: 0 })
  }

  @Builder
  NavTab(label: string, index: number) {
    Column({ space: 2 }) {
      Text(label)
        .fontSize(11)
        .fontWeight(this.currentTab === index ? 600 : 500)
        .fontColor(this.currentTab === index ? '#8B5CF6' : '#A1A1AA')
    }
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
    .onClick(() => {
      this.currentTab = index
      FeedbackEngine.play(FeedbackType.TAB_SWITCH)
    })
  }
}
"""

with open(ipath, "w", encoding="utf-8") as f:
    f.write(content)

checks = [
    ("braces", content.count("{") == content.count("}")),
    ("Stack layout", "CapsuleNav() {\n    Stack()" in content),
    ("centerX=50%", "x: '50%', y: 6" in content),
    ("btn 48vp", ".width(48)\n      .height(48)" in content),
    ("float 6vp", "y: 6" in content),
    ("height 72", ".height(72)" in content),
    ("radius 32", "borderRadius(32)" in content),
    ("padding 24", "padding({ left: 24, right: 24 })" in content),
    ("no btn shadow", "'rgba(139, 92, 246, 0.3)'" not in content),
    ("glass bg", "rgba(35, 30, 55, 0.78)" in content),
    ("no white capsule", "Color.White" not in content[content.find("CapsuleNav"):content.find("CapsuleNav")+500]),
]

for label, ok in checks:
    print(f"  [{'OK' if ok else 'FAIL'}] {label}")

print(f"\nbraces: {content.count('{')}/{content.count('}')}")
