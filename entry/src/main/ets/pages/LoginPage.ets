// 登录 / 注册页
import { AppTheme } from '../common/Theme';
import { CommonButton, CustomButtonType, ButtonSize } from '../components/CommonButton';
import { ApiService } from '../services/ApiService';
import router from '@ohos.router';

@Entry
@Component
struct LoginPage {

  @State currentTab: number = 0;

  @State isLoading: boolean = false;

  @State loginPhone: string = '';
  @State loginPassword: string = '';

  @State registerPhone: string = '';
  @State registerCode: string = '';
  @State registerPassword: string = '';
  @State registerConfirmPassword: string = '';
  @State codeCountDown: number = 0;

  private timerId: number = -1;

  private async doLogin(): Promise<void> {
    if (!this.loginPhone || !this.loginPassword) {
      return;
    }

    this.isLoading = true;
    try {
      const response = await ApiService.login({
        phone: this.loginPhone,
        password: this.loginPassword
      });

      // 登录成功后将令牌写入全局状态
      if (response.token) {
        AppStorage.setOrCreate('auth_token', response.token);
      }

      router.back();
    } catch (error) {
      console.error('登录失败:', JSON.stringify(error));
    }
    this.isLoading = false;
  }

  private async doRegister(): Promise<void> {
    if (!this.registerPhone || !this.registerCode || !this.registerPassword || !this.registerConfirmPassword) {
      return;
    }
    if (this.registerPassword !== this.registerConfirmPassword) {
      console.error('两次密码不一致');
      return;
    }

    this.isLoading = true;
    try {
      const response = await ApiService.register({
        phone: this.registerPhone,
        password: this.registerPassword,
        nickname: '花语用户'
      });

      // 注册成功后写入令牌
      if (response.token) {
        AppStorage.setOrCreate('auth_token', response.token);
      }

      router.back();
    } catch (error) {
      console.error('注册失败:', JSON.stringify(error));
    }
    this.isLoading = false;
  }

