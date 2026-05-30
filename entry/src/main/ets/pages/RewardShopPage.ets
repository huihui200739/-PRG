/**
 * 自定义奖励商店
 * v5.0: 浅色主题翻新
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { DatabaseHelper, CustomReward } from '../data/DatabaseHelper';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { CleanCard } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { ConfirmDialog } from '../components/base/ConfirmDialog';

@Entry
@Component
struct RewardShopPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State rewards: CustomReward[] = [];
  @State isLoading: boolean = true;
  @State showAddSheet: boolean = false;
  @State newRewardName: string = '';
  @State newRewardPrice: string = '100';
  @State showBuyConfirm: boolean = false;
  @State selectedReward: CustomReward | null = null;

  private dbHelper: DatabaseHelper | null = null;
  insufficientGoldDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '金币不足',
      message: '',
      primaryText: '确定',
      onPrimary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  buySuccessDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '购买成功!',
      message: '享受你的奖励吧~',
      primaryText: '太棒了',
      onPrimary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  deleteRewardDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '删除奖励',
      message: '',
      primaryText: '删除',
      secondaryText: '取消',
      onPrimary: () => {},
      onSecondary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.dbHelper = this.globalState.getDbHelper();
    this.loadRewards();
    this.applyWeeklyDiscount();
  }

  async loadRewards(): Promise<void> {
    if (!this.dbHelper) {
      this.isLoading = false;
      return;
    }
    const rewards = await this.dbHelper.getAllCustomRewards();
    this.rewards = rewards;
    this.isLoading = false;
  }

  applyWeeklyDiscount(): void {
    const nonDiscounted = this.rewards.filter((r: CustomReward) => !r.discounted);
    if (nonDiscounted.length > 0) {
      const target = nonDiscounted[Math.floor(Math.random() * nonDiscounted.length)];
      target.discounted = true;
      target.discountPct = Math.floor(Math.random() * 21) + 10;
      this.dbHelper?.updateCustomReward(target);
    }
  }

  async addReward(): Promise<void> {
    if (!this.newRewardName.trim() || !this.dbHelper) return;
    const price = parseInt(this.newRewardPrice) || 100;
    const reward: CustomReward = {
      id: `rw_${Date.now()}`,
      name: this.newRewardName.trim(),
      price: price,
      wishlisted: false,
      discounted: false,
      discountPct: 0,
      createdAt: new Date()
    };
    await this.dbHelper.insertCustomReward(reward);
    this.rewards.push(reward);
    this.newRewardName = '';
    this.newRewardPrice = '100';
    this.showAddSheet = false;
  }

  async deleteReward(reward: CustomReward): Promise<void> {
    if (!this.dbHelper) return;
    await this.dbHelper.deleteCustomReward(reward.id);
    this.rewards = this.rewards.filter((r: CustomReward) => r.id !== reward.id);
  }

  async toggleWishlist(reward: CustomReward): Promise<void> {
    if (!this.dbHelper) return;
    reward.wishlisted = !reward.wishlisted;
    await this.dbHelper.updateCustomReward(reward);
    this.rewards = [...this.rewards];
  }

  buyReward(reward: CustomReward): void {
    const price = reward.discounted
      ? Math.floor(reward.price * (1 - reward.discountPct / 100))
      : reward.price;

    if (this.globalState.gold < price) {
      this.insufficientGoldDialogController = new CustomDialogController({
        builder: ConfirmDialog({
          title: '金币不足',
          message: `还需要 ${price - this.globalState.gold} 金币`,
          primaryText: '确定',
          onPrimary: () => {}
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center
      });
      this.insufficientGoldDialogController.open();
      return;
    }

    this.selectedReward = reward;
    this.showBuyConfirm = true;
  }

  async confirmBuy(): Promise<void> {
    if (!this.selectedReward) return;
    const price = this.selectedReward.discounted
      ? Math.floor(this.selectedReward.price * (1 - this.selectedReward.discountPct / 100))
      : this.selectedReward.price;

    this.globalState.gold -= price;
    this.globalState.syncToAppStorage();
    this.globalState.persistAll();

    this.showBuyConfirm = false;
    this.selectedReward = null;

    this.buySuccessDialogController.open();
  }

  build() {
    Stack() {
      if (this.globalState.focusMode) {
        Column().width('100%').height('100%').backgroundColor('#0A0E17')
      } else {
        CosmicCanvasBackdrop()
      }

      Column() {
        AppTopHeader({ title: '奖杯架', showBack: true })

        // Balance bar
        Column() {
          CleanCard({ cardWidth: '100%', paddingSize: 14 }) {
            Row() {
              Text('💰')
                .fontSize(20)
              Column() {
                Text('我的金币')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_MUTED)
                Text(`${this.globalState.gold}`)
                  .fontSize(22)
                  .fontColor(AppTheme.ACCENT_AMBER)
                  .fontWeight(FontWeight.Bold)
              }
              .margin({ left: 10 })
              .alignItems(HorizontalAlign.Start)

              Blank()

              Button() {
                Text('+ 新增奖励')
                  .fontSize(11)
                  .fontColor(Color.White)
              }
              .height(32)
              .padding({ left: 14, right: 14 })
              .backgroundColor(AppTheme.BRAND_PURPLE)
              .borderRadius(16)
              .onClick(() => { this.showAddSheet = true; })
            }
            .width('100%')
          }
        }
        .margin({ left: 14, right: 14, top: 8 })

        Scroll() {
          Column() {
            // Wishlist section
            if (this.wishlistedRewards().length > 0) {
              Text('❤️ 心愿单')
                .fontSize(12)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .fontWeight(FontWeight.Bold)
                .alignSelf(ItemAlign.Start)
                .margin({ left: 14, top: 16, bottom: 8 })

              Scroll() {
                Row() {
                  ForEach(this.wishlistedRewards(), (reward: CustomReward) => {
                    this.RewardCard(reward)
                  })
                }
                .padding({ left: 14, right: 14 })
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .height(140)
            }

            // All rewards
            Row() {
              Text('📦 全部奖励')
                .fontSize(12)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .fontWeight(FontWeight.Bold)
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
            .padding({ left: 14 })
            .margin({ top: 16, bottom: 8 })

            if (this.isLoading) {
              Column() {
                LoadingProgress().width(32).height(32).color(AppTheme.BRAND_PURPLE)
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.Center)
            } else if (this.rewards.length === 0) {
              Column() {
                Text('🏹')
                  .fontSize(48)
                  .opacity(0.4)
                Text('还没有自定义奖励')
                  .fontSize(14)
                  .fontColor(AppTheme.TEXT_MUTED)
                  .margin({ top: 8 })
                Text('点击"新增奖励"来添加你想要的')
                  .fontSize(11)
                  .fontColor(AppTheme.TEXT_DIM)
                  .margin({ top: 4 })
              }
              .width('100%')
              .layoutWeight(1)
              .justifyContent(FlexAlign.Center)
            } else {
              Grid() {
                ForEach(this.rewards, (reward: CustomReward) => {
                  GridItem() {
                    this.RewardCardFull(reward)
                  }
                })
              }
              .columnsTemplate('1fr 1fr')
              .rowsGap(12)
              .columnsGap(12)
              .padding({ left: 14, right: 14 })
              .layoutWeight(1)
            }
          }
          .width('100%')
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      if (this.showAddSheet) {
        this.AddRewardSheet()
      }

      if (this.showBuyConfirm && this.selectedReward) {
        this.BuyConfirmDialog(this.selectedReward)
      }
    }
    .width('100%')
    .height('100%')
  }

  wishlistedRewards(): CustomReward[] {
    return this.rewards.filter((r: CustomReward) => r.wishlisted);
  }

  @Builder
  RewardCard(reward: CustomReward) {
    Stack({ alignContent: Alignment.TopEnd }) {
      CleanCard({ cardWidth: 130, paddingSize: 12 }) {
        Column() {
          Text(this.rewardIcon(reward.name))
            .fontSize(28)

          Text(reward.name)
            .fontSize(12)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 6 })

          if (reward.discounted) {
            Row() {
              Text(`${reward.price}`)
                .fontSize(10)
                .fontColor(AppTheme.TEXT_DIM)
                .decoration({ type: TextDecorationType.LineThrough })
              Text(` ${Math.floor(reward.price * (1 - reward.discountPct / 100))}G`)
                .fontSize(13)
                .fontColor(AppTheme.ACCENT_RED)
                .fontWeight(FontWeight.Bold)
            }
            .margin({ top: 4 })
          } else {
            Text(`${reward.price}G`)
              .fontSize(13)
              .fontColor(AppTheme.ACCENT_AMBER)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 4 })
          }

          Button('购买')
            .fontSize(10)
            .fontColor(Color.White)
            .height(26)
            .width('100%')
            .backgroundColor(AppTheme.BRAND_INDIGO)
            .borderRadius(8)
            .margin({ top: 6 })
            .onClick(() => { this.buyReward(reward); })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }

      Text(reward.wishlisted ? '❤️' : '🤍')
        .fontSize(16)
        .margin({ right: 6, top: 6 })
        .onClick(() => { this.toggleWishlist(reward); })
    }
    .width(130)
    .margin({ right: 8 })
  }

  @Builder
  RewardCardFull(reward: CustomReward) {
    Stack({ alignContent: Alignment.TopEnd }) {
      CleanCard({ cardWidth: '100%', paddingSize: 14 }) {
        Column() {
          Text(this.rewardIcon(reward.name))
            .fontSize(32)

          Text(reward.name)
            .fontSize(13)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 8 })

          if (reward.discounted) {
            Text(`-${reward.discountPct}%`)
              .fontSize(9)
              .fontColor(Color.White)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(AppTheme.ACCENT_RED)
              .borderRadius(4)
              .margin({ top: 4 })

            Row() {
              Text(`${reward.price}`)
                .fontSize(10)
                .fontColor(AppTheme.TEXT_DIM)
                .decoration({ type: TextDecorationType.LineThrough })
              Text(` ${Math.floor(reward.price * (1 - reward.discountPct / 100))}G`)
                .fontSize(15)
                .fontColor(AppTheme.ACCENT_RED)
                .fontWeight(FontWeight.Bold)
            }
            .margin({ top: 4 })
          } else {
            Text(`${reward.price}G`)
              .fontSize(15)
              .fontColor(AppTheme.ACCENT_AMBER)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 8 })
          }

          Button('购买')
            .fontSize(11)
            .fontColor(Color.White)
            .height(30)
            .width('100%')
            .backgroundColor(AppTheme.BRAND_PURPLE)
            .borderRadius(8)
            .margin({ top: 8 })
            .onClick(() => { this.buyReward(reward); })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }

      Row() {
        Text(reward.wishlisted ? '❤️' : '🤍')
          .fontSize(16)
          .onClick(() => { this.toggleWishlist(reward); })

        Text('🗑️')
          .fontSize(14)
          .margin({ left: 4 })
          .onClick(() => {
            this.deleteRewardDialogController = new CustomDialogController({
              builder: ConfirmDialog({
                title: '删除奖励',
                message: `确定删除"${reward.name}"吗？`,
                primaryText: '删除',
                secondaryText: '取消',
                onPrimary: () => { this.deleteReward(reward); },
                onSecondary: () => {}
              }),
              autoCancel: true,
              alignment: DialogAlignment.Center
            });
            this.deleteRewardDialogController.open();
          })
      }
      .margin({ right: 8, top: 8 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  AddRewardSheet() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000040')
        .onClick(() => { this.showAddSheet = false; })

      CleanCard({ cardWidth: '90%', paddingSize: 20 }) {
        Column() {
          Text('新增奖励')
            .fontSize(16)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 16 })

          TextInput({ placeholder: '奖励名称（例：看一部电影）', text: this.newRewardName })
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .placeholderColor(AppTheme.TEXT_DIM)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(8)
            .height(44)
            .padding({ left: 12 })
            .onChange((v: string) => { this.newRewardName = v; })

          TextInput({ placeholder: '金币价格', text: this.newRewardPrice })
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .placeholderColor(AppTheme.TEXT_DIM)
            .type(InputType.Number)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(8)
            .height(44)
            .padding({ left: 12 })
            .margin({ top: 12 })
            .onChange((v: string) => { this.newRewardPrice = v; })

          Row() {
            Button('取消')
              .fontSize(13)
              .fontColor(AppTheme.TEXT_MUTED)
              .height(40)
              .layoutWeight(1)
              .backgroundColor(AppTheme.BG_PRIMARY)
              .borderRadius(10)
              .onClick(() => { this.showAddSheet = false; })

            Button('添加')
              .fontSize(13)
              .fontColor(Color.White)
              .height(40)
              .layoutWeight(1)
              .backgroundColor(AppTheme.BRAND_PURPLE)
              .borderRadius(10)
              .margin({ left: 12 })
              .onClick(() => { this.addReward(); })
          }
          .width('100%')
          .margin({ top: 20 })
        }
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  BuyConfirmDialog(reward: CustomReward) {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000040')
        .onClick(() => { this.showBuyConfirm = false; })

      CleanCard({ cardWidth: '80%', paddingSize: 20 }) {
        Column() {
          Text('确认购买')
            .fontSize(16)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)

          Text(this.rewardIcon(reward.name))
            .fontSize(48)
            .margin({ top: 12 })

          Text(reward.name)
            .fontSize(15)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 8 })

          if (reward.discounted) {
            Text(`折扣价: ${Math.floor(reward.price * (1 - reward.discountPct / 100))}G`)
              .fontSize(13)
              .fontColor(AppTheme.ACCENT_RED)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 6 })
          } else {
            Text(`价格: ${reward.price}G`)
              .fontSize(13)
              .fontColor(AppTheme.ACCENT_AMBER)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 6 })
          }

          Text(`余额: ${this.globalState.gold}G`)
            .fontSize(11)
            .fontColor(AppTheme.TEXT_MUTED)
            .margin({ top: 4 })

          Row() {
            Button('取消')
              .fontSize(13)
              .fontColor(AppTheme.TEXT_MUTED)
              .height(40)
              .layoutWeight(1)
              .backgroundColor(AppTheme.BG_PRIMARY)
              .borderRadius(10)
              .onClick(() => { this.showBuyConfirm = false; })

            Button('确认购买')
              .fontSize(13)
              .fontColor(Color.White)
              .height(40)
              .layoutWeight(1)
              .backgroundColor(AppTheme.ACCENT_MINT)
              .borderRadius(10)
              .margin({ left: 12 })
              .onClick(() => { this.confirmBuy(); })
          }
          .width('100%')
          .margin({ top: 20 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }

  rewardIcon(name: string): string {
    const map: Record<string, string> = {
      '电影': '🎀', '游戏': '🎃', '零食': '🍖', '咖啡': '☕',
      '旅行': '✈️', '购物': '🛹', '书籍': '📎', '音乐': '🎍',
      '运动': '⚽', '美食': '🍟', '休息': '🛾', '派对': '🎉'
    };
    for (const key of Object.keys(map)) {
      if (name.includes(key)) return map[key];
    }
    return '🎵';
  }
}
