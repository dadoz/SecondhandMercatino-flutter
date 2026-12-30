import 'package:flutter/material.dart';
import 'app_state.dart';
import 'app_strings.dart';
import 'models.dart';
import 'shared_widgets.dart';
import 'theme.dart';

class BrowseScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOpenFilter;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenSell;
  final VoidCallback onOpenWallet;

  const BrowseScreen({
    required this.state,
    required this.onOpenFilter,
    required this.onOpenCart,
    required this.onOpenSell,
    required this.onOpenWallet,
  });

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _sortBy = 'Relevance';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tr = s.tr;
    final query = _searchCtrl.text.trim().toLowerCase();

    var items = s.listings.where((l) {
      if (s.filters.category != 'All' && l.category != s.filters.category) {
        return false;
      }
      if (l.price > s.filters.maxPrice) return false;
      if (s.filters.neighborhood != 'All Paris' &&
          !l.location.contains(s.filters.neighborhood)) {
        return false;
      }
      if (query.isNotEmpty) {
        final match = l.title.toLowerCase().contains(query) ||
            l.brand.toLowerCase().contains(query) ||
            l.category.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();

    if (_sortBy == 'Price: Low') {
      items.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High') {
      items.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortBy == 'Top Rated') {
      items.sort((a, b) => b.rating.compareTo(a.rating));
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth >= 1024
        ? 4
        : screenWidth >= 700
            ? 3
            : 2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Paris Vestiaire Hub pastel banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: ReWearGradients.hubPastel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: ReWearColors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: ReWearGradients.brand,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                                Icons.account_balance_wallet_outlined,
                                color: Colors.white,
                                size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Paris Vestiaire Hub',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: ReWearColors.onSurface,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF10B981),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  tr.hubSubtitle(
                                    s.activeListingsCount,
                                    formatEuro(s.lifetimeEarnings),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: ReWearColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: widget.onOpenWallet,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: ReWearColors.outlineVariant),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bolt_rounded,
                                      size: 13, color: ReWearColors.secondary),
                                  const SizedBox(width: 3),
                                  Text(
                                    tr.payoutReady,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: ReWearColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 44,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: ReWearColors.outlineVariant),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.search_rounded,
                                      size: 18, color: ReWearColors.outline),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: _searchCtrl,
                                      onChanged: (_) => setState(() {}),
                                      decoration: InputDecoration(
                                        hintText: tr.browseSearchHint,
                                        hintStyle: const TextStyle(
                                          fontSize: 12.5,
                                          color: ReWearColors.onSurfaceVariant,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _SquareIconBtn(
                            icon: Icons.tune_rounded,
                            onTap: widget.onOpenFilter,
                          ),
                          const SizedBox(width: 6),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _SquareIconBtn(
                                icon: Icons.shopping_bag_outlined,
                                onTap: widget.onOpenCart,
                              ),
                              if (s.cartItems.isNotEmpty)
                                Positioned(
                                  top: -3,
                                  right: -3,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: const BoxDecoration(
                                      color: ReWearColors.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${s.cartItems.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Horizontal category chips
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _BrowseChip(
                        label: tr.categoryLabel('All Listings'),
                        icon: Icons.verified_rounded,
                        selected: s.filters.category == 'All',
                        onTap: () =>
                            s.updateFilters(s.filters.copyWith(category: 'All')),
                      ),
                      const SizedBox(width: 8),
                      _BrowseChip(
                        label: tr.categoryLabel('Vintage Denim'),
                        dotColor: const Color(0xFF38BDF8),
                        selected: s.filters.category == 'Vintage Denim',
                        onTap: () => s.updateFilters(
                            s.filters.copyWith(category: 'Vintage Denim')),
                      ),
                      const SizedBox(width: 8),
                      _BrowseChip(
                        label: tr.categoryLabel('Designer Handbags'),
                        selected: s.filters.category == 'Designer Handbags',
                        onTap: () => s.updateFilters(
                            s.filters.copyWith(category: 'Designer Handbags')),
                      ),
                      const SizedBox(width: 8),
                      _BrowseChip(
                        label: tr.categoryLabel('Footwear'),
                        selected: s.filters.category == 'Footwear',
                        onTap: () => s.updateFilters(
                            s.filters.copyWith(category: 'Footwear')),
                      ),
                      const SizedBox(width: 8),
                      _BrowseChip(
                        label: tr.categoryLabel('Outerwear'),
                        selected: s.filters.category == 'Outerwear',
                        onTap: () => s.updateFilters(
                            s.filters.copyWith(category: 'Outerwear')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Count + Sort + Select toolbar
                Row(
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: tr.totalListingsPrefix,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: ReWearColors.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: tr.inParisSuffix,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: ReWearColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ReWearColors.outlineVariant),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sortBy,
                          isDense: true,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: ReWearColors.onSurface,
                          ),
                          items: [
                            DropdownMenuItem(
                                value: 'Relevance',
                                child: Text(tr.sortLabel('Relevance'))),
                            DropdownMenuItem(
                                value: 'Price: Low',
                                child: Text(tr.sortLabel('Price: Low'))),
                            DropdownMenuItem(
                                value: 'Price: High',
                                child: Text(tr.sortLabel('Price: High'))),
                            DropdownMenuItem(
                                value: 'Top Rated',
                                child: Text(tr.sortLabel('Top Rated'))),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _sortBy = v);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Filter capsule row
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterCapsule(
                        icon: Icons.filter_list_rounded,
                        label: tr.filterCapsuleMain,
                        onTap: widget.onOpenFilter,
                      ),
                      const SizedBox(width: 8),
                      _FilterCapsule(
                        icon: Icons.checkroom_outlined,
                        label: tr.filterCloset,
                        onTap: widget.onOpenFilter,
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: widget.onOpenSell,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: ReWearColors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add_rounded,
                                  size: 14, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                tr.listShort,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Product Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.62,
                  ),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    return _BrowseCard(
                      listing: item,
                      tr: tr,
                      isFavorite: s.favorites.contains(item.id),
                      onTap: () => s.openListing(item),
                      onToggleFavorite: () {
                        final added = s.toggleFavorite(item.id);
                        showToast(
                          context,
                          added
                              ? tr.savedToFavorites
                              : tr.removedFromFavorites,
                        );
                      },
                      onBuy: () {
                        final added = s.addToCart(item.id);
                        if (added) {
                          showToast(context, tr.addedToBag(item.title));
                        }
                        widget.onOpenCart();
                      },
                    );
                  },
                ),

                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: ReWearColors.primaryFixed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            size: 14, color: ReWearColors.secondary),
                        const SizedBox(width: 6),
                        Text(
                          tr.curatingFreshDrops,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ReWearColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SquareIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SquareIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ReWearColors.outlineVariant),
        ),
        child: Icon(icon, size: 19, color: ReWearColors.onSurface),
      ),
    );
  }
}

