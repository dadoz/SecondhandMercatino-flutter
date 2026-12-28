import 'package:flutter/material.dart';
import 'app_state.dart';
import 'models.dart';
import 'seed_data.dart';
import 'shared_widgets.dart';
import 'theme.dart';

void openSellSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SellSheet(state: state),
  );
}

void openOfferSheet(BuildContext context, AppState state, Listing listing) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _OfferSheet(state: state, listing: listing),
  );
}

void openCartSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CartSheet(state: state),
  );
}

void openFilterSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FilterSheet(state: state),
  );
}

void openAnalyticsSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SheetShell(
      title: 'Shop Analytics',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                    value: formatEuro(state.lifetimeEarnings),
                    label: 'LIFETIME'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    value: '${state.activeListingsCount}', label: 'ACTIVE'),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: StatTile(value: '99%', label: 'RESPONSE'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Monthly Revenue (EUR)',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: kMonthlyEarnings.map((entry) {
                final amount = entry['amount'] as double;
                final ratio = (amount / 440.0).clamp(0.15, 1.0);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '€${amount.toInt()}',
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ReWearColors.primary),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 105 * ratio,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          gradient: ReWearGradients.brand,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        entry['label'] as String,
                        style: const TextStyle(
                            fontSize: 11, color: ReWearColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    ),
  );
}

void openWalletSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _SheetShell(
      title: 'Paris Wardrobe Payouts',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: ReWearGradients.payouts,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AVAILABLE FOR TRANSFER',
                  style: TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '€780.00',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lifetime earned: ${formatEuro(state.lifetimeEarnings)} · BNP Paribas •••• 4821',
                  style: const TextStyle(
                    color: Color(0xD9FFFFFF),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GradientPillButton(
            label: 'Transfer €780.00 via SEPA',
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () {
              Navigator.pop(ctx);
              showToast(
                context,
                'Transfer of €780.00 initiated to BNP Paribas •••• 4821',
              );
            },
          ),
        ],
      ),
    ),
  );
}

void openQRSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _SheetShell(
      title: 'Share Closet QR',
      child: Column(
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: ReWearColors.surfaceLow,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: ReWearColors.outlineVariant),
            ),
            child: const Icon(Icons.qr_code_2_rounded,
                size: 132, color: ReWearColors.primary),
          ),
          const SizedBox(height: 12),
          const Text(
            'rewear.paris/@clara',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: ReWearColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          GradientPillButton(
            label: 'Copy Closet Link',
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 13),
            onTap: () {
              Navigator.pop(ctx);
              showToast(context, 'Share link copied to clipboard');
            },
          ),
        ],
      ),
    ),
  );
}

void openSettingsSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SettingsSheet(state: state),
  );
}

class _SheetShell extends StatelessWidget {
  final String title;
  final Widget child;
  const _SheetShell({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: ReWearColors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _SellSheet extends StatefulWidget {
  final AppState state;
  const _SellSheet({required this.state});

  @override
  State<_SellSheet> createState() => _SellSheetState();
}

class _SellSheetState extends State<_SellSheet> {
  final _titleCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '95');
  final _sizeCtrl = TextEditingController(text: 'Size 38');
  final _descCtrl = TextEditingController();
  String _category = 'Vintage Denim';
  String _condition = 'Very Good';
  String _location = 'Paris 3ème';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _sizeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'List a New Piece (Vendre)',
      child: Column(
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Title',
              hintText: 'e.g. Vintage Levi’s 501 Jeans',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _brandCtrl,
                  decoration: const InputDecoration(labelText: 'Brand'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (€)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: kCategories
                      .where((c) => c != 'All')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _category = v ?? _category),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _sizeCtrl,
                  decoration: const InputDecoration(labelText: 'Size'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _location,
            decoration: const InputDecoration(labelText: 'Paris Neighborhood'),
            items: kParisNeighborhoods
                .where((n) => n != 'All Paris')
                .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                .toList(),
            onChanged: (v) => setState(() => _location = v ?? _location),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 16),
          GradientPillButton(
            label: 'Publish to ReWear Paris',
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () {
              final title = _titleCtrl.text.trim();
              if (title.isEmpty) {
                showToast(context, 'Please enter a listing title');
                return;
              }
              final price = double.tryParse(_priceCtrl.text.trim()) ?? 85;
              widget.state.createListing(
                title: title,
                brand: _brandCtrl.text.trim().isEmpty
                    ? 'Vintage Archive'
                    : _brandCtrl.text.trim(),
                category: _category,
                price: price,
                size: _sizeCtrl.text.trim().isEmpty
                    ? 'One Size'
                    : _sizeCtrl.text.trim(),
                condition: _condition,
                location: _location,
                description: _descCtrl.text.trim().isEmpty
                    ? 'Authenticated Parisian piece ready for shipping or hand delivery.'
                    : _descCtrl.text.trim(),
                image: kSeedListings.first.image,
              );
              Navigator.pop(context);
              showToast(context, '$title published to ReWear Paris');
            },
          ),
        ],
      ),
    );
  }
}

