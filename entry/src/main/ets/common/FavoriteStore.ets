// 收藏方案本地持久化（使用 Preferences 保存方案 ID 列表）
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const PREF_NAME: string = 'flower_favorite';
const FAV_KEY: string = 'scheme_ids';

export class FavoriteStore {
  private static store: preferences.Preferences | null = null;

  static async init(context: common.Context): Promise<void> {
    FavoriteStore.store = await preferences.getPreferences(context, PREF_NAME);
  }

  static async getIds(): Promise<number[]> {
    if (!FavoriteStore.store) {
      return [];
    }
    const raw = await FavoriteStore.store.get(FAV_KEY, '') as string;
    if (!raw) {
      return [];
    }
    const ids: number[] = [];
    raw.split(',').forEach((item: string) => {
      const id = parseInt(item);
      if (!isNaN(id)) {
        ids.push(id);
      }
    });
    return ids;
  }

  static async toggle(id: number): Promise<boolean> {
    const ids = await FavoriteStore.getIds();
    const index = ids.indexOf(id);
    let added = false;
    if (index >= 0) {
      ids.splice(index, 1);
    } else {
      ids.push(id);
      added = true;
    }
    if (FavoriteStore.store) {
      await FavoriteStore.store.put(FAV_KEY, ids.join(','));
      await FavoriteStore.store.flush();
    }
    return added;
  }
}
