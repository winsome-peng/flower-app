// 我的：用户信息、数据统计、功能菜单与登录登出
import { AppTheme } from '../common/Theme';
import { UserInfo } from '../models/UserModel';
import { ApiService } from '../services/ApiService';
import { HttpUtil } from '../services/HttpUtil';
import { FavoriteStore } from '../common/FavoriteStore';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

interface MenuItem {
  icon: string;
  title: string;
  route: string;
}

@Entry
@Component
struct MinePage {

  @State userInfo: UserInfo | null = null;

  @State isLoggedIn: boolean = false;

  @State flowerCount: number = 0;
  @State recipientCount: number = 0;
  @State favoriteCount: number = 0;

  private menuItems: MenuItem[] = [
    { icon: '📦', title: '我的订单', route: 'pages/OrderListPage' },
    { icon: '⭐', title: '收藏的方案', route: 'pages/ResultPage' },
    { icon: '📅', title: '送花日历提醒', route: 'pages/RecommendPage' },
    { icon: '👥', title: '收花人档案', route: 'pages/RecipientProfile' },
    { icon: '🔔', title: '消息通知', route: 'pages/OrderListPage' },
    { icon: '⚙️', title: '设置', route: 'pages/MinePage' }
  ];

  private async checkLoginStatus(): Promise<void> {
    try {
      const token = await HttpUtil.getToken();
      this.isLoggedIn = token.length > 0;
      if (this.isLoggedIn) {

        this.loadUserInfo();
      }
    } catch (error) {
      this.isLoggedIn = false;
    }
  }

  private async loadUserInfo(): Promise<void> {
    try {

      // 后端字段为 snake_case，这里映射为前端模型字段
      const profile = await ApiService.getProfile() as Record<string, Object>;
      this.userInfo = {
        id: profile['id'] as number,
        username: (profile['phone'] as string) || '',
        nickname: (profile['nickname'] as string) || '花语爱好者',
        avatarUrl: (profile['avatar'] as string) || '',
        phone: (profile['phone'] as string) || '',
        email: '',
        createdAt: (profile['created_at'] as string) || '',
        updatedAt: (profile['updated_at'] as string) || ''
      };

      try {
        const recipients = await ApiService.getRecipients();
        this.recipientCount = recipients.length;
      } catch (e) {
        this.recipientCount = 0;
      }
      try {
        const orders = await ApiService.getOrders(1, 100);
        this.flowerCount = orders.total || 0;
      } catch (e) {
        this.flowerCount = 0;
      }
      this.favoriteCount = (await FavoriteStore.getIds()).length;
    } catch (error) {
      console.error('加载用户信息失败:', JSON.stringify(error));
      this.isLoggedIn = false;
      await HttpUtil.clearToken();
    }
  }

  private maskPhone(phone: string): string {
    if (phone && phone.length >= 7) {
      return phone.substring(0, 3) + '****' + phone.substring(7);
    }
    return phone;
  }

  private async logout(): Promise<void> {
    try {
      await HttpUtil.clearToken();
      this.isLoggedIn = false;
      this.userInfo = null;
      this.flowerCount = 0;
      this.recipientCount = 0;
      this.favoriteCount = 0;
    } catch (error) {
      console.error('退出登录失败:', JSON.stringify(error));
    }
  }

  private onMenuItemClick(item: MenuItem): void {
    router.pushUrl({ url: item.route }).catch((error: Error) => {
      console.error(`跳转失败: ${item.route}`, JSON.stringify(error));
    });
  }

