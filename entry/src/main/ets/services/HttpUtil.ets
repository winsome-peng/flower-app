// HTTP 请求封装：统一处理鉴权头、响应解析与超时
import http from '@ohos.net.http';
import { BASE_URL, HTTP_TIMEOUT } from '../utils/Constants';

export interface ApiResponse<T> {
  code: number;
  message: string;
  data: T;
}

export enum HttpMethod {
  GET = 'GET',
  POST = 'POST',
  PUT = 'PUT',
  DELETE = 'DELETE'
}

interface RequestOptions {
  url: string;
  method: HttpMethod;
  data?: object;
  headers?: Record<string, string>;

  auth?: boolean;
}

export class HttpUtil {

  static async request<T>(options: RequestOptions): Promise<ApiResponse<T>> {
    const httpRequest = http.createHttp();

    try {
      const headers: Record<string, string> = {
        'Content-Type': 'application/json',
        ...options.headers
      };

      // 需要鉴权的接口统一携带 Authorization 头
      if (options.auth) {
        const token = await HttpUtil.getToken();
        if (token) {
          headers['Authorization'] = `Bearer ${token}`;
        }
      }

      const fullUrl = options.url.startsWith('http') ? options.url : `${BASE_URL}${options.url}`;

      const response = await httpRequest.request(fullUrl, {
        method: options.method,
        header: headers,
        extraData: options.data ? JSON.stringify(options.data) : undefined,
        connectTimeout: HTTP_TIMEOUT,
        readTimeout: HTTP_TIMEOUT
      });

      if (response.responseCode === 200 || response.responseCode === 201) {
        const result: ApiResponse<T> = JSON.parse(response.result as string);
        if (result.code === 0 || result.code === 200 || result.code === 201) {
          return result;
        } else {
          throw new Error(`业务错误: ${result.message}`);
        }
      } else {
        throw new Error(`HTTP错误: ${response.responseCode}`);
      }
    } catch (error) {
      console.error(`请求失败 [${options.method} ${options.url}]:`, JSON.stringify(error));
      throw error;
    } finally {
      httpRequest.destroy();
    }
  }

  static async get<T>(url: string, params?: Record<string, string | number>,
    auth?: boolean): Promise<ApiResponse<T>> {
    let fullUrl = url;
    if (params) {
      const queryParts: string[] = [];
      for (const key in params) {
        if (params[key] !== undefined && params[key] !== null) {
          queryParts.push(`${key}=${encodeURIComponent(String(params[key]))}`);
        }
      }
      if (queryParts.length > 0) {
        fullUrl += `?${queryParts.join('&')}`;
      }
    }

    return HttpUtil.request<T>({
      url: fullUrl,
      method: HttpMethod.GET,
      auth: auth
    });
  }

  static async post<T>(url: string, data?: object, auth?: boolean): Promise<ApiResponse<T>> {
    return HttpUtil.request<T>({
      url: url,
      method: HttpMethod.POST,
      data: data,
      auth: auth
    });
  }

  static async put<T>(url: string, data?: object, auth?: boolean): Promise<ApiResponse<T>> {
    return HttpUtil.request<T>({
      url: url,
      method: HttpMethod.PUT,
      data: data,
      auth: auth
    });
  }

  static async delete<T>(url: string, auth?: boolean): Promise<ApiResponse<T>> {
    return HttpUtil.request<T>({
      url: url,
      method: HttpMethod.DELETE,
      auth: auth
    });
  }

  // 登录令牌保存在 AppStorage，供各页面读取
  static async saveToken(token: string): Promise<void> {
    AppStorage.setOrCreate('auth_token', token);
  }

  static async getToken(): Promise<string> {
    return AppStorage.get<string>('auth_token') || '';
  }

  static async clearToken(): Promise<void> {
    AppStorage.setOrCreate('auth_token', '');
  }
}
