
import http from '@ohos.net.http';
import preferences from '@ohos.data.preferences';
import { BusinessError } from '@ohos.base';

export class HttpUtil {
  private static baseUrl = 'https://lightinthebrain.com';
  private static token: string = '';
  private static preferenceName: string = 'LightNewsPreferences';
  private static tokenKey: string = 'auth_token';
  private static context: any = null;

  static init(context: any): void {
    this.context = context;
    this.loadToken();
  }

  private static async loadToken(): Promise<void> {
    try {
      if (this.context) {
        const pref = await preferences.getPreferences(this.context, this.preferenceName);
        this.token = pref.getSync(this.tokenKey, '') as string;
      }
    } catch (err) {
      console.error('Failed to load token:', JSON.stringify(err));
    }
  }

  static async saveToken(token: string): Promise<void> {
    this.token = token;
    try {
      if (this.context) {
        const pref = await preferences.getPreferences(this.context, this.preferenceName);
        await pref.put(this.tokenKey, token);
        await pref.flush();
      }
    } catch (err) {
      console.error('Failed to save token:', JSON.stringify(err));
    }
  }

  static async clearToken(): Promise<void> {
    this.token = '';
    try {
      if (this.context) {
        const pref = await preferences.getPreferences(this.context, this.preferenceName);
        await pref.delete(this.tokenKey);
        await pref.flush();
      }
    } catch (err) {
      console.error('Failed to clear token:', JSON.stringify(err));
    }
  }

  static getToken(): string {
    return this.token;
  }

  private static buildQuery(params?: Record<string, string | number>): string {
    if (!params || Object.keys(params).length === 0) {
      return '';
    }
    const queryString = Object.entries(params)
      .map(([key, value]) => `${encodeURIComponent(key)}=${encodeURIComponent(String(value))}`)
      .join('&');
    return `?${queryString}`;
  }

  static request<T>(
    method: http.RequestMethod,
    url: string,
    data?: Object,
    params?: Record<string, string | number>,
    extraData?: http.HttpRequestOptions
  ): Promise<T> {
    return new Promise((resolve, reject) => {
      const httpRequest = http.createHttp();
      const fullUrl = this.baseUrl + url + this.buildQuery(params);

      const headers: Record<string, string> = {
        'Content-Type': 'application/json'
      };

      if (this.token) {
        headers['Authorization'] = `Bearer ${this.token}`;
      }

      const options: http.HttpRequestOptions = {
        method: method,
        header: headers,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 60000,
        readTimeout: 60000,
        ...extraData
      };

      if (data && (method === http.RequestMethod.POST || method === http.RequestMethod.PUT)) {
        options.extraData = JSON.stringify(data);
      }

      httpRequest.request(fullUrl, options, (err: BusinessError, data: http.HttpResponse) => {
        httpRequest.destroy();
        if (err) {
          console.error('Request failed:', JSON.stringify(err));
          reject(err);
        } else {
          try {
            const result = JSON.parse(data.result as string) as T;
            resolve(result);
          } catch (parseErr) {
            console.error('Failed to parse response:', JSON.stringify(parseErr));
            reject(parseErr);
          }
        }
      });
    });
  }

  static get<T>(url: string, params?: Record<string, string | number>): Promise<T> {
    return this.request(http.RequestMethod.GET, url, undefined, params);
  }

  static post<T>(url: string, data?: Object): Promise<T> {
    return this.request(http.RequestMethod.POST, url, data);
  }
}