  private editProfile(): void {
    promptAction.showDialog({
      title: '修改昵称',
      message: '请输入新昵称',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确认', color: AppTheme.PRIMARY_COLOR }
      ]
    }).then((result: promptAction.ShowDialogSuccessResponse) => {
      if (result.index === 1) {
        // 弹窗未提供输入框，确认后直接提交当前昵称

        const newNickname = this.userInfo?.nickname || '';
        ApiService.updateProfile({ nickname: newNickname }).then(() => {
          promptAction.showToast({ message: '修改成功', duration: 1500 });
          this.loadUserInfo();
        }).catch((error: Error) => {
          promptAction.showToast({ message: '修改失败', duration: 1500 });
        });
      }
    });
  }

  aboutToAppear() {
    this.checkLoginStatus();
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          if (this.isLoggedIn && this.userInfo) {

            Column() {

              if (this.userInfo.avatarUrl) {
                Image(this.userInfo.avatarUrl)
                  .width(72)
                  .height(72)
                  .borderRadius(AppTheme.BORDER_RADIUS_CIRCLE)
                  .objectFit(ImageFit.Cover)
              } else {
                Circle() {
                  Text(this.userInfo.nickname.charAt(0))
                    .fontSize(AppTheme.FONT_SIZE_XLARGE)
                    .fontColor('#FFFFFF')
                    .fontWeight(FontWeight.Bold)
                }
                .width(72)
                .height(72)
                .fill(AppTheme.PRIMARY_COLOR)
              }

              Text(this.userInfo.nickname)
                .fontSize(AppTheme.FONT_SIZE_LARGE)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .fontWeight(FontWeight.Bold)
                .margin({ top: AppTheme.SPACING_MEDIUM })

              Text(this.maskPhone(this.userInfo.phone))
                .fontSize(AppTheme.FONT_SIZE_NORMAL)
                .fontColor(AppTheme.TEXT_SECONDARY)
                .margin({ top: AppTheme.SPACING_SMALL / 2 })

              Text('编辑资料')
                .fontSize(AppTheme.FONT_SIZE_SMALL)
                .fontColor(AppTheme.PRIMARY_COLOR)
                .margin({ top: AppTheme.SPACING_SMALL })
                .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                .borderRadius(AppTheme.BORDER_RADIUS_CIRCLE)
                .border({ width: 1, color: AppTheme.PRIMARY_COLOR, style: BorderStyle.Solid })
                .onClick(() => {
                  this.editProfile();
                })
            }
            .width('100%')
            .padding({ top: AppTheme.SPACING_XLARGE, bottom: AppTheme.SPACING_LARGE })
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            Row() {

              Column() {
                Text(`${this.flowerCount}`)
                  .fontSize(AppTheme.FONT_SIZE_XLARGE)
                  .fontColor(AppTheme.PRIMARY_COLOR)
                  .fontWeight(FontWeight.Bold)

                Text('送花次数')
                  .fontSize(AppTheme.FONT_SIZE_SMALL)
                  .fontColor(AppTheme.TEXT_SECONDARY)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)

              Divider()
                .vertical(true)
                .height(30)
                .color(AppTheme.DIVIDER_COLOR)

              Column() {
                Text(`${this.recipientCount}`)
                  .fontSize(AppTheme.FONT_SIZE_XLARGE)
                  .fontColor(AppTheme.PRIMARY_COLOR)
                  .fontWeight(FontWeight.Bold)

                Text('收花人数')
                  .fontSize(AppTheme.FONT_SIZE_SMALL)
                  .fontColor(AppTheme.TEXT_SECONDARY)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)

              Divider()
                .vertical(true)
                .height(30)
                .color(AppTheme.DIVIDER_COLOR)

              Column() {
                Text(`${this.favoriteCount}`)
                  .fontSize(AppTheme.FONT_SIZE_XLARGE)
                  .fontColor(AppTheme.PRIMARY_COLOR)
                  .fontWeight(FontWeight.Bold)

                Text('收藏方案')
                  .fontSize(AppTheme.FONT_SIZE_SMALL)
                  .fontColor(AppTheme.TEXT_SECONDARY)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .padding(AppTheme.SPACING_MEDIUM)
            .backgroundColor(AppTheme.CARD_BACKGROUND)
            .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            .margin({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM, top: AppTheme.SPACING_SMALL })
            .justifyContent(FlexAlign.SpaceAround)

            Column() {
              ForEach(this.menuItems, (item: MenuItem, index: number) => {
                Row() {
                  Text(item.icon)
                    .fontSize(22)
                    .margin({ right: AppTheme.SPACING_MEDIUM })

                  Text(item.title)
                    .fontSize(AppTheme.FONT_SIZE_NORMAL)
                    .fontColor(AppTheme.TEXT_PRIMARY)
                    .layoutWeight(1)

                  Text('›')
                    .fontSize(22)
                    .fontColor(AppTheme.TEXT_SECONDARY)
                }
                .width('100%')
                .height(56)
                .padding({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM })
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.onMenuItemClick(item);
                })

                if (index < this.menuItems.length - 1) {
                  Divider()
                    .color(AppTheme.DIVIDER_COLOR)
                    .margin({ left: 52 })
                }
              }, (item: MenuItem) => item.title)
            }
            .width('100%')
            .backgroundColor(AppTheme.CARD_BACKGROUND)
            .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            .margin({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM, top: AppTheme.SPACING_MEDIUM })
            .padding({ top: AppTheme.SPACING_SMALL, bottom: AppTheme.SPACING_SMALL })

            Button('退出登录')
              .width('90%')
              .height(44)
              .fontSize(AppTheme.FONT_SIZE_MEDIUM)
              .fontColor(AppTheme.ERROR_COLOR)
              .backgroundColor(Color.Transparent)
              .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
              .border({ width: 1, color: AppTheme.ERROR_COLOR, style: BorderStyle.Solid })
              .margin({ top: AppTheme.SPACING_LARGE, bottom: AppTheme.SPACING_LARGE })
              .onClick(() => {
                this.logout();
              })
          } else {

            Column() {

              Circle() {
                Text('👤')
                  .fontSize(32)
                  .fontColor(AppTheme.TEXT_SECONDARY)
              }
              .width(72)
              .height(72)
              .fill(AppTheme.PRIMARY_COLOR_ALPHA20)
              .stroke(AppTheme.PRIMARY_COLOR)
              .strokeWidth(2)

              Text('未登录')
                .fontSize(AppTheme.FONT_SIZE_LARGE)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .fontWeight(FontWeight.Bold)
                .margin({ top: AppTheme.SPACING_MEDIUM })

              Text('登录后享受更多服务')
                .fontSize(AppTheme.FONT_SIZE_NORMAL)
                .fontColor(AppTheme.TEXT_SECONDARY)
                .margin({ top: AppTheme.SPACING_SMALL })
            }
            .width('100%')
            .padding({ top: AppTheme.SPACING_XLARGE, bottom: AppTheme.SPACING_LARGE })
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            Button('登录 / 注册')
              .width('90%')
              .height(48)
              .fontSize(AppTheme.FONT_SIZE_MEDIUM)
              .fontColor('#FFFFFF')
              .backgroundColor(AppTheme.PRIMARY_COLOR)
              .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
              .margin({ top: AppTheme.SPACING_LARGE, bottom: AppTheme.SPACING_XLARGE })
              .onClick(() => {
                router.pushUrl({ url: 'pages/LoginPage' }).catch((error: Error) => {
                  console.error('跳转登录页失败:', JSON.stringify(error));
                });
              })

            Column() {
              ForEach(this.menuItems, (item: MenuItem, index: number) => {
                Row() {
                  Text(item.icon)
                    .fontSize(22)
                    .margin({ right: AppTheme.SPACING_MEDIUM })

                  Text(item.title)
                    .fontSize(AppTheme.FONT_SIZE_NORMAL)
                    .fontColor(AppTheme.DISABLED_COLOR)
                    .layoutWeight(1)

                  Text('›')
                    .fontSize(22)
                    .fontColor(AppTheme.DISABLED_COLOR)
                }
                .width('100%')
                .height(56)
                .padding({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM })
                .alignItems(VerticalAlign.Center)

                if (index < this.menuItems.length - 1) {
                  Divider()
                    .color(AppTheme.DIVIDER_COLOR)
                    .margin({ left: 52 })
                }
              }, (item: MenuItem) => item.title)
            }
            .width('100%')
            .backgroundColor(AppTheme.CARD_BACKGROUND)
            .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            .margin({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM, top: AppTheme.SPACING_MEDIUM })
            .padding({ top: AppTheme.SPACING_SMALL, bottom: AppTheme.SPACING_SMALL })
          }
        }
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.Spring)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND_COLOR)
  }
}