class _BrowseChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? dotColor;
  final bool selected;
  final VoidCallback onTap;

  const _BrowseChip({
    required this.label,
    this.icon,
    this.dotColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? ReWearGradients.brand : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? Colors.transparent : ReWearColors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 14,
                  color: selected ? Colors.white : ReWearColors.primary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : ReWearColors.onSurface,
              ),
            ),
            if (dotColor != null && !selected) ...[
              const SizedBox(width: 6),
              Container(
                width: 7,
                height: 7,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterCapsule extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FilterCapsule({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: ReWearColors.surfaceLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: ReWearColors.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 13, color: ReWearColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ReWearColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrowseCard extends StatelessWidget {
  final Listing listing;
  final AppStrings tr;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onBuy;

  const _BrowseCard({
    required this.listing,
    required this.tr,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final badge = listing.badge;
    final badgeBg = badge == 'Designer'
        ? ReWearColors.secondary
        : badge == 'Rare Find'
            ? ReWearColors.primary
            : const Color(0xEBFFFFFF);
    final badgeFg = (badge == 'Designer' || badge == 'Rare Find')
        ? Colors.white
        : ReWearColors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ReWearColors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SafeNetImage(url: listing.image),
                  if (badge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr.badgeLabel(badge),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: badgeFg,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: InkWell(
                      onTap: onToggleFavorite,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Color(0xEBFFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: isFavorite
                              ? ReWearColors.secondary
                              : ReWearColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xC21E1B33),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 11, color: Colors.white),
                          const SizedBox(width: 2),
                          Text(
                            listing.distance ?? listing.location,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star_rounded,
                          size: 13, color: Color(0xFFF59E0B)),
                      Text(
                        listing.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${listing.size} · ${listing.color}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: ReWearColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      MiniTag(
                        label: tr.shortTagLabel(
                          listing.shortTag ?? listing.category,
                        ),
                        bg: ReWearColors.primaryFixed,
                        fg: ReWearColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: MiniTag(
                          label: tr.conditionLabel(listing.condition),
                          bg: ReWearColors.tertiaryFixed,
                          fg: ReWearColors.tertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatEuro(listing.price),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      GradientPillButton(
                        label: tr.buyShort,
                        trailingIcon: Icons.arrow_forward_rounded,
                        fontSize: 11,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        onTap: onBuy,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
