import 'package:flutter/material.dart';
import 'alerts_screen.dart';
import 'app_state.dart';
import 'app_strings.dart';
import 'browse_screen.dart';
import 'discover_screen.dart';
import 'firebase_service.dart';
import 'inbox_screen.dart';
import 'listing_detail_screen.dart';
import 'modals.dart';
import 'models.dart';
import 'profile_screen.dart';
import 'shared_widgets.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await FirebaseService.instance.initialize();
  } catch (e) {
    debugPrint('Firebase startup warning: $e');
  }
  runApp(const ReWearApp());
}

class ReWearApp extends StatefulWidget {
  const ReWearApp();

  @override
  State<ReWearApp> createState() => _ReWearAppState();
}

class _ReWearAppState extends State<ReWearApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecondHand Mercatino',
      debugShowCheckedModeBanner: false,
      theme: buildReWearTheme(),
      home: ReWearShell(state: _state),
    );
  }
}

class ReWearShell extends StatelessWidget {
  final AppState state;

  const ReWearShell({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (ctx, _) {
        final tr = state.tr;
        final detail = state.selectedListing;
        final isDetailOpen = detail != null;
        final isWide = MediaQuery.of(ctx).size.width >= 768;

        Widget body;
        if (detail != null) {
          body = ListingDetailScreen(
            state: state,
            listing: detail,
            onOpenOffer: () => openOfferSheet(ctx, state, detail),
            onOpenCart: () => openCartSheet(ctx, state),
          );
        } else {
          switch (state.activeTab) {
            case RouteTab.discover:
              body = DiscoverScreen(
                state: state,
                onOpenSell: () => openSellSheet(ctx, state),
                onOpenFilter: () => openFilterSheet(ctx, state),
                onOpenAnalytics: () => openAnalyticsSheet(ctx, state),
              );
              break;
            case RouteTab.browse:
              body = BrowseScreen(
                state: state,
                onOpenFilter: () => openFilterSheet(ctx, state),
                onOpenCart: () => openCartSheet(ctx, state),
                onOpenSell: () => openSellSheet(ctx, state),
                onOpenWallet: () => openWalletSheet(ctx, state),
              );
              break;
            case RouteTab.inbox:
              body = InboxScreen(state: state);
              break;
            case RouteTab.alerts:
              body = AlertsScreen(
                state: state,
                onOpenWallet: () => openWalletSheet(ctx, state),
              );
              break;
            case RouteTab.profile:
              body = ProfileScreen(
                state: state,
                onOpenSell: () => openSellSheet(ctx, state),
                onOpenWallet: () => openWalletSheet(ctx, state),
                onOpenQR: () => openQRSheet(ctx, state),
                onOpenSettings: () => openSettingsSheet(ctx, state),
                onOpenAnalytics: () => openAnalyticsSheet(ctx, state),
                onOpenCounterOffer: (l) => openOfferSheet(ctx, state, l),
              );
              break;
          }
        }

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xF5FFFFFF),
                border: Border(
                  bottom: BorderSide(color: ReWearColors.outlineVariant),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          if (isDetailOpen)
                            IconButton(
                              onPressed: state.closeListing,
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                          InkWell(
                            onTap: () => state.selectTab(RouteTab.discover),
                            child: isWide
                                ? const GradientText(
                                    'SecondHand Mercatino',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  )
                                : const Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      GradientText(
                                        'SecondHand',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          height: 1.0,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      GradientText(
                                        'Mercatino',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          height: 1.05,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          if (!isWide)
                            Expanded(
                              child: Center(
                                child: Text(
                                  isDetailOpen
                                      ? tr.productDetails
                                      : tr.tabTitle(state.activeTab),
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            const Spacer(),
                            ...RouteTab.values.map((tab) {
                              final active =
                                  !isDetailOpen && state.activeTab == tab;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: InkWell(
                                  onTap: () => state.selectTab(tab),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 6),
                                    child: Text(
                                      tr.tabTitle(tab),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: active
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: active
                                            ? ReWearColors.primary
                                            : ReWearColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const Spacer(),
                          ],
                          if (isDetailOpen)
                            IconButton(
                              onPressed: () => showToast(
                                ctx,
                                tr.shareLinkCopied,
                              ),
                              icon: const Icon(Icons.share_outlined, size: 20),
                            ),
                          Tooltip(
                            message: tr.switchLanguageTooltip,
                            child: InkWell(
                              onTap: () => state.setLanguage(
                                state.language == AppLanguage.en
                                    ? AppLanguage.it
                                    : AppLanguage.en,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(
                                  color: ReWearColors.surfaceLow,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: ReWearColors.outlineVariant,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'EN',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight:
                                            state.language == AppLanguage.en
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                        color: state.language == AppLanguage.en
                                            ? ReWearColors.primary
                                            : ReWearColors.outline,
                                      ),
                                    ),
                                    const Text(
                                      ' / ',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: ReWearColors.outline,
                                      ),
                                    ),
                                    Text(
                                      'IT',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight:
                                            state.language == AppLanguage.it
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                        color: state.language == AppLanguage.it
                                            ? ReWearColors.primary
                                            : ReWearColors.outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                onPressed: () => openCartSheet(ctx, state),
                                icon: const Icon(Icons.shopping_bag_outlined,
                                    size: 22),
                              ),
                              if (state.cartItems.isNotEmpty)
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Container(
                                    width: 17,
                                    height: 17,
                                    decoration: const BoxDecoration(
                                      color: ReWearColors.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${state.cartItems.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (isWide) ...[
                            const SizedBox(width: 6),
                            GradientPillButton(
                              label: tr.sellButton,
                              icon: Icons.add_rounded,
                              fontSize: 13,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              onTap: () => openSellSheet(ctx, state),
                            ),
                            const SizedBox(width: 8),
                          ],
                          InkWell(
                            onTap: () => state.selectTab(RouteTab.profile),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: ReWearColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person_outline_rounded,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: body,
          floatingActionButton: !isWide && !isDetailOpen && state.activeTab != RouteTab.inbox
              ? GradientPillButton(
                  label: tr.sellButton,
                  icon: Icons.add_rounded,
                  fontSize: 13.5,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  onTap: () => openSellSheet(ctx, state),
                )
              : null,
          bottomNavigationBar: !isWide && !isDetailOpen
              ? _BottomBar(state: state)
              : null,
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  final AppState state;
  const _BottomBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final tr = state.tr;
    final items = [
      (RouteTab.discover, tr.tabTitle(RouteTab.discover), Icons.explore_outlined, Icons.explore_rounded, 0),
      (RouteTab.browse, tr.tabTitle(RouteTab.browse), Icons.grid_view_outlined, Icons.grid_view_rounded, 0),
      (RouteTab.inbox, tr.tabTitle(RouteTab.inbox), Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, state.unreadInboxCount),
      (RouteTab.alerts, tr.tabTitle(RouteTab.alerts), Icons.notifications_outlined, Icons.notifications_rounded, state.unreadAlertsCount),
      (RouteTab.profile, tr.tabTitle(RouteTab.profile), Icons.person_outline_rounded, Icons.person_rounded, 0),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: ReWearColors.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: items.map((entry) {
              final tab = entry.$1;
              final label = entry.$2;
              final active = state.activeTab == tab;
              final badge = entry.$5;
              return Expanded(
                child: InkWell(
                  onTap: () => state.selectTab(tab),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            active ? entry.$4 : entry.$3,
                            size: 22,
                            color: active
                                ? ReWearColors.primary
                                : ReWearColors.onSurfaceVariant,
                          ),
                          if (badge > 0)
                            Positioned(
                              top: -4,
                              right: -8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 1),
                                decoration: const BoxDecoration(
                                  color: ReWearColors.secondary,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(999)),
                                ),
                                child: Text(
                                  '$badge',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              active ? FontWeight.w800 : FontWeight.w500,
                          color: active
                              ? ReWearColors.primary
                              : ReWearColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
