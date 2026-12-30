import 'package:flutter/material.dart';
import 'app_state.dart';
import 'models.dart';
import 'seed_data.dart';
import 'shared_widgets.dart';
import 'theme.dart';

class ListingDetailScreen extends StatefulWidget {
  final AppState state;
  final Listing listing;
  final VoidCallback onOpenOffer;
  final VoidCallback onOpenCart;

  const ListingDetailScreen({
    required this.state,
    required this.listing,
    required this.onOpenOffer,
    required this.onOpenCart,
  });

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  int _activeImage = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tr = s.tr;
    final item = widget.listing;
    final gallery = item.gallery.isNotEmpty ? item.gallery : [item.image];
    final isFav = s.favorites.contains(item.id);
    final isFollowing = s.followedSellers.contains(item.sellerId);
    final related = s.listings
        .where((l) => l.id != item.id && l.category == item.category)
        .take(4)
        .toList();

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 108),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image gallery
                    AspectRatio(
                      aspectRatio: 4 / 5,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PageView.builder(
                            itemCount: gallery.length,
                            onPageChanged: (i) =>
                                setState(() => _activeImage = i),
                            itemBuilder: (_, i) =>
                                SafeNetImage(url: gallery[i]),
                          ),
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: ReWearColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr.badgeLabel(item.badge ?? 'Verified')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: InkWell(
                              onTap: () {
                                final added = s.toggleFavorite(item.id);
                                showToast(
                                  context,
                                  added
                                      ? tr.savedToFavorites
                                      : tr.removedFromFavorites,
                                );
                              },
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: Color(0xF0FFFFFF),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 21,
                                  color: isFav
                                      ? ReWearColors.secondary
                                      : ReWearColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                          if (gallery.length > 1)
                            Positioned(
                              bottom: 14,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(gallery.length, (i) {
                                  final active = i == _activeImage;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    width: active ? 22 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? ReWearColors.secondary
                                          : const Color(0xB3FFFFFF),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  );
                                }),
                              ),
                            ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Kicker + views pill
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.brand} · ${item.location}'.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: ReWearColors.primary,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              MiniTag(
                                label: tr.viewedToday,
                                bg: ReWearColors.secondaryContainer,
                                fg: ReWearColors.secondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                formatEuro(item.price, decimals: true),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: ReWearColors.onSurface,
                                ),
                              ),
                              if (item.originalPrice != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  formatEuro(item.originalPrice!,
                                      decimals: true),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: ReWearColors.outline,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                              const Spacer(),
                              MiniTag(
                                label: tr.sizeBadge(item.size),
                                bg: ReWearColors.primaryFixed,
                                fg: ReWearColors.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Seller Studio Card
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: ReWearColors.surfaceLow,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: ReWearColors.outlineVariant),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    ClipOval(
                                      child: SafeNetImage(
                                        url: kCamilleStudioAvatar,
                                        width: 46,
                                        height: 46,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.sellerName,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            tr.verifiedStudio(item.location),
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: ReWearColors
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    isFollowing
                                        ? OutlinedButton(
                                            onPressed: () {
                                              s.toggleFollowSeller(
                                                  item.sellerId);
                                              showToast(
                                                context,
                                                tr.unfollowedToast(
                                                    item.sellerName),
                                              );
                                            },
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  ReWearColors.primary,
                                              side: const BorderSide(
                                                  color: ReWearColors.primary),
                                              shape: const StadiumBorder(),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 8),
                                            ),
                                            child: Text(tr.following,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w700)),
                                          )
                                        : GradientPillButton(
                                            label: tr.follow,
                                            fontSize: 12,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 8),
                                            onTap: () {
                                              s.toggleFollowSeller(
                                                  item.sellerId);
                                              showToast(
                                                context,
                                                tr.followingToast(
                                                    item.sellerName),
                                              );
                                            },
                                          ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: StatTile(
                                          value: '42', label: tr.closetStat),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: StatTile(
                                          value: '€1,450',
                                          label: tr.lifetimeStat),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: StatTile(
                                          value: '4.9',
                                          label: tr.ratingStat58,
                                          showStar: true),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 2x2 Specifications
                          Text(
                            tr.itemSpecifications,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _SpecCard(
                                    label: tr.brandLabel, value: item.brand),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SpecCard(
                                    label: tr.materialLabel,
                                    value: item.material),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _SpecCard(
                                    label: tr.conditionUpperLabel,
                                    value: tr.conditionLabel(item.condition)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SpecCard(
                                    label: tr.colorLabel, value: item.color),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: ReWearColors.surfaceLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: ReWearColors.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: ReWearColors.primaryFixed,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                      Icons.local_shipping_outlined,
                                      size: 20,
                                      color: ReWearColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr.shippingTitle,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        tr.shippingSubtitle(
                                          item.shippingFee.toStringAsFixed(2),
                                          item.location,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: ReWearColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Description & Fit Notes
                          Text(
                            tr.descriptionHeading,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: ReWearColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _FitCheck(text: tr.checkAuthenticated),
                          const SizedBox(height: 6),
                          _FitCheck(text: tr.checkPackaged),
                          const SizedBox(height: 6),
                          _FitCheck(text: tr.checkInspection),

                          if (related.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            SectionHeader(
                              title: tr.moreInParis(item.category),
                              actionLabel: tr.seeAll,
                              onAction: () =>
                                  s.openBrowse(category: item.category),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 196,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: related.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (_, idx) {
                                  final r = related[idx];
                                  return InkWell(
                                    onTap: () => s.openListing(r),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      width: 144,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                            color: ReWearColors.outlineVariant),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                              child: SafeNetImage(
                                                  url: r.image,
                                                  width: double.infinity)),
                                          Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  r.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  formatEuro(r.price),
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: ReWearColors.primary,
                                                  ),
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
                          ],

                          const SizedBox(height: 20),
                          // ReWear Circular Protection banner
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: ReWearGradients.hubPastel,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: ReWearColors.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified_user_rounded,
                                    color: ReWearColors.primary, size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr.protectionTitle,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: ReWearColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        tr.protectionBody,
                                        style: const TextStyle(
                                          fontSize: 11.5,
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
                  ],
                ),
              ),
            ),
          ],
        ),

        // Sticky bottom checkout bar
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFAFFFFFF),
              border: Border(
                top: BorderSide(color: ReWearColors.outlineVariant),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => s.messageSeller(item),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: ReWearColors.surfaceLow,
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: ReWearColors.outlineVariant),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded,
                              color: ReWearColors.primary, size: 21),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: widget.onOpenOffer,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ReWearColors.primary,
                            side: const BorderSide(
                                color: ReWearColors.primary, width: 1.5),
                            shape: const StadiumBorder(),
                            minimumSize: const Size(0, 48),
                          ),
                          child: Text(
                            tr.makeOffer,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: GradientPillButton(
                          label: tr.buyNowPrice(
                              formatEuro(item.price, decimals: true)),
                          fontSize: 13.5,
                          expand: true,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          onTap: () {
                            final added = s.addToCart(item.id);
                            if (added) {
                              showToast(context, tr.addedToBag(item.title));
                            }
                            widget.onOpenCart();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpecCard extends StatelessWidget {
  final String label;
  final String value;
  const _SpecCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ReWearColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ReWearColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: ReWearColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FitCheck extends StatelessWidget {
  final String text;
  const _FitCheck({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded,
            size: 17, color: ReWearColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: ReWearColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
