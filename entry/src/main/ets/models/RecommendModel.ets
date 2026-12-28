// 推荐与订单相关数据模型

export enum SceneType {
  BIRTHDAY = 'birthday',
  CONFESSION = 'confession',
  ANNIVERSARY = 'anniversary',
  APOLOGY = 'apology',
  GRATITUDE = 'gratitude',
  VISIT = 'visit'
}

export interface GenerateRecommendationParams {
  scene: SceneType;
  budget?: number;
}

export interface BouquetScheme {
  id: number;
  name: string;
  description: string;
  flowers: FlowerItem[];
  totalPrice: number;
  style: string;
  meaning: string;
  imageUrl: string;
  matchScore: number;
}

export interface FlowerItem {
  flowerId: number;
  flowerName: string;
  quantity: number;
  unitPrice: number;
  color: string;
  meaning: string;
}

export interface RecommendationResponse {
  schemes: BouquetScheme[];
  reason: string;
  sceneAnalysis: string;
}

export interface CreateOrderParams {
  total_price: number;
  delivery_address: string;
  greeting_card_message?: string;
}

export interface OrderInfo {
  id: number;
  totalPrice: number;
  deliveryAddress: string;
  greetingCardMessage?: string;
  status: string;
  createdAt: string;
}

export interface OrderListResponse {
  items: OrderInfo[];
  total: number;
  page: number;
  pageSize: number;
}
