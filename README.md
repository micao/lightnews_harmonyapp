
# LightNews HarmonyOS App

这是一个针对 lightinthebrain.com 网站的 HarmonyOS 客户端应用。

## 功能特性

- 用户登录
- 新闻文章列表浏览
- 分类筛选
- 文章详情查看
- 分页加载

## 技术栈

- HarmonyOS NEXT (ArkTS)
- 网络请求
- 本地存储（token 管理）

## 快速开始

1. 使用 DevEco Studio 打开项目
2. 连接 HarmonyOS 设备或启动模拟器
3. 点击运行按钮

## 默认登录账号

- 用户名：guest_user
- 密码：default_pass_123

## API 接口

所有接口都来自 https://lightinthebrain.com

- POST /api/auth/login/ - 用户登录
- GET /api/articles/ - 获取文章列表
- GET /api/articles/{slug}/ - 获取文章详情
- GET /api/categories/ - 获取分类列表

## 项目结构

```
entry/src/main/ets/
├── entryability/
│   └── EntryAbility.ets          # 应用入口
├── model/
│   └── Models.ets                # 数据模型定义
├── pages/
│   ├── Login.ets                 # 登录页面
│   ├── Index.ets                 # 首页（文章列表）
│   └── ArticleDetail.ets         # 文章详情页
├── service/
│   └── ApiService.ets            # API 服务封装
└── utils/
    └── HttpUtil.ets              # HTTP 请求工具
```
