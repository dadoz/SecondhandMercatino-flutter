import React, { useEffect, useMemo, useRef, useState } from 'react';
import { CheckCircle2, X } from 'lucide-react';
import { AlertsView } from './components/AlertsView';
import { BottomNav } from './components/BottomNav';
import { BrowseView } from './components/BrowseView';
import { DiscoverView } from './components/DiscoverView';
import { InboxView } from './components/InboxView';
import { ListingDetailView } from './components/ListingDetailView';
import {
  AnalyticsModal,
  CartModal,
  FilterModal,
  OfferModal,
  QRModal,
  SellModal,
  SettingsModal,
  WalletModal,
} from './components/Modals';
import { ProfileView } from './components/ProfileView';
import { TopHeader } from './components/TopHeader';
import {
  CAMILLE_STUDIO_AVATAR,
  DEFAULT_USER_SETTINGS,
  SEED_ACTIVITIES,
  SEED_ALERTS,
  SEED_CONVERSATIONS,
  SEED_LISTINGS,
  SELLERS,
} from './data/seedData';
import {
  ActivityItem,
  AlertItem,
  Conversation,
  FilterState,
  Listing,
  RouteTab,
  UserSettings,
} from './types/marketplace';

const STORAGE_KEY = 'rewear_paris_state_v1';

interface PersistedState {
  listings: Listing[];
  favorites: string[];
  bookmarks: string[];
  cartIds: string[];
  activities: ActivityItem[];
  conversations: Conversation[];
  alerts: AlertItem[];
  lifetimeEarnings: number;
  settings: UserSettings;
}

const DEFAULT_FILTERS: FilterState = {
  category: 'All',
  maxPrice: 1500,
  condition: 'All',
  neighborhood: 'All Paris',
  delivery: 'all',
};

function loadInitialState(): PersistedState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<PersistedState>;
      if (parsed && Array.isArray(parsed.listings) && parsed.listings.length > 0) {
        return {
          listings: parsed.listings,
          favorites: Array.isArray(parsed.favorites) ? parsed.favorites : [],
          bookmarks: Array.isArray(parsed.bookmarks) ? parsed.bookmarks : [],
          cartIds: Array.isArray(parsed.cartIds) ? parsed.cartIds : [],
          activities: Array.isArray(parsed.activities)
            ? parsed.activities
            : SEED_ACTIVITIES,
          conversations: Array.isArray(parsed.conversations)
            ? parsed.conversations
            : SEED_CONVERSATIONS,
          alerts: Array.isArray(parsed.alerts) ? parsed.alerts : SEED_ALERTS,
          lifetimeEarnings:
            typeof parsed.lifetimeEarnings === 'number'
              ? parsed.lifetimeEarnings
              : 1450,
          settings: parsed.settings
            ? { ...DEFAULT_USER_SETTINGS, ...parsed.settings }
            : DEFAULT_USER_SETTINGS,
        };
      }
    }
  } catch {
    // ignore storage errors and fall back to seed state
  }
  return {
    listings: SEED_LISTINGS,
    favorites: ['celine-classic-box', 'browse-jacquemus-chiquito'],
    bookmarks: ['levis-501-medium-wash'],
    cartIds: ['browse-levis-501', 'browse-prada-05'],
    activities: SEED_ACTIVITIES,
    conversations: SEED_CONVERSATIONS,
    alerts: SEED_ALERTS,
    lifetimeEarnings: 1450,
    settings: DEFAULT_USER_SETTINGS,
  };
}

