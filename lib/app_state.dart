import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_strings.dart';
import 'firebase_service.dart';
import 'models.dart';
import 'seed_data.dart';

class AppState extends ChangeNotifier {
  static const String _storageKey = 'rewear_paris_flutter_v1';

  AppLanguage language = AppLanguage.en;
  AppStrings get tr => AppStrings(language);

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

  final FirebaseService _firebase = FirebaseService.instance;
  StreamSubscription<User?>? _authSub;
  User? currentUser;
  bool authReady = false;
  bool isSyncing = false;
  bool isSigningIn = false;
  String? authError;

  bool get isSignedIn => currentUser != null;

  AppState() {
    _load();
    _initAuthListener();
  }

  void _initAuthListener() {
    if (!_firebase.isInitialized) {
      authReady = true;
      return;
    }
    currentUser = _firebase.currentUser;
    authReady = true;
    _authSub = _firebase.authStateChanges().listen((user) {
      currentUser = user;
      authReady = true;
      authError = null;
      notifyListeners();
      if (user != null) {
        _syncFromCloud(user);
      }
    });
    if (currentUser != null) {
      _syncFromCloud(currentUser!);
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _syncCloudOp(Future<void> Function(User user) op) async {
    final user = currentUser;
    if (user == null || !_firebase.isInitialized) return;
    try {
      await op(user);
    } catch (e) {
      debugPrint('Cloud sync deferred: $e');
    }
  }

  Future<bool> signInWithGoogle() async {
    if (isSigningIn) return false;
    isSigningIn = true;
    authError = null;
    notifyListeners();
    try {
      final cred = await _firebase.signInWithGoogle();
      isSigningIn = false;
      if (cred?.user != null) {
        currentUser = cred!.user;
        notifyListeners();
        return true;
      }
      notifyListeners();
      return false;
    } catch (e) {
      isSigningIn = false;
      authError = _firebase.friendlyAuthError(e, italian: tr.isIt);
      debugPrint('Google Sign-In error: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    authError = null;
    try {
      await _firebase.signOut();
    } catch (e) {
      authError = _firebase.friendlyAuthError(e, italian: tr.isIt);
    }
    currentUser = null;
    notifyListeners();
  }

  Future<void> _syncFromCloud(User user) async {
    if (isSyncing) return;
    isSyncing = true;
    notifyListeners();
    try {
      await _firebase.ensureUserProfile(
        user,
        activeListingsCount: activeListingsCount,
        lifetimeEarnings: lifetimeEarnings,
        settings: settings,
      );

      final uid = user.uid;
      final profile = await _firebase.fetchUserProfile(uid);
      if (profile != null && profile['lifetimeEarnings'] is num) {
        lifetimeEarnings = (profile['lifetimeEarnings'] as num).toDouble();
      }

      final remoteSettings = await _firebase.fetchSettings(uid);
      if (remoteSettings != null) {
        settings = remoteSettings;
      }

      final remoteFavs = await _firebase.fetchUserFavorites(uid);
      if (remoteFavs.isNotEmpty) {
        favorites = remoteFavs;
      }

      final remoteFollows = await _firebase.fetchFollowedSellers(uid);
      if (remoteFollows.isNotEmpty) {
        followedSellers = remoteFollows;
      }

      final remoteCart = await _firebase.fetchCartIds(uid);
      if (remoteCart.isNotEmpty) {
        cartIds = remoteCart;
      }

      final remoteListings = await _firebase.fetchActiveListings();
      if (remoteListings.isNotEmpty) {
        final byId = <String, Listing>{for (final l in listings) l.id: l};
        for (final rl in remoteListings) {
          byId[rl.id] = rl;
        }
        listings = byId.values.toList();
      }

      final remoteAlerts = await _firebase.fetchAlerts(uid);
      if (remoteAlerts.isNotEmpty) {
        final byId = <String, AlertItem>{for (final a in alerts) a.id: a};
        for (final ra in remoteAlerts) {
          byId[ra.id] = ra;
        }
        alerts = byId.values.toList();
      }

      final remoteActivities = await _firebase.fetchActivities(uid);
      if (remoteActivities.isNotEmpty) {
        final byId = <String, ActivityItem>{
          for (final a in activities) a.id: a
        };
        for (final ra in remoteActivities) {
          byId[ra.id] = ra;
        }
        activities = byId.values.toList();
      }

      final remoteConvs = await _firebase.fetchConversations(uid);
      if (remoteConvs.isNotEmpty) {
        final byId = <String, Conversation>{
          for (final c in conversations) c.id: c
        };
        for (final rc in remoteConvs) {
          byId[rc.id] = rc;
        }
        conversations = byId.values.toList();
      }

      await _save();
    } catch (e) {
      debugPrint('Initial cloud sync warning: $e');
    } finally {
      isSyncing = false;
      notifyListeners();
    }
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
      if (data['language'] is String) {
        language = AppLanguage.fromCode(data['language'] as String);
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
        'language': language.code,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  void setLanguage(AppLanguage next) {
    if (language == next) return;
    language = next;
    notifyListeners();
    _save();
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
    _syncCloudOp((user) => _firebase.setFavorite(user.uid, id, added));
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
    _syncCloudOp(
      (user) => _firebase.setFollowedSeller(user.uid, sellerId, nowFollowing),
    );
    return nowFollowing;
  }

  bool addToCart(String id) {
    if (cartIds.contains(id)) return false;
    cartIds.add(id);
    notifyListeners();
    _save();
    _syncCloudOp((user) => _firebase.setCartItem(user.uid, id, true));
    return true;
  }

  void removeFromCart(String id) {
    cartIds.remove(id);
    notifyListeners();
    _save();
    _syncCloudOp((user) => _firebase.setCartItem(user.uid, id, false));
  }

  double checkout() {
    final items = cartItems;
    final total =
        items.fold<double>(0, (sum, item) => sum + item.price) + 5.0;
    final count = items.length;
    final removedIds = List<String>.from(cartIds);
    cartIds.clear();
    final alert = AlertItem(
      id: 'al-${DateTime.now().millisecondsSinceEpoch}',
      type: 'delivery',
      title: tr.orderConfirmedTitle(count),
      description: tr.orderConfirmedDesc(total.toStringAsFixed(2)),
      timestamp: 'Just now',
      read: false,
    );
    alerts.insert(0, alert);
    notifyListeners();
    _save();
    _syncCloudOp((user) async {
      await _firebase.clearCart(user.uid, removedIds);
      await _firebase.createAlert(user.uid, alert);
    });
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
    final newAlert = AlertItem(
      id: 'al-${DateTime.now().millisecondsSinceEpoch}',
      type: 'verified',
      title: tr.listedAlertTitle(title),
      description: tr.listedAlertDesc(location, price.toStringAsFixed(0)),
      timestamp: 'Just now',
      read: false,
      listingId: item.id,
      actionLabel: 'View Listing',
    );
    listings.insert(0, item);
    alerts.insert(0, newAlert);
    notifyListeners();
    _save();
    _syncCloudOp((user) async {
      await _firebase.createListing(user, item);
      await _firebase.createAlert(user.uid, newAlert);
      await _firebase.updateUserStats(
        user.uid,
        activeListingsCount: activeListingsCount,
        lifetimeEarnings: lifetimeEarnings,
      );
    });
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
    _syncCloudOp((user) async {
      await _firebase.respondActivityOffer(user.uid, activityId, decision);
      await _firebase.updateUserStats(
        user.uid,
        activeListingsCount: activeListingsCount,
        lifetimeEarnings: lifetimeEarnings,
      );
    });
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
            text: tr.firstMessageText(
              listing.sellerName,
              listing.title,
              listing.location,
            ),
            timestamp: 'Now',
          ),
        ],
      );
      conversations.insert(0, conv);
      activeConversationId = conv.id;
      _syncCloudOp((user) async {
        await _firebase.upsertConversation(user.uid, conv);
        if (conv.messages.isNotEmpty) {
          await _firebase.addMessage(user.uid, conv.id, conv.messages.first);
        }
      });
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
          : tr.sentOfferText(amount.toStringAsFixed(0), listing.title),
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
    final alert = AlertItem(
      id: 'al-${DateTime.now().millisecondsSinceEpoch}',
      type: 'offer',
      title: tr.offerSentAlertTitle(amount.toStringAsFixed(0)),
      description: tr.offerSentAlertDesc(listing.sellerName, listing.title),
      timestamp: 'Just now',
      read: false,
      listingId: listing.id,
      actionLabel: 'View Listing',
    );
    alerts.insert(0, alert);
    final activeConvId = activeConversationId;
    final targetConv = conversations.firstWhere((c) => c.id == activeConvId);
    notifyListeners();
    _save();
    _syncCloudOp((user) async {
      await _firebase.upsertConversation(user.uid, targetConv);
      await _firebase.addMessage(user.uid, targetConv.id, msg);
      await _firebase.createAlert(user.uid, alert);
    });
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
    if (id != null) {
      final matches = conversations.where((c) => c.id == id).toList();
      if (matches.isNotEmpty) {
        _syncCloudOp(
          (user) => _firebase.upsertConversation(user.uid, matches.first),
        );
      }
    }
  }

  void sendMessage(String conversationId, String text) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final msg = ChatMessage(
      id: 'm-${now.millisecondsSinceEpoch}',
      sender: 'me',
      text: text,
      timestamp: '$hh:$mm',
    );
    Conversation? updatedConv;
    conversations = conversations.map((c) {
      if (c.id != conversationId) return c;
      updatedConv = c.copyWith(
        unread: false,
        lastUpdated: 'Now',
        messages: [...c.messages, msg],
      );
      return updatedConv!;
    }).toList();
    notifyListeners();
    _save();
    if (updatedConv != null) {
      _syncCloudOp((user) async {
        await _firebase.upsertConversation(user.uid, updatedConv!);
        await _firebase.addMessage(user.uid, conversationId, msg);
      });
    }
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
    _syncCloudOp((user) async {
      await _firebase.respondMessageOffer(
        user.uid,
        conversationId,
        messageId,
        decision,
      );
      await _firebase.updateUserStats(
        user.uid,
        activeListingsCount: activeListingsCount,
        lifetimeEarnings: lifetimeEarnings,
      );
    });
  }

  void markAllAlertsRead() {
    final unreadIds =
        alerts.where((a) => !a.read).map((a) => a.id).toList();
    alerts = alerts.map((a) => a.copyWith(read: true)).toList();
    notifyListeners();
    _save();
    _syncCloudOp((user) => _firebase.markAllAlertsRead(user.uid, unreadIds));
  }

  void markAlertRead(String id) {
    alerts = alerts
        .map((a) => a.id == id ? a.copyWith(read: true) : a)
        .toList();
    notifyListeners();
    _save();
    _syncCloudOp((user) => _firebase.markAlertRead(user.uid, id));
  }

  void saveSettings(UserSettings next) {
    settings = next;
    notifyListeners();
    _save();
    _syncCloudOp((user) => _firebase.saveSettings(user.uid, next));
  }
}
