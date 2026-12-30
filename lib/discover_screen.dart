import 'package:flutter/material.dart';
import 'app_state.dart';
import 'app_strings.dart';
import 'models.dart';
import 'seed_data.dart';
import 'shared_widgets.dart';
import 'theme.dart';

class DiscoverScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOpenSell;
  final VoidCallback onOpenFilter;
  final VoidCallback onOpenAnalytics;

  const DiscoverScreen({
    required this.state,
    required this.onOpenSell,
    required this.onOpenFilter,
    required this.onOpenAnalytics,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _selectedChip = 'All Items';
  final TextEditingController _searchCtrl = TextEditingController();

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

    List<Listing> filterBySearch(List<Listing> items) {
      if (query.isEmpty) return items;
      return items.where((l) {
        return l.title.toLowerCase().contains(query) ||
            l.brand.toLowerCase().contains(query) ||
            l.location.toLowerCase().contains(query);
      }).toList();
    }

    final designerDrops = filterBySearch(
      s.listings.where((l) => l.section.contains('designer_drop')).toList(),
    );
    final vintageDenim = filterBySearch(
      s.listings.where((l) => l.section.contains('vintage_denim')).toList(),
    );

    final showDrops = _selectedChip == 'All Items' ||
        _selectedChip == 'Designer Handbags';
    final showDenim =
        _selectedChip == 'All Items' || _selectedChip == 'Vintage Denim';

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
                // Status strip
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: ReWearColors.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          tr.activeListingsCount(s.activeListingsCount),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ReWearColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      tr.earnedAmount(formatEuro(s.lifetimeEarnings)),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: ReWearColors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Search bar with filter button
                Container(
                  height: 50,
                  padding: const EdgeInsets.only(left: 14, right: 6),
                  decoration: BoxDecoration(
                    color: ReWearColors.surfaceLow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: ReWearColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded,
                          color: ReWearColors.outline, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: tr.discoverSearchHint,
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: ReWearColors.onSurfaceVariant,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onOpenFilter,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: ReWearColors.primary,
                          fixedSize: const Size(38, 38),
                        ),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ReWear Paris Boost hero card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: ReWearGradients.boost,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x334A0D9C),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0x2EFFFFFF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome_rounded,
                                    color: Colors.white, size: 13),
                                const SizedBox(width: 5),
                                Text(
                                  tr.boostBadge,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            tr.priorityOne,
                            style: const TextStyle(
                              color: Color(0xFFE0F2FE),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr.walletReached(formatEuro(s.lifetimeEarnings)),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr.boostDescription(s.activeListingsCount),
                        style: const TextStyle(
                          color: Color(0xD9FFFFFF),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: widget.onOpenAnalytics,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: ReWearColors.primary,
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 11),
                              elevation: 0,
                            ),
                            icon: Text(
                              tr.viewAnalytics,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            label: const Icon(Icons.arrow_forward_rounded,
                                size: 16),
                          ),
                          OutlinedButton(
                            onPressed: () => showToast(
                              context,
                              tr.boostActiveToast,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Color(0x66FFFFFF)),
                              backgroundColor: const Color(0x22FFFFFF),
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 11),
                            ),
                            child: Text(
                              tr.boostNow,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Favorite Parisian Sellers
                SectionHeader(
                  title: tr.favoriteSellersTitle,
                  subtitle: tr.favoriteSellersSubtitle,
                  actionLabel: tr.viewDirectory,
                  onAction: () => s.openBrowse(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 82,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kSellers.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, index) {
                      final seller = kSellers[index];
                      return InkWell(
                        onTap: () => s.openBrowse(),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 226,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border:
                                Border.all(color: ReWearColors.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              ClipOval(
                                child: SafeNetImage(
                                  url: seller.avatar,
                                  width: 48,
                                  height: 48,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            seller.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (index == 0) ...[
                                          const SizedBox(width: 6),
                                          const MiniTag(
                                            label: 'TOP',
                                            bg: ReWearColors.secondaryContainer,
                                            fg: ReWearColors.secondary,
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      tr.sellerPieces(
                                        seller.neighborhood,
                                        seller.activePieces,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: ReWearColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded,
                                            size: 13,
                                            color: Color(0xFFF59E0B)),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${seller.rating.toStringAsFixed(1)} (${seller.salesCount})',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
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
                    },
                  ),
                ),
                const SizedBox(height: 18),

                // Category Chips
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _CategoryChip(
                        label: tr.categoryLabel('All Items'),
                        icon: Icons.stars_rounded,
                        selected: _selectedChip == 'All Items',
                        onTap: () =>
                            setState(() => _selectedChip = 'All Items'),
                      ),
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: tr.categoryLabel('Vintage Denim'),
                        selected: _selectedChip == 'Vintage Denim',
                        onTap: () =>
                            setState(() => _selectedChip = 'Vintage Denim'),
                      ),
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: tr.categoryLabel('Designer Handbags'),
                        selected: _selectedChip == 'Designer Handbags',
                        onTap: () => setState(
                            () => _selectedChip = 'Designer Handbags'),
                      ),
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: tr.categoryLabel('Footwear'),
                        selected: _selectedChip == 'Footwear',
                        onTap: () =>
                            s.openBrowse(category: 'Footwear'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Listings Toolbar Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ReWearColors.surfaceLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ReWearColors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                tr.listingsCountLabel(s.activeListingsCount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: ReWearColors.outline,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                tr.recentlyAdded,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: ReWearColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => s.selectTab(RouteTab.profile),
                            child: Text(
                              tr.manage,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: ReWearColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              children: [
                                const Icon(Icons.tune_rounded,
                                    size: 15, color: ReWearColors.primary),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    tr.allCategoriesParisAvailable,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: ReWearColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: widget.onOpenSell,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ReWearColors.primary,
                              side: const BorderSide(
                                  color: ReWearColors.primary),
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded,
                                size: 15),
                            label: Text(
                              tr.listNewItem,
                              style: const TextStyle(
                                  fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Trending Designer Drops
                if (showDrops && designerDrops.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  SectionHeader(
                    title: tr.trendingDesignerDrops,
                    subtitle: tr.trendingDesignerDropsSubtitle,
                    countBadge: '18',
                    actionLabel: tr.seeAll,
                    onAction: () =>
                        s.openBrowse(category: 'Designer Handbags'),
                  ),
                  const SizedBox(height: 12),
                  _buildGrid(designerDrops, crossAxisCount, tr),
                ],

                // Vintage Denim Favorites
                if (showDenim && vintageDenim.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  SectionHeader(
                    title: tr.vintageDenimFavorites,
                    subtitle: tr.vintageDenimFavoritesSubtitle,
                    countBadge: '24',
                    actionLabel: tr.seeAll,
                    onAction: () => s.openBrowse(category: 'Vintage Denim'),
                  ),
                  const SizedBox(height: 12),
                  _buildGrid(vintageDenim, crossAxisCount, tr),
                ],

                const SizedBox(height: 22),
                // Hand delivery banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ReWearColors.surfaceLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ReWearColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: ReWearColors.primaryFixed,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.local_shipping_outlined,
                            color: ReWearColors.primary, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr.handDeliveryBannerTitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tr.handDeliveryBannerSubtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: ReWearColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(List<Listing> items, int crossAxisCount, AppStrings tr) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 14,
        childAspectRatio: 0.66,
      ),
      itemBuilder: (_, index) => _DiscoverCard(
        listing: items[index],
        tr: tr,
        isFavorite: widget.state.favorites.contains(items[index].id),
        onTap: () => widget.state.openListing(items[index]),
        onToggleFavorite: () {
          final added = widget.state.toggleFavorite(items[index].id);
          showToast(
            context,
            added ? tr.savedToFavorites : tr.removedFromFavorites,
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? ReWearGradients.brand : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : ReWearColors.outlineVariant,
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
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : ReWearColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverCard extends StatelessWidget {
  final Listing listing;
  final AppStrings tr;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _DiscoverCard({
    required this.listing,
    required this.tr,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
                  if (listing.badge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xEBFFFFFF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr.badgeLabel(listing.badge),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ReWearColors.primary,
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
                          size: 17,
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
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xBF1E1B33),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        listing.location,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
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
                  Text(
                    listing.brand.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: ReWearColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ReWearColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatEuro(listing.price),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: ReWearColors.onSurface,
                        ),
                      ),
                      Text(
                        listing.shortTag != null
                            ? tr.shortTagLabel(listing.shortTag)
                            : listing.size,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: ReWearColors.secondary,
                        ),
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