class _OfferSheet extends StatefulWidget {
  final AppState state;
  final Listing listing;
  const _OfferSheet({required this.state, required this.listing});

  @override
  State<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<_OfferSheet> {
  late final TextEditingController _amountCtrl;
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(
      text: (widget.listing.price * 0.9).round().toString(),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Make an Offer',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.listing.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          Text(
            'Listed at ${formatEuro(widget.listing.price)}',
            style: const TextStyle(
                fontSize: 12, color: ReWearColors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Your offer (€)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Message (optional)',
              hintText: 'Available for Le Marais pickup...',
            ),
          ),
          const SizedBox(height: 16),
          GradientPillButton(
            label: 'Send Offer',
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () {
              final amt = double.tryParse(_amountCtrl.text.trim()) ??
                  widget.listing.price * 0.9;
              widget.state
                  .submitOffer(widget.listing, amt, _noteCtrl.text.trim());
              Navigator.pop(context);
              showToast(context,
                  'Offer of ${formatEuro(amt)} sent to ${widget.listing.sellerName}');
            },
          ),
        ],
      ),
    );
  }
}

class _CartSheet extends StatelessWidget {
  final AppState state;
  const _CartSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (ctx, _) {
        final items = state.cartItems;
        final subtotal =
            items.fold<double>(0, (sum, i) => sum + i.price);
        final total = items.isEmpty ? 0.0 : subtotal + 5.0;

        return _SheetShell(
          title: 'Shopping Bag (${items.length})',
          child: items.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      'Your Paris shopping bag is empty.',
                      style: TextStyle(color: ReWearColors.onSurfaceVariant),
                    ),
                  ),
                )
              : Column(
                  children: [
                    ...items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              SafeNetImage(
                                url: item.image,
                                width: 52,
                                height: 52,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      formatEuro(item.price),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: ReWearColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => state.removeFromCart(item.id),
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: ReWearColors.error),
                              ),
                            ],
                          ),
                        )),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total (incl. €5 shipping)',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          formatEuro(total, decimals: true),
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GradientPillButton(
                      label: 'Checkout · ${formatEuro(total, decimals: true)}',
                      expand: true,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      onTap: () {
                        final paid = state.checkout();
                        Navigator.pop(ctx);
                        showToast(
                          context,
                          'Order confirmed for ${formatEuro(paid, decimals: true)}',
                        );
                      },
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _FilterSheet extends StatefulWidget {
  final AppState state;
  const _FilterSheet({required this.state});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _category;
  late String _neighborhood;
  late double _maxPrice;

  @override
  void initState() {
    super.initState();
    _category = widget.state.filters.category;
    _neighborhood = widget.state.filters.neighborhood;
    _maxPrice = widget.state.filters.maxPrice;
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Filter Paris Listings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: kCategories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _neighborhood,
            decoration: const InputDecoration(labelText: 'Neighborhood'),
            items: kParisNeighborhoods
                .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                .toList(),
            onChanged: (v) =>
                setState(() => _neighborhood = v ?? _neighborhood),
          ),
          const SizedBox(height: 14),
          Text(
            'Max price: ${formatEuro(_maxPrice)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          Slider(
            value: _maxPrice,
            min: 50,
            max: 1500,
            divisions: 29,
            activeColor: ReWearColors.primary,
            onChanged: (v) => setState(() => _maxPrice = v),
          ),
          const SizedBox(height: 10),
          GradientPillButton(
            label: 'Apply Filters',
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () {
              widget.state.updateFilters(
                widget.state.filters.copyWith(
                  category: _category,
                  neighborhood: _neighborhood,
                  maxPrice: _maxPrice,
                ),
              );
              Navigator.pop(context);
              showToast(context, 'Filters applied');
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsSheet extends StatefulWidget {
  final AppState state;
  const _SettingsSheet({required this.state});

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late UserSettings _local;

  @override
  void initState() {
    super.initState();
    _local = widget.state.settings;
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Closet Preferences',
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Paris Hand Delivery'),
            value: _local.handDeliveryEnabled,
            activeColor: ReWearColors.primary,
            onChanged: (v) =>
                setState(() => _local = _local.copyWith(handDeliveryEnabled: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Instant Offer Alerts'),
            value: _local.instantOfferAlerts,
            activeColor: ReWearColors.primary,
            onChanged: (v) =>
                setState(() => _local = _local.copyWith(instantOfferAlerts: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Price Drop Digest'),
            value: _local.priceDropDigest,
            activeColor: ReWearColors.primary,
            onChanged: (v) =>
                setState(() => _local = _local.copyWith(priceDropDigest: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Auto SEPA Payouts'),
            value: _local.autoPayoutEnabled,
            activeColor: ReWearColors.primary,
            onChanged: (v) =>
                setState(() => _local = _local.copyWith(autoPayoutEnabled: v)),
          ),
          const SizedBox(height: 12),
          GradientPillButton(
            label: 'Save Preferences',
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () {
              widget.state.saveSettings(_local);
              Navigator.pop(context);
              showToast(context, 'Closet preferences saved');
            },
          ),
        ],
      ),
    );
  }
}
