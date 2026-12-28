import React, { useMemo, useState } from 'react';
import {
  ArrowRight,
  ChevronRight,
  Heart,
  PlusCircle,
  Search,
  SlidersHorizontal,
  Sparkles,
  Star,
  Truck,
  X,
} from 'lucide-react';
import { SELLERS } from '../data/seedData';
import { Listing, Seller } from '../types/marketplace';
import { SafeImage } from './SafeImage';

interface DiscoverViewProps {
  listings: Listing[];
  favorites: string[];
  bookmarks: string[];
  cartCount: number;
  activeListingsCount: number;
  lifetimeEarnings: number;
  onToggleFavorite: (id: string) => void;
  onToggleBookmark: (id: string) => void;
  onOpenListing: (listing: Listing) => void;
  onOpenBrowse: (category?: string) => void;
  onOpenProfile: () => void;
  onOpenCart: () => void;
  onOpenSell: () => void;
  onOpenAnalytics: () => void;
  onOpenFilterModal: () => void;
  onNotify: (msg: string) => void;
}

const DISCOVER_CHIPS = [
  'All Items',
  'Vintage Denim',
  'Designer Handbags',
  'Paris Sellers',
  'Under €100',
  'Just Dropped',
] as const;

type SortMode = 'recent' | 'price_asc' | 'price_desc';

const SELLER_REVIEWS: Record<string, number> = {
  camille: 88,
  manon: 124,
  juliette: 63,
};

const DESIGNER_HIGHLIGHTS: Record<string, { badge: string; note: string; hot?: boolean }> = {
  'lv-speedy-30': { badge: 'Mint', note: 'Verified', hot: true },
  'celine-classic-box': { badge: 'Rare', note: 'Box & Dustbag' },
  'prada-reedition-2000': { badge: 'Pristine', note: 'Hot', hot: true },
  'dior-saddle-oblique': { badge: 'Archival', note: 'Authentic', hot: true },
  'ysl-loulou-small': { badge: 'Like New', note: 'Verified', hot: true },
};

const DENIM_HIGHLIGHTS: Record<string, { badge: string; note: string }> = {
  'levis-501-medium-wash': { badge: 'Size 28', note: 'Med Wash' },
  'ami-paris-raw-denim': { badge: 'Raw Indigo', note: 'Size 30' },
  'margiela-distressed-jeans': { badge: 'Runway', note: 'Size 27' },
  'balenciaga-wide-leg-denim': { badge: 'Oversized', note: 'Size 32' },
  'ksubi-chitch-vintage-blue': { badge: 'Vintage', note: 'Size 32' },
  'featured-levis-501': { badge: 'Verified', note: '28W 32L' },
};

