
import { Article } from '../model/Models';
import { ApiService } from '../service/ApiService';
import { HttpUtil } from '../utils/HttpUtil';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct Index {
  @State articles: Article[] = [];
  @State isLoading: boolean = false;
  @State currentPage: number = 1;
  @State hasMore: boolean = true;
  @State selectedCategory: string = '';
  @State categories: string[] = [];
  @State refreshing: boolean = false;

  async aboutToAppear() {
    // 检查是否有token
    if (!HttpUtil.getToken()) {
      router.replaceUrl({ url: 'pages/Login' });
      return;
    }
    await this.loadCategories();
    await this.loadArticles(true);
  }

  async loadCategories() {
    try {
      const response = await ApiService.getCategories();
      if (response.success) {
        this.categories = response.categories.map(cat => cat.name);
      }
    } catch (error) {
      console.error('Failed to load categories:', JSON.stringify(error));
    }
  }

  async loadArticles(reset: boolean = false) {
    if (reset) {
      this.currentPage = 1;
      this.hasMore = true;
      this.articles = [];
    }

    if (!this.hasMore) return;

    this.isLoading = true;
    try {
      const response = await ApiService.getArticles(
        this.currentPage,
        10,
        this.selectedCategory
      );
      if (response.success) {
        if (reset) {
          this.articles = response.articles;
        } else {
          this.articles = this.articles.concat(response.articles);
        }
        this.hasMore = response.has_more;
        this.currentPage++;
      }
    } catch (error) {
      console.error('Failed to load articles:', JSON.stringify(error));
      promptAction.showToast({ message: '加载失败，请重试' });
    } finally {
      this.isLoading = false;
      this.refreshing = false;
    }
  }

  async onRefresh() {
    this.refreshing = true;
    await this.loadArticles(true);
  }

  logout() {
    HttpUtil.clearToken();
    router.replaceUrl({ url: 'pages/Login' });
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Text('LightNews')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary_color'));

        Blank();

        Button('退出')
          .type(ButtonType.Normal)
          .fontSize(14)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.secondary_text_color'))
          .onClick(() => {
            this.logout();
          });
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 });

      // 分类选择
      if (this.categories.length > 0) {
        Scroll() {
          Row() {
            ForEach(['全部', ...this.categories], (category: string) => {
              Button(category)
                .type(ButtonType.Normal)
                .backgroundColor(
                  (category === '全部' && !this.selectedCategory) || category === this.selectedCategory
                    ? $r('app.color.primary_color')
                    : $r('app.color.background_color')
                )
                .fontColor(
                  (category === '全部' && !this.selectedCategory) || category === this.selectedCategory
                    ? Color.White
                    : $r('app.color.text_color')
                )
                .margin({ right: 8 })
                .onClick(() => {
                  this.selectedCategory = category === '全部' ? '' : category;
                  this.loadArticles(true);
                });
            });
          }
          .padding({ left: 16, right: 16 });
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .height(40);
      }

      // 文章列表
      if (this.isLoading && this.articles.length === 0) {
        LoadingProgress()
          .width(50)
          .height(50)
          .margin({ top: 100 });
      } else {
        List({ space: 12 }) {
          ForEach(this.articles, (article: Article) => {
            ListItem() {
              this.ArticleItemComponent(article);
            }
          }, (article: Article) => article.id.toString());

          if (this.hasMore) {
            ListItem() {
              this.LoadMoreComponent();
            }
          }
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 16 })
        .onReachEnd(() => {
          if (!this.isLoading && this.hasMore) {
            this.loadArticles(false);
          }
        })
        .edgeEffect(EdgeEffect.Spring);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'));
  }

  @Builder
  ArticleItemComponent(article: Article) {
    Column() {
      Row() {
        Column() {
          Text(article.title)
            .fontSize(16)
            .fontColor($r('app.color.text_color'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });

          Text(article.summary)
            .fontSize(14)
            .fontColor($r('app.color.secondary_text_color'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 4 });

          Row() {
            Text(article.author_name)
              .fontSize(12)
              .fontColor($r('app.color.secondary_text_color'));

            Text(article.category)
              .fontSize(12)
              .fontColor($r('app.color.primary_color'))
              .margin({ left: 8 })
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
              .backgroundColor('rgba(0, 125, 255, 0.1)');
          }
          .margin({ top: 4 });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);

        if (article.cover_image) {
          Image(article.cover_image)
            .width(100)
            .height(75)
            .borderRadius(8)
            .objectFit(ImageFit.Cover)
            .margin({ left: 12 })
            .alt($r('sys.media.ohos_ic_public_loading'));
        }
      }
      .width('100%');
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/ArticleDetail',
        params: {
          slug: article.slug
        }
      });
    });
  }

  @Builder
  LoadMoreComponent() {
    Row() {
      if (this.isLoading) {
        LoadingProgress()
          .width(20)
          .height(20);
        Text('加载中...')
          .fontSize(14)
          .fontColor($r('app.color.secondary_text_color'))
          .margin({ left: 8 });
      } else {
        Text('上拉加载更多')
          .fontSize(14)
          .fontColor($r('app.color.secondary_text_color'));
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 20, bottom: 20 });
  }
}
