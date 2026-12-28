import React, { useState } from 'react';
import {
  BadgeCheck,
  ChevronRight,
  Eye,
  Handshake,
  Heart,
  Landmark,
  MapPin,
  QrCode,
  Settings,
  Share2,
  Shirt,
  Star,
  Tag,
  TrendingUp,
  Truck,
  Wallet,
  Zap,
} from 'lucide-react';
import { CURRENT_USER } from '../data/seedData';
import { ActivityItem, Listing } from '../types/marketplace';
import { SafeImage } from './SafeImage';

interface ProfileViewProps {
  wardrobe: Listing[];
  activities: ActivityItem[];
  cartCount: number;
  activeListingsCount: number;
  lifetimeEarnings: number;
  onOpenListing: (listing: Listing) => void;
  onOpenCart: () => void;
  onOpenSell: () => void;
  onOpenWallet: () => void;
  onOpenQR: () => void;
  onOpenSettings: () => void;
  onOpenAnalytics: () => void;
  onDropPrice: (listingId: string) => void;
  onRemoveListing: (listingId: string) => void;
  onRespondOffer: (activityId: string, decision: 'accepted' | 'declined') => void;
  onCounterOffer: (activity: ActivityItem) => void;
  onNotify: (msg: string) => void;
}

const WARDROBE_META: Record<
  string,
  { badge: string; stat: string; statType: 'views' | 'likes'; note: string; accent?: boolean }
> = {
  'wardrobe-levis-501': {
    badge: 'Denim',
    stat: '34 vues',
    statType: 'views',
    note: 'Publié hier',
  },
  'wardrobe-prada-pouch': {
    badge: 'Luxe',
    stat: '18 favoris',
    statType: 'likes',
    note: 'Haute demande',
    accent: true,
  },
  'wardrobe-burberry-trench': {
    badge: 'Archive',
    stat: '89 vues',
    statType: 'views',
    note: 'Publié il y a 3j',
  },
};

