// 首页：轮播文案、场景选择与花材百科入口
import { AppTheme } from '../common/Theme';
import { SceneSelector } from '../components/SceneSelector';
import { CommonButton, CustomButtonType, ButtonSize } from '../components/CommonButton';
import { SceneType } from '../models/RecommendModel';
import router from '@ohos.router';

// 轮播文案与背景配色
const BANNER_TEXTS: string[] = ['把花语说给你听', '生日 · 表白 · 纪念日', '一束花，抵一万句喜欢'];
const BANNER_COLORS: string[] = ['#7F7499', '#6C8598', '#8A7C9B'];

@Entry
@Component
export struct HomePage {
  @State selectedScene: SceneType = SceneType.BIRTHDAY;

  build() {
    Column() {
      Scroll() {
        Column() {

          Swiper() {
            ForEach(BANNER_TEXTS, (text: string, index?: number) => {
              Text(text)
                .width('100%')
                .height('100%')
                .fontSize(AppTheme.FONT_SIZE_LARGE)
                .fontColor('#FFFFFF')
                .fontWeight(FontWeight.Bold)
                .textAlign(TextAlign.Center)
                .backgroundColor(BANNER_COLORS[(index ?? 0) % BANNER_COLORS.length])
                .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            }, (text: string) => text)
          }
          .width('100%')
          .height(150)
          .autoPlay(true)
          .interval(3000)
          .loop(true)
          .indicator(true)

          Text('选一个送花场景')
            .fontSize(AppTheme.FONT_SIZE_LARGE)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .margin({ top: AppTheme.SPACING_LARGE, bottom: AppTheme.SPACING_MEDIUM })

          SceneSelector({
            onSceneSelect: (scene: SceneType) => {
              this.selectedScene = scene;
            }
          })

          Row() {
            Text('📖  花材知识百科')
              .fontSize(AppTheme.FONT_SIZE_NORMAL)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .layoutWeight(1)

            Text('›')
              .fontSize(22)
              .fontColor(AppTheme.TEXT_SECONDARY)
          }
          .width('100%')
          .height(52)
          .padding({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM })
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .margin({ top: AppTheme.SPACING_MEDIUM })
          .onClick(() => {
            router.pushUrl({ url: 'pages/FlowerWikiPage' }).catch((error: Error) => {
              console.error('跳转花材百科失败:', JSON.stringify(error));
            });
          })

          Column() {
            Text('今日花语')
              .fontSize(AppTheme.FONT_SIZE_SMALL)
              .fontColor(AppTheme.PRIMARY_COLOR)
              .fontWeight(FontWeight.Bold)

            Text('玫瑰 · 热烈的爱，适合表白与纪念日这样郑重的时刻。')
              .fontSize(AppTheme.FONT_SIZE_NORMAL)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .lineHeight(22)
              .margin({ top: AppTheme.SPACING_SMALL })
          }
          .width('100%')
          .padding(AppTheme.SPACING_MEDIUM)
          .backgroundColor(AppTheme.CARD_BACKGROUND)
          .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
          .alignItems(HorizontalAlign.Start)
          .margin({ top: AppTheme.SPACING_MEDIUM })
        }
        .width('100%')
        .padding({
          left: AppTheme.SPACING_MEDIUM,
          right: AppTheme.SPACING_MEDIUM,
          top: AppTheme.SPACING_MEDIUM
        })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)

      CommonButton({
        text: '开始推荐',
        type: CustomButtonType.PRIMARY,
        size: ButtonSize.LARGE,
        onClick: () => {
          // 通过 AppStorage 将所选场景传给推荐页，并切换到推荐 Tab
          AppStorage.setOrCreate('selectedScene', this.selectedScene);
          AppStorage.setOrCreate('currentTab', 1);
        }
      })
        .width('90%')
        .margin({ top: AppTheme.SPACING_MEDIUM, bottom: AppTheme.SPACING_MEDIUM })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND_COLOR)
  }
}
