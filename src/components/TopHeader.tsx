import React from 'react';
import {
  ArrowLeft,
  Bell,
  MessageCircle,
  Plus,
  Share2,
  ShoppingBag,
  User,
} from 'lucide-react';
import { RouteTab } from '../types/marketplace';

interface TopHeaderProps {
  activeTab: RouteTab;
  isDetailOpen: boolean;
  cartCount: number;
  unreadInboxCount: number;
  unreadAlertsCount: number;
  onSelectTab: (tab: RouteTab) => void;
  onBackFromDetail: () => void;
  onShare: () => void;
  onOpenCart: () => void;
  onOpenSell: () => void;
  onQuickSearch: () => void;
}

const TAB_TITLES: Record<RouteTab, string> = {
  discover: 'Discover',
  browse: 'Browse',
  inbox: 'Inbox',
  alerts: 'Alerts',
  profile: 'Profile',
};

const NAV_ITEMS: { id: RouteTab; label: string }[] = [
  { id: 'discover', label: 'Discover' },
  { id: 'browse', label: 'Browse' },
  { id: 'inbox', label: 'Inbox' },
  { id: 'alerts', label: 'Alerts' },
  { id: 'profile', label: 'Profile' },
];

export const TopHeader: React.FC<TopHeaderProps> = ({
  activeTab,
  isDetailOpen,
  cartCount,
  unreadInboxCount,
  unreadAlertsCount,
  onSelectTab,
  onBackFromDetail,
  onShare,
  onOpenCart,
  onOpenSell,
}) => {
  return (
    <header className="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-xl pt-safe border-b border-outline-variant/60">
      <div className="max-w-7xl mx-auto h-16 px-4 md:px-8 flex items-center justify-between gap-4 md:gap-8">
        {/* Zone 1: Brand / Back */}
        <div className="flex items-center gap-1.5 shrink-0">
          {isDetailOpen ? (
            <button
              type="button"
              onClick={onBackFromDetail}
              aria-label="Go back"
              className="w-10 h-10 -ml-2 flex items-center justify-center rounded-full text-on-surface hover:bg-surface-container active:bg-surface-container-high transition-colors cursor-pointer"
            >
              <ArrowLeft className="w-5 h-5" />
            </button>
          ) : null}
          <button
            type="button"
            onClick={() => onSelectTab('discover')}
            className="text-left cursor-pointer whitespace-nowrap shrink-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary rounded-lg"
          >
            <span className="rewear-gradient-text text-[22px] font-bold tracking-tight whitespace-nowrap shrink-0">
              ReWear
            </span>
          </button>
        </div>

        {/* Zone 2: Mobile title OR Desktop Navigation */}
        <div className="md:hidden flex-1 text-center px-1 truncate">
          <h1 className="text-[17px] font-semibold text-on-surface truncate">
            {isDetailOpen ? 'Product Details' : TAB_TITLES[activeTab]}
          </h1>
        </div>

        <nav
          aria-label="Primary navigation"
          className="hidden md:flex items-center gap-7 text-sm font-medium"
        >
          {NAV_ITEMS.map((item) => {
            const isActive = !isDetailOpen && activeTab === item.id;
            const badgeCount =
              item.id === 'inbox'
                ? unreadInboxCount
                : item.id === 'alerts'
                  ? unreadAlertsCount
                  : 0;

            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelectTab(item.id)}
                className={`relative py-2 whitespace-nowrap shrink-0 transition-colors cursor-pointer flex items-center gap-1.5 ${
                  isActive
                    ? 'text-primary font-semibold'
                    : 'text-on-surface-variant hover:text-primary'
                }`}
              >
                <span>{item.label}</span>
                {badgeCount > 0 && (
                  <span className="inline-flex items-center justify-center min-w-[18px] h-[18px] px-1 rounded-full bg-secondary-container text-on-secondary-container text-[10px] font-bold tabular-nums">
                    {badgeCount}
                  </span>
                )}
                {isActive && (
                  <span className="absolute bottom-0 left-0 right-0 h-0.5 rounded-full rewear-gradient-bg" />
                )}
              </button>
            );
          })}
        </nav>

        {/* Zone 3: Bag + Share/Sell + Violet Profile Circle */}
        <div className="flex items-center gap-2 md:gap-3 shrink-0">
          {isDetailOpen && (
            <button
              type="button"
              onClick={onShare}
              aria-label="Share listing"
              className="w-10 h-10 flex items-center justify-center rounded-full text-on-surface hover:bg-surface-container transition-colors cursor-pointer"
            >
              <Share2 className="w-5 h-5" />
            </button>
          )}

          <button
            type="button"
            onClick={onOpenCart}
            aria-label={`Open shopping bag (${cartCount} items)`}
            className="relative w-10 h-10 flex items-center justify-center rounded-full text-on-surface hover:bg-surface-container transition-colors cursor-pointer"
          >
            <ShoppingBag className="w-[22px] h-[22px] stroke-[2]" />
            {cartCount > 0 && (
              <span className="absolute top-0.5 right-0.5 min-w-[18px] h-[18px] px-1 rounded-full bg-secondary text-white text-[10px] font-bold flex items-center justify-center tabular-nums shadow-sm">
                {cartCount}
              </span>
            )}
          </button>

          <button
            type="button"
            onClick={onOpenSell}
            className="hidden md:inline-flex items-center gap-1.5 h-10 px-4 rounded-full rewear-gradient-bg text-white text-sm font-semibold hover:brightness-105 active:scale-95 transition-all cursor-pointer whitespace-nowrap shrink-0 shadow-[0_6px_18px_rgba(108,18,168,0.28)]"
          >
            <Plus className="w-4 h-4 stroke-[2.5]" />
            <span>Vendre</span>
          </button>

          <button
            type="button"
            onClick={() => onSelectTab('profile')}
            aria-label="Open Clara's profile"
            className="w-10 h-10 flex items-center justify-center rounded-full bg-primary text-white hover:bg-primary-container active:scale-95 transition-all cursor-pointer shrink-0 shadow-sm"
          >
            <User className="w-5 h-5 fill-white/15" />
          </button>
        </div>
      </div>
    </header>
  );
};

export { Bell, MessageCircle };
