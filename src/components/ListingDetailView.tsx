import React, { useMemo, useState } from 'react';
import {
  AlignLeft,
  Check,
  ChevronRight,
  Gem,
  Heart,
  Layers,
  MapPin,
  MessageSquare,
  Palette,
  Ruler,
  ShieldCheck,
  Star,
  Tag,
  Truck,
} from 'lucide-react';
import { CAMILLE_STUDIO_AVATAR, SELLERS } from '../data/seedData';
import { Listing } from '../types/marketplace';
import { SafeImage } from './SafeImage';

interface ListingDetailViewProps {
  listing: Listing;
  allListings: Listing[];
  isFavorite: boolean;
  isInCart: boolean;
  onToggleFavorite: (id: string) => void;
  onShare: (listing: Listing) => void;
  onOpenListing: (listing: Listing) => void;
  onOpenBrowse: (category?: string) => void;
  onMessageSeller: (listing: Listing) => void;
  onOpenOffer: (listing: Listing) => void;
  onBuyNow: (listing: Listing) => void;
  onNotify: (msg: string) => void;
}

export const ListingDetailView: React.FC<ListingDetailViewProps> = ({
  listing,
  allListings,
  isFavorite,
  isInCart,
  onToggleFavorite,
  onOpenListing,
  onOpenBrowse,
  onMessageSeller,
  onOpenOffer,
  onBuyNow,
  onNotify,
}) => {
  const gallery = useMemo(() => {
    if (listing.gallery && listing.gallery.length > 0) return listing.gallery;
    return [listing.image];
  }, [listing]);

  const [activeImageIdx, setActiveImageIdx] = useState(0);
  const [following, setFollowing] = useState(false);

  const seller = useMemo(() => {
    const found = SELLERS.find((s) => s.id === listing.sellerId);
    if (found) {
      return {
        ...found,
        name: listing.sellerName || found.name,
        avatar:
          listing.sellerName === 'Camille Studio'
            ? CAMILLE_STUDIO_AVATAR
            : found.avatar,
      };
    }
    return {
      id: listing.sellerId,
      name: listing.sellerName || 'Camille Studio',
      neighborhood: listing.location,
      avatar: CAMILLE_STUDIO_AVATAR,
      activePieces: 42,
      lifetimeEarnings: 1450,
      rating: listing.rating || 4.9,
    };
  }, [listing]);

  const relatedItems = useMemo(() => {
    const sameCategory = allListings.filter(
      (item) =>
        item.id !== listing.id &&
        item.category === listing.category &&
        !item.isOwnedByUser,
    );
    const others = allListings.filter(
      (item) =>
        item.id !== listing.id &&
        item.category !== listing.category &&
        !item.isOwnedByUser,
    );
    return [...sameCategory, ...others].slice(0, 6);
  }, [allListings, listing]);

  const totalPrice = (listing.price + listing.shippingFee).toFixed(2);
  const strikePrice =
    listing.originalPrice ??
    (listing.id === 'featured-levis-501' ? 140 : undefined);

  const specCards = [
    {
      icon: Tag,
      label: 'BRAND',
      value: listing.brand,
      circleCls: 'bg-primary-fixed text-primary',
    },
    {
      icon: Layers,
      label: 'MATERIAL',
      value: listing.material,
      circleCls: 'bg-surface-container-high text-on-surface',
    },
    {
      icon: Gem,
      label: 'CONDITION',
      value: listing.condition,
      circleCls: 'bg-secondary-container text-secondary',
    },
    {
      icon: Palette,
      label: 'COLOR',
      value: listing.color,
      circleCls: 'bg-tertiary-fixed text-tertiary',
    },
  ];

  const handleFollowToggle = () => {
    setFollowing((prev) => {
      onNotify(!prev ? `Following ${seller.name}` : `Unfollowed ${seller.name}`);
      return !prev;
    });
  };

  return (
    <div className="flex flex-col w-full bg-surface pb-24 md:pb-12">
      <div className="max-w-7xl mx-auto w-full px-4 md:px-8 pt-3 md:pt-7">
        {/* Desktop Breadcrumb */}
        <div className="hidden md:flex items-center gap-2 text-xs text-on-surface-variant mb-5">
          <button
            type="button"
            onClick={() => onOpenBrowse(listing.category)}
            className="hover:text-primary transition-colors cursor-pointer"
          >
            {listing.category}
          </button>
          <span aria-hidden="true">/</span>
          <span className="text-on-surface font-medium truncate">
            {listing.title}
          </span>
        </div>

        {/* Main 2-Column Split on Desktop, Vertical Stack on Mobile */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 lg:gap-10 items-start">
          {/* Gallery Column */}
          <section className="lg:col-span-6 flex flex-col gap-3">
            <div className="relative w-full aspect-[4/5] max-h-[620px] rounded-[28px] overflow-hidden bg-[#d7d6de] shadow-sm border border-outline-variant/50">
              <SafeImage
                src={gallery[activeImageIdx] || listing.image}
                alt={listing.title}
                className="w-full h-full object-cover transition-opacity duration-300"
                fallbackLabel="img"
              />

              {/* Subtle bottom gradient for dots readability */}
              <div className="pointer-events-none absolute inset-x-0 bottom-0 h-20 bg-gradient-to-t from-black/30 to-transparent" />

              {/* Top Overlay Actions */}
              <div className="absolute top-3.5 left-3.5 right-3.5 flex items-center justify-between pointer-events-none">
                <span className="px-3 py-1 rounded-full bg-white/95 backdrop-blur-md text-[10.5px] font-bold tracking-wider uppercase text-primary shadow-sm pointer-events-auto">
                  {listing.badge || 'VERIFIED'}
                </span>
                <button
                  type="button"
                  aria-label={isFavorite ? 'Remove favorite' : 'Favorite item'}
                  onClick={() => onToggleFavorite(listing.id)}
                  className={`pointer-events-auto w-10 h-10 rounded-full bg-white/95 backdrop-blur-md flex items-center justify-center shadow-sm active:scale-90 transition-all cursor-pointer ${
                    isFavorite
                      ? 'text-secondary'
                      : 'text-secondary hover:scale-105'
                  }`}
                >
                  <Heart
                    className="w-5 h-5"
                    fill={isFavorite ? 'currentColor' : 'none'}
                  />
                </button>
              </div>

              {/* Carousel Dots */}
              {gallery.length > 1 && (
                <div className="absolute bottom-4 left-0 right-0 flex items-center justify-center gap-1.5">
                  {gallery.map((_, idx) => (
                    <button
                      key={idx}
                      type="button"
                      aria-label={`View photo ${idx + 1}`}
                      onClick={() => setActiveImageIdx(idx)}
                      className={`h-1.5 rounded-full transition-all cursor-pointer shadow-sm ${
                        activeImageIdx === idx
                          ? 'w-5 bg-secondary'
                          : 'w-1.5 bg-white/85'
                      }`}
                    />
                  ))}
                </div>
              )}
            </div>

            {gallery.length > 1 && (
              <div className="hidden sm:flex items-center gap-2.5 overflow-x-auto no-scrollbar">
                {gallery.map((img, idx) => (
                  <button
                    key={idx}
                    type="button"
                    onClick={() => setActiveImageIdx(idx)}
                    className={`w-16 h-16 md:w-20 md:h-20 rounded-xl overflow-hidden shrink-0 border-2 transition-all cursor-pointer ${
                      activeImageIdx === idx
                        ? 'border-primary shadow-sm'
                        : 'border-transparent opacity-70 hover:opacity-100'
                    }`}
                  >
                    <SafeImage
                      src={img}
                      alt={`${listing.title} thumbnail ${idx + 1}`}
                      className="w-full h-full object-cover"
                    />
                  </button>
                ))}
              </div>
            )}
          </section>

          {/* Details Column */}
          <div className="lg:col-span-6 flex flex-col gap-5">
            {/* Kicker + Title + Price */}
            <section className="flex flex-col gap-2">
              <div className="flex items-center justify-between gap-2">
                <span className="text-[11px] font-bold uppercase tracking-wider text-primary">
                  {listing.category} Selection
                </span>
                <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-secondary-container text-secondary text-[11px] font-semibold">
                  <span className="w-1.5 h-1.5 rounded-full bg-secondary" />3 viewed today
                </span>
              </div>

              <h1 className="text-[22px] md:text-[28px] font-bold text-on-surface tracking-tight leading-snug">
                {listing.title}
              </h1>

              <div className="flex items-center justify-between gap-3 flex-wrap pt-0.5">
                <div className="flex items-baseline gap-2">
                  <span className="text-[24px] md:text-[28px] font-bold text-on-surface tabular-nums">
                    €{listing.price.toFixed(2)}
                  </span>
                  {strikePrice && (
                    <span className="text-[14px] text-outline line-through tabular-nums">
                      €{strikePrice.toFixed(2)}
                    </span>
                  )}
                </div>

                <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary-fixed text-primary text-[12px] font-semibold">
                  <Ruler className="w-3.5 h-3.5" />
                  Size {listing.size}
                </span>
              </div>
            </section>

            {/* Seller Card */}
            <section className="p-4 rounded-2xl bg-surface-container-low border border-outline-variant/60 flex flex-col gap-3.5">
              <div className="flex items-center justify-between gap-3">
                <div className="flex items-center gap-3 min-w-0">
                  <div className="relative shrink-0">
                    <div className="w-12 h-12 rounded-full overflow-hidden bg-[#d7d6de]">
                      <SafeImage
                        src={seller.avatar}
                        alt={seller.name}
                        className="w-full h-full object-cover"
                        fallbackLabel="img"
                      />
                    </div>
                    <span className="absolute -bottom-0.5 -right-0.5 w-4 h-4 rounded-full bg-primary flex items-center justify-center text-white border-2 border-white">
                      <Check className="w-2.5 h-2.5 stroke-[3]" />
                    </span>
                  </div>
                  <div className="min-w-0">
                    <h2 className="text-[15px] font-bold text-on-surface truncate">
                      {seller.name}
                    </h2>
                    <p className="text-[12px] text-on-surface-variant flex items-center gap-1 truncate">
                      <MapPin className="w-3.5 h-3.5 text-on-surface-variant shrink-0" />
                      {listing.location}
                    </p>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleFollowToggle}
                  className={`h-8 px-4 rounded-full text-[12px] font-semibold transition-all cursor-pointer shrink-0 border ${
                    following
                      ? 'bg-primary text-white border-primary'
                      : 'bg-white text-primary border-outline-variant/90 hover:border-primary'
                  }`}
                >
                  {following ? 'Suivi' : 'Suivre'}
                </button>
              </div>

              <div className="grid grid-cols-3 gap-2">
                <div className="bg-white rounded-xl py-2.5 px-2 text-center border border-outline-variant/50">
                  <p className="text-[15px] font-bold text-on-surface tabular-nums">
                    {seller.activePieces}
                  </p>
                  <p className="text-[11px] text-on-surface-variant">Closet</p>
                </div>
                <div className="bg-white rounded-xl py-2.5 px-2 text-center border border-outline-variant/50">
                  <p className="text-[15px] font-bold text-on-surface tabular-nums">
                    €{seller.lifetimeEarnings.toLocaleString('en-IE')}
                  </p>
                  <p className="text-[11px] text-on-surface-variant">Lifetime</p>
                </div>
                <div className="bg-white rounded-xl py-2.5 px-2 text-center border border-outline-variant/50">
                  <p className="text-[15px] font-bold text-on-surface inline-flex items-center justify-center gap-0.5 tabular-nums">
                    <Star className="w-3.5 h-3.5 text-secondary fill-secondary" />
                    {seller.rating.toFixed(1)}
                  </p>
                  <p className="text-[11px] text-on-surface-variant">Rating (58)</p>
                </div>
              </div>
            </section>

            {/* Desktop Action Bar */}
            <section className="hidden md:flex items-center gap-3">
              <button
                type="button"
                aria-label="Message seller"
                onClick={() => onMessageSeller(listing)}
                className="w-12 h-12 rounded-2xl bg-surface-container text-on-surface hover:text-primary hover:bg-primary-fixed active:scale-95 transition-all shrink-0 flex items-center justify-center cursor-pointer"
              >
                <MessageSquare className="w-5 h-5" />
              </button>
              <button
                type="button"
                onClick={() => onOpenOffer(listing)}
                className="h-12 px-6 rounded-full bg-primary-fixed/80 hover:bg-primary-fixed text-primary text-sm font-semibold active:scale-95 transition-all shrink-0 cursor-pointer whitespace-nowrap"
              >
                Make Offer
              </button>
              <button
                type="button"
                onClick={() => onBuyNow(listing)}
                className="h-12 px-6 rounded-full rewear-gradient-bg text-white text-sm font-semibold flex-1 flex items-center justify-center gap-2 shadow-md active:scale-[0.98] transition-all cursor-pointer whitespace-nowrap hover:brightness-105"
              >
                <span>{isInCart ? 'In Bag — View Checkout' : 'Buy Now'}</span>
                {!isInCart && (
                  <>
                    <span className="text-white/60">·</span>
                    <span className="font-bold tabular-nums">€{totalPrice}</span>
                  </>
                )}
              </button>
            </section>

            {/* Item Specifications 2x2 Grid + Full Shipping Card */}
            <section className="flex flex-col gap-2.5">
              <h2 className="text-[17px] font-bold text-on-surface">
                Item Specifications
              </h2>
              <div className="grid grid-cols-2 gap-2.5">
                {specCards.map(({ icon: Icon, label, value, circleCls }) => (
                  <div
                    key={label}
                    className="p-3 rounded-2xl bg-white border border-outline-variant/70 flex items-center gap-2.5 shadow-[0_1px_6px_rgba(20,18,36,0.03)]"
                  >
                    <span
                      className={`w-9 h-9 rounded-full flex items-center justify-center shrink-0 ${circleCls}`}
                    >
                      <Icon className="w-4 h-4" />
                    </span>
                    <div className="min-w-0">
                      <p className="text-[10px] font-semibold uppercase tracking-wide text-on-surface-variant">
                        {label}
                      </p>
                      <p className="text-[13px] font-bold text-on-surface truncate">
                        {value}
                      </p>
                    </div>
                  </div>
                ))}
              </div>

              <div className="p-3.5 rounded-2xl bg-white border border-outline-variant/70 flex items-center justify-between gap-3 shadow-[0_1px_6px_rgba(20,18,36,0.03)]">
                <div className="flex items-center gap-3 min-w-0">
                  <span className="w-9 h-9 rounded-full bg-surface-container text-on-surface flex items-center justify-center shrink-0">
                    <Truck className="w-4 h-4" />
                  </span>
                  <div className="min-w-0">
                    <p className="text-[13.5px] font-bold text-on-surface truncate">
                      Relais Colis or Courrier
                    </p>
                    <p className="text-[11.5px] text-on-surface-variant truncate">
                      Dispatched with certified tracking
                    </p>
                  </div>
                </div>
                <span className="text-[13px] font-bold text-primary whitespace-nowrap tabular-nums">
                  €{listing.shippingFee.toFixed(2)} Flat
                </span>
              </div>
            </section>

            {/* Seller Description & Fit Notes */}
            <section className="p-4 md:p-5 rounded-2xl bg-surface-container-low border border-outline-variant/60">
              <div className="flex items-center gap-2 mb-2">
                <AlignLeft className="w-4 h-4 text-primary" />
                <h2 className="text-[15.5px] font-bold text-primary">
                  Seller Description &amp; Fit Notes
                </h2>
              </div>
              <p className="text-[13.5px] text-on-surface-variant leading-relaxed">
                {listing.description}
              </p>
              <div className="mt-4 flex flex-col gap-2.5">
                {[
                  'Authenticated by ReWear Paris team',
                  'Ships within 48 hours',
                  'Accepted returns within 14 days',
                ].map((line) => (
                  <div key={line} className="flex items-center gap-2.5">
                    <span className="w-5 h-5 rounded-full bg-primary text-white flex items-center justify-center shrink-0">
                      <Check className="w-3 h-3 stroke-[3]" />
                    </span>
                    <span className="text-[13px] text-on-surface">{line}</span>
                  </div>
                ))}
              </div>
            </section>
          </div>
        </div>

        {/* Related Carousel */}
        <section className="mt-8 flex flex-col gap-3">
          <div className="flex items-start justify-between gap-2">
            <div>
              <h2 className="text-[17px] md:text-[20px] font-bold text-on-surface">
                More {listing.category} in Paris
              </h2>
              <p className="text-[12.5px] text-on-surface-variant">
                Hand-picked by local circular stylists
              </p>
            </div>
            <button
              type="button"
              onClick={() => onOpenBrowse(listing.category)}
              className="text-[13px] text-primary hover:underline inline-flex items-center gap-0.5 font-semibold cursor-pointer whitespace-nowrap pt-0.5"
            >
              <span>View All</span>
              <ChevronRight className="w-4 h-4" />
            </button>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-3">
            {relatedItems.map((item) => (
              <article
                key={item.id}
                onClick={() => {
                  setActiveImageIdx(0);
                  onOpenListing(item);
                }}
                className="rounded-2xl bg-white border border-outline-variant/70 overflow-hidden shadow-[0_2px_10px_rgba(20,18,36,0.04)] hover:shadow-md transition-all cursor-pointer group flex flex-col"
              >
                <div className="relative w-full aspect-[4/5] bg-[#d7d6de] overflow-hidden">
                  <SafeImage
                    src={item.image}
                    alt={item.title}
                    className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                    fallbackLabel="img"
                  />
                  <span className="absolute top-2 left-2 px-2.5 py-0.5 rounded-full bg-white/95 text-primary text-[10px] font-bold shadow-sm">
                    {item.badge || 'Curated'}
                  </span>
                </div>
                <div className="p-2.5 flex flex-col gap-0.5">
                  <h3 className="text-[13px] font-bold text-on-surface truncate">
                    {item.title}
                  </h3>
                  <p className="text-[11px] text-on-surface-variant truncate">
                    {item.size} · {item.location}
                  </p>
                  <p className="text-[14px] font-bold text-on-surface mt-1 tabular-nums">
                    €{item.price.toFixed(2)}
                  </p>
                </div>
              </article>
            ))}
          </div>
        </section>

        {/* Bottom Guarantee Banner */}
        <section className="mt-6 rounded-2xl bg-surface-container-low border border-outline-variant/60 p-4 flex items-center gap-3.5">
          <div className="w-11 h-11 rounded-full bg-primary text-white flex items-center justify-center shrink-0">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <div className="min-w-0">
            <h3 className="text-[14px] font-bold text-on-surface">
              ReWear Circular Protection
            </h3>
            <p className="text-[12.5px] text-on-surface-variant leading-snug">
              Full refund if the piece deviates from description.
            </p>
          </div>
        </section>
      </div>

      {/* Mobile Sticky Checkout Bar (sits cleanly at bottom without tab bar overlap) */}
      <div className="md:hidden fixed bottom-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-xl px-4 py-3 pb-safe border-t border-outline-variant/70 shadow-[0_-4px_18px_rgba(20,18,36,0.06)]">
        <div className="max-w-md mx-auto flex items-center justify-between gap-2.5">
          <button
            type="button"
            aria-label="Message seller"
            onClick={() => onMessageSeller(listing)}
            className="w-11 h-11 rounded-2xl bg-surface-container text-on-surface hover:text-primary active:scale-95 transition-all shrink-0 flex items-center justify-center cursor-pointer"
          >
            <MessageSquare className="w-5 h-5" />
          </button>
          <button
            type="button"
            onClick={() => onOpenOffer(listing)}
            className="h-11 px-4 rounded-full bg-primary-fixed text-primary text-[13px] font-semibold active:scale-95 transition-all shrink-0 cursor-pointer whitespace-nowrap"
          >
            Make Offer
          </button>
          <button
            type="button"
            onClick={() => onBuyNow(listing)}
            className="h-11 px-4 rounded-full rewear-gradient-bg text-white text-[13px] font-semibold flex-1 flex items-center justify-center gap-1.5 shadow-md active:scale-98 transition-all cursor-pointer whitespace-nowrap"
          >
            <span>{isInCart ? 'View Bag' : 'Buy Now'}</span>
            {!isInCart && (
              <>
                <span className="text-white/60">·</span>
                <span className="font-bold tabular-nums">€{totalPrice}</span>
              </>
            )}
          </button>
        </div>
      </div>
    </div>
  );
};
