
import { Article } from '../model/Models';
import { ApiService } from '../service/ApiService';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct ArticleDetail {
  @State article: Article | null = null;
  @State isLoading: boolean = true;
  private slug: string = '';

  async aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    if (params && params['slug']) {
      this.slug = params['slug'];
      await this.loadArticle();
    }
  }

  async loadArticle() {
    this.isLoading = true;
    try {
      const response = await ApiService.getArticleDetail(this.slug);
      if (response.success) {
        this.article = response.article;
      }
    } catch (error) {
      console.error('Failed to load article:', JSON.stringify(error));
      promptAction.showToast({ message: '加载失败，请重试' });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      this.HeaderComponent();

      if (this.isLoading) {
        LoadingProgress()
          .width(50)
          .height(50)
          .margin({ top: 100 });
      } else if (this.article) {
        this.ContentComponent();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White);
  }

  @Builder
  HeaderComponent() {
    Row() {
      Button() {
        Image($r('sys.media.ohos_ic_public_arrow_left'))
          .width(24)
          .height(24);
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        router.back();
      });

      Text('文章详情')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Blank();
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 });
  }

  @Builder
  ContentComponent() {
    Scroll() {
      Column() {
        Text(this.article?.title || '')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .width('100%');

        Row() {
          Text(this.article?.author_name || '')
            .fontSize(14)
            .fontColor($r('app.color.secondary_text_color'));

          if (this.article?.published_at) {
            Text(this.formatDate(this.article.published_at))
              .fontSize(14)
              .fontColor($r('app.color.secondary_text_color'))
              .margin({ left: 12 });
          }

          if (this.article?.category) {
            Badge({
              value: this.article.category,
              position: BadgePosition.Right,
              style: {
                badgeSize: 14,
                badgeColor: $r('app.color.primary_color'),
                badgeTextColor: Color.White
              }
            }) {
              Text('')
                .fontSize(14);
            }
            .margin({ left: 12 });
          }

          if (this.article?.is_vip) {
            Badge({
              value: 'VIP',
              position: BadgePosition.Right,
              style: {
                badgeSize: 14,
                badgeColor: '#FFD700',
                badgeTextColor: Color.Black
              }
            }) {
              Text('')
                .fontSize(14);
            }
            .margin({ left: 8 });
          }
        }
        .width('100%')
        .margin({ top: 12 });

        if (this.article?.cover_image) {
          Image(this.article.cover_image)
            .width('100%')
            .height(200)
            .borderRadius(12)
            .objectFit(ImageFit.Cover)
            .margin({ top: 16 });
        }

        if (this.article?.content) {
          // 使用 Web 组件来渲染 HTML 内容，或者简单显示文本
          Text(this.article.content)
            .fontSize(16)
            .lineHeight(28)
            .width('100%')
            .margin({ top: 16 });
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 20 });
    }
    .layoutWeight(1);
  }

  formatDate(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return date.toLocaleDateString('zh-CN', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      });
    } catch (e) {
      return dateStr;
    }
  }
}
