
import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { BusinessError } from '@ohos.base';
import { HttpUtil } from '../utils/HttpUtil';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
    // 初始化 HttpUtil
    HttpUtil.init(this.context);
    
    // 设置主窗口
    windowStage.loadContent('pages/Login', (err: BusinessError) => {
      if (err.code) {
        console.error('Failed to load content. Cause: ' + JSON.stringify(err));
        return;
      }
      console.info('Succeeded in loading content.');
    });
  }
}
