import 'package:flutter/material.dart';
import 'app_state.dart';
import 'app_strings.dart';
import 'models.dart';
import 'shared_widgets.dart';
import 'theme.dart';

class AlertsScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenWallet;

  const AlertsScreen({
    required this.state,
    required this.onOpenWallet,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    final tr = s.tr;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.activityAndAlerts,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          tr.unreadUpdates(s.unreadAlertsCount),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: ReWearColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (s.unreadAlertsCount > 0)
                      TextButton(
                        onPressed: () {
                          s.markAllAlertsRead();
                          showToast(context, tr.allAlertsMarkedRead);
                        },
                        child: Text(
                          tr.markAllRead,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ReWearColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (s.alerts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 34,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ReWearColors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          size: 40,
                          color: ReWearColors.outline,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr.noAlertsTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: ReWearColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tr.noAlertsSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: ReWearColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...s.alerts.map((alert) => _AlertCard(
                        alert: alert,
                        tr: tr,
                        onTap: () {
                          s.markAlertRead(alert.id);
                          if (alert.listingId != null) {
                            s.openListingById(alert.listingId!);
                          } else if (alert.type == 'offer') {
                            s.selectTab(RouteTab.profile);
                          } else if (alert.type == 'sale') {
                            onOpenWallet();
                          }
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

class _AlertCard extends StatelessWidget {
  final AlertItem alert;
  final AppStrings tr;
  final VoidCallback onTap;

  const _AlertCard({
    required this.alert,
    required this.tr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color bg;
    Color fg;
    switch (alert.type) {
      case 'offer':
        icon = Icons.local_offer_outlined;
        bg = ReWearColors.secondaryContainer;
        fg = ReWearColors.secondary;
        break;
      case 'verified':
        icon = Icons.verified_rounded;
        bg = ReWearColors.primaryFixed;
        fg = ReWearColors.primary;
        break;
      case 'price_drop':
        icon = Icons.trending_down_rounded;
        bg = ReWearColors.tertiaryFixed;
        fg = ReWearColors.tertiary;
        break;
      case 'sale':
      case 'delivery':
        icon = Icons.check_circle_outline_rounded;
        bg = ReWearColors.successBg;
        fg = ReWearColors.success;
        break;
      default:
        icon = Icons.favorite_outline_rounded;
        bg = ReWearColors.amberBg;
        fg = ReWearColors.amber;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: alert.read ? Colors.white : ReWearColors.surfaceLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: alert.read
                  ? ReWearColors.outlineVariant
                  : const Color(0x664A0D9C),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr.alertTitle(alert),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: alert.read
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!alert.read)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: ReWearColors.secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tr.alertDescription(alert),
                      style: const TextStyle(
                        fontSize: 12,
                        color: ReWearColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr.relativeTime(alert.timestamp),
                          style: const TextStyle(
                            fontSize: 11,
                            color: ReWearColors.outline,
                          ),
                        ),
                        if (alert.actionLabel != null)
                          Text(
                            tr.alertActionLabel(alert.actionLabel)!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: ReWearColors.primary,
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
      ),
    );
  }
}
