import React, { useState } from 'react';
import {
  BadgeCheck,
  CheckCheck,
  Handshake,
  Heart,
  TrendingDown,
  Truck,
} from 'lucide-react';
import { AlertItem } from '../types/marketplace';

interface AlertsViewProps {
  alerts: AlertItem[];
  onMarkAllRead: () => void;
  onAlertAction: (alert: AlertItem) => void;
}

export const AlertsView: React.FC<AlertsViewProps> = ({
  alerts,
  onMarkAllRead,
  onAlertAction,
}) => {
  const [filter, setFilter] = useState<'all' | 'unread'>('all');

  const visible =
    filter === 'unread' ? alerts.filter((a) => !a.read) : alerts;
  const unreadCount = alerts.filter((a) => !a.read).length;

  const getIcon = (type: AlertItem['type']) => {
    switch (type) {
      case 'offer':
        return Handshake;
      case 'price_drop':
        return TrendingDown;
      case 'sale':
      case 'delivery':
        return Truck;
      case 'verified':
        return BadgeCheck;
      default:
        return Heart;
    }
  };

  return (
    <div className="max-w-4xl mx-auto w-full px-4 md:px-8 py-5 flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="font-display text-xl font-bold text-on-surface">
            Activity &amp; Alerts
          </h2>
          <p className="text-xs text-on-surface-variant tabular-nums">
            {unreadCount} unread updates across your Paris closet
          </p>
        </div>

        <div className="flex items-center gap-2">
          <div className="flex items-center gap-1 p-1 bg-surface-container rounded-lg">
            <button
              type="button"
              onClick={() => setFilter('all')}
              className={`px-3 py-1.5 rounded-md font-display text-xs font-semibold cursor-pointer transition-colors ${
                filter === 'all'
                  ? 'bg-surface-container-lowest text-primary shadow-sm'
                  : 'text-on-surface-variant'
              }`}
            >
              All
            </button>
            <button
              type="button"
              onClick={() => setFilter('unread')}
              className={`px-3 py-1.5 rounded-md font-display text-xs font-semibold cursor-pointer transition-colors ${
                filter === 'unread'
                  ? 'bg-surface-container-lowest text-primary shadow-sm'
                  : 'text-on-surface-variant'
              }`}
            >
              Unread
            </button>
          </div>

          {unreadCount > 0 && (
            <button
              type="button"
              onClick={onMarkAllRead}
              className="h-9 px-3 rounded-lg bg-surface-container-high text-primary font-display text-xs font-semibold inline-flex items-center gap-1.5 hover:bg-primary-fixed transition-colors cursor-pointer"
            >
              <CheckCheck className="w-4 h-4" />
              <span>Mark all read</span>
            </button>
          )}
        </div>
      </div>

      {visible.length === 0 ? (
        <div className="rounded-2xl bg-surface-container-low border border-surface-container-high p-10 text-center text-sm text-on-surface-variant">
          You are all caught up. No unread alerts right now.
        </div>
      ) : (
        <div className="flex flex-col gap-2.5">
          {visible.map((alert) => {
            const Icon = getIcon(alert.type);
            return (
              <div
                key={alert.id}
                onClick={() => onAlertAction(alert)}
                className={`p-4 rounded-2xl border transition-all cursor-pointer flex items-start gap-3.5 ${
                  alert.read
                    ? 'bg-surface-container-low border-surface-container-high/70 hover:bg-surface-container'
                    : 'bg-surface-container-lowest border-primary/35 shadow-sm hover:bg-surface-container-low'
                }`}
              >
                <div
                  className={`w-10 h-10 rounded-full flex items-center justify-center shrink-0 ${
                    alert.type === 'verified' || alert.type === 'price_drop'
                      ? 'bg-accent-mint/70 text-secondary'
                      : 'bg-primary/15 text-primary'
                  }`}
                >
                  <Icon className="w-5 h-5" />
                </div>

                <div className="flex-1 min-w-0">
                  <div className="flex items-start justify-between gap-2">
                    <h3 className="font-display text-[15px] font-semibold text-on-surface">
                      {alert.title}
                    </h3>
                    <span className="font-display text-[11px] text-outline shrink-0">
                      {alert.timestamp}
                    </span>
                  </div>
                  <p className="text-[13px] text-on-surface-variant mt-0.5 leading-snug">
                    {alert.description}
                  </p>
                  {alert.actionLabel && (
                    <span className="inline-block mt-2 font-display text-xs font-semibold text-primary">
                      {alert.actionLabel} →
                    </span>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};
