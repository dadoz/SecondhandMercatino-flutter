import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'seed_data.dart';

class AppState extends ChangeNotifier {
  static const String _storageKey = 'rewear_paris_flutter_v1';

  RouteTab activeTab = RouteTab.discover;
  String? selectedListingId;
  List<Listing> listings = List<Listing>.from(kSeedListings);
  Set<String> favorites = {'celine-classic-box', 'browse-jacquemus-chiquito'};
  Set<String> followedSellers = {};
  List<String> cartIds = ['browse-levis-501', 'browse-prada-05'];
  List<ActivityItem> activities = List<ActivityItem>.from(kSeedActivities);
  List<Conversation> conversations = List<Conversation>.from(kSeedConversations);
  String? activeConversationId = kSeedConversations.first.id;
  List<AlertItem> alerts = List<AlertItem>.from(kSeedAlerts);
  double lifetimeEarnings = 1450;
  UserSettings settings = const UserSettings();
  FilterState filters = const FilterState();

  AppState() {
    _load();
  }

  List<Listing> get wardrobe =>
      listings.where((l) => l.isOwnedByUser).toList();

  int get activeListingsCount {
    final value = 42 + (wardrobe.length - 3);
    return value < 0 ? 0 : value;
  }

  Listing? get selectedListing {
    if (selectedListingId == null) return null;
    for (final l in listings) {
      if (l.id == selectedListingId) return l;
    }
    return null;
  }

  List<Listing> get cartItems {
    final result = <Listing>[];
    for (final id in cartIds) {
      for (final l in listings) {
        if (l.id == id) {
          result.add(l);
          break;
        }
      }
    }
    return result;
  }

