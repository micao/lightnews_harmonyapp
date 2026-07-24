
import { HttpUtil } from '../utils/HttpUtil';
import {
  ArticleListResponse,
  ArticleDetailResponse,
  CategoriesResponse,
  LiveNewsResponse,
  MarketTickerResponse,
  LoginRequest,
  LoginResponse,
  ProfileResponse
} from '../model/Models';

export class ApiService {
  // 登录
  static async login(request: LoginRequest): Promise<LoginResponse> {
    return await HttpUtil.post<LoginResponse>('/api/auth/login/', request);
  }

  // 获取个人资料
  static async getProfile(): Promise<ProfileResponse> {
    return await HttpUtil.get<ProfileResponse>('/api/auth/profile/');
  }

  // 获取文章列表
  static async getArticles(
    page: number = 1,
    limit: number = 10,
    category?: string,
    q?: string
  ): Promise<ArticleListResponse> {
    const params: Record<string, string | number> = { page, limit };
    if (category) params.category = category;
    if (q) params.q = q;
    return await HttpUtil.get<ArticleListResponse>('/api/articles/', params);
  }

  // 获取文章详情
  static async getArticleDetail(slug: string): Promise<ArticleDetailResponse> {
    return await HttpUtil.get<ArticleDetailResponse>(`/api/articles/${slug}/`);
  }

  // 获取分类列表
  static async getCategories(): Promise<CategoriesResponse> {
    return await HttpUtil.get<CategoriesResponse>('/api/categories/');
  }

  // 获取即时快讯
  static async getLiveNews(): Promise<LiveNewsResponse> {
    return await HttpUtil.get<LiveNewsResponse>('/api/livenews/');
  }

  // 获取投融资信息
  static async getMarketTicker(): Promise<MarketTickerResponse> {
    return await HttpUtil.get<MarketTickerResponse>('/api/market/ticker/');
  }
}