export default function App() {
  const initial = useMemo(() => loadInitialState(), []);

  const [activeTab, setActiveTab] = useState<RouteTab>('discover');
  const [selectedListingId, setSelectedListingId] = useState<string | null>(
    null,
  );
  const [listings, setListings] = useState<Listing[]>(initial.listings);
  const [favorites, setFavorites] = useState<string[]>(initial.favorites);
  const [bookmarks, setBookmarks] = useState<string[]>(initial.bookmarks);
  const [cartIds, setCartIds] = useState<string[]>(initial.cartIds);
  const [activities, setActivities] = useState<ActivityItem[]>(
    initial.activities,
  );
  const [conversations, setConversations] = useState<Conversation[]>(
    initial.conversations,
  );
  const [activeConversationId, setActiveConversationId] = useState<
    string | null
  >(initial.conversations[0]?.id ?? null);
  const [alerts, setAlerts] = useState<AlertItem[]>(initial.alerts);
  const [lifetimeEarnings, setLifetimeEarnings] = useState<number>(
    initial.lifetimeEarnings,
  );
  const [settings, setSettings] = useState<UserSettings>(initial.settings);
  const [filters, setFilters] = useState<FilterState>(DEFAULT_FILTERS);

  // Modal states
  const [showSellModal, setShowSellModal] = useState(false);
  const [showCartModal, setShowCartModal] = useState(false);
  const [showFilterModal, setShowFilterModal] = useState(false);
  const [showAnalyticsModal, setShowAnalyticsModal] = useState(false);
  const [showWalletModal, setShowWalletModal] = useState(false);
  const [showQRModal, setShowQRModal] = useState(false);
  const [showSettingsModal, setShowSettingsModal] = useState(false);
  const [offerListing, setOfferListing] = useState<Listing | null>(null);

  // Toast
  const [toast, setToast] = useState<string | null>(null);
  const toastTimer = useRef<number | null>(null);

  const notify = (msg: string) => {
    setToast(msg);
    if (toastTimer.current) window.clearTimeout(toastTimer.current);
    toastTimer.current = window.setTimeout(() => setToast(null), 2800);
  };

  useEffect(() => {
    try {
      const payload: PersistedState = {
        listings,
        favorites,
        bookmarks,
        cartIds,
        activities,
        conversations,
        alerts,
        lifetimeEarnings,
        settings,
      };
      localStorage.setItem(STORAGE_KEY, JSON.stringify(payload));
    } catch {
      // ignore quota errors
    }
  }, [
    listings,
    favorites,
    bookmarks,
    cartIds,
    activities,
    conversations,
    alerts,
    lifetimeEarnings,
    settings,
  ]);

  const wardrobe = useMemo(
    () => listings.filter((l) => l.isOwnedByUser),
    [listings],
  );

  // Keep Clara's displayed active listing count grounded in 42 baseline + newly added/removed items
  const activeListingsCount = useMemo(
    () => Math.max(0, 42 + (wardrobe.length - 3)),
    [wardrobe.length],
  );

  const selectedListing = useMemo(
    () =>
      selectedListingId
        ? listings.find((l) => l.id === selectedListingId) ?? null
        : null,
    [listings, selectedListingId],
  );

  const cartItems = useMemo(
    () =>
      cartIds
        .map((id) => listings.find((l) => l.id === id))
        .filter((x): x is Listing => Boolean(x)),
    [cartIds, listings],
  );

  const unreadInboxCount = useMemo(
    () => conversations.filter((c) => c.unread).length,
    [conversations],
  );

  const unreadAlertsCount = useMemo(
    () => alerts.filter((a) => !a.read).length,
    [alerts],
  );

  const handleSelectTab = (tab: RouteTab) => {
    setSelectedListingId(null);
    setActiveTab(tab);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleOpenListing = (listing: Listing) => {
    setSelectedListingId(listing.id);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleOpenBrowse = (category?: string) => {
    setSelectedListingId(null);
    if (category) {
      setFilters((prev) => ({ ...prev, category }));
    } else {
      setFilters(DEFAULT_FILTERS);
    }
    setActiveTab('browse');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleToggleFavorite = (id: string) => {
    setFavorites((prev) => {
      const exists = prev.includes(id);
      notify(exists ? 'Removed from favorites' : 'Saved to favorites');
      return exists ? prev.filter((x) => x !== id) : [...prev, id];
    });
  };

  const handleToggleBookmark = (id: string) => {
    setBookmarks((prev) => {
      const exists = prev.includes(id);
      notify(exists ? 'Removed bookmark' : 'Bookmarked for later');
      return exists ? prev.filter((x) => x !== id) : [...prev, id];
    });
  };

  const handleBuyNow = (listing: Listing) => {
    if (cartIds.includes(listing.id)) {
      setShowCartModal(true);
      return;
    }
    setCartIds((prev) => [...prev, listing.id]);
    notify(`Added ${listing.title} to your bag`);
    setShowCartModal(true);
  };

  const handleCheckout = () => {
    const count = cartItems.length;
    const total = cartItems.reduce((s, i) => s + i.price, 0) + 5;
    setCartIds([]);
    setShowCartModal(false);
    setAlerts((prev) => [
      {
        id: `al-${Date.now()}`,
        type: 'delivery',
        title: `Order confirmed (${count} ${count === 1 ? 'piece' : 'pieces'})`,
        description: `Total paid €${total.toFixed(2)} including flat-rate Paris shipping. Tracking will arrive shortly.`,
        timestamp: 'Just now',
        read: false,
      },
      ...prev,
    ]);
    notify(`Order confirmed for €${total.toFixed(2)}`);
  };

  const handleCreateListing = (
    draft: Omit<Listing, 'id' | 'likes' | 'listedAt' | 'section' | 'rating'>,
  ) => {
    const newItem: Listing = {
      ...draft,
      id: `user-${Date.now()}`,
      likes: 0,
      listedAt: 'Just now',
      rating: 5.0,
      section: [
        'wardrobe',
        'browse',
        draft.category === 'Designer Handbags'
          ? 'designer_drop'
          : 'vintage_denim',
      ],
    };
    setListings((prev) => [newItem, ...prev]);
    setAlerts((prev) => [
      {
        id: `al-${Date.now()}`,
        type: 'verified',
        title: `Listed: ${newItem.title}`,
        description: `Published in ${newItem.location} for €${newItem.price}.`,
        timestamp: 'Just now',
        read: false,
        listingId: newItem.id,
        actionLabel: 'View Listing',
      },
      ...prev,
    ]);
    notify(`${newItem.title} published to ReWear Paris`);
  };

  const handleDropPrice = (listingId: string) => {
    setListings((prev) =>
      prev.map((item) => {
        if (item.id !== listingId) return item;
        const nextPrice = Math.max(10, item.price - 10);
        setActivities((acts) => [
          {
            id: `act-${Date.now()}`,
            type: 'price_drop',
            title: `Price Drop: ${item.title}`,
            subtitle: 'Reduced by €10',
            amountLabel: `€${nextPrice} active`,
            statusLabel: 'Live in Paris search',
            dateLabel: 'Today',
            listingId,
          },
          ...acts,
        ]);
        return {
          ...item,
          originalPrice: item.originalPrice ?? item.price,
          price: nextPrice,
          priceDrop: true,
        };
      }),
    );
    notify('Price reduced by €10');
  };

  const handleRemoveListing = (listingId: string) => {
    setListings((prev) => prev.filter((item) => item.id !== listingId));
    setCartIds((prev) => prev.filter((id) => id !== listingId));
    notify('Listing removed from your wardrobe');
  };

  const handleRespondProfileOffer = (
    activityId: string,
    decision: 'accepted' | 'declined',
  ) => {
    setActivities((prev) =>
      prev.map((act) => {
        if (act.id !== activityId) return act;
        if (decision === 'accepted' && act.offerAmount) {
          setLifetimeEarnings((e) => e + act.offerAmount!);
        }
        return { ...act, offerStatus: decision };
      }),
    );
    notify(
      decision === 'accepted'
        ? 'Offer accepted! Added to your earnings.'
        : 'Offer declined.',
    );
  };

  const handleMessageSeller = (listing: Listing) => {
    const existing = conversations.find((c) => c.listingId === listing.id);
    if (existing) {
      setActiveConversationId(existing.id);
    } else {
      const seller = SELLERS.find((s) => s.id === listing.sellerId);
      const newConv: Conversation = {
        id: `conv-${Date.now()}`,
        participantName: listing.sellerName,
        participantAvatar: seller?.avatar ?? CAMILLE_STUDIO_AVATAR,
        participantNeighborhood: listing.location,
        listingId: listing.id,
        listingTitle: listing.title,
        listingImage: listing.image,
        listingPrice: listing.price,
        unread: false,
        lastUpdated: 'Now',
        messages: [
          {
            id: `m-${Date.now()}`,
            sender: 'me',
            text: `Bonjour ${listing.sellerName}, is the ${listing.title} still available for pickup in ${listing.location}?`,
            timestamp: 'Now',
          },
        ],
      };
      setConversations((prev) => [newConv, ...prev]);
      setActiveConversationId(newConv.id);
    }
    setSelectedListingId(null);
    setActiveTab('inbox');
  };

  const handleSubmitOffer = (
    listing: Listing,
    amount: number,
    note: string,
  ) => {
    const existing = conversations.find((c) => c.listingId === listing.id);
    const offerMessage = {
      id: `m-${Date.now()}`,
      sender: 'me' as const,
      text: note || `Sent an offer of €${amount} for ${listing.title}.`,
      timestamp: 'Now',
      offerAmount: amount,
      offerStatus: 'pending' as const,
    };
    if (existing) {
      setConversations((prev) =>
        prev.map((c) =>
          c.id === existing.id
            ? {
                ...c,
                lastUpdated: 'Now',
                messages: [...c.messages, offerMessage],
              }
            : c,
        ),
      );
      setActiveConversationId(existing.id);
    } else {
      const seller = SELLERS.find((s) => s.id === listing.sellerId);
      const newConv: Conversation = {
        id: `conv-${Date.now()}`,
        participantName: listing.sellerName,
        participantAvatar: seller?.avatar ?? CAMILLE_STUDIO_AVATAR,
        participantNeighborhood: listing.location,
        listingId: listing.id,
        listingTitle: listing.title,
        listingImage: listing.image,
        listingPrice: listing.price,
        unread: false,
        lastUpdated: 'Now',
        messages: [offerMessage],
      };
      setConversations((prev) => [newConv, ...prev]);
      setActiveConversationId(newConv.id);
    }
    setAlerts((prev) => [
      {
        id: `al-${Date.now()}`,
        type: 'offer',
        title: `Offer sent: €${amount}`,
        description: `Waiting for ${listing.sellerName} to reply on ${listing.title}.`,
        timestamp: 'Just now',
        read: false,
        listingId: listing.id,
        actionLabel: 'View Listing',
      },
      ...prev,
    ]);
    notify(`Offer of €${amount} sent to ${listing.sellerName}`);
  };

  const handleSendMessage = (conversationId: string, text: string) => {
    const now = new Date();
    const hhmm = now.toTimeString().slice(0, 5);
    setConversations((prev) =>
      prev.map((c) =>
        c.id === conversationId
          ? {
              ...c,
              unread: false,
              lastUpdated: 'Now',
              messages: [
                ...c.messages,
                { id: `m-${Date.now()}`, sender: 'me', text, timestamp: hhmm },
              ],
            }
          : c,
      ),
    );
  };

  const handleSelectConversation = (id: string | null) => {
    setActiveConversationId(id);
    if (id) {
      setConversations((prev) =>
        prev.map((c) => (c.id === id ? { ...c, unread: false } : c)),
      );
    }
  };

  const handleRespondMessageOffer = (
    conversationId: string,
    messageId: string,
    decision: 'accepted' | 'declined',
  ) => {
    setConversations((prev) =>
      prev.map((c) => {
        if (c.id !== conversationId) return c;
        return {
          ...c,
          messages: c.messages.map((m) => {
            if (m.id !== messageId) return m;
            if (decision === 'accepted' && m.offerAmount) {
              setLifetimeEarnings((e) => e + m.offerAmount!);
            }
            return { ...m, offerStatus: decision };
          }),
        };
      }),
    );
    notify(decision === 'accepted' ? 'Offer accepted!' : 'Offer declined');
  };

  const handleAlertAction = (alert: AlertItem) => {
    setAlerts((prev) =>
      prev.map((a) => (a.id === alert.id ? { ...a, read: true } : a)),
    );
    if (alert.listingId) {
      const target = listings.find((l) => l.id === alert.listingId);
      if (target) handleOpenListing(target);
    } else if (alert.type === 'offer') {
      handleSelectTab('profile');
    } else if (alert.type === 'sale') {
      setShowWalletModal(true);
    }
  };

  const handleShare = (listing?: Listing) => {
    const url = listing
      ? `https://rewear.paris/items/${listing.id}`
      : 'https://rewear.paris/@clara';
    if (navigator.clipboard?.writeText) {
      navigator.clipboard.writeText(url).catch(() => {});
    }
    notify('Share link copied to clipboard');
  };

  return (
    <div className="bg-surface text-on-surface antialiased min-h-screen flex flex-col relative">
      <TopHeader
        activeTab={activeTab}
        isDetailOpen={Boolean(selectedListing)}
        cartCount={cartItems.length}
        unreadInboxCount={unreadInboxCount}
        unreadAlertsCount={unreadAlertsCount}
        onSelectTab={handleSelectTab}
        onBackFromDetail={() => setSelectedListingId(null)}
        onShare={() => handleShare(selectedListing ?? undefined)}
        onOpenCart={() => setShowCartModal(true)}
        onOpenSell={() => setShowSellModal(true)}
        onQuickSearch={() => handleOpenBrowse()}
      />

      {/* Toast Notification */}
      {toast && (
        <div
          role="status"
          className="fixed top-20 left-4 right-4 md:left-auto md:right-8 md:max-w-sm z-[80] animate-toast-in"
        >
          <div className="bg-inverse-surface text-inverse-on-surface px-4 py-3 rounded-2xl shadow-xl flex items-center justify-between gap-3 border border-accent-mint/30">
            <div className="flex items-center gap-2.5 min-w-0">
              <CheckCircle2 className="w-5 h-5 text-accent-mint shrink-0" />
              <span className="text-sm font-medium truncate">{toast}</span>
            </div>
            <button
              type="button"
              aria-label="Dismiss notification"
              onClick={() => setToast(null)}
              className="text-inverse-on-surface/70 hover:text-accent-mint cursor-pointer shrink-0"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </div>
      )}

      {/* Main Content */}
      <main className="flex-1 w-full bg-surface pt-16 pb-24 md:pb-12">
        {selectedListing ? (
          <ListingDetailView
            listing={selectedListing}
            allListings={listings}
            isFavorite={favorites.includes(selectedListing.id)}
            isInCart={cartIds.includes(selectedListing.id)}
            onToggleFavorite={handleToggleFavorite}
            onShare={handleShare}
            onOpenListing={handleOpenListing}
            onOpenBrowse={handleOpenBrowse}
            onMessageSeller={handleMessageSeller}
            onOpenOffer={(item) => setOfferListing(item)}
            onBuyNow={handleBuyNow}
            onNotify={notify}
          />
        ) : activeTab === 'discover' ? (
          <DiscoverView
            listings={listings}
            favorites={favorites}
            bookmarks={bookmarks}
            cartCount={cartItems.length}
            activeListingsCount={activeListingsCount}
            lifetimeEarnings={lifetimeEarnings}
            onToggleFavorite={handleToggleFavorite}
            onToggleBookmark={handleToggleBookmark}
            onOpenListing={handleOpenListing}
            onOpenBrowse={handleOpenBrowse}
            onOpenProfile={() => handleSelectTab('profile')}
            onOpenCart={() => setShowCartModal(true)}
            onOpenSell={() => setShowSellModal(true)}
            onOpenAnalytics={() => setShowAnalyticsModal(true)}
            onOpenFilterModal={() => setShowFilterModal(true)}
            onNotify={notify}
          />
        ) : activeTab === 'browse' ? (
          <BrowseView
            listings={listings}
            favorites={favorites}
            cartCount={cartItems.length}
            activeListingsCount={activeListingsCount}
            lifetimeEarnings={lifetimeEarnings}
            filters={filters}
            onChangeFilters={setFilters}
            onOpenFilterModal={() => setShowFilterModal(true)}
            onToggleFavorite={handleToggleFavorite}
            onOpenListing={handleOpenListing}
            onBuyNow={handleBuyNow}
            onOpenCart={() => setShowCartModal(true)}
            onOpenSell={() => setShowSellModal(true)}
            onOpenWallet={() => setShowWalletModal(true)}
            onNotify={notify}
          />
        ) : activeTab === 'inbox' ? (
          <InboxView
            conversations={conversations}
            activeConversationId={activeConversationId}
            onSelectConversation={handleSelectConversation}
            onSendMessage={handleSendMessage}
            onRespondMessageOffer={handleRespondMessageOffer}
            onOpenListingById={(id) => {
              const found = listings.find((l) => l.id === id);
              if (found) handleOpenListing(found);
            }}
          />
        ) : activeTab === 'alerts' ? (
          <AlertsView
            alerts={alerts}
            onMarkAllRead={() => {
              setAlerts((prev) => prev.map((a) => ({ ...a, read: true })));
              notify('All alerts marked as read');
            }}
            onAlertAction={handleAlertAction}
          />
        ) : (
          <ProfileView
            wardrobe={wardrobe}
            activities={activities}
            cartCount={cartItems.length}
            activeListingsCount={activeListingsCount}
            lifetimeEarnings={lifetimeEarnings}
            onOpenListing={handleOpenListing}
            onOpenCart={() => setShowCartModal(true)}
            onOpenSell={() => setShowSellModal(true)}
            onOpenWallet={() => setShowWalletModal(true)}
            onOpenQR={() => setShowQRModal(true)}
            onOpenSettings={() => setShowSettingsModal(true)}
            onOpenAnalytics={() => setShowAnalyticsModal(true)}
            onDropPrice={handleDropPrice}
            onRemoveListing={handleRemoveListing}
            onRespondOffer={handleRespondProfileOffer}
            onCounterOffer={(act) => {
              const target =
                listings.find((l) => l.title.toLowerCase().includes('celine')) ||
                listings[0];
              setOfferListing({
                ...target,
                title: act.subtitle,
                price: 195,
              });
            }}
            onNotify={notify}
          />
        )}
      </main>

      {/* Quiet Desktop Footer */}
      <footer className="hidden md:block border-t border-surface-container-high bg-surface-container-low/60">
        <div className="max-w-7xl mx-auto px-8 py-5 flex items-center justify-between text-xs text-on-surface-variant">
          <span className="font-display font-semibold text-primary">
            ReWear Paris · Authenticated Vintage &amp; Designer Resale
          </span>
          <div className="flex items-center gap-6">
            <button
              type="button"
              onClick={() => handleSelectTab('discover')}
              className="hover:text-primary cursor-pointer"
            >
              Discover
            </button>
            <button
              type="button"
              onClick={() => handleSelectTab('browse')}
              className="hover:text-primary cursor-pointer"
            >
              Browse
            </button>
            <button
              type="button"
              onClick={() => setShowWalletModal(true)}
              className="hover:text-primary cursor-pointer"
            >
              Payouts
            </button>
            <button
              type="button"
              onClick={() => setShowSettingsModal(true)}
              className="hover:text-primary cursor-pointer"
            >
              Settings
            </button>
          </div>
        </div>
      </footer>

      <BottomNav
        activeTab={activeTab}
        isDetailOpen={Boolean(selectedListing)}
        unreadInboxCount={unreadInboxCount}
        unreadAlertsCount={unreadAlertsCount}
        onSelectTab={handleSelectTab}
        onOpenSell={() => setShowSellModal(true)}
      />

      {/* Interactive Modals */}
      {showSellModal && (
        <SellModal
          onClose={() => setShowSellModal(false)}
          onCreate={handleCreateListing}
        />
      )}
      {offerListing && (
        <OfferModal
          listing={offerListing}
          onClose={() => setOfferListing(null)}
          onSubmitOffer={handleSubmitOffer}
        />
      )}
      {showCartModal && (
        <CartModal
          items={cartItems}
          onClose={() => setShowCartModal(false)}
          onRemove={(id) =>
            setCartIds((prev) => prev.filter((itemId) => itemId !== id))
          }
          onCheckout={handleCheckout}
        />
      )}
      {showFilterModal && (
        <FilterModal
          filters={filters}
          onApply={(next) => {
            setFilters(next);
            notify('Filters applied');
          }}
          onClose={() => setShowFilterModal(false)}
        />
      )}
      {showAnalyticsModal && (
        <AnalyticsModal
          lifetimeEarnings={lifetimeEarnings}
          activeListingsCount={activeListingsCount}
          onClose={() => setShowAnalyticsModal(false)}
        />
      )}
      {showWalletModal && (
        <WalletModal
          lifetimeEarnings={lifetimeEarnings}
          onClose={() => setShowWalletModal(false)}
          onTransfer={() =>
            notify('Transfer of €780.00 initiated to BNP Paribas •••• 4821')
          }
        />
      )}
      {showQRModal && (
        <QRModal
          onClose={() => setShowQRModal(false)}
          onCopy={() => handleShare()}
        />
      )}
      {showSettingsModal && (
        <SettingsModal
          settings={settings}
          onSave={(next) => {
            setSettings(next);
            notify('Closet preferences saved');
          }}
          onClose={() => setShowSettingsModal(false)}
        />
      )}
    </div>
  );
}
