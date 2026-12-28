import React, { useState } from 'react';
import {
  BadgeCheck,
  Check,
  Copy,
  CreditCard,
  QrCode,
  ShoppingBag,
  Trash2,
  X,
} from 'lucide-react';
import {
  CURRENT_USER,
  PARIS_NEIGHBORHOODS,
  PHOTO_PRESETS,
  WEEKLY_EARNINGS_DATA,
} from '../data/seedData';
import {
  FilterState,
  Listing,
  ListingCategory,
  UserSettings,
} from '../types/marketplace';
import { SafeImage } from './SafeImage';

/* ---------- Reusable Sheet Shell ---------- */
const ModalShell: React.FC<{
  title: string;
  subtitle?: string;
  onClose: () => void;
  children: React.ReactNode;
}> = ({ title, subtitle, onClose, children }) => (
  <div
    className="fixed inset-0 z-[70] flex items-end md:items-center justify-center bg-[#0e1e23]/45 backdrop-blur-sm"
    onClick={onClose}
  >
    <div
      onClick={(e) => e.stopPropagation()}
      className="w-full md:max-w-lg max-h-[90vh] bg-surface rounded-t-3xl md:rounded-3xl shadow-2xl border border-surface-container-high flex flex-col overflow-hidden animate-slide-up md:animate-fade-in-scale"
    >
      <div className="md:hidden w-10 h-1.5 bg-outline-variant/70 rounded-full mx-auto mt-2.5" />
      <div className="px-5 py-4 border-b border-surface-container-high flex items-center justify-between gap-3">
        <div className="min-w-0">
          <h2 className="font-display text-lg font-bold text-on-surface truncate">
            {title}
          </h2>
          {subtitle && (
            <p className="text-xs text-on-surface-variant truncate">{subtitle}</p>
          )}
        </div>
        <button
          type="button"
          onClick={onClose}
          aria-label="Close modal"
          className="w-9 h-9 rounded-full flex items-center justify-center text-on-surface-variant hover:bg-surface-container transition-colors cursor-pointer shrink-0"
        >
          <X className="w-5 h-5" />
        </button>
      </div>
      <div className="p-5 overflow-y-auto flex-1">{children}</div>
    </div>
  </div>
);

