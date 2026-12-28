import React, { useMemo, useState } from 'react';
import {
  ArrowRight,
  ChevronDown,
  Heart,
  MapPin,
  Search,
  Shirt,
  ShoppingBag,
  SlidersHorizontal,
  Sparkles,
  Star,
  Tag,
  Wallet,
  X,
  Zap,
  Check,
} from 'lucide-react';
import { FilterState, Listing } from '../types/marketplace';
import { SafeImage } from './SafeImage';

interface BrowseViewProps {
  listings: Listing[];
  favorites: string[];
  cartCount: number;
  activeListingsCount: number;
  lifetimeEarnings: number;
  filters: FilterState;
  onChangeFilters: (next: FilterState) => void;
  onOpenFilterModal: () => void;
  onToggleFavorite: (id: string) => void;
  onOpenListing: (listing: Listing) => void;
  onBuyNow: (listing: Listing) => void;
  onOpenCart: () => void;
  onOpenSell: () => void;
  onOpenWallet: () => void;
  onNotify: (msg: string) => void;
}

const BROWSE_CHIPS = [
  { id: 'All Listings', label: 'All Listings' },
  { id: 'Vintage Denim', label: 'Vintage Denim', dot: true },
  { id: 'Designer Handbags', label: 'Designer Handbags' },
  { id: 'Ready to Ship', label: 'Ready to Ship' },
  { id: 'Hand Delivery Paris', label: 'Hand Delivery Paris' },
  { id: 'Price Drop', label: 'Price Drop' },
];

type SortOption = 'relevance' | 'newest' | 'price_asc' | 'price_desc';

function getCategoryTagStyle(category: string): { label: string; cls: string } {
  switch (category) {
    case 'Vintage Denim':
      return { label: 'Denim', cls: 'bg-[#e8f0fe] text-[#2856a3]' };
    case 'Designer Handbags':
      return { label: 'Handbag', cls: 'bg-[#f1e8ff] text-[#5b12b0]' };
    case 'Footwear':
      return { label: 'Footwear', cls: 'bg-[#ede9ff] text-[#4a0d9c]' };
    case 'Outerwear':
      return { label: 'Outerwear', cls: 'bg-[#ffe8ec] text-[#b01846]' };
    case 'Jewelry':
      return { label: 'Jewelry', cls: 'bg-[#f4e8ff] text-[#6d10a8]' };
    default:
      return { label: 'Vintage', cls: 'bg-[#e6f3fb] text-[#0c5673]' };
  }
}

function getConditionTagStyle(condition: string): { cls: string } {
  const lower = condition.toLowerCase();
  if (lower.includes('nwt') || lower.includes('mint')) {
    return { cls: 'bg-[#e4f7ee] text-[#176b44]' };
  }
  return { cls: 'bg-[#f3f2f8] text-[#5f5d73]' };
}

function getCornerBadgeClass(badge?: string): string {
  const b = (badge || '').toLowerCase();
  if (b === 'designer') return 'bg-secondary text-white';
  if (b === 'rare find' || b === 'rare') return 'bg-primary text-white';
  return 'bg-white/95 text-primary';
}