export const DiscoverView: React.FC<DiscoverViewProps> = ({
  listings,
  favorites,
  activeListingsCount,
  lifetimeEarnings,
  onToggleFavorite,
  onOpenListing,
  onOpenBrowse,
  onOpenProfile,
  onOpenSell,
  onOpenAnalytics,
  onOpenFilterModal,
  onNotify,
}) => {
  const [searchQuery, setSearchQuery] = useState('');
  const [activeChip, setActiveChip] = useState<string>('All Items');
  const [sortMode, setSortMode] = useState<SortMode>('recent');
  const [selectedSellerFilter, setSelectedSellerFilter] = useState<string | null>(
    null,
  );

  const filterFn = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();

    return (item: Listing) => {
      if (selectedSellerFilter && item.sellerId !== selectedSellerFilter) {
        return false;
      }
      if (q) {
        const hay =
          `${item.title} ${item.brand} ${item.category} ${item.location} ${item.color} ${item.material}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      switch (activeChip) {
        case 'Vintage Denim':
          return item.category === 'Vintage Denim';
        case 'Designer Handbags':
          return item.category === 'Designer Handbags';
        case 'Paris Sellers':
          return item.location.toLowerCase().includes('paris');
        case 'Under €100':
          return item.price <= 100;
        case 'Just Dropped':
          return (
            item.listedAt.includes('Nov 2') ||
            item.listedAt.includes('Nov 19') ||
            item.listedAt === 'Just now'
          );
        default:
          return true;
      }
    };
  }, [searchQuery, activeChip, selectedSellerFilter]);

  const sortList = (items: Listing[]) => {
    const copy = [...items];
    if (sortMode === 'price_asc') copy.sort((a, b) => a.price - b.price);
    if (sortMode === 'price_desc') copy.sort((a, b) => b.price - a.price);
    return copy;
  };

  const designerDrops = useMemo(
    () =>
      sortList(
        listings
          .filter((l) => l.section.includes('designer_drop'))
          .filter(filterFn),
      ),
    [listings, filterFn, sortMode],
  );

  const vintageDenim = useMemo(
    () =>
      sortList(
        listings
          .filter((l) => l.section.includes('vintage_denim'))
          .filter(filterFn),
      ),
    [listings, filterFn, sortMode],
  );

  const cycleSort = () => {
    setSortMode((prev) =>
      prev === 'recent' ? 'price_asc' : prev === 'price_asc' ? 'price_desc' : 'recent',
    );
  };

  const sortLabel =
    sortMode === 'recent'
      ? 'Recently Added'
      : sortMode === 'price_asc'
        ? 'Price: Low to High'
        : 'Price: High to Low';

  const handleSellerClick = (seller: Seller) => {
    if (selectedSellerFilter === seller.id) {
      setSelectedSellerFilter(null);
      onNotify('Showing all Parisian sellers');
    } else {
      setSelectedSellerFilter(seller.id);
      onNotify(`Filtered to ${seller.name}'s pieces`);
    }
  };

  return (
    <div className="flex flex-col w-full bg-surface">
      <div className="max-w-7xl mx-auto w-full px-4 md:px-8 pt-3 pb-8 flex flex-col gap-5 md:gap-7">
        {/* Status Strip + Rounded Search Bar */}
        <section className="flex flex-col gap-2.5">
          <div className="flex items-center justify-between gap-2 px-0.5 text-[13px]">
            <div className="flex items-center gap-1.5 font-semibold text-primary">
              <span className="w-2 h-2 rounded-full bg-secondary shrink-0" />
              <span className="tabular-nums">{activeListingsCount} active listings</span>
            </div>
            <span className="font-semibold text-on-surface tabular-nums">
              €{lifetimeEarnings.toLocaleString('en-IE')} earned
            </span>
          </div>

          <div className="relative flex items-center bg-surface-container rounded-full h-12 pl-4 pr-2 border border-transparent focus-within:border-primary/40 focus-within:bg-white focus-within:shadow-sm transition-all">
            <Search className="w-[18px] h-[18px] text-outline mr-2.5 shrink-0" />
            <input
              aria-label="Search vintage denim, bags, archival brands"
              className="bg-transparent border-0 outline-none w-full text-[14px] text-on-surface placeholder:text-outline min-w-0 truncate"
              placeholder="Search vintage denim, bags, archival brands..."
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => setSearchQuery('')}
                aria-label="Clear search"
                className="w-8 h-8 rounded-full flex items-center justify-center text-outline hover:text-primary cursor-pointer shrink-0 mr-1"
              >
                <X className="w-4 h-4" />
              </button>
            )}
            <button
              type="button"
              onClick={onOpenFilterModal}
              aria-label="Open filters"
              className="w-9 h-9 rounded-full bg-white text-primary flex items-center justify-center shadow-sm hover:bg-primary-fixed transition-colors cursor-pointer shrink-0"
            >
              <SlidersHorizontal className="w-4 h-4" />
            </button>
          </div>
        </section>

        {/* Hero Boost Banner (Berry Pink -> Violet -> Deep Teal Gradient) */}
        <section
          aria-label="ReWear Paris Boost"
          className="relative overflow-hidden rounded-[26px] rewear-boost-bg p-5 md:p-8 text-white shadow-[0_14px_34px_rgba(74,13,156,0.22)]"
        >
          <div className="relative flex flex-col gap-4 max-w-2xl">
            <div className="flex items-center justify-between gap-2">
              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-white/18 backdrop-blur-md text-[11px] font-bold tracking-wider uppercase text-white">
                <Sparkles className="w-3.5 h-3.5" />
                <span>ReWear Paris Boost</span>
              </span>
              <span className="text-[12px] font-medium text-white/90 whitespace-nowrap">
                Priority #1
              </span>
            </div>

            <div className="flex flex-col gap-1.5">
              <h2 className="text-[22px] md:text-[30px] font-bold tracking-tight leading-tight tabular-nums">
                Your wallet reached €{lifetimeEarnings.toLocaleString('en-IE')}
              </h2>
              <p className="text-[13.5px] md:text-[15px] text-white/88 leading-relaxed max-w-xl">
                Keep your {activeListingsCount} active listings updated for priority placement in local searches across Paris.
              </p>
            </div>

            <div className="flex flex-wrap items-center gap-2.5 pt-1">
              <button
                type="button"
                onClick={onOpenAnalytics}
                className="h-10 px-5 rounded-full bg-white text-primary text-[13px] font-semibold inline-flex items-center gap-1.5 shadow-sm hover:bg-white/95 active:scale-95 transition-all cursor-pointer whitespace-nowrap"
              >
                <span>View Analytics</span>
                <ArrowRight className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => onNotify('Priority boost activated for your Paris closet')}
                className="h-10 px-5 rounded-full bg-white/14 hover:bg-white/22 border border-white/35 text-white text-[13px] font-semibold active:scale-95 transition-all cursor-pointer whitespace-nowrap"
              >
                Boost Now
              </button>
            </div>
          </div>
        </section>

        {/* Favorite Parisian Sellers */}
        <section aria-label="Favorite Parisian Sellers" className="flex flex-col gap-3">
          <div className="flex items-start justify-between gap-3">
            <div className="min-w-0">
              <h2 className="text-[17px] md:text-[20px] font-bold text-on-surface leading-snug">
                Favorite Parisian Sellers
              </h2>
              <p className="text-[12.5px] md:text-[13px] text-on-surface-variant leading-snug">
                Curated tastemakers from Saint-Germain to Montmartre
              </p>
            </div>
            <button
              type="button"
              onClick={() => {
                setSelectedSellerFilter(null);
                onOpenBrowse();
              }}
              className="text-[12.5px] font-semibold text-primary inline-flex items-center gap-0.5 hover:underline cursor-pointer shrink-0 pt-0.5 whitespace-nowrap"
            >
              <span>View Directory</span>
              <ChevronRight className="w-4 h-4" />
            </button>
          </div>

          <div className="grid grid-flow-col auto-cols-[260px] md:grid-flow-row md:grid-cols-3 gap-3 overflow-x-auto no-scrollbar -mx-4 px-4 md:mx-0 md:px-0 py-0.5">
            {SELLERS.map((seller) => {
              const isSelected = selectedSellerFilter === seller.id;
              const badgeLabel =
                seller.badge === 'Top Seller'
                  ? 'TOP'
                  : seller.badge.toUpperCase();
              return (
                <button
                  key={seller.id}
                  type="button"
                  onClick={() => handleSellerClick(seller)}
                  className={`text-left rounded-2xl p-3.5 flex items-center gap-3.5 transition-all cursor-pointer border ${
                    isSelected
                      ? 'bg-primary-fixed/50 border-primary shadow-sm'
                      : 'bg-white border-outline-variant/80 hover:border-primary/40 shadow-[0_2px_10px_rgba(20,18,36,0.04)]'
                  }`}
                >
                  <SafeImage
                    src={seller.avatar}
                    alt={seller.name}
                    className="w-12 h-12 rounded-full object-cover shrink-0 bg-[#d7d6de]"
                    fallbackLabel="img"
                  />
                  <div className="flex flex-col min-w-0">
                    <div className="flex items-center gap-1.5">
                      <span className="text-[15px] font-bold text-on-surface truncate">
                        {seller.name}
                      </span>
                      <span
                        className={`px-1.5 py-0.5 rounded-full text-[9px] font-bold tracking-wide shrink-0 ${
                          seller.badge === 'Top Seller'
                            ? 'bg-secondary-container text-secondary'
                            : 'bg-primary-fixed text-primary'
                        }`}
                      >
                        {badgeLabel}
                      </span>
                    </div>
                    <span className="text-[12px] text-on-surface-variant truncate tabular-nums">
                      {seller.neighborhood} · {seller.activePieces} pieces
                    </span>
                    <span className="inline-flex items-center gap-1 text-[11.5px] font-semibold text-on-surface mt-0.5 tabular-nums">
                      <Star className="w-3.5 h-3.5 text-amber-500 fill-amber-500" />
                      {seller.rating.toFixed(1)}
                      <span className="text-on-surface-variant font-normal">
                        ({SELLER_REVIEWS[seller.id] ?? 42})
                      </span>
                    </span>
                  </div>
                </button>
              );
            })}
          </div>
        </section>

        {/* Filter Chips Row */}
        <section aria-label="Search Filter Categories">
          <div className="flex items-center gap-2 overflow-x-auto no-scrollbar -mx-4 px-4 md:mx-0 md:px-0 py-0.5">
            {DISCOVER_CHIPS.map((chip) => {
              const active = activeChip === chip;
              return (
                <button
                  key={chip}
                  type="button"
                  onClick={() => setActiveChip(chip)}
                  className={`h-9 px-4 rounded-full text-[13px] font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0 transition-all cursor-pointer ${
                    active
                      ? 'rewear-gradient-bg text-white shadow-[0_6px_16px_rgba(124,18,168,0.28)]'
                      : 'bg-white text-on-surface border border-outline-variant/90 hover:border-primary/40 hover:text-primary'
                  }`}
                >
                  {active && <Sparkles className="w-3.5 h-3.5" />}
                  <span>{chip}</span>
                </button>
              );
            })}
            {selectedSellerFilter && (
              <button
                type="button"
                onClick={() => setSelectedSellerFilter(null)}
                className="h-9 px-3.5 rounded-full bg-secondary-container text-on-secondary-container text-xs font-semibold inline-flex items-center gap-1 whitespace-nowrap shrink-0 cursor-pointer"
              >
                <span>Clear Seller</span>
                <X className="w-3.5 h-3.5" />
              </button>
            )}
          </div>
        </section>

        {/* Listings Summary Toolbar */}
        <section
          aria-label="Listings Toolbar"
          className="rounded-2xl bg-surface-container-low border border-outline-variant/70 p-4 flex flex-col gap-3"
        >
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2 flex-wrap">
              <span className="text-[16px] font-bold text-on-surface tabular-nums">
                {activeListingsCount} listings
              </span>
              <span className="text-outline-variant">•</span>
              <button
                type="button"
                onClick={cycleSort}
                className="text-[13px] text-on-surface-variant hover:text-primary cursor-pointer transition-colors"
              >
                {sortLabel}
              </button>
            </div>
            <button
              type="button"
              onClick={onOpenProfile}
              className="text-[13px] font-semibold text-primary hover:underline cursor-pointer whitespace-nowrap"
            >
              Manage
            </button>
          </div>

          <div className="flex flex-wrap items-center justify-between gap-2.5">
            <div className="flex items-center gap-1.5 text-[12px] text-on-surface-variant">
              <SlidersHorizontal className="w-3.5 h-3.5 text-on-surface-variant shrink-0" />
              <span>All Categories · Paris · Available</span>
            </div>
            <button
              type="button"
              onClick={onOpenSell}
              className="h-9 px-3.5 rounded-full bg-white border border-outline-variant/90 text-on-surface hover:border-primary hover:text-primary text-[12.5px] font-semibold inline-flex items-center gap-1.5 shadow-sm transition-colors cursor-pointer whitespace-nowrap"
            >
              <PlusCircle className="w-4 h-4 text-primary" />
              <span>List New Item</span>
            </button>
          </div>
        </section>

        {/* Section 1: Trending Designer Drops (2-col mobile, 4-col desktop) */}
        <section aria-label="Trending Designer Drops" className="flex flex-col gap-3">
          <div className="flex items-start justify-between gap-2">
            <div>
              <div className="flex items-center gap-2">
                <h2 className="text-[17px] md:text-[20px] font-bold text-on-surface">
                  Trending Designer Drops
                </h2>
                <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-primary text-[11px] font-bold tabular-nums">
                  {18 + Math.max(0, designerDrops.length - 5)}
                </span>
              </div>
              <p className="text-[12.5px] text-on-surface-variant mt-0.5">
                Authenticated archival bags sourced in Paris
              </p>
            </div>
            <button
              type="button"
              onClick={() => onOpenBrowse('Designer Handbags')}
              className="text-[13px] font-semibold text-primary hover:underline cursor-pointer whitespace-nowrap pt-0.5"
            >
              See all
            </button>
          </div>

          {designerDrops.length === 0 ? (
            <div className="rounded-2xl bg-surface-container-low border border-outline-variant/70 p-6 text-center text-sm text-on-surface-variant">
              No designer drops match your current filter.
            </div>
          ) : (
            <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3 md:gap-4">
              {designerDrops.slice(0, 4).map((item) => {
                const isFav = favorites.includes(item.id);
                const meta = DESIGNER_HIGHLIGHTS[item.id];
                const badgeText = meta?.badge || item.badge || 'Mint';
                const rightNote = meta?.note || 'Verified';
                const isHot = meta?.hot ?? false;

                return (
                  <article
                    key={item.id}
                    onClick={() => onOpenListing(item)}
                    className="bg-white rounded-2xl border border-outline-variant/75 overflow-hidden shadow-[0_2px_12px_rgba(20,18,36,0.04)] hover:shadow-md transition-all cursor-pointer flex flex-col group"
                  >
                    <div className="relative w-full aspect-[4/5] bg-[#d7d6de] overflow-hidden">
                      <SafeImage
                        src={item.image}
                        alt={item.title}
                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                        fallbackLabel="img"
                      />

                      <span className="absolute top-2.5 left-2.5 px-2.5 py-0.5 rounded-full bg-white/95 text-secondary text-[10.5px] font-bold shadow-sm">
                        {badgeText}
                      </span>

                      <button
                        type="button"
                        aria-label={isFav ? 'Remove favorite' : 'Favorite'}
                        onClick={(e) => {
                          e.stopPropagation();
                          onToggleFavorite(item.id);
                        }}
                        className={`absolute top-2 right-2 w-8 h-8 rounded-full bg-white/95 flex items-center justify-center shadow-sm transition-transform active:scale-110 cursor-pointer ${
                          isFav
                            ? 'text-secondary'
                            : 'text-on-surface hover:text-secondary'
                        }`}
                      >
                        <Heart
                          className="w-4 h-4"
                          fill={isFav ? 'currentColor' : 'none'}
                        />
                      </button>

                      <span className="absolute bottom-2.5 left-2.5 px-2.5 py-0.5 rounded-full bg-inverse-surface/80 backdrop-blur-sm text-white text-[10.5px] font-medium">
                        {item.location}
                      </span>
                    </div>

                    <div className="p-3 flex flex-col gap-0.5 flex-1 justify-between">
                      <div>
                        <p className="text-[10px] font-semibold uppercase tracking-wider text-on-surface-variant truncate">
                          {item.brand}
                        </p>
                        <h3 className="text-[14px] font-semibold text-on-surface truncate mt-0.5">
                          {item.title}
                        </h3>
                      </div>

                      <div className="flex items-center justify-between gap-2 mt-2">
                        <span className="text-[16px] font-bold text-on-surface tabular-nums">
                          €{item.price.toLocaleString('en-IE')}
                        </span>
                        <span
                          className={`text-[11px] font-semibold truncate ${
                            isHot ? 'text-secondary' : 'text-on-surface-variant'
                          }`}
                        >
                          {rightNote}
                        </span>
                      </div>
                    </div>
                  </article>
                );
              })}
            </div>
          )}
        </section>

        {/* Section 2: Vintage Denim Favorites (2-col mobile, 4-col desktop) */}
        <section aria-label="Vintage Denim Favorites" className="flex flex-col gap-3">
          <div className="flex items-start justify-between gap-2">
            <div>
              <div className="flex items-center gap-2">
                <h2 className="text-[17px] md:text-[20px] font-bold text-on-surface">
                  Vintage Denim Favorites
                </h2>
                <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-primary text-[11px] font-bold tabular-nums">
                  {24 + Math.max(0, vintageDenim.length - 5)}
                </span>
              </div>
              <p className="text-[12.5px] text-on-surface-variant mt-0.5">
                Archival cuts sourced directly from Paris vintage hubs
              </p>
            </div>
            <button
              type="button"
              onClick={() => onOpenBrowse('Vintage Denim')}
              className="text-[13px] font-semibold text-primary hover:underline cursor-pointer whitespace-nowrap pt-0.5"
            >
              See all
            </button>
          </div>

          {vintageDenim.length === 0 ? (
            <div className="rounded-2xl bg-surface-container-low border border-outline-variant/70 p-6 text-center text-sm text-on-surface-variant">
              No vintage denim matches your current filter.
            </div>
          ) : (
            <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3 md:gap-4">
              {vintageDenim.slice(0, 4).map((item) => {
                const isFav = favorites.includes(item.id);
                const meta = DENIM_HIGHLIGHTS[item.id];
                const badgeText = meta?.badge || item.size;
                const rightNote = meta?.note || item.size;

                return (
                  <article
                    key={item.id}
                    onClick={() => onOpenListing(item)}
                    className="bg-white rounded-2xl border border-outline-variant/75 overflow-hidden shadow-[0_2px_12px_rgba(20,18,36,0.04)] hover:shadow-md transition-all cursor-pointer flex flex-col group"
                  >
                    <div className="relative w-full aspect-[4/5] bg-[#d7d6de] overflow-hidden">
                      <SafeImage
                        src={item.image}
                        alt={item.title}
                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                        fallbackLabel="img"
                      />

                      <span className="absolute top-2.5 left-2.5 px-2.5 py-0.5 rounded-full bg-white/95 text-primary text-[10.5px] font-bold shadow-sm">
                        {badgeText}
                      </span>

                      <button
                        type="button"
                        aria-label={isFav ? 'Remove favorite' : 'Favorite'}
                        onClick={(e) => {
                          e.stopPropagation();
                          onToggleFavorite(item.id);
                        }}
                        className={`absolute top-2 right-2 w-8 h-8 rounded-full bg-white/95 flex items-center justify-center shadow-sm transition-transform active:scale-110 cursor-pointer ${
                          isFav
                            ? 'text-secondary'
                            : 'text-on-surface hover:text-secondary'
                        }`}
                      >
                        <Heart
                          className="w-4 h-4"
                          fill={isFav ? 'currentColor' : 'none'}
                        />
                      </button>

                      <span className="absolute bottom-2.5 left-2.5 px-2.5 py-0.5 rounded-full bg-inverse-surface/80 backdrop-blur-sm text-white text-[10.5px] font-medium">
                        {item.location}
                      </span>
                    </div>

                    <div className="p-3 flex flex-col gap-0.5 flex-1 justify-between">
                      <div>
                        <p className="text-[10px] font-semibold uppercase tracking-wider text-on-surface-variant truncate">
                          {item.brand}
                        </p>
                        <h3 className="text-[14px] font-semibold text-on-surface truncate mt-0.5">
                          {item.title}
                        </h3>
                      </div>

                      <div className="flex items-center justify-between gap-2 mt-2">
                        <span className="text-[16px] font-bold text-on-surface tabular-nums">
                          €{item.price.toLocaleString('en-IE')}
                        </span>
                        <span className="text-[11px] font-medium text-on-surface-variant truncate">
                          {rightNote}
                        </span>
                      </div>
                    </div>
                  </article>
                );
              })}
            </div>
          )}
        </section>

        {/* Bottom Callout Banner: Hand delivery in central Paris */}
        <section className="rounded-2xl bg-surface-container-low border border-outline-variant/60 p-4 flex items-center gap-3.5">
          <div className="w-11 h-11 rounded-full bg-primary-fixed text-primary flex items-center justify-center shrink-0">
            <Truck className="w-5 h-5" />
          </div>
          <div className="min-w-0">
            <h3 className="text-[14px] font-bold text-on-surface">
              Hand delivery in central Paris
            </h3>
            <p className="text-[12.5px] text-on-surface-variant leading-snug">
              Opt for zero-waste in-person pickup via secure metro lockers.
            </p>
          </div>
        </section>
      </div>
    </div>
  );
};
