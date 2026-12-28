// 花材知识百科页：基于内置数据的本地检索
import { AppTheme } from '../common/Theme';
import router from '@ohos.router';

interface WikiItem {
  icon: string;
  name: string;
  meaning: string;
  scene: string;
  price: number;
}

const FLOWER_DATA: WikiItem[] = [
  { icon: '🌹', name: '红玫瑰', meaning: '热烈的爱', scene: '表白 · 纪念日', price: 12 },
  { icon: '🌷', name: '粉玫瑰', meaning: '初恋与感动', scene: '生日 · 表白', price: 9 },
  { icon: '💮', name: '白百合', meaning: '纯洁与祝福', scene: '探望 · 婚礼', price: 15 },
  { icon: '🌻', name: '向日葵', meaning: '沉默的爱', scene: '感谢 · 探望', price: 10 },
  { icon: '🌸', name: '康乃馨', meaning: '母爱与尊敬', scene: '母亲节 · 探望', price: 8 },
  { icon: '💐', name: '绣球花', meaning: '希望与圆满', scene: '乔迁 · 纪念日', price: 18 },
  { icon: '🌼', name: '满天星', meaning: '真心的喜欢', scene: '点缀 · 表白', price: 3 },
  { icon: '🌾', name: '尤加利叶', meaning: '回忆与祝福', scene: '搭配 · 日常', price: 5 }
];

@Entry
@Component
export struct FlowerWikiPage {
  @State keyword: string = '';

  private filterList(): WikiItem[] {
    const key = this.keyword.trim();
    if (!key) {
      return FLOWER_DATA;
    }
    return FLOWER_DATA.filter((item: WikiItem) =>
      item.name.indexOf(key) >= 0 || item.meaning.indexOf(key) >= 0);
  }

  build() {
    Column() {

      Row() {
        Text('<')
          .fontSize(AppTheme.FONT_SIZE_LARGE)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .padding(AppTheme.SPACING_SMALL)
          .onClick(() => {
            router.back();
          })

        Text('花材知识百科')
          .fontSize(AppTheme.FONT_SIZE_LARGE)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .margin({ left: AppTheme.SPACING_SMALL })
      }
      .width('100%')
      .height(56)
      .padding({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM })
      .backgroundColor(AppTheme.CARD_BACKGROUND)

      TextInput({ placeholder: '搜索花材名称或花语' })
        .width('100%')
        .height(40)
        .fontSize(AppTheme.FONT_SIZE_NORMAL)
        .backgroundColor(AppTheme.CARD_BACKGROUND)
        .borderRadius(AppTheme.BORDER_RADIUS_SMALL)
        .padding({ left: 12, right: 12 })
        .margin({ top: AppTheme.SPACING_MEDIUM, bottom: AppTheme.SPACING_SMALL })
        .onChange((value: string) => {
          this.keyword = value;
        })

      List({ space: AppTheme.SPACING_SMALL }) {
        ForEach(this.filterList(), (item: WikiItem) => {
          ListItem() {
            Column() {
              Row() {
                Text(item.icon)
                  .fontSize(22)
                  .margin({ right: AppTheme.SPACING_MEDIUM })

                Column() {
                  Text(item.name)
                    .fontSize(AppTheme.FONT_SIZE_MEDIUM)
                    .fontColor(AppTheme.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Medium)

                  Text(`花语：${item.meaning}`)
                    .fontSize(AppTheme.FONT_SIZE_SMALL)
                    .fontColor(AppTheme.TEXT_SECONDARY)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(`¥${item.price}/支`)
                  .fontSize(AppTheme.FONT_SIZE_NORMAL)
                  .fontColor(AppTheme.ACCENT_COLOR)
                  .fontWeight(FontWeight.Bold)
              }
              .width('100%')

              Text(`适用场景：${item.scene}`)
                .fontSize(AppTheme.FONT_SIZE_SMALL)
                .fontColor(AppTheme.TEXT_SECONDARY)
                .margin({ top: AppTheme.SPACING_SMALL })
            }
            .width('100%')
            .padding(AppTheme.SPACING_MEDIUM)
            .backgroundColor(AppTheme.CARD_BACKGROUND)
            .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
            .alignItems(HorizontalAlign.Start)
          }
        }, (item: WikiItem) => item.name)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      if (this.filterList().length === 0) {
        Text('没有找到相关花材')
          .fontSize(AppTheme.FONT_SIZE_NORMAL)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .margin({ top: AppTheme.SPACING_XLARGE })
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: AppTheme.SPACING_MEDIUM, right: AppTheme.SPACING_MEDIUM })
    .backgroundColor(AppTheme.BACKGROUND_COLOR)
  }
}