export const BrowseView: React.FC<BrowseViewProps> = ({
  listings,
  favorites,
  cartCount,
  activeListingsCount,
  lifetimeEarnings,
  filters,
  onChangeFilters,
  onOpenFilterModal,
  onToggleFavorite,
  onOpenListing,
  onBuyNow,
  onOpenCart,
  onOpenSell,
  onOpenWallet,
  onNotify,
}) => {
  const [searchQuery, setSearchQuery] = useState('');
  const [closetFilter, setClosetFilter] = useState('');
  const [activeChip, setActiveChip] = useState<string>(
    filters.category !== 'All' ? filters.category : 'All Listings',
  );
  const [sortOption, setSortOption] = useState<SortOption>('relevance');
  const [selectMode, setSelectMode] = useState(false);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);

  const handleChipClick = (chipId: string) => {
    setActiveChip(chipId);
    if (chipId === 'All Listings') {
      onChangeFilters({
        ...filters,
        category: 'All',
        delivery: 'all',
      });
    } else if (chipId === 'Vintage Denim' || chipId === 'Designer Handbags') {
      onChangeFilters({ ...filters, category: chipId });
    } else if (chipId === 'Ready to Ship') {
      onChangeFilters({ ...filters, delivery: 'ready' });
    } else if (chipId === 'Hand Delivery Paris') {
      onChangeFilters({ ...filters, delivery: 'hand' });
    }
  };

  const filteredItems = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    const cf = closetFilter.trim().toLowerCase();

    const base = listings.filter((item) => !item.isOwnedByUser);
    const result = base.filter((item) => {
      if (q) {
        const hay =
          `${item.title} ${item.brand} ${item.category} ${item.color} ${item.location} ${item.material}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      if (cf) {
        const hay = `${item.title} ${item.size} ${item.color} ${item.brand}`.toLowerCase();
        if (!hay.includes(cf)) return false;
      }
      if (filters.category !== 'All' && item.category !== filters.category) {
        return false;
      }
      if (item.price > filters.maxPrice) return false;
      if (
        filters.condition !== 'All' &&
        !item.condition.toLowerCase().includes(filters.condition.toLowerCase())
      ) {
        return false;
      }
      if (
        filters.neighborhood !== 'All Paris' &&
        !item.location.toLowerCase().includes(filters.neighborhood.toLowerCase())
      ) {
        return false;
      }
      if (filters.delivery === 'ready' && !item.readyToShip) return false;
      if (filters.delivery === 'hand' && !item.handDelivery) return false;
      if (activeChip === 'Price Drop' && !item.priceDrop && !item.originalPrice) {
        return false;
      }
      return true;
    });

    const sorted = [...result];
    if (sortOption === 'price_asc') sorted.sort((a, b) => a.price - b.price);
    if (sortOption === 'price_desc') sorted.sort((a, b) => b.price - a.price);
    if (sortOption === 'newest') sorted.reverse();
    return sorted;
  }, [listings, searchQuery, closetFilter, filters, activeChip, sortOption]);

  const cycleSort = () => {
    setSortOption((prev) =>
      prev === 'relevance'
        ? 'newest'
        : prev === 'newest'
          ? 'price_asc'
          : prev === 'price_asc'
            ? 'price_desc'
            : 'relevance',
    );
  };

  const sortLabel =
    sortOption === 'relevance'
      ? 'Relevance'
      : sortOption === 'newest'
        ? 'Newest'
        : sortOption === 'price_asc'
          ? 'Low €'
          : 'High €';

  const toggleSelect = (id: string) => {
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id],
    );
  };

  const handleBulkFavorite = () => {
    selectedIds.forEach((id) => {
      if (!favorites.includes(id)) onToggleFavorite(id);
    });
    onNotify(`Saved ${selectedIds.length} pieces to your favorites`);
    setSelectedIds([]);
    setSelectMode(false);
  };

  const activeFiltersCount = [
    filters.category !== 'All',
    filters.maxPrice < 1500,
    filters.condition !== 'All',
    filters.neighborhood !== 'All Paris',
    filters.delivery !== 'all',
  ].filter(Boolean).length;

  const isUnfiltered =
    activeChip === 'All Listings' &&
    !searchQuery.trim() &&
    !closetFilter.trim() &&
    activeFiltersCount === 0;

  return (
    <div className="flex flex-col w-full bg-surface pb-10">
      <div className="max-w-7xl mx-auto w-full px-4 md:px-8 pt-3 flex flex-col gap-3.5">
        {/* Paris Vestiaire Hub Gradient Banner */}
        <section className="rounded-3xl bg-gradient-to-br from-[#f8e4f0] via-[#f5f2fc] to-[#e9e3fb] border border-outline-variant/50 p-3.5 md:p-4 flex flex-col gap-3 shadow-sm">
          <div className="flex items-center justify-between gap-2.5">
            <div className="flex items-center gap-3 min-w-0">
              <div className="w-10 h-10 rounded-full rewear-gradient-bg text-white flex items-center justify-center shrink-0 shadow-sm">
                <Wallet className="w-5 h-5" />
              </div>
              <div className="min-w-0">
                <div className="flex items-center gap-1.5">
                  <span className="text-[13.5px] font-bold text-on-surface truncate">
                    Paris Vestiaire Hub
                  </span>
                  <span className="w-2 h-2 rounded-full bg-emerald-500 shrink-0" />
                </div>
                <p className="text-[12px] text-on-surface-variant truncate tabular-nums">
                  {activeListingsCount} active listings ·{' '}
                  <span className="font-semibold text-primary">
                    €{lifetimeEarnings.toLocaleString('en-IE')} earned
                  </span>
                </p>
              </div>
            </div>

            <button
              type="button"
              onClick={onOpenWallet}
              className="h-8 px-3 rounded-full bg-white/95 border border-outline-variant/60 text-[10.5px] font-bold text-on-surface inline-flex items-center gap-1 shadow-sm cursor-pointer shrink-0 whitespace-nowrap hover:border-primary/40"
            >
              <Zap className="w-3.5 h-3.5 text-secondary fill-secondary" />
              <span>PAYOUT READY</span>
            </button>
          </div>

          {/* Search Row inside Hub */}
          <div className="flex items-center gap-2">
            <div className="flex-1 h-11 bg-white rounded-full px-4 flex items-center gap-2.5 shadow-sm border border-outline-variant/50 focus-within:border-primary/40 transition-colors">
              <Search className="w-[18px] h-[18px] text-outline shrink-0" />
              <input
                aria-label="Search designers, denim, or handbags in Paris"
                className="bg-transparent border-0 outline-none w-full text-[13.5px] text-on-surface placeholder:text-outline truncate"
                placeholder="Search designers, denim, or handbags"
                type="text"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
              />
              {searchQuery && (
                <button
                  type="button"
                  onClick={() => setSearchQuery('')}
                  aria-label="Clear search"
                  className="text-outline hover:text-primary cursor-pointer"
                >
                  <X className="w-4 h-4" />
                </button>
              )}
            </div>

            <button
              type="button"
              onClick={onOpenFilterModal}
              aria-label="Open filters"
              className="relative w-11 h-11 rounded-full bg-white text-on-surface flex items-center justify-center shadow-sm border border-outline-variant/50 hover:text-primary cursor-pointer shrink-0"
            >
              <SlidersHorizontal className="w-[18px] h-[18px]" />
              {activeFiltersCount > 0 && (
                <span className="absolute -top-0.5 -right-0.5 min-w-[17px] h-[17px] px-1 rounded-full bg-primary text-white text-[9.5px] font-bold flex items-center justify-center tabular-nums">
                  {activeFiltersCount}
                </span>
              )}
            </button>

            <button
              type="button"
              onClick={onOpenCart}
              aria-label="Open shopping bag"
              className="relative w-11 h-11 rounded-full bg-white text-on-surface flex items-center justify-center shadow-sm border border-outline-variant/50 hover:text-primary cursor-pointer shrink-0"
            >
              <ShoppingBag className="w-[18px] h-[18px]" />
              {cartCount > 0 && (
                <span className="absolute -top-0.5 -right-0.5 min-w-[18px] h-[18px] px-1 rounded-full bg-secondary text-white text-[10px] font-bold flex items-center justify-center tabular-nums">
                  {cartCount}
                </span>
              )}
            </button>
          </div>
        </section>

        {/* Filter Chips */}
        <section className="overflow-x-auto no-scrollbar -mx-4 px-4 md:mx-0 md:px-0 py-0.5">
          <div className="flex items-center gap-2 min-w-max">
            {BROWSE_CHIPS.map((chip) => {
              const active = activeChip === chip.id;
              return (
                <button
                  key={chip.id}
                  type="button"
                  onClick={() => handleChipClick(chip.id)}
                  className={`h-9 px-4 rounded-full flex items-center gap-1.5 text-[12.5px] font-semibold transition-all active:scale-95 cursor-pointer whitespace-nowrap shrink-0 ${
                    active
                      ? 'rewear-gradient-bg text-white shadow-[0_6px_16px_rgba(124,18,168,0.25)]'
                      : 'bg-white text-on-surface hover:text-primary border border-outline-variant/85'
                  }`}
                >
                  {active && <Sparkles className="w-3.5 h-3.5" />}
                  <span>{chip.label}</span>
                  {!active && chip.dot && (
                    <span className="w-1.5 h-1.5 rounded-full bg-sky-400" />
                  )}
                </button>
              );
            })}
          </div>
        </section>

        {/* Toolbar */}
        <section className="flex flex-col gap-2.5 pt-0.5">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-baseline gap-1.5 min-w-0">
              <span className="text-[17px] font-bold text-on-surface tabular-nums whitespace-nowrap">
                {isUnfiltered ? '1,420' : filteredItems.length} listings
              </span>
              <span className="text-[12px] text-on-surface-variant truncate">
                in {filters.neighborhood === 'All Paris' ? 'Paris' : filters.neighborhood}
              </span>
            </div>

            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={cycleSort}
                className="h-8 px-3 rounded-full bg-white flex items-center gap-1 text-on-surface text-[12px] font-semibold border border-outline-variant/80 hover:border-primary/40 cursor-pointer whitespace-nowrap"
              >
                <span>{sortLabel}</span>
                <ChevronDown className="w-3.5 h-3.5 text-on-surface-variant" />
              </button>
              <button
                type="button"
                onClick={() => {
                  setSelectMode((v) => !v);
                  setSelectedIds([]);
                }}
                className={`h-8 px-3.5 rounded-full text-[12px] font-semibold transition-colors border cursor-pointer whitespace-nowrap ${
                  selectMode
                    ? 'bg-primary text-white border-primary'
                    : 'bg-primary-fixed/80 text-primary border-transparent hover:bg-primary-fixed'
                }`}
              >
                {selectMode ? 'Cancel' : 'Select'}
              </button>
            </div>
          </div>

          {selectMode && selectedIds.length > 0 && (
            <div className="flex items-center justify-between bg-primary-fixed/60 border border-primary/25 px-4 py-2 rounded-xl">
              <span className="text-xs font-semibold text-primary tabular-nums">
                {selectedIds.length} selected
              </span>
              <button
                type="button"
                onClick={handleBulkFavorite}
                className="h-7 px-3.5 rounded-full rewear-gradient-bg text-white text-xs font-semibold cursor-pointer"
              >
                Save to Favorites
              </button>
            </div>
          )}

          {/* Compact Filter Capsules Row */}
          <div className="flex items-center gap-2 overflow-x-auto no-scrollbar -mx-4 px-4 md:mx-0 md:px-0">
            <button
              type="button"
              onClick={onOpenFilterModal}
              className="h-9 px-3 rounded-full bg-white border border-outline-variant/80 text-[12px] font-medium text-on-surface flex items-center gap-1.5 whitespace-nowrap shrink-0 cursor-pointer hover:border-primary/40"
            >
              <SlidersHorizontal className="w-3.5 h-3.5 text-on-surface-variant" />
              <span>Category · Size · Condition · Price</span>
            </button>

            <div className="h-9 px-3 rounded-full bg-white border border-outline-variant/80 flex items-center gap-1.5 shrink-0 min-w-[155px]">
              <Shirt className="w-3.5 h-3.5 text-on-surface-variant shrink-0" />
              <input
                type="text"
                value={closetFilter}
                onChange={(e) => setClosetFilter(e.target.value)}
                placeholder="Filter closet..."
                className="bg-transparent border-0 outline-none text-[12px] text-on-surface placeholder:text-outline w-24 md:w-36"
              />
            </div>

            <button
              type="button"
              onClick={onOpenSell}
              aria-label="List Item"
              className="h-9 px-3.5 rounded-full bg-primary text-white text-[12px] font-semibold inline-flex items-center gap-1 shrink-0 cursor-pointer hover:bg-primary-container whitespace-nowrap"
            >
              <Tag className="w-3.5 h-3.5" />
              <span>List</span>
            </button>
          </div>
        </section>

        {/* Product Card Grid (2-col mobile, 3-col tablet, 4-col desktop) */}
        {filteredItems.length === 0 ? (
          <div className="rounded-2xl bg-surface-container-low border border-outline-variant/70 p-10 text-center flex flex-col items-center gap-3">
            <Search className="w-8 h-8 text-primary/60" />
            <h3 className="text-lg font-bold text-on-surface">
              No pieces match those filters
            </h3>
            <p className="text-sm text-on-surface-variant max-w-md">
              Try widening your maximum price, selecting All Paris, or resetting your category filter.
            </p>
            <button
              type="button"
              onClick={() => {
                setSearchQuery('');
                setClosetFilter('');
                setActiveChip('All Listings');
                onChangeFilters({
                  category: 'All',
                  maxPrice: 1500,
                  condition: 'All',
                  neighborhood: 'All Paris',
                  delivery: 'all',
                });
              }}
              className="mt-1 h-10 px-5 rounded-full rewear-gradient-bg text-white text-xs font-semibold cursor-pointer"
            >
              Reset Filters
            </button>
          </div>
        ) : (
          <section className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3 md:gap-4 pt-1">
            {filteredItems.map((item) => {
              const isFav = favorites.includes(item.id);
              const isSelected = selectedIds.includes(item.id);
              const catTag = getCategoryTagStyle(item.category);
              const condTag = getConditionTagStyle(item.condition);

              return (
                <article
                  key={item.id}
                  onClick={() =>
                    selectMode ? toggleSelect(item.id) : onOpenListing(item)
                  }
                  className={`bg-white rounded-[22px] overflow-hidden shadow-[0_2px_12px_rgba(20,18,36,0.05)] flex flex-col justify-between group transition-all hover:shadow-md cursor-pointer border ${
                    isSelected
                      ? 'border-primary ring-2 ring-primary/30'
                      : 'border-outline-variant/65'
                  }`}
                >
                  <div className="relative w-full aspect-[4/5] bg-[#d7d6de] overflow-hidden rounded-[20px] m-0">
                    <SafeImage
                      src={item.image}
                      alt={item.title}
                      className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                      fallbackLabel="img"
                    />

                    {selectMode ? (
                      <div
                        className={`absolute top-2.5 left-2.5 w-6 h-6 rounded-full flex items-center justify-center border-2 transition-colors ${
                          isSelected
                            ? 'bg-primary border-primary text-white'
                            : 'bg-white/90 border-outline-variant'
                        }`}
                      >
                        {isSelected && <Check className="w-3.5 h-3.5" />}
                      </div>
                    ) : item.badge ? (
                      <span
                        className={`absolute top-2.5 left-2.5 px-2.5 py-0.5 rounded-full text-[10px] font-bold tracking-wide shadow-sm ${getCornerBadgeClass(item.badge)}`}
                      >
                        {item.badge}
                      </span>
                    ) : null}

                    {!selectMode && (
                      <button
                        type="button"
                        aria-label={isFav ? 'Remove favorite' : 'Favorite'}
                        onClick={(e) => {
                          e.stopPropagation();
                          onToggleFavorite(item.id);
                        }}
                        className={`absolute top-2 right-2 w-8 h-8 rounded-full bg-white/95 flex items-center justify-center transition-transform active:scale-110 shadow-sm cursor-pointer ${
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
                    )}

                    <span className="absolute bottom-2.5 left-2.5 px-2.5 py-0.5 rounded-full bg-inverse-surface/80 backdrop-blur-sm text-white text-[10px] font-medium inline-flex items-center gap-1">
                      <MapPin className="w-3 h-3 opacity-90" />
                      {item.distance || item.location}
                    </span>
                  </div>

                  <div className="p-2.5 md:p-3 flex flex-col flex-1 justify-between gap-2">
                    <div className="flex flex-col gap-1">
                      <div className="flex items-center justify-between gap-1.5">
                        <h2 className="text-[13.5px] md:text-[14px] font-bold text-on-surface truncate">
                          {item.title}
                        </h2>
                        <span className="inline-flex items-center gap-0.5 text-[11px] font-bold text-on-surface shrink-0 tabular-nums">
                          <Star className="w-3 h-3 text-amber-500 fill-amber-500" />
                          {item.rating.toFixed(1)}
                        </span>
                      </div>

                      <p className="text-[11.5px] text-on-surface-variant truncate">
                        {item.size} · {item.color}
                      </p>

                      <div className="flex items-center gap-1.5 pt-0.5 flex-wrap">
                        <span
                          className={`px-2 py-0.5 rounded-full text-[10px] font-semibold ${catTag.cls}`}
                        >
                          {catTag.label}
                        </span>
                        <span
                          className={`px-2 py-0.5 rounded-full text-[10px] font-medium ${condTag.cls}`}
                        >
                          {item.shortTag || item.condition}
                        </span>
                      </div>
                    </div>

                    <div className="pt-1 flex items-center justify-between gap-1.5">
                      <span className="text-[16px] font-bold text-on-surface tabular-nums">
                        €{item.price.toLocaleString('en-IE')}
                      </span>
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          onBuyNow(item);
                        }}
                        className="h-8 px-3 rounded-full rewear-gradient-bg text-white text-[11.5px] font-semibold inline-flex items-center gap-1 hover:brightness-105 active:scale-95 transition-all cursor-pointer whitespace-nowrap shrink-0 shadow-sm"
                      >
                        <span>Buy</span>
                        <ArrowRight className="w-3 h-3" />
                      </button>
                    </div>
                  </div>
                </article>
              );
            })}
          </section>
        )}

        {/* Curating footer pill matching reference */}
        <div className="flex justify-center pt-3">
          <span className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-primary-fixed/80 text-primary text-[11.5px] font-semibold">
            <Sparkles className="w-3.5 h-3.5 text-secondary" />
            <span>Curating fresh Paris wardrobe drops...</span>
          </span>
        </div>
      </div>
    </div>
  );
};
