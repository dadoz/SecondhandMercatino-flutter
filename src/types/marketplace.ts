export type RouteTab = 'discover' | 'browse' | 'inbox' | 'alerts' | 'profile';

export type ListingCategory =
  | 'Designer Handbags'
  | 'Vintage Denim'
  | 'Footwear'
  | 'Outerwear'
  | 'Jewelry'
  | 'Accessories';

export type ListingSection = 'designer_drop' | 'vintage_denim' | 'browse' | 'wardrobe';

export interface Seller {
  id: string;
  name: string;
  neighborhood: string;
  city: string;
  avatar: string;
  activePieces: number;
  lifetimeEarnings: number;
  rating: number;
  salesCount: number;
  badge: 'Top Seller' | 'Verified' | 'Pro' | 'Studio';
  responseRate: number;
  bio: string;
}

export interface Listing {
  id: string;
  title: string;
  brand: string;
  category: ListingCategory;
  price: number;
  originalPrice?: number;
  size: string;
  condition: string;
  color: string;
  material: string;
  location: string;
  distance?: string;
  rating: number;
  badge?: string;
  shortTag?: string;
  image: string;
  gallery?: string[];
  description: string;
  shippingFee: number;
  sellerId: string;
  sellerName: string;
  likes: number;
  listedAt: string;
  section: ListingSection[];
  readyToShip?: boolean;
  handDelivery?: boolean;
  priceDrop?: boolean;
  isOwnedByUser?: boolean;
  status?: 'active' | 'reserved' | 'sold';
}

export interface ActivityItem {
  id: string;
  type: 'sold' | 'price_drop' | 'offer';
  title: string;
  subtitle: string;
  amountLabel: string;
  statusLabel: string;
  dateLabel: string;
  listingId?: string;
  offerStatus?: 'pending' | 'accepted' | 'declined';
  offerAmount?: number;
}

export interface Message {
  id: string;
  sender: 'me' | 'other';
  text: string;
  timestamp: string;
  offerAmount?: number;
  offerStatus?: 'pending' | 'accepted' | 'declined';
}

export interface Conversation {
  id: string;
  participantName: string;
  participantAvatar: string;
  participantNeighborhood: string;
  listingId: string;
  listingTitle: string;
  listingImage: string;
  listingPrice: number;
  unread: boolean;
  lastUpdated: string;
  messages: Message[];
}

export interface AlertItem {
  id: string;
  type: 'offer' | 'sale' | 'price_drop' | 'like' | 'delivery' | 'verified';
  title: string;
  description: string;
  timestamp: string;
  read: boolean;
  listingId?: string;
  actionLabel?: string;
}

export interface CartItem {
  listingId: string;
  addedAt: string;
}

export interface FilterState {
  category: string;
  maxPrice: number;
  condition: string;
  neighborhood: string;
  delivery: 'all' | 'ready' | 'hand';
}

export interface UserSettings {
  handDeliveryEnabled: boolean;
  instantOfferAlerts: boolean;
  priceDropDigest: boolean;
  autoPayoutEnabled: boolean;
  defaultNeighborhood: string;
}