export const ProfileView: React.FC<ProfileViewProps> = ({
  wardrobe,
  activities,
  activeListingsCount,
  lifetimeEarnings,
  onOpenListing,
  onOpenSell,
  onOpenWallet,
  onOpenQR,
  onOpenSettings,
  onOpenAnalytics,
  onRespondOffer,
  onCounterOffer,
  onNotify,
}) => {
  const [showAllHistory, setShowAllHistory] = useState(false);

  const goalPct = Math.min(100, (lifetimeEarnings / 2000) * 100);
  const listingsPct = Math.min(100, (activeListingsCount / 50) * 100);

  return (
    <div className="flex flex-col w-full bg-surface pb-12">
      <div className="max-w-7xl mx-auto w-full px-4 md:px-8 pt-4 flex flex-col gap-5">
        {/* Top Grid: Profile Header Card + Aperçu Boutique */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">
          {/* Clara Profile Card with soft pastel gradient */}
          <section className="lg:col-span-5 rounded-[28px] bg-gradient-to-br from-[#faf2f9] via-[#f5f3fd] to-[#e9f4fc] border border-outline-variant/60 p-5 flex flex-col justify-between gap-5 shadow-[0_6px_24px_rgba(74,13,156,0.06)]">
            <div className="flex items-start gap-4">
              <div className="relative shrink-0">
                <div className="w-[78px] h-[78px] rounded-full p-[2.5px] rewear-gradient-bg shadow-sm">
                  <div className="w-full h-full rounded-full overflow-hidden bg-white p-[2px]">
                    <SafeImage
                      src={CURRENT_USER.avatar}
                      alt={CURRENT_USER.name}
                      className="w-full h-full rounded-full object-cover"
                      fallbackLabel="img"
                    />
                  </div>
                </div>
                <span className="absolute -bottom-0.5 right-0 w-6 h-6 rounded-full rewear-gradient-bg border-2 border-white shadow-sm" />
              </div>

              <div className="flex-1 min-w-0">
                <div className="flex items-center justify-between gap-2 flex-wrap">
                  <div className="flex items-center gap-1.5">
                    <h2 className="text-[21px] font-bold text-on-surface truncate">
                      {CURRENT_USER.name}
                    </h2>
                    <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-primary text-[10px] font-bold">
                      PRO
                    </span>
                  </div>

                  <div className="flex items-center gap-1.5">
                    <button
                      type="button"
                      onClick={onOpenQR}
                      aria-label="QR Code"
                      className="w-8 h-8 rounded-full bg-white border border-outline-variant/60 flex items-center justify-center text-on-surface hover:text-primary shadow-sm cursor-pointer"
                    >
                      <QrCode className="w-4 h-4" />
                    </button>
                    <button
                      type="button"
                      onClick={() => onNotify('Lien du dressing copié')}
                      aria-label="Share"
                      className="w-8 h-8 rounded-full bg-white border border-outline-variant/60 flex items-center justify-center text-on-surface hover:text-primary shadow-sm cursor-pointer"
                    >
                      <Share2 className="w-4 h-4" />
                    </button>
                    <button
                      type="button"
                      onClick={onOpenSettings}
                      aria-label="Settings"
                      className="w-8 h-8 rounded-full bg-white border border-outline-variant/60 flex items-center justify-center text-on-surface hover:text-primary shadow-sm cursor-pointer"
                    >
                      <Settings className="w-4 h-4" />
                    </button>
                  </div>
                </div>

                <p className="text-[13px] text-on-surface-variant flex items-center gap-1 mt-1">
                  <MapPin className="w-3.5 h-3.5 text-secondary shrink-0" />
                  <span>{CURRENT_USER.city}</span>
                </p>
                <p className="text-[12.5px] text-on-surface-variant mt-0.5 leading-snug">
                  Manage your listed wardrobe
                </p>
              </div>
            </div>

            {/* 3 White Count Tiles */}
            <div className="grid grid-cols-3 gap-2.5">
              <div className="bg-white/95 rounded-2xl py-3 px-2 text-center border border-outline-variant/40 shadow-sm">
                <span className="block text-[20px] font-bold text-on-surface tabular-nums">
                  {activeListingsCount}
                </span>
                <span className="block text-[10px] font-semibold tracking-wider text-on-surface-variant uppercase mt-0.5">
                  Dressing
                </span>
              </div>
              <div className="bg-white/95 rounded-2xl py-3 px-2 text-center border border-outline-variant/40 shadow-sm">
                <span className="block text-[20px] font-bold text-primary tabular-nums">
                  {CURRENT_USER.salesCount}
                </span>
                <span className="block text-[10px] font-semibold tracking-wider text-on-surface-variant uppercase mt-0.5">
                  Ventes
                </span>
              </div>
              <div className="bg-white/95 rounded-2xl py-3 px-2 text-center border border-outline-variant/40 shadow-sm">
                <span className="inline-flex items-center justify-center gap-0.5 text-[20px] font-bold text-on-surface tabular-nums">
                  {CURRENT_USER.rating.toFixed(1)}
                  <Star className="w-3.5 h-3.5 text-secondary fill-secondary" />
                </span>
                <span className="block text-[10px] font-semibold tracking-wider text-on-surface-variant uppercase mt-0.5">
                  Avis (184)
                </span>
              </div>
            </div>
          </section>

          {/* Aperçu boutique */}
          <section className="lg:col-span-7 flex flex-col gap-3">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <h3 className="text-[17px] font-bold text-on-surface">
                  Aperçu boutique
                </h3>
                <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-surface-container-low border border-outline-variant/60 text-[10.5px] font-semibold text-on-surface">
                  <span className="w-1.5 h-1.5 rounded-full bg-secondary" />
                  Live Sync
                </span>
              </div>
              <button
                type="button"
                onClick={onOpenAnalytics}
                className="text-[12.5px] font-semibold text-primary hover:underline cursor-pointer whitespace-nowrap"
              >
                Mois en cours
              </button>
            </div>

            {/* Wide Revenue Card */}
            <div className="rounded-2xl bg-white border border-outline-variant/70 p-4 shadow-[0_2px_10px_rgba(20,18,36,0.04)] flex flex-col gap-3">
              <div className="flex items-start justify-between gap-3">
                <div className="flex items-center gap-3">
                  <span className="w-10 h-10 rounded-full bg-secondary-container text-secondary flex items-center justify-center shrink-0">
                    <Wallet className="w-5 h-5" />
                  </span>
                  <div>
                    <p className="text-[12px] text-on-surface-variant">
                      Revenus Générés
                    </p>
                    <div className="flex items-baseline gap-2">
                      <span className="text-[22px] font-bold text-on-surface tabular-nums">
                        €{lifetimeEarnings.toLocaleString('en-IE')}
                      </span>
                      <span className="inline-flex items-center gap-0.5 text-[12px] font-semibold text-secondary">
                        <TrendingUp className="w-3.5 h-3.5" />
                        +15%
                      </span>
                    </div>
                  </div>
                </div>
                <span className="text-[11.5px] font-medium text-on-surface-variant whitespace-nowrap tabular-nums">
                  Objectif: €2,000
                </span>
              </div>

              <div className="w-full h-2 rounded-full bg-surface-container overflow-hidden">
                <div
                  className="h-full rounded-full transition-all"
                  style={{
                    width: `${goalPct}%`,
                    background:
                      'linear-gradient(90deg, #c81d60 0%, #5b12b0 55%, #68b4e8 100%)',
                  }}
                />
              </div>
            </div>

            {/* 2 Mini Insight Cards */}
            <div className="grid grid-cols-2 gap-3 flex-1">
              <div className="rounded-2xl bg-white border border-outline-variant/70 p-4 shadow-[0_2px_10px_rgba(20,18,36,0.04)] flex flex-col justify-between gap-2">
                <div className="flex items-center justify-between gap-2">
                  <span className="text-[12px] text-on-surface-variant font-medium">
                    Pièces Actives
                  </span>
                  <Shirt className="w-4 h-4 text-primary shrink-0" />
                </div>
                <div>
                  <div className="flex items-baseline gap-1">
                    <span className="text-[20px] font-bold text-on-surface tabular-nums">
                      {activeListingsCount}
                    </span>
                    <span className="text-[12px] text-on-surface-variant tabular-nums">
                      / 50 max
                    </span>
                  </div>
                  <p className="text-[11px] font-semibold text-primary mt-0.5">
                    +4 cette semaine
                  </p>
                </div>
                <div className="w-full h-1.5 rounded-full bg-surface-container overflow-hidden">
                  <div
                    className="h-full rounded-full bg-primary transition-all"
                    style={{ width: `${listingsPct}%` }}
                  />
                </div>
              </div>

              <div className="rounded-2xl bg-white border border-outline-variant/70 p-4 shadow-[0_2px_10px_rgba(20,18,36,0.04)] flex flex-col justify-between gap-2">
                <div className="flex items-center justify-between gap-2">
                  <span className="text-[12px] text-on-surface-variant font-medium">
                    Taux Réponse
                  </span>
                  <Zap className="w-4 h-4 text-sky-400 fill-sky-200 shrink-0" />
                </div>
                <div>
                  <span className="text-[20px] font-bold text-on-surface tabular-nums">
                    {CURRENT_USER.responseRate}%
                  </span>
                  <p className="text-[11.5px] text-on-surface-variant mt-0.5">
                    Moyenne: &lt; 1h
                  </p>
                </div>
                <span className="inline-flex items-center gap-1.5 text-[10px] font-bold uppercase tracking-wide text-secondary">
                  <span className="w-2 h-2 rounded-full bg-secondary" />
                  Badge Express
                </span>
              </div>
            </div>
          </section>
        </div>

        {/* Full-Width Vibrant Violet Payout Banner */}
        <button
          type="button"
          onClick={onOpenWallet}
          className="w-full text-left rounded-2xl bg-gradient-to-r from-[#4a0d9c] via-[#5e14b8] to-[#7422d2] p-4 text-white flex items-center justify-between gap-3 shadow-[0_10px_26px_rgba(74,13,156,0.24)] hover:brightness-105 active:scale-[0.99] transition-all cursor-pointer"
        >
          <div className="flex items-center gap-3.5 min-w-0">
            <span className="w-11 h-11 rounded-full bg-white/18 flex items-center justify-center shrink-0">
              <Landmark className="w-5 h-5" />
            </span>
            <div className="min-w-0">
              <div className="flex items-center gap-1.5">
                <span className="text-[15px] font-bold truncate">
                  Paris Wardrobe Payouts
                </span>
                <BadgeCheck className="w-4 h-4 text-sky-200 shrink-0" />
              </div>
              <p className="text-[12px] text-white/85 truncate">
                IBAN vérifié · Virement instantané actif
              </p>
            </div>
          </div>
          <ChevronRight className="w-5 h-5 text-white/90 shrink-0" />
        </button>

        {/* Bottom 2-Column Split: Dressing Actif & Activité Récente */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
          {/* Dressing Actif */}
          <section className="lg:col-span-6 flex flex-col gap-3">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <h3 className="text-[17px] font-bold text-on-surface">
                  Dressing Actif
                </h3>
                <span className="px-2.5 py-0.5 rounded-full bg-surface-container text-[11px] font-semibold text-on-surface-variant tabular-nums">
                  {wardrobe.length + 9} en ligne
                </span>
              </div>
              <button
                type="button"
                onClick={() => {
                  setShowAllHistory((v) => !v);
                  onOpenSell();
                }}
                className="text-[12.5px] font-semibold text-primary hover:underline cursor-pointer"
              >
                {showAllHistory ? 'Ajouter' : 'Historique'}
              </button>
            </div>

            <div className="flex flex-col gap-2.5">
              {wardrobe.map((item) => {
                const meta = WARDROBE_META[item.id];
                const badge = meta?.badge || item.category.split(' ')[0];
                const statLabel = meta?.stat || `${item.likes} favoris`;
                const note = meta?.note || `Publié ${item.listedAt}`;
                const accent = meta?.accent ?? false;

                return (
                  <div
                    key={item.id}
                    onClick={() => onOpenListing(item)}
                    className="bg-white rounded-2xl border border-outline-variant/70 p-3 flex items-center justify-between gap-3 shadow-[0_2px_10px_rgba(20,18,36,0.03)] hover:shadow-md transition-all cursor-pointer"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <div className="relative w-16 h-16 rounded-xl overflow-hidden bg-[#d7d6de] shrink-0">
                        <SafeImage
                          src={item.image}
                          alt={item.title}
                          className="w-full h-full object-cover"
                          fallbackLabel="img"
                        />
                        <span className="absolute top-1 left-1 px-1.5 py-0.5 rounded-md bg-white/95 text-[9px] font-bold text-on-surface shadow-sm">
                          {badge}
                        </span>
                      </div>

                      <div className="min-w-0 flex flex-col gap-0.5">
                        <h4 className="text-[14.5px] font-bold text-on-surface truncate">
                          {item.title}
                        </h4>
                        <p className="text-[12px] text-on-surface-variant truncate">
                          {item.category} · {item.size}
                        </p>
                        <span className="inline-flex items-center gap-1 text-[11px] font-medium text-on-surface mt-0.5">
                          {meta?.statType === 'views' ? (
                            <Eye className="w-3.5 h-3.5 text-secondary" />
                          ) : (
                            <Heart className="w-3.5 h-3.5 text-secondary" />
                          )}
                          {statLabel}
                        </span>
                      </div>
                    </div>

                    <div className="text-right shrink-0">
                      <span className="block text-[16px] font-bold text-on-surface tabular-nums">
                        €{item.price}
                      </span>
                      <span
                        className={`block text-[10.5px] font-semibold mt-0.5 whitespace-nowrap ${
                          accent ? 'text-primary' : 'text-on-surface-variant'
                        }`}
                      >
                        {note}
                      </span>
                    </div>
                  </div>
                );
              })}
            </div>
          </section>

          {/* Activité Récente */}
          <section className="lg:col-span-6 flex flex-col gap-3">
            <div className="flex items-center justify-between gap-2">
              <h3 className="text-[17px] font-bold text-on-surface">
                Activité Récente
              </h3>
              <span className="text-[12px] text-on-surface-variant">
                Dernières 24h
              </span>
            </div>

            <div className="flex flex-col gap-3">
              {activities.map((act) => {
                if (act.type === 'sold') {
                  return (
                    <div
                      key={act.id}
                      className="bg-white rounded-2xl border border-outline-variant/70 p-4 shadow-[0_2px_10px_rgba(20,18,36,0.03)] flex items-start gap-3"
                    >
                      <span className="w-10 h-10 rounded-full bg-secondary-container text-secondary flex items-center justify-center shrink-0">
                        <Truck className="w-5 h-5" />
                      </span>
                      <div className="flex-1 min-w-0">
                        <div className="flex items-start justify-between gap-2">
                          <p className="text-[14.5px] font-bold text-on-surface truncate">
                            Vente: Céline Triomphe
                          </p>
                          <span className="text-[14px] font-bold text-secondary whitespace-nowrap tabular-nums">
                            +€780
                          </span>
                        </div>
                        <p className="text-[12px] text-on-surface-variant mt-0.5 leading-snug">
                          Dépôt relais confirmé · En transit vers l’acheteuse
                        </p>
                        <span className="inline-block mt-2 px-2.5 py-0.5 rounded-full bg-primary-fixed text-primary text-[10.5px] font-semibold">
                          Bordereau scanné
                        </span>
                      </div>
                    </div>
                  );
                }

                if (act.type === 'price_drop') {
                  return (
                    <div
                      key={act.id}
                      className="bg-white rounded-2xl border border-outline-variant/70 p-4 shadow-[0_2px_10px_rgba(20,18,36,0.03)] flex items-start gap-3"
                    >
                      <span className="w-10 h-10 rounded-full bg-primary-fixed text-primary flex items-center justify-center shrink-0">
                        <Tag className="w-5 h-5" />
                      </span>
                      <div className="flex-1 min-w-0">
                        <div className="flex items-start justify-between gap-2">
                          <p className="text-[14.5px] font-bold text-on-surface truncate">
                            Baisse de prix: Acne Studios
                          </p>
                          <span className="text-[14px] font-bold text-on-surface whitespace-nowrap tabular-nums">
                            {act.amountLabel.replace(' active', '')}
                          </span>
                        </div>
                        <p className="text-[12px] text-on-surface-variant mt-0.5 leading-snug">
                          Écharpe Mohair · Réduction de €15 envoyée aux 12 abonnés
                        </p>
                      </div>
                    </div>
                  );
                }

                // Offer Card
                const isPending = act.offerStatus === 'pending';
                return (
                  <div
                    key={act.id}
                    className="bg-white rounded-2xl border border-outline-variant/70 p-4 shadow-[0_4px_16px_rgba(74,13,156,0.06)] flex flex-col gap-3"
                  >
                    <div className="flex items-start gap-3">
                      <span className="w-10 h-10 rounded-full rewear-gradient-bg text-white flex items-center justify-center shrink-0">
                        <Handshake className="w-5 h-5" />
                      </span>
                      <div className="flex-1 min-w-0">
                        <div className="flex items-center justify-between gap-2">
                          <span className="px-2 py-0.5 rounded-full bg-secondary-container text-secondary text-[10px] font-bold tracking-wide uppercase">
                            Nouvelle Offre
                          </span>
                          <span className="text-[11px] text-on-surface-variant whitespace-nowrap">
                            Il y a 14 min
                          </span>
                        </div>
                        <p className="text-[15px] font-bold text-on-surface mt-1 truncate">
                          {act.subtitle}
                        </p>
                        <div className="flex items-baseline gap-2 mt-0.5">
                          <span className="text-[18px] font-bold text-secondary tabular-nums">
                            €{act.offerAmount ?? 160}
                          </span>
                          <span className="text-[12px] text-outline line-through tabular-nums">
                            €195 initial
                          </span>
                        </div>
                      </div>
                    </div>

                    {isPending ? (
                      <div className="grid grid-cols-3 gap-2 pt-0.5">
                        <button
                          type="button"
                          onClick={() => onRespondOffer(act.id, 'declined')}
                          className="h-10 rounded-full bg-surface-container text-on-surface text-[12.5px] font-semibold hover:bg-surface-container-high active:scale-95 transition-all cursor-pointer"
                        >
                          Refuser
                        </button>
                        <button
                          type="button"
                          onClick={() => onCounterOffer(act)}
                          className="h-10 rounded-full bg-primary-fixed/80 text-primary text-[12.5px] font-semibold hover:bg-primary-fixed active:scale-95 transition-all cursor-pointer"
                        >
                          Contre-offre
                        </button>
                        <button
                          type="button"
                          onClick={() => onRespondOffer(act.id, 'accepted')}
                          className="h-10 rounded-full rewear-gradient-bg text-white text-[12.5px] font-semibold hover:brightness-105 active:scale-95 transition-all cursor-pointer shadow-sm"
                        >
                          Accepter
                        </button>
                      </div>
                    ) : (
                      <div className="text-xs font-semibold text-primary">
                        {act.offerStatus === 'accepted'
                          ? 'Offre acceptée — €160 ajoutés à vos revenus'
                          : 'Offre refusée'}
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </section>
        </div>
      </div>
    </div>
  );
};
