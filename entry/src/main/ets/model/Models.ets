
export interface Article {
  id: number;
  title: string;
  slug: string;
  content: string;
  summary: string;
  cover_image: string;
  category: string;
  author: string;
  author_name: string;
  published_at: string;
  is_vip: boolean;
  status: string;
  created_at: string;
  updated_at: string;
}

export interface ArticleListResponse {
  success: boolean;
  total: number;
  page: number;
  limit: number;
  has_more: boolean;
  articles: Article[];
}

export interface ArticleDetailResponse {
  success: boolean;
  article: Article;
}

export interface Category {
  id: number;
  name: string;
  slug: string;
  description: string;
  created_at: string;
  updated_at: string;
}

export interface CategoriesResponse {
  success: boolean;
  categories: Category[];
}

export interface LiveNews {
  id: number;
  content: string;
  source: string;
  created_at: string;
}

export interface LiveNewsResponse {
  success: boolean;
  news: LiveNews[];
}

export interface MarketDeal {
  id: number;
  company: string;
  round: string;
  amount: string;
  investors: string;
  industry: string;
  created_at: string;
}

export interface MarketTickerResponse {
  success: boolean;
  deals: MarketDeal[];
}

export interface LoginRequest {
  username: string;
  password?: string;
  roleType?: string;
}

export interface LoginResponse {
  success: boolean;
  token: string;
  user: User;
}

export interface User {
  id: number;
  username: string;
  email: string;
  role: string;
  is_vip: boolean;
  created_at: string;
}

export interface ProfileResponse {
  success: boolean;
  user: User;
}
