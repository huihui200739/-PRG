/**
 * 好友/对手页面
 * P2: 本地对手系统，添加对手、点赞、战力对比
 */

import { GlobalState } from '../viewmodel/GlobalState';
import { DatabaseHelper } from '../data/DatabaseHelper';
import { Friend } from '../model/FriendModel';
import { AppTheme } from '../common/constants/AppTheme';
import { AppTopHeader } from '../components/base/AppTopHeader';
import { GlassCard } from '../components/base/UiPrimitives';
import { CosmicCanvasBackdrop } from '../components/base/CosmicCanvasBackdrop';
import { RadarChart } from '../components/business/RadarChart';
import { ConfirmDialog } from '../components/base/ConfirmDialog';

@Entry
@Component
struct FriendsPage {
  @StorageLink('globalState') globalState: GlobalState = GlobalState.getInstance();
  @State friends: Friend[] = [];
  @State isLoading: boolean = true;
  @State showAddSheet: boolean = false;
  @State newFriendName: string = '';

  private dbHelper: DatabaseHelper | null = null;
  alreadyLikedDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '今天已经点赞过了',
      message: '每天只能给每位好友点一次赞',
      primaryText: '知道了',
      onPrimary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  likeSuccessDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '点赞成功!',
      message: '你获得了 +5 XP!',
      primaryText: '好的',
      onPrimary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  deleteFriendDialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '移除对手',
      message: '',
      primaryText: '移除',
      secondaryText: '取消',
      onPrimary: () => {},
      onSecondary: () => {}
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.dbHelper = this.globalState.getDbHelper();
    this.loadFriends();
  }

  async loadFriends(): Promise<void> {
    if (!this.dbHelper) { this.isLoading = false; return; }
    this.friends = await this.dbHelper.getAllFriends();
    this.isLoading = false;
  }

  async addFriend(): Promise<void> {
    if (!this.newFriendName.trim() || !this.dbHelper) return;
    const friend = Friend.create(this.newFriendName.trim(), this.globalState.avatar.level);
    await this.dbHelper.insertFriend(friend);
    this.friends.push(friend);
    this.newFriendName = '';
    this.showAddSheet = false;
  }

  async likeFriend(friend: Friend): Promise<void> {
    if (!this.dbHelper) return;
    const today = new Date().toISOString().split('T')[0];
    if (friend.likedToday && friend.lastLikeDate === today) {
      this.alreadyLikedDialogController.open();
      return;
    }

    friend.likedToday = true;
    friend.lastLikeDate = today;
    await this.dbHelper.updateFriend(friend);

    // Give user +5 XP
    const result = this.globalState.avatar.addExp(5);
    this.globalState.syncToAppStorage();

    this.friends = [...this.friends];

    this.likeSuccessDialogController.open();
  }

  async deleteFriend(friend: Friend): Promise<void> {
    if (!this.dbHelper) return;
    await this.dbHelper.deleteFriend(friend.id);
    this.friends = this.friends.filter((f: Friend) => f.id !== friend.id);
  }

  userTotalPower(): number {
    const s = this.globalState.avatar.stats;
    return s.int + s.str + s.vit + s.soc + s.luk + s.foc;
  }

  build() {
    Stack() {
      if (this.globalState.focusMode) {
        Column().width('100%').height('100%').backgroundColor('#0A0E17')
      } else {
        CosmicCanvasBackdrop()
      }

      Column() {
        AppTopHeader({ title: '好友', showBack: true })

        // User power card
        Column() {
          GlassCard({ variant: 'dark', cardWidth: '100%', paddingSize: 14 }) {
            Row() {
              Column() {
                Text('我的战力')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_MUTED)
                Text(`${this.userTotalPower()}`)
                  .fontSize(24)
                  .fontColor(AppTheme.ACCENT_AMBER)
                  .fontWeight(FontWeight.Bold)
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Button() {
                Text('+ 添加对手')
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
            .margin({ left: 0, right: 0, top: 0, bottom: 0 })
          }
        }
        .margin({ left: 14, right: 14, top: 8 })

        Column() {
          if (this.isLoading) {
            Column() {
              LoadingProgress().width(32).height(32).color(AppTheme.BRAND_PURPLE)
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else if (this.friends.length === 0) {
            Column() {
              Text('🌟')
                .fontSize(48)
                .opacity(0.4)
              Text('还没有冒险伙伴')
                .fontSize(14)
                .fontColor(AppTheme.TEXT_MUTED)
                .margin({ top: 12 })
              Text('添加对手来激励自己吧')
                .fontSize(11)
                .fontColor(AppTheme.TEXT_DIM)
                .margin({ top: 6 })
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else {
            List() {
              ForEach(this.friends, (friend: Friend) => {
                ListItem() {
                  this.FriendCard(friend)
                }
              })
            }
            .width('100%')
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .padding({ left: 14, right: 14, bottom: 40 })
          }
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      if (this.showAddSheet) {
        this.AddFriendSheet()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  FriendCard(friend: Friend) {
    Column() {
      GlassCard({ variant: 'dark', cardWidth: '100%', paddingSize: 16 }) {
        Row() {
          // Avatar placeholder
          Column()
            .width(48)
            .height(48)
            .borderRadius(24)
            .linearGradient({
              direction: GradientDirection.Bottom,
              colors: [['#7C5AE8', 0], [AppTheme.BRAND_INDIGO, 1]]
            })
            .shadow({ radius: 8, color: '#7C5AE815', offsetX: 0, offsetY: 4 })

          Column() {
            Row() {
              Text(friend.name)
                .fontSize(14)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .fontWeight(FontWeight.Bold)
              Text(` Lv.${friend.level}`)
                .fontSize(11)
                .fontColor(AppTheme.BRAND_PURPLE)
                .fontWeight(FontWeight.Bold)
                .margin({ left: 6 })
            }

            Text(`战力 ${friend.totalPower}`)
              .fontSize(11)
              .fontColor(AppTheme.ACCENT_AMBER)
              .margin({ top: 4 })

            Row() {
              this.MiniStat('🧠', friend.stats.int)
              this.MiniStat('💪', friend.stats.str)
              this.MiniStat('🛡️', friend.stats.vit)
              this.MiniStat('👥', friend.stats.soc)
            }
            .margin({ top: 6 })
          }
          .layoutWeight(1)
          .margin({ left: 12 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            // Like button
            Button() {
              Text(friend.likedToday ? '❤️' : '🤍')
                .fontSize(16)
            }
            .width(36)
            .height(36)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(18)
            .onClick(() => { this.likeFriend(friend); })

            // Delete button
            Text('🗑️')
              .fontSize(14)
              .opacity(0.5)
              .margin({ top: 12 })
              .onClick(() => {
                this.deleteFriendDialogController = new CustomDialogController({
                  builder: ConfirmDialog({
                    title: '移除对手',
                    message: `确定移除"${friend.name}"吗？`,
                    primaryText: '移除',
                    secondaryText: '取消',
                    onPrimary: () => { this.deleteFriend(friend); },
                    onSecondary: () => {}
                  }),
                  autoCancel: true,
                  alignment: DialogAlignment.Center
                });
                this.deleteFriendDialogController.open();
              })
          }
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
      }
    }
    .margin({ top: 8 })
  }

  @Builder
  MiniStat(icon: string, val: number) {
    Row() {
      Text(icon).fontSize(10)
      Text(`${val}`).fontSize(10).fontColor(AppTheme.TEXT_MUTED).margin({ left: 2 })
    }
    .margin({ right: 8 })
  }

  @Builder
  AddFriendSheet() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000040')
        .onClick(() => { this.showAddSheet = false; })

      GlassCard({ variant: 'dark', cardWidth: '85%', paddingSize: 20, blurAmount: 20 }) {
        Column() {
          Text('添加冒险伙伴')
            .fontSize(16)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 4 })

          Text('给新对手起个名字，系统会自动生成等级和属性')
            .fontSize(10)
            .fontColor(AppTheme.TEXT_MUTED)
            .margin({ bottom: 16 })

          TextInput({ placeholder: '对手名称', text: this.newFriendName })
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .placeholderColor(AppTheme.TEXT_DIM)
            .backgroundColor(AppTheme.BG_PRIMARY)
            .borderRadius(8)
            .height(44)
            .padding({ left: 12 })
            .onChange((v: string) => { this.newFriendName = v; })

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
              .onClick(() => { this.addFriend(); })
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
}
