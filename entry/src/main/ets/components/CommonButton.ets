// 通用按钮组件
import { AppTheme } from '../common/Theme';

// 自定义按钮样式（避免与系统 ButtonType 冲突）
export enum CustomButtonType {
  PRIMARY,
  SECONDARY,
  OUTLINE,
  TEXT
}

export enum ButtonSize {
  LARGE,
  MEDIUM,
  SMALL
}

@Component
export struct CommonButton {

  @Prop text: string = '';

  @Prop type: CustomButtonType = CustomButtonType.PRIMARY;

  @Prop size: ButtonSize = ButtonSize.MEDIUM;

  @Prop disabled: boolean = false;

  onClick?: () => void;

  private getBackgroundColor(): ResourceColor {
    if (this.disabled) {
      return AppTheme.DISABLED_COLOR;
    }
    switch (this.type) {
      case CustomButtonType.PRIMARY:
        return AppTheme.PRIMARY_COLOR;
      case CustomButtonType.SECONDARY:
        return AppTheme.SECONDARY_COLOR;
      case CustomButtonType.OUTLINE:
        return Color.Transparent;
      case CustomButtonType.TEXT:
        return Color.Transparent;
      default:
        return AppTheme.PRIMARY_COLOR;
    }
  }

  private getTextColor(): ResourceColor {
    if (this.disabled) {
      return '#FFFFFF';
    }
    switch (this.type) {
      case CustomButtonType.PRIMARY:
        return '#FFFFFF';
      case CustomButtonType.SECONDARY:
        return '#FFFFFF';
      case CustomButtonType.OUTLINE:
        return AppTheme.PRIMARY_COLOR;
      case CustomButtonType.TEXT:
        return AppTheme.PRIMARY_COLOR;
      default:
        return '#FFFFFF';
    }
  }

  private getButtonHeight(): number {
    switch (this.size) {
      case ButtonSize.LARGE:
        return 48;
      case ButtonSize.MEDIUM:
        return 40;
      case ButtonSize.SMALL:
        return 32;
      default:
        return 40;
    }
  }

  private getFontSize(): number {
    switch (this.size) {
      case ButtonSize.LARGE:
        return AppTheme.FONT_SIZE_MEDIUM;
      case ButtonSize.MEDIUM:
        return AppTheme.FONT_SIZE_NORMAL;
      case ButtonSize.SMALL:
        return AppTheme.FONT_SIZE_SMALL;
      default:
        return AppTheme.FONT_SIZE_NORMAL;
    }
  }

  build() {
    Button(this.text)
      .width(this.size === ButtonSize.LARGE ? '100%' : undefined)
      .height(this.getButtonHeight())
      .fontSize(this.getFontSize())
      .fontColor(this.getTextColor())
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(AppTheme.BORDER_RADIUS_MEDIUM)
      .border(this.type === CustomButtonType.OUTLINE && !this.disabled ? {
        width: 1,
        color: AppTheme.PRIMARY_COLOR,
        style: BorderStyle.Solid
      } : undefined)
      .type(ButtonType.Capsule)
      .enabled(!this.disabled)
      .onClick(() => {
        if (!this.disabled && this.onClick) {
          this.onClick();
        }
      })
  }
}
