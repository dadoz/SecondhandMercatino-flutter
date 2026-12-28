import React from 'react';
import {
  Bell,
  Compass,
  LayoutGrid,
  MessageSquare,
  Plus,
  User,
} from 'lucide-react';
import { RouteTab } from '../types/marketplace';

interface BottomNavProps {
  activeTab: RouteTab;
  isDetailOpen: boolean;
  unreadInboxCount: number;
  unreadAlertsCount: number;
  onSelectTab: (tab: RouteTab) => void;
  onOpenSell: () => void;
  hideFab?: boolean;
}

export const BottomNav: React.FC<BottomNavProps> = ({
  activeTab,
  isDetailOpen,
  unreadInboxCount,
  unreadAlertsCount,
  onSelectTab,
  onOpenSell,
  hideFab = false,
}) => {
  const navItems: {
    id: RouteTab;
    label: string;
    icon: React.FC<{ className?: string }>;
    badge?: number;
  }[] = [
    { id: 'discover', label: 'Discover', icon: Compass },
    { id: 'browse', label: 'Browse', icon: LayoutGrid },
    {
      id: 'inbox',
      label: 'Inbox',
      icon: MessageSquare,
      badge: unreadInboxCount,
    },
    { id: 'alerts', label: 'Alerts', icon: Bell, badge: unreadAlertsCount },
    { id: 'profile', label: 'Profile', icon: User },
  ];

  if (isDetailOpen) return null;

  return (
    <>
      {!hideFab && (
        <aside className="md:hidden fixed right-4 bottom-[80px] z-40 pb-safe pointer-events-none">
          <button
            type="button"
            onClick={onOpenSell}
            className="pointer-events-auto flex items-center gap-1.5 h-12 px-5 rounded-full rewear-gradient-bg text-white shadow-[0_10px_26px_rgba(124,18,168,0.42)] hover:brightness-105 active:scale-95 transition-all cursor-pointer"
          >
            <Plus className="w-[18px] h-[18px] stroke-[2.5]" />
            <span className="text-[14px] font-semibold tracking-wide whitespace-nowrap">
              Vendre
            </span>
          </button>
        </aside>
      )}

      <nav
        aria-label="Mobile tab bar"
        className="md:hidden fixed bottom-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-xl pb-safe border-t border-outline-variant/70"
      >
        <div className="h-[64px] max-w-md mx-auto px-2 flex items-center justify-around">
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive =
              activeTab === item.id || (isDetailOpen && item.id === 'browse');

            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelectTab(item.id)}
                aria-current={isActive ? 'page' : undefined}
                className={`relative flex flex-col items-center justify-center flex-1 h-full cursor-pointer transition-colors ${
                  isActive
                    ? 'text-primary font-semibold'
                    : 'text-on-surface-variant hover:text-primary'
                }`}
              >
                <div className="relative flex items-center justify-center">
                  <Icon
                    className={`w-[22px] h-[22px] ${isActive ? 'stroke-[2.25]' : 'stroke-[1.75]'}`}
                  />
                  {item.badge && item.badge > 0 ? (
                    <span className="absolute -top-1 -right-1.5 w-2 h-2 rounded-full bg-secondary" />
                  ) : null}
                </div>
                <span className="text-[11px] leading-tight mt-1 tracking-tight">
                  {item.label}
                </span>
              </button>
            );
          })}
        </div>
      </nav>
    </>
  );
};
