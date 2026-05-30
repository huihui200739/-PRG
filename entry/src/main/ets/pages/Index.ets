/**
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
          .layoutWeight(1)
          .backgroundColor('#F7F5FF')

          this.CapsuleNav()
        }
        .width('100%')
        .height('100%')
      } else {
        Column() {
          Text('💡')
            .fontSize(48)
            .fontColor('#7C5CE7')
            .opacity(0.6)
          Text('人生RPG')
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
        this.NavTab('世界', 0)
        this.NavTab('冒险', 1)

        Column()
          .layoutWeight(1)
          .height('100%')

        this.NavTab('档案', 2)
        this.NavTab('营地', 3)
      }
      .width('100%')
      .height(72)
      .backgroundColor('rgba(35, 30, 55, 0.78)')
      .backdropBlur(25)
      .borderRadius(32)

      Button() {
        Text('+')
          .fontSize(26)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Regular)
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor('rgba(35, 30, 55, 0.78)')
      .backdropBlur(25)
      .position({ x: '50%', y: 6 })
      .translate({ x: '-50%' })
      .onClick(() => {
        this.showQuickAdd = true
        FeedbackEngine.play(FeedbackType.QUICK_ADD_OPEN)
      })
    }
    .padding({ left: 20, right: 20 })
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