  private sendVerifyCode(): void {
    if (!this.registerPhone || this.codeCountDown > 0) {
      return;
    }

    // 验证码目前为本地模拟发送，仅打印日志并启动倒计时
    console.info(`验证码已发送至: ${this.registerPhone}`);
    this.codeCountDown = 60;

    this.timerId = setInterval(() => {
      this.codeCountDown--;
      if (this.codeCountDown <= 0) {
        this.codeCountDown = 0;
        clearInterval(this.timerId);
      }
    }, 1000) as number;
  }

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
    }
  }

  build() {
    Column() {

      Row() {
        Text('←')
          .fontSize(24)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .padding(AppTheme.SPACING_SMALL)
          .onClick(() => {
            router.back();
          })
      }
      .width('100%')
      .padding({ left: AppTheme.SPACING_SMALL, top: AppTheme.SPACING_SMALL })

      Column() {
        Text('🌸')
          .fontSize(48)
          .margin({ bottom: AppTheme.SPACING_SMALL })

        Text('花语')
          .fontSize(AppTheme.FONT_SIZE_TITLE)
          .fontColor(AppTheme.PRIMARY_COLOR)
          .fontWeight(FontWeight.Bold)

        Text('让每一束花都有故事')
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .margin({ top: AppTheme.SPACING_SMALL })
      }
      .margin({ top: AppTheme.SPACING_LARGE, bottom: AppTheme.SPACING_XLARGE })

      Row() {
        Text('登录')
          .fontSize(AppTheme.FONT_SIZE_MEDIUM)
          .fontColor(this.currentTab === 0 ? AppTheme.PRIMARY_COLOR : AppTheme.TEXT_SECONDARY)
          .fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Normal)
          .padding({ left: 24, right: 24, top: 8, bottom: 8 })
          .borderRadius({ topLeft: AppTheme.BORDER_RADIUS_MEDIUM, topRight: AppTheme.BORDER_RADIUS_MEDIUM })
          .backgroundColor(this.currentTab === 0 ? AppTheme.PRIMARY_COLOR_ALPHA20 : Color.Transparent)
          .onClick(() => { this.currentTab = 0; })

        Text('注册')
          .fontSize(AppTheme.FONT_SIZE_MEDIUM)
          .fontColor(this.currentTab === 1 ? AppTheme.PRIMARY_COLOR : AppTheme.TEXT_SECONDARY)
          .fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Normal)
          .padding({ left: 24, right: 24, top: 8, bottom: 8 })
          .borderRadius({ topLeft: AppTheme.BORDER_RADIUS_MEDIUM, topRight: AppTheme.BORDER_RADIUS_MEDIUM })
          .backgroundColor(this.currentTab === 1 ? AppTheme.PRIMARY_COLOR_ALPHA20 : Color.Transparent)
          .margin({ left: AppTheme.SPACING_SMALL })
          .onClick(() => { this.currentTab = 1; })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: AppTheme.SPACING_LARGE })

      if (this.currentTab === 0) {

        this.LoginFormBuilder()
      } else {

        this.RegisterFormBuilder()
      }

      Row() {
        Text('登录即表示同意 ')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)

        Text('《用户协议》')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.PRIMARY_COLOR)
          .onClick(() => {
            console.info('查看用户协议');
          })

        Text(' 和 ')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)

        Text('《隐私政策》')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.PRIMARY_COLOR)
          .onClick(() => {
            console.info('查看隐私政策');
          })
      }
      .justifyContent(FlexAlign.Center)
      .margin({ top: AppTheme.SPACING_LARGE, bottom: AppTheme.SPACING_LARGE })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND_COLOR)
    .padding({ left: AppTheme.SPACING_LARGE, right: AppTheme.SPACING_LARGE })
  }

  @Builder
  LoginFormBuilder() {
    Column() {

      Column() {
        Text('手机号')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: AppTheme.SPACING_SMALL / 2 })

        TextInput({ placeholder: '请输入手机号', text: this.loginPhone })
          .width('100%')
          .height(48)
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .placeholderColor(AppTheme.TEXT_SECONDARY)
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .padding({ left: 16 })
          .type(InputType.PhoneNumber)
          .onChange((value: string) => { this.loginPhone = value; })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppTheme.SPACING_MEDIUM })

      Column() {
        Text('密码')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: AppTheme.SPACING_SMALL / 2 })

        TextInput({ placeholder: '请输入密码', text: this.loginPassword })
          .width('100%')
          .height(48)
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .placeholderColor(AppTheme.TEXT_SECONDARY)
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .padding({ left: 16 })
          .type(InputType.Password)
          .onChange((value: string) => { this.loginPassword = value; })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppTheme.SPACING_LARGE })

      CommonButton({
        text: this.isLoading ? '登录中...' : '登录',
        type: CustomButtonType.PRIMARY,
        size: ButtonSize.LARGE,
        disabled: !this.loginPhone || !this.loginPassword || this.isLoading,
        onClick: () => {
          this.doLogin();
        }
      })
    }
    .width('100%')
  }

  @Builder
  RegisterFormBuilder() {
    Column() {

      Column() {
        Text('手机号')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: AppTheme.SPACING_SMALL / 2 })

        TextInput({ placeholder: '请输入手机号', text: this.registerPhone })
          .width('100%')
          .height(48)
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .placeholderColor(AppTheme.TEXT_SECONDARY)
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .padding({ left: 16 })
          .type(InputType.PhoneNumber)
          .onChange((value: string) => { this.registerPhone = value; })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppTheme.SPACING_MEDIUM })

      Column() {
        Text('验证码')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: AppTheme.SPACING_SMALL / 2 })

        Row() {
          TextInput({ placeholder: '请输入验证码', text: this.registerCode })
            .layoutWeight(1)
            .height(48)
            .fontSize(AppTheme.FONT_SIZE_NORMAL)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .placeholderColor(AppTheme.TEXT_SECONDARY)
            .backgroundColor(AppTheme.CARD_BACKGROUND)
            .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            .padding({ left: 16 })
            .type(InputType.Number)
            .onChange((value: string) => { this.registerCode = value; })

          Button(this.codeCountDown > 0 ? `${this.codeCountDown}s` : '获取验证码')
            .width(100)
            .height(48)
            .fontSize(AppTheme.FONT_SIZE_SMALL)
            .fontColor(this.codeCountDown > 0 ? AppTheme.TEXT_SECONDARY : '#FFFFFF')
            .backgroundColor(this.codeCountDown > 0 ? AppTheme.DISABLED_COLOR : AppTheme.SECONDARY_COLOR)
            .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            .margin({ left: AppTheme.SPACING_SMALL })
            .enabled(this.codeCountDown <= 0 && this.registerPhone.length > 0)
            .onClick(() => {
              this.sendVerifyCode();
            })
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppTheme.SPACING_MEDIUM })

      Column() {
        Text('密码')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: AppTheme.SPACING_SMALL / 2 })

        TextInput({ placeholder: '请输入密码（6位以上）', text: this.registerPassword })
          .width('100%')
          .height(48)
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .placeholderColor(AppTheme.TEXT_SECONDARY)
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .padding({ left: 16 })
          .type(InputType.Password)
          .onChange((value: string) => { this.registerPassword = value; })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppTheme.SPACING_MEDIUM })

      Column() {
        Text('确认密码')
          .fontSize(AppTheme.FONT_SIZE_SMALL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: AppTheme.SPACING_SMALL / 2 })

        TextInput({ placeholder: '请再次输入密码', text: this.registerConfirmPassword })
          .width('100%')
          .height(48)
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .placeholderColor(AppTheme.TEXT_SECONDARY)
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .padding({ left: 16 })
          .type(InputType.Password)
          .onChange((value: string) => { this.registerConfirmPassword = value; })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppTheme.SPACING_LARGE })

      CommonButton({
        text: this.isLoading ? '注册中...' : '注册',
        type: CustomButtonType.PRIMARY,
        size: ButtonSize.LARGE,
        disabled: !this.registerPhone || !this.registerCode || !this.registerPassword ||
          !this.registerConfirmPassword || this.isLoading,
        onClick: () => {
          this.doRegister();
        }
      })
    }
    .width('100%')
  }
}
