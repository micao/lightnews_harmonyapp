
import { ApiService } from '../service/ApiService';
import { HttpUtil } from '../utils/HttpUtil';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct Login {
  @State username: string = 'guest_user';
  @State password: string = 'default_pass_123';
  @State isLoading: boolean = false;

  async login() {
    if (!this.username) {
      promptAction.showToast({ message: '请输入用户名' });
      return;
    }

    this.isLoading = true;
    try {
      const response = await ApiService.login({
        username: this.username,
        password: this.password,
        roleType: 'user'
      });

      if (response.success && response.token) {
        await HttpUtil.saveToken(response.token);
        promptAction.showToast({ message: '登录成功' });
        router.replaceUrl({ url: 'pages/Index' });
      } else {
        promptAction.showToast({ message: '登录失败' });
      }
    } catch (error) {
      console.error('Login error:', JSON.stringify(error));
      promptAction.showToast({ message: '登录出错，请重试' });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      Text('LightNews')
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 40, top: 60 })
        .fontColor($r('app.color.primary_color'))

      Text('前沿科技创投新闻')
        .fontSize(16)
        .fontColor($r('app.color.secondary_text_color'))
        .margin({ bottom: 40 });

      TextInput({ text: this.username, placeholder: '用户名' })
        .onChange((value: string) => {
          this.username = value;
        })
        .width('80%')
        .margin({ bottom: 20 });

      TextInput({ text: this.password, placeholder: '密码' })
        .type(InputType.Password)
        .onChange((value: string) => {
          this.password = value;
        })
        .width('80%')
        .margin({ bottom: 40 });

      Button(this.isLoading ? '登录中...' : '登录')
        .width('80%')
        .height(48)
        .enabled(!this.isLoading)
        .onClick(() => {
          this.login();
        });

      Text('使用 guest_user / default_pass_123 快速体验')
        .fontSize(12)
        .fontColor($r('app.color.secondary_text_color'))
        .margin({ top: 20 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'));
  }
}
