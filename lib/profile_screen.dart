import 'package:flutter/material.dart';
import 'app_state.dart';
import 'app_strings.dart';
import 'firebase_service.dart';
import 'models.dart';
import 'shared_widgets.dart';
import 'theme.dart';

class ProfileScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenSell;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenQR;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAnalytics;
  final void Function(Listing listing) onOpenCounterOffer;

  const ProfileScreen({
    required this.state,
    required this.onOpenSell,
    required this.onOpenWallet,
    required this.onOpenQR,
    required this.onOpenSettings,
    required this.onOpenAnalytics,
    required this.onOpenCounterOffer,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    final tr = s.tr;
    final wardrobe = s.wardrobe;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Real user / Guest gradient profile card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: ReWearGradients.brand,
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
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: const BoxDecoration(
                              color: Color(0x88FFFFFF),
                              shape: BoxShape.circle,
                            ),
                            child: s.profileAvatarUrl.isNotEmpty
                                ? ClipOval(
                                    child: SafeNetImage(
                                      url: s.profileAvatarUrl,
                                      width: 58,
                                      height: 58,
                                    ),
                                  )
                                : const CircleAvatar(
                                    radius: 29,
                                    backgroundColor: Color(0x33FFFFFF),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        s.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    MiniTag(
                                      label: s.isSignedIn
                                          ? tr.verifiedMemberBadge
                                          : tr.guestBadge,
                                      bg: Colors.white,
                                      fg: ReWearColors.primary,
                                    ),
                                  ],
                                ),
                                Text(
                                  s.profileSubtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xD9FFFFFF),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _HeaderCircleBtn(
                              icon: Icons.qr_code_2_rounded, onTap: onOpenQR),
                          const SizedBox(width: 6),
                          _HeaderCircleBtn(
                            icon: Icons.share_outlined,
                            onTap: () => showToast(
                              context,
                              tr.profileLinkCopied(s.shareProfileUrl),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _HeaderCircleBtn(
                              icon: Icons.settings_outlined,
                              onTap: onOpenSettings),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: StatTile(
                              value: '${s.activeListingsCount}',
                              label: tr.wardrobeStat,
                              lightOnDark: true,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: StatTile(
                              value: '${s.salesCount}',
                              label: tr.salesStat,
                              lightOnDark: true,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: StatTile(
                              value: s.salesCount > 0 ? '5.0' : '—',
                              label: tr.reviewsStat,
                              showStar: s.salesCount > 0,
                              lightOnDark: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Cloud Sync / Google Sign-In card
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: ReWearColors.surfaceLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ReWearColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: s.isSignedIn
                              ? ReWearColors.successBg
                              : ReWearColors.primaryFixed,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          s.isSignedIn
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_outlined,
                          size: 19,
                          color: s.isSignedIn
                              ? ReWearColors.success
                              : ReWearColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.isSignedIn
                                  ? tr.syncedWithFirebase
                                  : tr.cloudSync,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: ReWearColors.onSurface,
                              ),
                            ),
                            Text(
                              s.isSignedIn
                                  ? (s.isSyncing
                                      ? tr.refreshingCloset
                                      : tr.backedUpSubtitle)
                                  : (s.authError ?? tr.signInPrompt),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: (!s.isSignedIn && s.authError != null)
                                    ? ReWearColors.error
                                    : ReWearColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (s.isSignedIn)
                        OutlinedButton(
                          onPressed: () async {
                            await s.signOut();
                            if (context.mounted) {
                              showToast(context, tr.signedOutToast);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ReWearColors.primary,
                            side: const BorderSide(
                                color: ReWearColors.outlineVariant),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          child: Text(
                            tr.signOut,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        GradientPillButton(
                          label: s.isSigningIn ? tr.signingIn : 'Google',
                          icon: Icons.login_rounded,
                          fontSize: 12,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 8),
                          onTap: () async {
                            final status = await s.signInWithGoogle();
                            if (!context.mounted) return;
                            if (status == GoogleSignInStatus.success) {
                              showToast(context, tr.signedInToast);
                            } else if (status ==
                                GoogleSignInStatus.redirecting) {
                              showToast(context, tr.signInRedirectingToast);
                            } else {
                              showToast(
                                context,
                                s.authError ?? tr.signInCanceledToast,
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Shop Overview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          tr.shopOverview,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        MiniTag(
                          label: s.isSignedIn ? tr.liveSync : tr.localOnlyBadge,
                          bg: s.isSignedIn
                              ? ReWearColors.successBg
                              : ReWearColors.primaryFixed,
                          fg: s.isSignedIn
                              ? ReWearColors.success
                              : ReWearColors.primary,
                        ),
                      ],
                    ),
                    Text(
                      tr.currentMonth,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ReWearColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Revenue Generated card
                InkWell(
                  onTap: onOpenAnalytics,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ReWearColors.surfaceLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ReWearColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr.revenueGenerated,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ReWearColors.onSurfaceVariant,
                              ),
                            ),
                            MiniTag(
                              label: tr.growthThisMonth,
                              bg: ReWearColors.successBg,
                              fg: ReWearColors.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatEuro(s.lifetimeEarnings, decimals: true),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 9,
                            width: double.infinity,
                            color: ReWearColors.outlineVariant,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: (s.lifetimeEarnings / 1000)
                                  .clamp(0.0, 1.0)
                                  .toDouble(),
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: ReWearGradients.revenueBar,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 2 mini stat cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border:
                              Border.all(color: ReWearColors.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr.activePieces,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ReWearColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${s.activeListingsCount}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr.syncedParis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: ReWearColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border:
                              Border.all(color: ReWearColors.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr.responseRate,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ReWearColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.salesCount > 0 ? '99%' : '—',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            MiniTag(
                              label: tr.expressBadge,
                              bg: ReWearColors.secondaryContainer,
                              fg: ReWearColors.secondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Paris Wardrobe Payouts banner
                InkWell(
                  onTap: onOpenWallet,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: ReWearGradients.payouts,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded,
                            color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr.parisPayouts,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                tr.payoutsBannerSub(
                                  formatEuro(
                                    s.lifetimeEarnings,
                                    decimals: true,
                                  ),
                                ),
                                style: const TextStyle(
                                  color: Color(0xD9FFFFFF),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Active Wardrobe
                SectionHeader(
                  title: tr.activeWardrobe,
                  countBadge: tr.onlineCount(wardrobe.length),
                  actionLabel: tr.history,
                  onAction: onOpenSell,
                ),
                const SizedBox(height: 10),
                if (wardrobe.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: ReWearColors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.checkroom_outlined,
                          size: 36,
                          color: ReWearColors.outline,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr.noWardrobeTitle,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: ReWearColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr.noWardrobeSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: ReWearColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ...wardrobe.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => s.openListing(item),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border:
                                Border.all(color: ReWearColors.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              Stack(
                                children: [
                                  SafeNetImage(
                                    url: item.image,
                                    width: 68,
                                    height: 68,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  Positioned(
                                    bottom: 4,
                                    left: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xD9141224),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        tr.badgeLabel(item.badge ?? 'Active'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${item.size} · ${tr.conditionLabel(item.condition)}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: ReWearColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.favorite_rounded,
                                            size: 13,
                                            color: ReWearColors.secondary),
                                        const SizedBox(width: 3),
                                        Text(
                                          tr.likesAndViews(
                                            item.likes,
                                            item.likes * 4 + 18,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color:
                                                ReWearColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                formatEuro(item.price),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: ReWearColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )),
                const SizedBox(height: 18),

                // Recent Activity
                SectionHeader(
                  title: tr.recentActivity,
                  subtitle: tr.last24h,
                ),
                const SizedBox(height: 10),
                if (s.activities.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: ReWearColors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 34,
                          color: ReWearColors.outline,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr.noActivityTitle,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: ReWearColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr.noActivitySubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: ReWearColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ...s.activities.map((act) => _ActivityCard(
                      activity: act,
                      tr: tr,
                      onAccept: () {
                        s.respondProfileOffer(act.id, 'accepted');
                        showToast(
                          context,
                          tr.offerAcceptedEarnings('€160'),
                        );
                      },
                      onDecline: () {
                        s.respondProfileOffer(act.id, 'declined');
                        showToast(context, tr.offerDeclinedToast);
                      },
                      onCounter: () {
                        final base = s.listings.firstWhere(
                          (l) => l.title.toLowerCase().contains('celine'),
                          orElse: () => s.listings.first,
                        );
                        onOpenCounterOffer(
                          Listing(
                            id: base.id,
                            title: act.subtitle,
                            brand: 'Miu Miu',
                            category: 'Footwear',
                            price: 195,
                            size: 'Size 38',
                            condition: 'Very Good',
                            color: 'Black',
                            material: 'Leather',
                            location: 'Paris',
                            rating: 5.0,
                            image: base.image,
                            description: base.description,
                            shippingFee: 5.0,
                            sellerId: base.sellerId,
                            sellerName: base.sellerName,
                            likes: base.likes,
                            listedAt: base.listedAt,
                            section: base.section,
                          ),
                        );
                      },
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0x2EFFFFFF),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final ActivityItem activity;
  final AppStrings tr;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onCounter;

  const _ActivityCard({
    required this.activity,
    required this.tr,
    required this.onAccept,
    required this.onDecline,
    required this.onCounter,
  });

  @override
  Widget build(BuildContext context) {
    final isOffer = activity.type == 'offer';
    final isPending = isOffer && activity.offerStatus == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOffer ? ReWearColors.surfaceLow : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOffer
              ? const Color(0x66C81D60)
              : ReWearColors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: activity.type == 'sold'
                      ? ReWearColors.successBg
                      : activity.type == 'price_drop'
                          ? ReWearColors.primaryFixed
                          : ReWearColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  activity.type == 'sold'
                      ? Icons.check_circle_outline_rounded
                      : activity.type == 'price_drop'
                          ? Icons.trending_down_rounded
                          : Icons.local_offer_rounded,
                  size: 18,
                  color: activity.type == 'sold'
                      ? ReWearColors.success
                      : activity.type == 'price_drop'
                          ? ReWearColors.primary
                          : ReWearColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.activityTitle(activity),
                      style: TextStyle(
                        fontSize: isOffer ? 11 : 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: isOffer ? 0.5 : 0,
                        color: isOffer
                            ? ReWearColors.secondary
                            : ReWearColors.onSurface,
                      ),
                    ),
                    Text(
                      tr.activitySubtitle(activity),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ReWearColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    tr.activityAmount(activity),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: ReWearColors.primary,
                    ),
                  ),
                  Text(
                    tr.relativeTime(activity.dateLabel),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: ReWearColors.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ReWearColors.error,
                      side: const BorderSide(color: ReWearColors.error),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(tr.decline,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCounter,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ReWearColors.primary,
                      side: const BorderSide(color: ReWearColors.primary),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(tr.counterOffer,
                        style: const TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GradientPillButton(
                    label: tr.accept,
                    fontSize: 12,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    onTap: onAccept,
                  ),
                ),
              ],
            ),
          ] else if (isOffer && activity.offerStatus != null) ...[
            const SizedBox(height: 8),
            MiniTag(
              label: activity.offerStatus == 'accepted'
                  ? tr.offerAcceptedTag
                  : tr.offerDeclinedTag,
              bg: activity.offerStatus == 'accepted'
                  ? ReWearColors.successBg
                  : ReWearColors.errorContainer,
              fg: activity.offerStatus == 'accepted'
                  ? ReWearColors.success
                  : ReWearColors.error,
            ),
          ],
        ],
      ),
    );
  }
}