/* ---------- 1. Sell / List New Item ("Vendre") Modal ---------- */
export const SellModal: React.FC<{
  onClose: () => void;
  onCreate: (listing: Omit<Listing, 'id' | 'likes' | 'listedAt' | 'section' | 'rating'>) => void;
}> = ({ onClose, onCreate }) => {
  const [title, setTitle] = useState('');
  const [brand, setBrand] = useState('');
  const [category, setCategory] = useState<ListingCategory>('Vintage Denim');
  const [price, setPrice] = useState('95');
  const [size, setSize] = useState('Size 28');
  const [condition, setCondition] = useState('Very Good');
  const [color, setColor] = useState('Indigo Blue');
  const [material, setMaterial] = useState('100% Cotton');
  const [location, setLocation] = useState('Paris 3ème');
  const [description, setDescription] = useState('');
  const [image, setImage] = useState(PHOTO_PRESETS[0].url);
  const [error, setError] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const numericPrice = Number(price);
    if (!title.trim() || !brand.trim()) {
      setError('Please enter both an item title and brand.');
      return;
    }
    if (!numericPrice || numericPrice <= 0) {
      setError('Please enter a valid price in euros.');
      return;
    }
    onCreate({
      title: title.trim(),
      brand: brand.trim(),
      category,
      price: Math.round(numericPrice),
      size: size.trim() || 'One Size',
      condition,
      color: color.trim() || 'Classic',
      material: material.trim() || 'Authenticated Material',
      location,
      distance: 'Le Marais',
      badge: 'New Drop',
      shortTag: condition,
      image,
      description:
        description.trim() ||
        'Carefully stored in a smoke-free Parisian apartment. Ready for hand delivery or flat-rate shipping.',
      shippingFee: 5.0,
      sellerId: CURRENT_USER.id,
      sellerName: CURRENT_USER.name,
      readyToShip: true,
      handDelivery: true,
      isOwnedByUser: true,
      status: 'active',
    });
    onClose();
  };

  return (
    <ModalShell
      title="List New Item"
      subtitle="Publish to your Paris wardrobe & Browse feed"
      onClose={onClose}
    >
      <form onSubmit={handleSubmit} className="flex flex-col gap-3.5">
        {error && (
          <div className="p-3 rounded-xl bg-error-container text-on-error-container text-xs font-medium">
            {error}
          </div>
        )}

        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1.5">
            Select Cover Photo
          </label>
          <div className="grid grid-cols-6 gap-2">
            {PHOTO_PRESETS.map((preset) => (
              <button
                key={preset.label}
                type="button"
                onClick={() => setImage(preset.url)}
                className={`relative aspect-square rounded-xl overflow-hidden border-2 cursor-pointer transition-all ${
                  image === preset.url
                    ? 'border-primary ring-2 ring-primary/30'
                    : 'border-transparent opacity-75 hover:opacity-100'
                }`}
                title={preset.label}
              >
                <SafeImage
                  src={preset.url}
                  alt={preset.label}
                  className="w-full h-full object-cover"
                />
              </button>
            ))}
          </div>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Title
            </label>
            <input
              type="text"
              placeholder="e.g. Maje Tweed Jacket"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            />
          </div>
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Brand
            </label>
            <input
              type="text"
              placeholder="e.g. Maje"
              value={brand}
              onChange={(e) => setBrand(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            />
          </div>
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Category
            </label>
            <select
              value={category}
              onChange={(e) => setCategory(e.target.value as ListingCategory)}
              className="w-full h-10 rounded-xl bg-surface-container px-2.5 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            >
              <option value="Vintage Denim">Vintage Denim</option>
              <option value="Designer Handbags">Designer Handbags</option>
              <option value="Footwear">Footwear</option>
              <option value="Outerwear">Outerwear</option>
              <option value="Jewelry">Jewelry</option>
              <option value="Accessories">Accessories</option>
            </select>
          </div>
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Price (€)
            </label>
            <input
              type="number"
              min={5}
              value={price}
              onChange={(e) => setPrice(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary tabular-nums"
            />
          </div>
          <div className="col-span-2 sm:col-span-1">
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Size
            </label>
            <input
              type="text"
              value={size}
              onChange={(e) => setSize(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            />
          </div>
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Condition
            </label>
            <select
              value={condition}
              onChange={(e) => setCondition(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-2.5 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            >
              <option>NWT</option>
              <option>Mint Condition</option>
              <option>Like New</option>
              <option>Very Good</option>
              <option>Good</option>
            </select>
          </div>
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Color
            </label>
            <input
              type="text"
              value={color}
              onChange={(e) => setColor(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            />
          </div>
          <div className="col-span-2 sm:col-span-1">
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              District
            </label>
            <select
              value={location}
              onChange={(e) => setLocation(e.target.value)}
              className="w-full h-10 rounded-xl bg-surface-container px-2.5 text-sm outline-none border border-outline-variant/40 focus:border-primary"
            >
              {PARIS_NEIGHBORHOODS.filter((n) => n !== 'All Paris').map((n) => (
                <option key={n} value={n}>
                  {n}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
            Material
          </label>
          <input
            type="text"
            value={material}
            onChange={(e) => setMaterial(e.target.value)}
            className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary"
          />
        </div>

        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
            Fit Notes &amp; Description
          </label>
          <textarea
            rows={3}
            placeholder="Share measurements, provenance, or pickup availability..."
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            className="w-full rounded-xl bg-surface-container p-3 text-sm outline-none border border-outline-variant/40 focus:border-primary resize-none"
          />
        </div>

        <button
          type="submit"
          className="mt-1 h-12 rounded-full bg-primary text-on-primary font-display text-sm font-semibold hover:bg-primary-container active:scale-[0.99] transition-all cursor-pointer shadow-md"
        >
          Publish Listing to Paris
        </button>
      </form>
    </ModalShell>
  );
};

/* ---------- 2. Make Offer Modal ---------- */
export const OfferModal: React.FC<{
  listing: Listing;
  onClose: () => void;
  onSubmitOffer: (listing: Listing, amount: number, note: string) => void;
}> = ({ listing, onClose, onSubmitOffer }) => {
  const [amount, setAmount] = useState(Math.round(listing.price * 0.9));
  const [note, setNote] = useState('');

  const presets = [
    { label: '10% off', val: Math.round(listing.price * 0.9) },
    { label: '15% off', val: Math.round(listing.price * 0.85) },
    { label: '20% off', val: Math.round(listing.price * 0.8) },
  ];

  return (
    <ModalShell
      title="Make an Offer"
      subtitle={`Send a private offer to ${listing.sellerName}`}
      onClose={onClose}
    >
      <div className="flex flex-col gap-4">
        <div className="flex items-center gap-3 p-3 rounded-2xl bg-surface-container-low border border-surface-container-high">
          <SafeImage
            src={listing.image}
            alt={listing.title}
            className="w-16 h-16 rounded-xl object-cover shrink-0"
          />
          <div className="min-w-0">
            <p className="font-display text-sm font-semibold text-on-surface truncate">
              {listing.title}
            </p>
            <p className="text-xs text-on-surface-variant">
              Listed at €{listing.price.toFixed(2)} · {listing.size}
            </p>
          </div>
        </div>

        <div className="grid grid-cols-3 gap-2">
          {presets.map((p) => (
            <button
              key={p.label}
              type="button"
              onClick={() => setAmount(p.val)}
              className={`py-2.5 rounded-xl border font-display text-xs font-semibold cursor-pointer transition-all tabular-nums ${
                amount === p.val
                  ? 'bg-primary text-on-primary border-primary'
                  : 'bg-surface-container text-on-surface border-outline-variant/40 hover:bg-surface-container-high'
              }`}
            >
              <div>€{p.val}</div>
              <div className="text-[10px] opacity-80">{p.label}</div>
            </button>
          ))}
        </div>

        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
            Your Offer (€)
          </label>
          <input
            type="number"
            min={1}
            max={listing.price}
            value={amount}
            onChange={(e) => setAmount(Number(e.target.value))}
            className="w-full h-12 rounded-xl bg-surface-container px-4 font-display text-xl font-bold text-primary outline-none border border-outline-variant/40 focus:border-primary tabular-nums"
          />
        </div>

        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
            Optional note
          </label>
          <input
            type="text"
            placeholder="e.g. Can pick up in Le Marais tomorrow"
            value={note}
            onChange={(e) => setNote(e.target.value)}
            className="w-full h-10 rounded-xl bg-surface-container px-3 text-sm outline-none border border-outline-variant/40 focus:border-primary"
          />
        </div>

        <button
          type="button"
          onClick={() => {
            if (amount > 0) {
              onSubmitOffer(listing, amount, note.trim());
              onClose();
            }
          }}
          className="h-12 rounded-full bg-primary text-on-primary font-display text-sm font-semibold hover:bg-primary-container transition-all cursor-pointer shadow-md"
        >
          Send Offer · €{amount}
        </button>
      </div>
    </ModalShell>
  );
};

/* ---------- 3. Shopping Bag / Checkout Drawer ---------- */
export const CartModal: React.FC<{
  items: Listing[];
  onClose: () => void;
  onRemove: (id: string) => void;
  onCheckout: () => void;
}> = ({ items, onClose, onRemove, onCheckout }) => {
  const subtotal = items.reduce((sum, i) => sum + i.price, 0);
  const shipping = items.length > 0 ? 5.0 : 0;
  const total = subtotal + shipping;

  return (
    <ModalShell
      title="Shopping Bag"
      subtitle={`${items.length} authenticated ${items.length === 1 ? 'piece' : 'pieces'} reserved`}
      onClose={onClose}
    >
      {items.length === 0 ? (
        <div className="py-10 text-center flex flex-col items-center gap-3">
          <ShoppingBag className="w-10 h-10 text-primary/40" />
          <p className="font-display text-base font-semibold text-on-surface">
            Your bag is empty
          </p>
          <p className="text-xs text-on-surface-variant">
            Tap Buy Now on any Parisian listing to reserve it with flat-rate €5 shipping.
          </p>
        </div>
      ) : (
        <div className="flex flex-col gap-4">
          <div className="flex flex-col gap-2.5">
            {items.map((item) => (
              <div
                key={item.id}
                className="flex items-center gap-3 p-2.5 rounded-2xl bg-surface-container-low border border-surface-container-high"
              >
                <SafeImage
                  src={item.image}
                  alt={item.title}
                  className="w-16 h-16 rounded-xl object-cover shrink-0"
                />
                <div className="flex-1 min-w-0">
                  <p className="font-display text-sm font-semibold text-on-surface truncate">
                    {item.title}
                  </p>
                  <p className="text-xs text-on-surface-variant truncate">
                    {item.size} · {item.sellerName}
                  </p>
                  <p className="font-display text-sm font-bold text-primary mt-0.5 tabular-nums">
                    €{item.price.toFixed(2)}
                  </p>
                </div>
                <button
                  type="button"
                  aria-label="Remove from bag"
                  onClick={() => onRemove(item.id)}
                  className="w-9 h-9 rounded-full flex items-center justify-center text-outline hover:text-error hover:bg-error-container/40 cursor-pointer transition-colors"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            ))}
          </div>

          <div className="rounded-2xl bg-surface-container p-4 flex flex-col gap-2 text-sm border border-outline-variant/30">
            <div className="flex justify-between text-on-surface-variant">
              <span>Subtotal</span>
              <span className="tabular-nums">€{subtotal.toFixed(2)}</span>
            </div>
            <div className="flex justify-between text-on-surface-variant">
              <span>Paris Flat-Rate Shipping</span>
              <span className="tabular-nums">€{shipping.toFixed(2)}</span>
            </div>
            <div className="h-px bg-outline-variant/40 my-1" />
            <div className="flex justify-between font-display font-bold text-base text-on-surface">
              <span>Total</span>
              <span className="text-primary tabular-nums">€{total.toFixed(2)}</span>
            </div>
          </div>

          <button
            type="button"
            onClick={onCheckout}
            className="h-12 rounded-full bg-primary text-on-primary font-display text-sm font-semibold hover:bg-primary-container active:scale-[0.99] transition-all cursor-pointer shadow-md flex items-center justify-center gap-2"
          >
            <CreditCard className="w-4 h-4" />
            <span>Complete Order · €{total.toFixed(2)}</span>
          </button>
        </div>
      )}
    </ModalShell>
  );
};

/* ---------- 4. Filter Modal ---------- */
export const FilterModal: React.FC<{
  filters: FilterState;
  onApply: (next: FilterState) => void;
  onClose: () => void;
}> = ({ filters, onApply, onClose }) => {
  const [draft, setDraft] = useState<FilterState>(filters);

  return (
    <ModalShell
      title="Filter Listings"
      subtitle="Refine Paris inventory by category, price, and district"
      onClose={onClose}
    >
      <div className="flex flex-col gap-4">
        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1.5">
            Category
          </label>
          <div className="flex flex-wrap gap-2">
            {[
              'All',
              'Vintage Denim',
              'Designer Handbags',
              'Footwear',
              'Outerwear',
              'Jewelry',
            ].map((cat) => (
              <button
                key={cat}
                type="button"
                onClick={() => setDraft({ ...draft, category: cat })}
                className={`h-9 px-3.5 rounded-lg font-display text-xs font-semibold cursor-pointer transition-colors ${
                  draft.category === cat
                    ? 'bg-primary text-on-primary'
                    : 'bg-surface-container text-on-surface-variant hover:bg-surface-container-high'
                }`}
              >
                {cat}
              </button>
            ))}
          </div>
        </div>

        <div>
          <div className="flex justify-between font-display text-xs font-semibold mb-1.5">
            <span className="text-on-surface-variant">Maximum Price</span>
            <span className="text-primary tabular-nums">€{draft.maxPrice}</span>
          </div>
          <input
            type="range"
            min={50}
            max={1500}
            step={25}
            value={draft.maxPrice}
            onChange={(e) =>
              setDraft({ ...draft, maxPrice: Number(e.target.value) })
            }
            className="w-full accent-primary"
          />
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Condition
            </label>
            <select
              value={draft.condition}
              onChange={(e) => setDraft({ ...draft, condition: e.target.value })}
              className="w-full h-10 rounded-xl bg-surface-container px-2.5 text-sm outline-none border border-outline-variant/40"
            >
              <option value="All">All Conditions</option>
              <option value="NWT">NWT</option>
              <option value="Mint">Mint</option>
              <option value="Pristine">Pristine</option>
              <option value="Like New">Like New</option>
              <option value="Very Good">Very Good</option>
              <option value="Good">Good</option>
            </select>
          </div>
          <div>
            <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1">
              Paris District
            </label>
            <select
              value={draft.neighborhood}
              onChange={(e) =>
                setDraft({ ...draft, neighborhood: e.target.value })
              }
              className="w-full h-10 rounded-xl bg-surface-container px-2.5 text-sm outline-none border border-outline-variant/40"
            >
              {PARIS_NEIGHBORHOODS.map((n) => (
                <option key={n} value={n}>
                  {n}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div>
          <label className="block font-display text-xs font-semibold text-on-surface-variant mb-1.5">
            Delivery Preference
          </label>
          <div className="grid grid-cols-3 gap-2">
            {[
              { id: 'all', label: 'Any' },
              { id: 'ready', label: 'Ready to Ship' },
              { id: 'hand', label: 'Hand Delivery' },
            ].map((opt) => (
              <button
                key={opt.id}
                type="button"
                onClick={() =>
                  setDraft({
                    ...draft,
                    delivery: opt.id as FilterState['delivery'],
                  })
                }
                className={`h-9 rounded-lg font-display text-xs font-semibold cursor-pointer ${
                  draft.delivery === opt.id
                    ? 'bg-primary text-on-primary'
                    : 'bg-surface-container text-on-surface-variant'
                }`}
              >
                {opt.label}
              </button>
            ))}
          </div>
        </div>

        <div className="flex items-center gap-2 pt-2">
          <button
            type="button"
            onClick={() =>
              setDraft({
                category: 'All',
                maxPrice: 1500,
                condition: 'All',
                neighborhood: 'All Paris',
                delivery: 'all',
              })
            }
            className="h-11 px-4 rounded-full bg-surface-container-high text-on-surface font-display text-xs font-semibold cursor-pointer"
          >
            Reset
          </button>
          <button
            type="button"
            onClick={() => {
              onApply(draft);
              onClose();
            }}
            className="flex-1 h-11 rounded-full bg-primary text-on-primary font-display text-sm font-semibold cursor-pointer hover:bg-primary-container"
          >
            Apply Filters
          </button>
        </div>
      </div>
    </ModalShell>
  );
};

/* ---------- 5. Analytics Modal ---------- */
export const AnalyticsModal: React.FC<{
  lifetimeEarnings: number;
  activeListingsCount: number;
  onClose: () => void;
}> = ({ lifetimeEarnings, activeListingsCount, onClose }) => {
  const maxVal = Math.max(...WEEKLY_EARNINGS_DATA.map((d) => d.amount));

  return (
    <ModalShell
      title="Seller Analytics"
      subtitle="ReWear Paris Boost · Performance Overview"
      onClose={onClose}
    >
      <div className="flex flex-col gap-5">
        <div className="grid grid-cols-3 gap-2.5">
          <div className="p-3 rounded-xl bg-surface-container-low border border-surface-container-high text-center">
            <p className="font-display text-lg font-bold text-primary tabular-nums">
              €{lifetimeEarnings.toLocaleString('en-IE')}
            </p>
            <p className="text-[11px] text-on-surface-variant">Lifetime</p>
          </div>
          <div className="p-3 rounded-xl bg-surface-container-low border border-surface-container-high text-center">
            <p className="font-display text-lg font-bold text-secondary tabular-nums">
              {activeListingsCount}
            </p>
            <p className="text-[11px] text-on-surface-variant">Active</p>
          </div>
          <div className="p-3 rounded-xl bg-surface-container-low border border-surface-container-high text-center">
            <p className="font-display text-lg font-bold text-on-surface tabular-nums">
              1,240
            </p>
            <p className="text-[11px] text-on-surface-variant">Views / mo</p>
          </div>
        </div>

        <div className="p-4 rounded-2xl bg-surface-container-low border border-surface-container-high">
          <h3 className="font-display text-sm font-semibold text-on-surface mb-4">
            Monthly Earnings (€)
          </h3>
          <div className="flex items-end justify-between gap-2 h-36">
            {WEEKLY_EARNINGS_DATA.map((d) => (
              <div
                key={d.label}
                className="flex-1 flex flex-col items-center justify-end gap-1.5 h-full"
              >
                <span className="font-display text-[10px] font-semibold text-primary tabular-nums">
                  €{d.amount}
                </span>
                <div
                  className="w-full max-w-[36px] rounded-t-lg bg-gradient-to-t from-primary to-secondary transition-all"
                  style={{ height: `${Math.round((d.amount / maxVal) * 78)}%` }}
                />
                <span className="font-display text-[11px] text-on-surface-variant">
                  {d.label}
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </ModalShell>
  );
};

/* ---------- 6. Wallet & Payouts Modal ---------- */
export const WalletModal: React.FC<{
  lifetimeEarnings: number;
  onClose: () => void;
  onTransfer: () => void;
}> = ({ lifetimeEarnings, onClose, onTransfer }) => (
  <ModalShell
    title="Paris Wardrobe Payouts"
    subtitle="IBAN verified · Auto-transfer active"
    onClose={onClose}
  >
    <div className="flex flex-col gap-4">
      <div className="p-5 rounded-2xl rewear-boost-bg text-white shadow-md">
        <p className="text-xs opacity-85">Available for transfer</p>
        <p className="text-3xl font-bold mt-1 tabular-nums">
          €780.00
        </p>
        <p className="text-xs text-white/90 mt-2 tabular-nums">
          Lifetime earnings: €{lifetimeEarnings.toLocaleString('en-IE')}
        </p>
      </div>

      <div className="p-3.5 rounded-xl bg-surface-container-low border border-surface-container-high flex items-center justify-between">
        <div>
          <p className="font-display text-sm font-semibold text-on-surface">
            BNP Paribas · •••• 4821
          </p>
          <p className="text-xs text-secondary font-medium inline-flex items-center gap-1">
            <BadgeCheck className="w-3.5 h-3.5" />
            Verified SEPA account
          </p>
        </div>
      </div>

      <button
        type="button"
        onClick={() => {
          onTransfer();
          onClose();
        }}
        className="h-12 rounded-full bg-primary text-on-primary font-display text-sm font-semibold hover:bg-primary-container cursor-pointer"
      >
        Transfer €780.00 Now
      </button>
    </div>
  </ModalShell>
);

/* ---------- 7. QR Share Modal ---------- */
export const QRModal: React.FC<{
  onClose: () => void;
  onCopy: () => void;
}> = ({ onClose, onCopy }) => (
  <ModalShell
    title="Share Clara's Closet"
    subtitle="rewear.paris/@clara"
    onClose={onClose}
  >
    <div className="flex flex-col items-center gap-4 py-2">
      <div className="w-48 h-48 rounded-2xl bg-surface-container-lowest border-2 border-accent-mint shadow-md flex flex-col items-center justify-center gap-2 text-primary">
        <QrCode className="w-28 h-28" />
        <span className="font-display text-xs font-bold">ReWear Paris</span>
      </div>
      <p className="text-xs text-on-surface-variant text-center max-w-xs">
        Buyers in Paris can scan this code at pop-ups or hand deliveries to view your authenticated listings.
      </p>
      <button
        type="button"
        onClick={onCopy}
        className="h-11 px-6 rounded-full bg-primary text-on-primary font-display text-xs font-semibold inline-flex items-center gap-2 cursor-pointer"
      >
        <Copy className="w-4 h-4" />
        Copy Closet Link
      </button>
    </div>
  </ModalShell>
);

/* ---------- 8. Settings Modal ---------- */
export const SettingsModal: React.FC<{
  settings: UserSettings;
  onSave: (next: UserSettings) => void;
  onClose: () => void;
}> = ({ settings, onSave, onClose }) => {
  const [draft, setDraft] = useState(settings);

  const toggles: { key: keyof UserSettings; label: string; desc: string }[] = [
    {
      key: 'handDeliveryEnabled',
      label: 'Paris Hand Delivery',
      desc: 'Allow local buyers to request pickup in your district',
    },
    {
      key: 'instantOfferAlerts',
      label: 'Instant Offer Alerts',
      desc: 'Show incoming offers immediately in Alerts and Inbox',
    },
    {
      key: 'priceDropDigest',
      label: 'Price Drop Notifications',
      desc: 'Notify when favorited designer items drop in price',
    },
    {
      key: 'autoPayoutEnabled',
      label: 'Automatic SEPA Payouts',
      desc: 'Transfer wallet balance within 48h of delivery confirmation',
    },
  ];

  return (
    <ModalShell
      title="Closet Settings"
      subtitle="Preferences for Clara · Paris"
      onClose={onClose}
    >
      <div className="flex flex-col gap-3">
        {toggles.map((t) => {
          const val = Boolean(draft[t.key]);
          return (
            <button
              key={t.key}
              type="button"
              onClick={() => setDraft({ ...draft, [t.key]: !val })}
              className="w-full text-left p-3.5 rounded-2xl bg-surface-container-low border border-surface-container-high flex items-center justify-between gap-3 cursor-pointer"
            >
              <div>
                <p className="font-display text-sm font-semibold text-on-surface">
                  {t.label}
                </p>
                <p className="text-xs text-on-surface-variant">{t.desc}</p>
              </div>
              <span
                className={`w-10 h-6 rounded-full flex items-center px-1 transition-colors shrink-0 ${
                  val ? 'bg-primary justify-end' : 'bg-outline-variant justify-start'
                }`}
              >
                <span className="w-4 h-4 rounded-full bg-white shadow flex items-center justify-center">
                  {val && <Check className="w-2.5 h-2.5 text-primary" />}
                </span>
              </span>
            </button>
          );
        })}

        <button
          type="button"
          onClick={() => {
            onSave(draft);
            onClose();
          }}
          className="mt-2 h-11 rounded-full bg-primary text-on-primary font-display text-sm font-semibold cursor-pointer hover:bg-primary-container"
        >
          Save Preferences
        </button>
      </div>
    </ModalShell>
  );
};
