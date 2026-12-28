import { UIAbility, AbilityConstant, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { FavoriteStore } from '../common/FavoriteStore';

// 应用入口 Ability，负责初始化本地存储并加载首页
export class EntryAbility extends UIAbility {

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    console.info('[EntryAbility] onCreate');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    console.info('[EntryAbility] onWindowStageCreate');

    // 启动时初始化收藏数据的本地存储
    FavoriteStore.init(this.context).catch((error: Error) => {
      console.error('[EntryAbility] 初始化收藏存储失败: ' + JSON.stringify(error));
    });

    windowStage.loadContent('pages/Index', (err, data) => {
      if (err.code) {
        console.error('[EntryAbility] loadContent failed: ' + JSON.stringify(err));
        return;
      }
      console.info('[EntryAbility] loadContent success');
    });
  }

  onForeground(): void {
    console.info('[EntryAbility] onForeground');
  }

  onBackground(): void {
    console.info('[EntryAbility] onBackground');
  }

  onWindowStageDestroy(): void {
    console.info('[EntryAbility] onWindowStageDestroy');
  }

  onDestroy(): void {
    console.info('[EntryAbility] onDestroy');
  }
}
