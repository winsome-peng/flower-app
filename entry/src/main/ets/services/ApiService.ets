// 后端接口统一封装，负责解包响应数据
import { HttpUtil } from './HttpUtil';
import {
  LoginParams,
  LoginResponse,
  RegisterParams,
  RegisterResponse,
  RecipientInfo,
  CreateRecipientParams,
  UserInfo
} from '../models/UserModel';
import {
  GenerateRecommendationParams,
  RecommendationResponse,
  CreateOrderParams,
  OrderInfo,
  OrderListResponse
} from '../models/RecommendModel';

export class ApiService {

  static async login(params: LoginParams): Promise<LoginResponse> {
    const response = await HttpUtil.post<LoginResponse>('/auth/login', params);
    if (response.data.token) {
      await HttpUtil.saveToken(response.data.token);
    }
    return response.data;
  }

  static async register(params: RegisterParams): Promise<RegisterResponse> {
    const response = await HttpUtil.post<RegisterResponse>('/auth/register', params);
    if (response.data.token) {
      await HttpUtil.saveToken(response.data.token);
    }
    return response.data;
  }

  static async getProfile(): Promise<UserInfo> {
    const response = await HttpUtil.get<UserInfo>('/auth/profile', undefined, true);
    return response.data;
  }

  static async updateProfile(params: { nickname?: string; avatar?: string }): Promise<UserInfo> {
    const response = await HttpUtil.put<UserInfo>('/auth/profile', params, true);
    return response.data;
  }

  static async getRecipients(): Promise<RecipientInfo[]> {
    const response = await HttpUtil.get<RecipientInfo[]>('/recipients', undefined, true);
    return response.data;
  }

  static async createRecipient(params: CreateRecipientParams): Promise<RecipientInfo> {
    const response = await HttpUtil.post<RecipientInfo>('/recipients', params, true);
    return response.data;
  }

  static async updateRecipient(id: number, params: CreateRecipientParams): Promise<RecipientInfo> {
    const response = await HttpUtil.put<RecipientInfo>(`/recipients/${id}`, params, true);
    return response.data;
  }

  static async deleteRecipient(id: number): Promise<void> {
    await HttpUtil.delete<void>(`/recipients/${id}`, true);
  }

  static async generateRecommendation(params: GenerateRecommendationParams): Promise<RecommendationResponse> {
    const response = await HttpUtil.post<RecommendationResponse>('/recommendations/generate', params);
    return response.data;
  }

  static async createOrder(params: CreateOrderParams): Promise<object> {
    const response = await HttpUtil.post<object>('/orders', params);
    return response.data;
  }

  static async getOrders(page: number = 1, pageSize: number = 20): Promise<OrderListResponse> {
    const response = await HttpUtil.get<Record<string, Object>>('/orders', { page, pageSize }, true);
    // 后端分页结构映射为前端统一格式
    const raw = response.data as Record<string, Object>;
    const pagination = raw['pagination'] as Record<string, number> || {};
    return {
      items: (raw['items'] as OrderInfo[]) || [],
      total: (pagination['total'] as number) || 0,
      page: (pagination['page'] as number) || page,
      pageSize: (pagination['pageSize'] as number) || pageSize
    };
  }
}