  int get unreadInboxCount => conversations.where((c) => c.unread).length;
  int get unreadAlertsCount => alerts.where((a) => !a.read).length;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (data['listings'] is List) {
        final loaded = (data['listings'] as List)
            .map((e) => Listing.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) listings = loaded;
      }
      if (data['favorites'] is List) {
        favorites = (data['favorites'] as List).cast<String>().toSet();
      }
      if (data['followedSellers'] is List) {
        followedSellers =
            (data['followedSellers'] as List).cast<String>().toSet();
      }
      if (data['cartIds'] is List) {
        cartIds = (data['cartIds'] as List).cast<String>().toList();
      }
      if (data['activities'] is List) {
        activities = (data['activities'] as List)
            .map((e) => ActivityItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['conversations'] is List) {
        conversations = (data['conversations'] as List)
            .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['alerts'] is List) {
        alerts = (data['alerts'] as List)
            .map((e) => AlertItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['lifetimeEarnings'] is num) {
        lifetimeEarnings = (data['lifetimeEarnings'] as num).toDouble();
      }
      if (data['settings'] is Map<String, dynamic>) {
        settings =
            UserSettings.fromJson(data['settings'] as Map<String, dynamic>);
      }
      notifyListeners();
    } catch (_) {
      // Fall back to seed data on storage errors.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'listings': listings.map((l) => l.toJson()).toList(),
        'favorites': favorites.toList(),
        'followedSellers': followedSellers.toList(),
        'cartIds': cartIds,
        'activities': activities.map((a) => a.toJson()).toList(),
        'conversations': conversations.map((c) => c.toJson()).toList(),
        'alerts': alerts.map((a) => a.toJson()).toList(),
        'lifetimeEarnings': lifetimeEarnings,
        'settings': settings.toJson(),
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  void selectTab(RouteTab tab) {
    selectedListingId = null;
    activeTab = tab;
    notifyListeners();
  }

  void openListing(Listing listing) {
    selectedListingId = listing.id;
    notifyListeners();
  }

  void openListingById(String id) {
    selectedListingId = id;
    notifyListeners();
  }

  void closeListing() {
    selectedListingId = null;
    notifyListeners();
  }

  void openBrowse({String? category}) {
    selectedListingId = null;
    filters = category != null
        ? filters.copyWith(category: category)
        : const FilterState();
    activeTab = RouteTab.browse;
    notifyListeners();
  }

  void updateFilters(FilterState next) {
    filters = next;
    notifyListeners();
  }

  bool toggleFavorite(String id) {
    final added = !favorites.contains(id);
    if (added) {
      favorites.add(id);
    } else {
      favorites.remove(id);
    }
    notifyListeners();
    _save();
    return added;
  }

  bool toggleFollowSeller(String sellerId) {
    final nowFollowing = !followedSellers.contains(sellerId);
    if (nowFollowing) {
      followedSellers.add(sellerId);
    } else {
      followedSellers.remove(sellerId);
    }
    notifyListeners();
    _save();
    return nowFollowing;
  }

  bool addToCart(String id) {
    if (cartIds.contains(id)) return false;
    cartIds.add(id);
    notifyListeners();
    _save();
    return true;
  }

  void removeFromCart(String id) {
    cartIds.remove(id);
    notifyListeners();
    _save();
  }

  double checkout() {
    final items = cartItems;
    final total =
        items.fold<double>(0, (sum, item) => sum + item.price) + 5.0;
    final count = items.length;
    cartIds.clear();
    alerts.insert(
      0,
      AlertItem(
        id: 'al-${DateTime.now().millisecondsSinceEpoch}',
        type: 'delivery',
        title: 'Order confirmed ($count ${count == 1 ? 'piece' : 'pieces'})',
        description:
            'Total paid €${total.toStringAsFixed(2)} including flat-rate Paris shipping.',
        timestamp: 'Just now',
        read: false,
      ),
    );
    notifyListeners();
    _save();
    return total;
  }

  void createListing({
    required String title,
    required String brand,
    required String category,
    required double price,
    required String size,
    required String condition,
    required String location,
    required String description,
    required String image,
  }) {
    final item = Listing(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      brand: brand,
      category: category,
      price: price,
      size: size,
      condition: condition,
      color: 'Archive',
      material: 'Authenticated',
      location: location,
      rating: 5.0,
      badge: 'Verified',
      shortTag: category == 'Designer Handbags' ? 'Luxe' : 'Denim',
      image: image,
      description: description,
      shippingFee: 4.9,
      sellerId: 'clara',
      sellerName: 'Clara',
      likes: 0,
      listedAt: 'Just now',
      section: [
        'wardrobe',
        'browse',
        category == 'Designer Handbags' ? 'designer_drop' : 'vintage_denim',
      ],
      readyToShip: true,
      handDelivery: true,
      isOwnedByUser: true,
    );
    listings.insert(0, item);
    alerts.insert(
      0,
      AlertItem(
        id: 'al-${DateTime.now().millisecondsSinceEpoch}',
        type: 'verified',
        title: 'Listed: $title',
        description: 'Published in $location for €${price.toStringAsFixed(0)}.',
        timestamp: 'Just now',
        read: false,
        listingId: item.id,
        actionLabel: 'View Listing',
      ),
    );
    notifyListeners();
    _save();
  }

  void respondProfileOffer(String activityId, String decision) {
    activities = activities.map((act) {
      if (act.id != activityId) return act;
      if (decision == 'accepted' && act.offerAmount != null) {
        lifetimeEarnings += act.offerAmount!;
      }
      return act.copyWith(offerStatus: decision);
    }).toList();
    notifyListeners();
    _save();
  }

  void messageSeller(Listing listing) {
    final existing = conversations
        .where((c) => c.listingId == listing.id)
        .toList();
    if (existing.isNotEmpty) {
      activeConversationId = existing.first.id;
    } else {
      final seller = kSellers.firstWhere(
        (s) => s.id == listing.sellerId,
        orElse: () => kSellers.first,
      );
      final conv = Conversation(
        id: 'conv-${DateTime.now().millisecondsSinceEpoch}',
        participantName: listing.sellerName,
        participantAvatar: seller.avatar,
        participantNeighborhood: listing.location,
        listingId: listing.id,
        listingTitle: listing.title,
        listingImage: listing.image,
        listingPrice: listing.price,
        unread: false,
        lastUpdated: 'Now',
        messages: [
          ChatMessage(
            id: 'm-${DateTime.now().millisecondsSinceEpoch}',
            sender: 'me',
            text:
                'Bonjour ${listing.sellerName}, is the ${listing.title} still available in ${listing.location}?',
            timestamp: 'Now',
          ),
        ],
      );
      conversations.insert(0, conv);
      activeConversationId = conv.id;
    }
    selectedListingId = null;
    activeTab = RouteTab.inbox;
    notifyListeners();
    _save();
  }

  void submitOffer(Listing listing, double amount, String note) {
    final msg = ChatMessage(
      id: 'm-${DateTime.now().millisecondsSinceEpoch}',
      sender: 'me',
      text: note.isNotEmpty
          ? note
          : 'Sent an offer of €${amount.toStringAsFixed(0)} for ${listing.title}.',
      timestamp: 'Now',
      offerAmount: amount,
      offerStatus: 'pending',
    );
    final idx = conversations.indexWhere((c) => c.listingId == listing.id);
    if (idx != -1) {
      final conv = conversations[idx];
      conversations[idx] = conv.copyWith(
        lastUpdated: 'Now',
        messages: [...conv.messages, msg],
      );
      activeConversationId = conv.id;
    } else {
      final seller = kSellers.firstWhere(
        (s) => s.id == listing.sellerId,
        orElse: () => kSellers.first,
      );
      final conv = Conversation(
        id: 'conv-${DateTime.now().millisecondsSinceEpoch}',
        participantName: listing.sellerName,
        participantAvatar: seller.avatar,
        participantNeighborhood: listing.location,
        listingId: listing.id,
        listingTitle: listing.title,
        listingImage: listing.image,
        listingPrice: listing.price,
        unread: false,
        lastUpdated: 'Now',
        messages: [msg],
      );
      conversations.insert(0, conv);
      activeConversationId = conv.id;
    }
    alerts.insert(
      0,
      AlertItem(
        id: 'al-${DateTime.now().millisecondsSinceEpoch}',
        type: 'offer',
        title: 'Offer sent: €${amount.toStringAsFixed(0)}',
        description:
            'Waiting for ${listing.sellerName} to reply on ${listing.title}.',
        timestamp: 'Just now',
        read: false,
        listingId: listing.id,
        actionLabel: 'View Listing',
      ),
    );
    notifyListeners();
    _save();
  }

  void selectConversation(String? id) {
    activeConversationId = id;
    if (id != null) {
      conversations = conversations
          .map((c) => c.id == id ? c.copyWith(unread: false) : c)
          .toList();
    }
    notifyListeners();
    _save();
  }

  void sendMessage(String conversationId, String text) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    conversations = conversations.map((c) {
      if (c.id != conversationId) return c;
      return c.copyWith(
        unread: false,
        lastUpdated: 'Now',
        messages: [
          ...c.messages,
          ChatMessage(
            id: 'm-${now.millisecondsSinceEpoch}',
            sender: 'me',
            text: text,
            timestamp: '$hh:$mm',
          ),
        ],
      );
    }).toList();
    notifyListeners();
    _save();
  }

  void respondMessageOffer(
    String conversationId,
    String messageId,
    String decision,
  ) {
    conversations = conversations.map((c) {
      if (c.id != conversationId) return c;
      return c.copyWith(
        messages: c.messages.map((m) {
          if (m.id != messageId) return m;
          if (decision == 'accepted' && m.offerAmount != null) {
            lifetimeEarnings += m.offerAmount!;
          }
          return m.copyWith(offerStatus: decision);
        }).toList(),
      );
    }).toList();
    notifyListeners();
    _save();
  }

  void markAllAlertsRead() {
    alerts = alerts.map((a) => a.copyWith(read: true)).toList();
    notifyListeners();
    _save();
  }

  void markAlertRead(String id) {
    alerts = alerts
        .map((a) => a.id == id ? a.copyWith(read: true) : a)
        .toList();
    notifyListeners();
    _save();
  }

  void saveSettings(UserSettings next) {
    settings = next;
    notifyListeners();
    _save();
  }
}
