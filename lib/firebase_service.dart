import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';
import 'models.dart';

enum OperationType {
  create('create'),
  update('update'),
  delete('delete'),
  list('list'),
  get('get'),
  write('write');

  final String value;
  const OperationType(this.value);
}

enum GoogleSignInStatus { success, canceled, redirecting }

class GoogleSignInResult {
  final GoogleSignInStatus status;
  final UserCredential? credential;
  const GoogleSignInResult({required this.status, this.credential});
}

class FirestoreErrorInfo {
  final String error;
  final OperationType operationType;
  final String? path;
  final Map<String, dynamic> authInfo;

  const FirestoreErrorInfo({
    required this.error,
    required this.operationType,
    required this.path,
    required this.authInfo,
  });

  Map<String, dynamic> toJson() => {
        'error': error,
        'operationType': operationType.value,
        'path': path,
        'authInfo': authInfo,
      };
}

class FirestoreDiagnosticException implements Exception {
  final String jsonPayload;
  const FirestoreDiagnosticException(this.jsonPayload);

  @override
  String toString() => jsonPayload;
}

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  FirebaseApp? _app;
  FirebaseAuth? _auth;
  FirebaseFirestore? _db;
  bool _initialized = false;
  bool _googleInitialized = false;
  Object? startupAuthError;

  bool get isInitialized => _initialized;
  FirebaseAuth get auth {
    final a = _auth;
    if (a == null) {
      throw StateError('FirebaseAuth requested before initialize().');
    }
    return a;
  }

  FirebaseFirestore get db {
    final d = _db;
    if (d == null) {
      throw StateError('FirebaseFirestore requested before initialize().');
    }
    return d;
  }

  User? get currentUser => _initialized ? _auth?.currentUser : null;

  Stream<User?> authStateChanges() {
    if (!_initialized || _auth == null) {
      return const Stream<User?>.empty();
    }
    return _auth!.authStateChanges();
  }

  Never handleFirestoreError(
    Object error,
    OperationType operationType,
    String? path,
  ) {
    final user = _auth?.currentUser;
    final info = FirestoreErrorInfo(
      error: error.toString(),
      operationType: operationType,
      path: path,
      authInfo: {
        'userId': user?.uid,
        'email': user?.email,
        'emailVerified': user?.emailVerified,
        'isAnonymous': user?.isAnonymous,
        'tenantId': user?.tenantId,
        'providerInfo': user?.providerData
                .map((p) => {
                      'providerId': p.providerId,
                      'email': p.email,
                    })
                .toList() ??
            <Map<String, String?>>[],
      },
    );
    final payload = jsonEncode(info.toJson());
    debugPrint('Firestore Error: $payload');
    throw FirestoreDiagnosticException(payload);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _app = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _auth = FirebaseAuth.instanceFor(app: _app!);
    // CRITICAL: Always pass the explicit Enterprise firestoreDatabaseId.
    _db = FirebaseFirestore.instanceFor(
      app: _app!,
      databaseId: DefaultFirebaseOptions.firestoreDatabaseId,
    );
    _initialized = true;

    if (!kIsWeb && !_googleInitialized) {
      try {
        await GoogleSignIn.instance.initialize(
          serverClientId: DefaultFirebaseOptions.oAuthClientId,
        );
        _googleInitialized = true;
      } catch (e) {
        debugPrint('GoogleSignIn init warning: $e');
      }
    }

    if (kIsWeb) {
      // Complete any pending signInWithRedirect flow before listeners settle.
      try {
        await _auth!.getRedirectResult();
      } catch (e) {
        startupAuthError = e;
        debugPrint('Web redirect auth result warning: $e');
      }
    }

    await testConnection();
  }

  /// Startup connectivity check per Firebase integration specification.
  Future<void> testConnection() async {
    if (!_initialized || _db == null) return;
    try {
      await _db!
          .doc('test/connection')
          .get(const GetOptions(source: Source.server));
    } catch (error) {
      final msg = error.toString().toLowerCase();
      if (msg.contains('the client is offline') || msg.contains('unavailable')) {
        debugPrint('Please check your Firebase configuration.');
      }
    }
  }

  /// Human-readable error message for Google Sign-In and FirebaseAuth failures.
  String friendlyAuthError(Object error, {bool italian = false}) {
    String t(String en, String it) => italian ? it : en;
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'unauthorized-domain':
          return t(
            'Domain not authorized in Firebase Console (add dadozdadoz.github.io under Auth → Authorized domains).',
            'Dominio non autorizzato in Firebase Console (aggiungi dadozdadoz.github.io in Auth → Domini autorizzati).',
          );
        case 'operation-not-allowed':
          return t(
            'Google Sign-In is disabled in Firebase Console → Authentication → Sign-in method.',
            'L\'accesso con Google è disabilitato in Firebase Console → Authentication → Metodo di accesso.',
          );
        case 'popup-blocked':
          return t(
            'Popup was blocked by the browser. Allow popups and try again.',
            'Il popup è stato bloccato dal browser. Consenti i popup e riprova.',
          );
        case 'web-context-canceled':
        case 'redirect-cancelled-by-user':
        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
          return t('Sign-in canceled.', 'Accesso annullato.');
        case 'network-request-failed':
          return t(
            'Network error while signing in with Google.',
            'Errore di rete durante l\'accesso con Google.',
          );
        case 'invalid-credential':
        case 'account-exists-with-different-credential':
          return error.message ??
              t(
                'Invalid Google credential (${error.code}).',
                'Credenziali Google non valide (${error.code}).',
              );
        default:
          return error.message ??
              t(
                'Sign-in failed (${error.code}).',
                'Accesso non riuscito (${error.code}).',
              );
      }
    }
    if (error is GoogleSignInException) {
      final detail = (error.description ?? '').trim();
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
          return t('Sign-in canceled.', 'Accesso annullato.');
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          return detail.isNotEmpty
              ? t(
                  'Google OAuth config error: $detail',
                  'Errore configurazione Google OAuth: $detail',
                )
              : t(
                  'Android OAuth / SHA-1 mismatch. Register this APK SHA-1 in Firebase Console.',
                  'Configurazione OAuth / SHA-1 Android non corrispondente. Registra lo SHA-1 in Firebase Console.',
                );
        case GoogleSignInExceptionCode.uiUnavailable:
          return t(
            'Sign-in UI could not open on this device.',
            'Impossibile aprire la schermata di accesso su questo dispositivo.',
          );
        case GoogleSignInExceptionCode.interrupted:
          return t(
            'Google Sign-In was interrupted. Please try again.',
            'L\'accesso con Google è stato interrotto. Riprova.',
          );
        case GoogleSignInExceptionCode.userMismatch:
          return t(
            'Google account mismatch. Sign out and try again.',
            'Account Google non corrispondente. Esci e riprova.',
          );
        default:
          return detail.isNotEmpty
              ? t(
                  'Google Sign-In failed: $detail',
                  'Accesso Google non riuscito: $detail',
                )
              : t(
                  'Google Sign-In failed. Check SHA-1 fingerprint & Google provider settings.',
                  'Accesso Google non riuscito. Controlla l\'impronta SHA-1 e il provider Google.',
                );
      }
    }
    return error.toString();
  }

  /// Google Sign-In (popup with redirect fallback on Web; GoogleSignIn v7 with
  /// Firebase OAuth browser fallback on Android if SHA-1 / Credential Manager fails).
  Future<GoogleSignInResult> signInWithGoogle() async {
    final provider = GoogleAuthProvider()
      ..addScope('email')
      ..addScope('profile')
      ..setCustomParameters({'prompt': 'select_account'});

    if (kIsWeb) {
      if (!_initialized) {
        await initialize();
      }
      try {
        // Call directly without extra awaits when initialized so browsers treat it as a user gesture.
        final cred = await auth.signInWithPopup(provider);
        return GoogleSignInResult(
          status: GoogleSignInStatus.success,
          credential: cred,
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return const GoogleSignInResult(status: GoogleSignInStatus.canceled);
        }
        if (e.code == 'popup-blocked' ||
            e.code == 'operation-not-supported-in-this-environment') {
          await auth.signInWithRedirect(provider);
          return const GoogleSignInResult(
            status: GoogleSignInStatus.redirecting,
          );
        }
        rethrow;
      }
    }

    if (!_initialized) {
      await initialize();
    }

    if (!_googleInitialized) {
      try {
        await GoogleSignIn.instance.initialize(
          serverClientId: DefaultFirebaseOptions.oAuthClientId,
        );
        _googleInitialized = true;
      } catch (e) {
        debugPrint('GoogleSignIn initialize fallback triggered: $e');
      }
    }

    if (_googleInitialized) {
      try {
        final GoogleSignInAccount account =
            await GoogleSignIn.instance.authenticate(
          scopeHint: const ['email', 'profile', 'openid'],
        );
        final GoogleSignInAuthentication googleAuth = account.authentication;
        final idToken = googleAuth.idToken;
        if (idToken == null || idToken.isEmpty) {
          throw StateError('Google Sign-In did not return an ID token.');
        }
        final credential = GoogleAuthProvider.credential(idToken: idToken);
        final cred = await auth.signInWithCredential(credential);
        return GoogleSignInResult(
          status: GoogleSignInStatus.success,
          credential: cred,
        );
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return const GoogleSignInResult(status: GoogleSignInStatus.canceled);
        }
        // Fallback to Firebase's Chrome Custom Tab OAuth flow when Credential Manager
        // hits SHA-1 / clientConfigurationError (common on CI-signed APKs).
        if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
            e.code == GoogleSignInExceptionCode.providerConfigurationError ||
            e.code == GoogleSignInExceptionCode.uiUnavailable ||
            e.code == GoogleSignInExceptionCode.unknownError) {
          debugPrint('Falling back to FirebaseAuth.signInWithProvider: $e');
          return _signInWithProviderFallback(provider);
        }
        rethrow;
      }
    }

    return _signInWithProviderFallback(provider);
  }

  Future<GoogleSignInResult> _signInWithProviderFallback(
    GoogleAuthProvider provider,
  ) async {
    try {
      final cred = await auth.signInWithProvider(provider);
      return GoogleSignInResult(
        status: GoogleSignInStatus.success,
        credential: cred,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'web-context-canceled' ||
          e.code == 'redirect-cancelled-by-user' ||
          e.code == 'canceled') {
        return const GoogleSignInResult(status: GoogleSignInStatus.canceled);
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    if (!kIsWeb && _googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await auth.signOut();
  }

  // ---------------------------------------------------------------------------
  // Defensive sanitization helpers matching firebase-blueprint.json verbatim
  // ---------------------------------------------------------------------------
  String _clamp(String value, int maxLen, {String fallback = ''}) {
    final trimmed = value.trim();
    final safe = trimmed.isEmpty ? fallback : trimmed;
    if (safe.length <= maxLen) return safe;
    return safe.substring(0, maxLen);
  }

  String _sanitizeId(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '-');
    final nonEmpty = cleaned.isEmpty ? 'item' : cleaned;
    return nonEmpty.length <= 128 ? nonEmpty : nonEmpty.substring(0, 128);
  }

  String _sanitizeHandle(String raw) {
    final cleaned =
        raw.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9._\-]'), '');
    final nonEmpty = cleaned.isEmpty ? 'member' : cleaned;
    return nonEmpty.length <= 40 ? nonEmpty : nonEmpty.substring(0, 40);
  }

  // ---------------------------------------------------------------------------
  // Profile, isolated PII, and settings
  // ---------------------------------------------------------------------------
  Future<void> ensureUserProfile(
    User user, {
    required int activeListingsCount,
    required double lifetimeEarnings,
    required UserSettings settings,
  }) async {
    final uid = _sanitizeId(user.uid);
    final profilePath = 'users/$uid';
    try {
      final ref = db.doc(profilePath);
      final snap = await ref.get();
      if (!snap.exists) {
        final rawName = (user.displayName ?? '').trim();
        final displayName = _clamp(
          rawName.isNotEmpty ? rawName : 'Member',
          80,
          fallback: 'Member',
        );
        final emailPrefix = (user.email ?? 'member').split('@').first;
        final handle = _sanitizeHandle(emailPrefix);
        await ref.set({
          'uid': uid,
          'displayName': displayName,
          'handle': handle,
          'neighborhood': _clamp(
            settings.defaultNeighborhood,
            80,
            fallback: 'Paris 3ème · Le Marais',
          ),
          'avatarUrl': _clamp(user.photoURL ?? '', 1024),
          'activeListingsCount': activeListingsCount < 0 ? 0 : activeListingsCount,
          'lifetimeEarnings': lifetimeEarnings < 0 ? 0.0 : lifetimeEarnings,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      handleFirestoreError(error, OperationType.write, profilePath);
    }

    // Store email strictly in isolated private document (Pillar 6)
    final email = (user.email ?? '').trim();
    if (email.length >= 3 && email.contains('@')) {
      final privatePath = 'users/$uid/private/info';
      try {
        final ref = db.doc(privatePath);
        final snap = await ref.get();
        if (!snap.exists) {
          await ref.set({
            'uid': uid,
            'email': _clamp(email, 254),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else if (snap.data()?['email'] != email) {
          await ref.update({
            'email': _clamp(email, 254),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } catch (error) {
        handleFirestoreError(error, OperationType.write, privatePath);
      }
    }

    // Ensure settings document exists
    final settingsPath = 'users/$uid/settings/preferences';
    try {
      final ref = db.doc(settingsPath);
      final snap = await ref.get();
      if (!snap.exists) {
        await ref.set({
          'uid': uid,
          'handDeliveryEnabled': settings.handDeliveryEnabled,
          'instantOfferAlerts': settings.instantOfferAlerts,
          'priceDropDigest': settings.priceDropDigest,
          'autoPayoutEnabled': settings.autoPayoutEnabled,
          'defaultNeighborhood': _clamp(
            settings.defaultNeighborhood,
            80,
            fallback: 'Paris 3ème · Le Marais',
          ),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      handleFirestoreError(error, OperationType.write, settingsPath);
    }
  }

  Future<Map<String, dynamic>?> fetchUserProfile(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid';
    try {
      final snap = await db.doc(path).get();
      return snap.exists ? snap.data() : null;
    } catch (error) {
      handleFirestoreError(error, OperationType.get, path);
    }
  }

  Future<void> updateUserStats(
    String uid, {
    required int activeListingsCount,
    required double lifetimeEarnings,
  }) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid';
    try {
      await db.doc(path).update({
        'activeListingsCount': activeListingsCount < 0 ? 0 : activeListingsCount,
        'lifetimeEarnings': lifetimeEarnings < 0 ? 0.0 : lifetimeEarnings,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      handleFirestoreError(error, OperationType.update, path);
    }
  }

  Future<UserSettings?> fetchSettings(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/settings/preferences';
    try {
      final snap = await db.doc(path).get();
      final data = snap.data();
      if (data == null) return null;
      return UserSettings.fromJson(data);
    } catch (error) {
      handleFirestoreError(error, OperationType.get, path);
    }
  }

  Future<void> saveSettings(String uid, UserSettings settings) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/settings/preferences';
    try {
      await db.doc(path).update({
        'handDeliveryEnabled': settings.handDeliveryEnabled,
        'instantOfferAlerts': settings.instantOfferAlerts,
        'priceDropDigest': settings.priceDropDigest,
        'autoPayoutEnabled': settings.autoPayoutEnabled,
        'defaultNeighborhood': _clamp(
          settings.defaultNeighborhood,
          80,
          fallback: 'Paris 3ème · Le Marais',
        ),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      handleFirestoreError(error, OperationType.update, path);
    }
  }

  // ---------------------------------------------------------------------------
  // Marketplace listings
  // ---------------------------------------------------------------------------
  Future<List<Listing>> fetchActiveListings() async {
    const path = 'listings';
    try {
      final snap = await db
          .collection(path)
          .where('status', isEqualTo: 'active')
          .limit(50)
          .get();
      return snap.docs.map((doc) {
        final data = doc.data();
        return Listing(
          id: doc.id,
          title: (data['title'] as String?) ?? '',
          brand: (data['brand'] as String?) ?? '',
          category: (data['category'] as String?) ?? 'All',
          price: ((data['price'] as num?) ?? 0).toDouble(),
          originalPrice: (data['originalPrice'] as num?)?.toDouble(),
          size: (data['size'] as String?) ?? '',
          condition: (data['condition'] as String?) ?? '',
          color: (data['color'] as String?) ?? 'Archive',
          material: (data['material'] as String?) ?? 'Authenticated',
          location: (data['location'] as String?) ?? 'Paris',
          distance: data['distance'] as String?,
          rating: ((data['rating'] as num?) ?? 5.0).toDouble(),
          badge: data['badge'] as String?,
          shortTag: data['shortTag'] as String?,
          image: (data['image'] as String?) ?? '',
          gallery: (data['gallery'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
          description: (data['description'] as String?) ?? '',
          shippingFee: ((data['shippingFee'] as num?) ?? 4.9).toDouble(),
          sellerId: (data['sellerId'] as String?) ?? '',
          sellerName: (data['sellerName'] as String?) ?? '',
          likes: ((data['likes'] as num?) ?? 0).toInt(),
          listedAt: (data['listedAt'] as String?) ?? 'Recently',
          section: (data['section'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
          readyToShip: (data['readyToShip'] as bool?) ?? false,
          handDelivery: (data['handDelivery'] as bool?) ?? false,
          priceDrop: (data['priceDrop'] as bool?) ?? false,
          isOwnedByUser: (data['ownerId'] == currentUser?.uid),
          status: (data['status'] as String?) ?? 'active',
        );
      }).toList();
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> createListing(User user, Listing listing) async {
    final safeId = _sanitizeId(listing.id);
    final safeUid = _sanitizeId(user.uid);
    final path = 'listings/$safeId';
    try {
      final gallery = listing.gallery
          .take(8)
          .map((u) => _clamp(u, 1024))
          .where((u) => u.isNotEmpty)
          .toList();
      final section = listing.section
          .take(6)
          .map((s) => _clamp(s, 40))
          .where((s) => s.isNotEmpty)
          .toList();
      final payload = <String, dynamic>{
        'id': safeId,
        'ownerId': safeUid,
        'title': _clamp(listing.title, 120, fallback: 'Vintage Piece'),
        'brand': _clamp(listing.brand, 80, fallback: 'Archive'),
        'category': _clamp(listing.category, 60, fallback: 'Vintage Denim'),
        'price': listing.price <= 0 ? 1.0 : listing.price,
        'size': _clamp(listing.size, 40, fallback: 'One Size'),
        'condition': _clamp(listing.condition, 40, fallback: 'Very Good'),
        'color': _clamp(listing.color, 40, fallback: 'Archive'),
        'material': _clamp(listing.material, 60, fallback: 'Authenticated'),
        'location': _clamp(listing.location, 80, fallback: 'Paris'),
        'rating': listing.rating.clamp(0.0, 5.0),
        'image': _clamp(listing.image, 1024, fallback: 'https://example.com'),
        'gallery': gallery,
        'description': _clamp(
          listing.description,
          2000,
          fallback: 'Curated Parisian piece.',
        ),
        'shippingFee': listing.shippingFee.clamp(0.0, 500.0),
        'sellerId': _sanitizeId(listing.sellerId),
        'sellerName': _clamp(listing.sellerName, 80, fallback: 'Member'),
        'likes': listing.likes < 0 ? 0 : listing.likes,
        'listedAt': _clamp(listing.listedAt, 40, fallback: 'Just now'),
        'section': section,
        'readyToShip': listing.readyToShip,
        'handDelivery': listing.handDelivery,
        'priceDrop': listing.priceDrop,
        'isOwnedByUser': listing.isOwnedByUser,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (listing.originalPrice != null && listing.originalPrice! >= 0) {
        payload['originalPrice'] = listing.originalPrice;
      }
      if (listing.distance != null && listing.distance!.isNotEmpty) {
        payload['distance'] = _clamp(listing.distance!, 40);
      }
      if (listing.badge != null && listing.badge!.isNotEmpty) {
        payload['badge'] = _clamp(listing.badge!, 40);
      }
      if (listing.shortTag != null && listing.shortTag!.isNotEmpty) {
        payload['shortTag'] = _clamp(listing.shortTag!, 40);
      }
      await db.doc(path).set(payload);
    } catch (error) {
      handleFirestoreError(error, OperationType.create, path);
    }
  }

  // ---------------------------------------------------------------------------
  // Favorites, followed sellers, and shopping cart
  // ---------------------------------------------------------------------------
  Future<Set<String>> fetchUserFavorites(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/favorites';
    try {
      final snap = await db
          .collection(path)
          .where('userId', isEqualTo: safeUid)
          .limit(100)
          .get();
      return snap.docs.map((d) => d.id).toSet();
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> setFavorite(String uid, String listingId, bool added) async {
    final safeUid = _sanitizeId(uid);
    final safeListingId = _sanitizeId(listingId);
    final path = 'users/$safeUid/favorites/$safeListingId';
    try {
      if (added) {
        await db.doc(path).set({
          'userId': safeUid,
          'listingId': safeListingId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await db.doc(path).delete();
      }
    } catch (error) {
      handleFirestoreError(
        error,
        added ? OperationType.create : OperationType.delete,
        path,
      );
    }
  }

  Future<Set<String>> fetchFollowedSellers(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/followedSellers';
    try {
      final snap = await db
          .collection(path)
          .where('userId', isEqualTo: safeUid)
          .limit(100)
          .get();
      return snap.docs.map((d) => d.id).toSet();
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> setFollowedSeller(
    String uid,
    String sellerId,
    bool following,
  ) async {
    final safeUid = _sanitizeId(uid);
    final safeSellerId = _sanitizeId(sellerId);
    final path = 'users/$safeUid/followedSellers/$safeSellerId';
    try {
      if (following) {
        await db.doc(path).set({
          'userId': safeUid,
          'sellerId': safeSellerId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await db.doc(path).delete();
      }
    } catch (error) {
      handleFirestoreError(
        error,
        following ? OperationType.create : OperationType.delete,
        path,
      );
    }
  }

  Future<List<String>> fetchCartIds(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/cart';
    try {
      final snap = await db
          .collection(path)
          .where('userId', isEqualTo: safeUid)
          .limit(50)
          .get();
      return snap.docs.map((d) => d.id).toList();
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> setCartItem(String uid, String listingId, bool added) async {
    final safeUid = _sanitizeId(uid);
    final safeListingId = _sanitizeId(listingId);
    final path = 'users/$safeUid/cart/$safeListingId';
    try {
      if (added) {
        await db.doc(path).set({
          'userId': safeUid,
          'listingId': safeListingId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await db.doc(path).delete();
      }
    } catch (error) {
      handleFirestoreError(
        error,
        added ? OperationType.create : OperationType.delete,
        path,
      );
    }
  }

  Future<void> clearCart(String uid, List<String> listingIds) async {
    if (listingIds.isEmpty) return;
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/cart';
    try {
      final batch = db.batch();
      for (final rawId in listingIds.take(50)) {
        final safeId = _sanitizeId(rawId);
        batch.delete(db.doc('$path/$safeId'));
      }
      await batch.commit();
    } catch (error) {
      handleFirestoreError(error, OperationType.delete, path);
    }
  }

  // ---------------------------------------------------------------------------
  // Alerts & Activities
  // ---------------------------------------------------------------------------
  Future<List<AlertItem>> fetchAlerts(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/alerts';
    try {
      final snap = await db
          .collection(path)
          .where('userId', isEqualTo: safeUid)
          .limit(50)
          .get();
      return snap.docs.map((d) => AlertItem.fromJson(d.data())).toList();
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> createAlert(String uid, AlertItem alert) async {
    final safeUid = _sanitizeId(uid);
    final safeId = _sanitizeId(alert.id);
    final path = 'users/$safeUid/alerts/$safeId';
    try {
      final payload = <String, dynamic>{
        'id': safeId,
        'userId': safeUid,
        'type': alert.type,
        'title': _clamp(alert.title, 140, fallback: 'Alert'),
        'description': _clamp(alert.description, 500, fallback: 'Update'),
        'timestamp': _clamp(alert.timestamp, 40, fallback: 'Just now'),
        'read': alert.read,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (alert.listingId != null && alert.listingId!.isNotEmpty) {
        payload['listingId'] = _sanitizeId(alert.listingId!);
      }
      if (alert.actionLabel != null && alert.actionLabel!.isNotEmpty) {
        payload['actionLabel'] = _clamp(alert.actionLabel!, 40);
      }
      await db.doc(path).set(payload);
    } catch (error) {
      handleFirestoreError(error, OperationType.create, path);
    }
  }

  Future<void> markAlertRead(String uid, String alertId) async {
    final safeUid = _sanitizeId(uid);
    final safeId = _sanitizeId(alertId);
    final path = 'users/$safeUid/alerts/$safeId';
    try {
      await db.doc(path).update({
        'read': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      handleFirestoreError(error, OperationType.update, path);
    }
  }

  Future<void> markAllAlertsRead(String uid, List<String> unreadIds) async {
    if (unreadIds.isEmpty) return;
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/alerts';
    try {
      final batch = db.batch();
      for (final rawId in unreadIds.take(50)) {
        final safeId = _sanitizeId(rawId);
        batch.update(db.doc('$path/$safeId'), {
          'read': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (error) {
      handleFirestoreError(error, OperationType.update, path);
    }
  }

  Future<List<ActivityItem>> fetchActivities(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/activities';
    try {
      final snap = await db
          .collection(path)
          .where('userId', isEqualTo: safeUid)
          .limit(50)
          .get();
      return snap.docs.map((d) => ActivityItem.fromJson(d.data())).toList();
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> respondActivityOffer(
    String uid,
    String activityId,
    String decision,
  ) async {
    if (decision != 'accepted' && decision != 'declined') return;
    final safeUid = _sanitizeId(uid);
    final safeId = _sanitizeId(activityId);
    final path = 'users/$safeUid/activities/$safeId';
    try {
      await db.doc(path).update({
        'offerStatus': decision,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      handleFirestoreError(error, OperationType.update, path);
    }
  }

  // ---------------------------------------------------------------------------
  // Conversations & messages subcollection
  // ---------------------------------------------------------------------------
  Future<List<Conversation>> fetchConversations(String uid) async {
    final safeUid = _sanitizeId(uid);
    final path = 'users/$safeUid/conversations';
    try {
      final snap = await db
          .collection(path)
          .where('userId', isEqualTo: safeUid)
          .limit(30)
          .get();
      final results = <Conversation>[];
      for (final doc in snap.docs) {
        final data = doc.data();
        final msgPath = '$path/${doc.id}/messages';
        final msgSnap = await db
            .collection(msgPath)
            .where('userId', isEqualTo: safeUid)
            .where('conversationId', isEqualTo: doc.id)
            .limit(50)
            .get();
        final messages = msgSnap.docs
            .map((m) => ChatMessage.fromJson(m.data()))
            .toList();
        results.add(Conversation(
          id: doc.id,
          participantName: (data['participantName'] as String?) ?? '',
          participantAvatar: (data['participantAvatar'] as String?) ?? '',
          participantNeighborhood:
              (data['participantNeighborhood'] as String?) ?? 'Paris',
          listingId: (data['listingId'] as String?) ?? '',
          listingTitle: (data['listingTitle'] as String?) ?? '',
          listingImage: (data['listingImage'] as String?) ?? '',
          listingPrice: ((data['listingPrice'] as num?) ?? 0).toDouble(),
          unread: (data['unread'] as bool?) ?? false,
          lastUpdated: (data['lastUpdated'] as String?) ?? 'Now',
          messages: messages,
        ));
      }
      return results;
    } catch (error) {
      handleFirestoreError(error, OperationType.list, path);
    }
  }

  Future<void> upsertConversation(String uid, Conversation conv) async {
    final safeUid = _sanitizeId(uid);
    final safeId = _sanitizeId(conv.id);
    final path = 'users/$safeUid/conversations/$safeId';
    try {
      final ref = db.doc(path);
      final snap = await ref.get();
      if (!snap.exists) {
        await ref.set({
          'id': safeId,
          'userId': safeUid,
          'participantName':
              _clamp(conv.participantName, 80, fallback: 'Seller'),
          'participantAvatar': _clamp(conv.participantAvatar, 1024),
          'participantNeighborhood':
              _clamp(conv.participantNeighborhood, 80, fallback: 'Paris'),
          'listingId': _sanitizeId(conv.listingId),
          'listingTitle': _clamp(conv.listingTitle, 120, fallback: 'Listing'),
          'listingImage': _clamp(conv.listingImage, 1024),
          'listingPrice': conv.listingPrice < 0 ? 0.0 : conv.listingPrice,
          'unread': conv.unread,
          'lastUpdated': _clamp(conv.lastUpdated, 40, fallback: 'Now'),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.update({
          'unread': conv.unread,
          'lastUpdated': _clamp(conv.lastUpdated, 40, fallback: 'Now'),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      handleFirestoreError(error, OperationType.write, path);
    }
  }

  Future<void> addMessage(
    String uid,
    String conversationId,
    ChatMessage message,
  ) async {
    final safeUid = _sanitizeId(uid);
    final safeConvId = _sanitizeId(conversationId);
    final safeMsgId = _sanitizeId(message.id);
    final path = 'users/$safeUid/conversations/$safeConvId/messages/$safeMsgId';
    try {
      final payload = <String, dynamic>{
        'id': safeMsgId,
        'userId': safeUid,
        'conversationId': safeConvId,
        'sender': message.sender == 'other' ? 'other' : 'me',
        'text': _clamp(message.text, 1000, fallback: '...'),
        'timestamp': _clamp(message.timestamp, 40, fallback: 'Now'),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (message.offerAmount != null && message.offerAmount! >= 0) {
        payload['offerAmount'] = message.offerAmount;
      }
      if (message.offerStatus != null &&
          const {'pending', 'accepted', 'declined'}
              .contains(message.offerStatus)) {
        payload['offerStatus'] = message.offerStatus;
      }
      await db.doc(path).set(payload);
    } catch (error) {
      handleFirestoreError(error, OperationType.create, path);
    }
  }

  Future<void> respondMessageOffer(
    String uid,
    String conversationId,
    String messageId,
    String decision,
  ) async {
    if (decision != 'accepted' && decision != 'declined') return;
    final safeUid = _sanitizeId(uid);
    final safeConvId = _sanitizeId(conversationId);
    final safeMsgId = _sanitizeId(messageId);
    final path = 'users/$safeUid/conversations/$safeConvId/messages/$safeMsgId';
    try {
      await db.doc(path).update({
        'offerStatus': decision,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      handleFirestoreError(error, OperationType.update, path);
    }
  }
}
