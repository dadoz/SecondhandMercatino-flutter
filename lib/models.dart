enum RouteTab { discover, browse, inbox, alerts, profile }

class Seller {
  final String id;
  final String name;
  final String neighborhood;
  final String city;
  final String avatar;
  final int activePieces;
  final double lifetimeEarnings;
  final double rating;
  final int salesCount;
  final String badge;
  final int responseRate;
  final String bio;

  const Seller({
    required this.id,
    required this.name,
    required this.neighborhood,
    required this.city,
    required this.avatar,
    required this.activePieces,
    required this.lifetimeEarnings,
    required this.rating,
    required this.salesCount,
    required this.badge,
    required this.responseRate,
    required this.bio,
  });
}

class Listing {
  final String id;
  final String title;
  final String brand;
  final String category;
  final double price;
  final double? originalPrice;
  final String size;
  final String condition;
  final String color;
  final String material;
  final String location;
  final String? distance;
  final double rating;
  final String? badge;
  final String? shortTag;
  final String image;
  final List<String> gallery;
  final String description;
  final double shippingFee;
  final String sellerId;
  final String sellerName;
  final int likes;
  final String listedAt;
  final List<String> section;
  final bool readyToShip;
  final bool handDelivery;
  final bool priceDrop;
  final bool isOwnedByUser;
  final String status;

  const Listing({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.size,
    required this.condition,
    required this.color,
    required this.material,
    required this.location,
    this.distance,
    required this.rating,
    this.badge,
    this.shortTag,
    required this.image,
    this.gallery = const [],
    required this.description,
    required this.shippingFee,
    required this.sellerId,
    required this.sellerName,
    required this.likes,
    required this.listedAt,
    required this.section,
    this.readyToShip = false,
    this.handDelivery = false,
    this.priceDrop = false,
    this.isOwnedByUser = false,
    this.status = 'active',
  });

  Listing copyWith({
    double? price,
    double? originalPrice,
    bool? priceDrop,
    String? status,
  }) {
    return Listing(
      id: id,
      title: title,
      brand: brand,
      category: category,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      size: size,
      condition: condition,
      color: color,
      material: material,
      location: location,
      distance: distance,
      rating: rating,
      badge: badge,
      shortTag: shortTag,
      image: image,
      gallery: gallery,
      description: description,
      shippingFee: shippingFee,
      sellerId: sellerId,
      sellerName: sellerName,
      likes: likes,
      listedAt: listedAt,
      section: section,
      readyToShip: readyToShip,
      handDelivery: handDelivery,
      priceDrop: priceDrop ?? this.priceDrop,
      isOwnedByUser: isOwnedByUser,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'brand': brand,
        'category': category,
        'price': price,
        'originalPrice': originalPrice,
        'size': size,
        'condition': condition,
        'color': color,
        'material': material,
        'location': location,
        'distance': distance,
        'rating': rating,
        'badge': badge,
        'shortTag': shortTag,
        'image': image,
        'gallery': gallery,
        'description': description,
        'shippingFee': shippingFee,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'likes': likes,
        'listedAt': listedAt,
        'section': section,
        'readyToShip': readyToShip,
        'handDelivery': handDelivery,
        'priceDrop': priceDrop,
        'isOwnedByUser': isOwnedByUser,
        'status': status,
      };

  factory Listing.fromJson(Map<String, dynamic> json) => Listing(
        id: json['id'] as String,
        title: json['title'] as String,
        brand: json['brand'] as String,
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
        originalPrice: json['originalPrice'] != null
            ? (json['originalPrice'] as num).toDouble()
            : null,
        size: json['size'] as String,
        condition: json['condition'] as String,
        color: json['color'] as String,
        material: json['material'] as String,
        location: json['location'] as String,
        distance: json['distance'] as String?,
        rating: (json['rating'] as num).toDouble(),
        badge: json['badge'] as String?,
        shortTag: json['shortTag'] as String?,
        image: json['image'] as String,
        gallery: (json['gallery'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        description: json['description'] as String,
        shippingFee: (json['shippingFee'] as num).toDouble(),
        sellerId: json['sellerId'] as String,
        sellerName: json['sellerName'] as String,
        likes: json['likes'] as int,
        listedAt: json['listedAt'] as String,
        section: (json['section'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        readyToShip: (json['readyToShip'] as bool?) ?? false,
        handDelivery: (json['handDelivery'] as bool?) ?? false,
        priceDrop: (json['priceDrop'] as bool?) ?? false,
        isOwnedByUser: (json['isOwnedByUser'] as bool?) ?? false,
        status: (json['status'] as String?) ?? 'active',
      );
}

class ActivityItem {
  final String id;
  final String type; // 'sold' | 'price_drop' | 'offer'
  final String title;
  final String subtitle;
  final String amountLabel;
  final String statusLabel;
  final String dateLabel;
  final String? listingId;
  final String? offerStatus; // 'pending' | 'accepted' | 'declined'
  final double? offerAmount;

  const ActivityItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    required this.statusLabel,
    required this.dateLabel,
    this.listingId,
    this.offerStatus,
    this.offerAmount,
  });

  ActivityItem copyWith({String? offerStatus}) => ActivityItem(
        id: id,
        type: type,
        title: title,
        subtitle: subtitle,
        amountLabel: amountLabel,
        statusLabel: statusLabel,
        dateLabel: dateLabel,
        listingId: listingId,
        offerStatus: offerStatus ?? this.offerStatus,
        offerAmount: offerAmount,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'amountLabel': amountLabel,
        'statusLabel': statusLabel,
        'dateLabel': dateLabel,
        'listingId': listingId,
        'offerStatus': offerStatus,
        'offerAmount': offerAmount,
      };

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        amountLabel: json['amountLabel'] as String,
        statusLabel: json['statusLabel'] as String,
        dateLabel: json['dateLabel'] as String,
        listingId: json['listingId'] as String?,
        offerStatus: json['offerStatus'] as String?,
        offerAmount: json['offerAmount'] != null
            ? (json['offerAmount'] as num).toDouble()
            : null,
      );
}

class ChatMessage {
  final String id;
  final String sender; // 'me' | 'other'
  final String text;
  final String timestamp;
  final double? offerAmount;
  final String? offerStatus; // 'pending' | 'accepted' | 'declined'

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.offerAmount,
    this.offerStatus,
  });

  ChatMessage copyWith({String? offerStatus}) => ChatMessage(
        id: id,
        sender: sender,
        text: text,
        timestamp: timestamp,
        offerAmount: offerAmount,
        offerStatus: offerStatus ?? this.offerStatus,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender,
        'text': text,
        'timestamp': timestamp,
        'offerAmount': offerAmount,
        'offerStatus': offerStatus,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        sender: json['sender'] as String,
        text: json['text'] as String,
        timestamp: json['timestamp'] as String,
        offerAmount: json['offerAmount'] != null
            ? (json['offerAmount'] as num).toDouble()
            : null,
        offerStatus: json['offerStatus'] as String?,
      );
}

class Conversation {
  final String id;
  final String participantName;
  final String participantAvatar;
  final String participantNeighborhood;
  final String listingId;
  final String listingTitle;
  final String listingImage;
  final double listingPrice;
  final bool unread;
  final String lastUpdated;
  final List<ChatMessage> messages;

  const Conversation({
    required this.id,
    required this.participantName,
    required this.participantAvatar,
    required this.participantNeighborhood,
    required this.listingId,
    required this.listingTitle,
    required this.listingImage,
    required this.listingPrice,
    required this.unread,
    required this.lastUpdated,
    required this.messages,
  });

  Conversation copyWith({
    bool? unread,
    String? lastUpdated,
    List<ChatMessage>? messages,
  }) =>
      Conversation(
        id: id,
        participantName: participantName,
        participantAvatar: participantAvatar,
        participantNeighborhood: participantNeighborhood,
        listingId: listingId,
        listingTitle: listingTitle,
        listingImage: listingImage,
        listingPrice: listingPrice,
        unread: unread ?? this.unread,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        messages: messages ?? this.messages,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'participantName': participantName,
        'participantAvatar': participantAvatar,
        'participantNeighborhood': participantNeighborhood,
        'listingId': listingId,
        'listingTitle': listingTitle,
        'listingImage': listingImage,
        'listingPrice': listingPrice,
        'unread': unread,
        'lastUpdated': lastUpdated,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        participantName: json['participantName'] as String,
        participantAvatar: json['participantAvatar'] as String,
        participantNeighborhood: json['participantNeighborhood'] as String,
        listingId: json['listingId'] as String,
        listingTitle: json['listingTitle'] as String,
        listingImage: json['listingImage'] as String,
        listingPrice: (json['listingPrice'] as num).toDouble(),
        unread: json['unread'] as bool,
        lastUpdated: json['lastUpdated'] as String,
        messages: (json['messages'] as List<dynamic>? ?? [])
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class AlertItem {
  final String id;
  final String type; // 'offer' | 'sale' | 'price_drop' | 'like' | 'delivery' | 'verified'
  final String title;
  final String description;
  final String timestamp;
  final bool read;
  final String? listingId;
  final String? actionLabel;

  const AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.read,
    this.listingId,
    this.actionLabel,
  });

  AlertItem copyWith({bool? read}) => AlertItem(
        id: id,
        type: type,
        title: title,
        description: description,
        timestamp: timestamp,
        read: read ?? this.read,
        listingId: listingId,
        actionLabel: actionLabel,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'description': description,
        'timestamp': timestamp,
        'read': read,
        'listingId': listingId,
        'actionLabel': actionLabel,
      };

  factory AlertItem.fromJson(Map<String, dynamic> json) => AlertItem(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        timestamp: json['timestamp'] as String,
        read: json['read'] as bool,
        listingId: json['listingId'] as String?,
        actionLabel: json['actionLabel'] as String?,
      );
}

class FilterState {
  final String category;
  final double maxPrice;
  final String condition;
  final String neighborhood;
  final String delivery; // 'all' | 'ready' | 'hand'

  const FilterState({
    this.category = 'All',
    this.maxPrice = 1500,
    this.condition = 'All',
    this.neighborhood = 'All Paris',
    this.delivery = 'all',
  });

  FilterState copyWith({
    String? category,
    double? maxPrice,
    String? condition,
    String? neighborhood,
    String? delivery,
  }) =>
      FilterState(
        category: category ?? this.category,
        maxPrice: maxPrice ?? this.maxPrice,
        condition: condition ?? this.condition,
        neighborhood: neighborhood ?? this.neighborhood,
        delivery: delivery ?? this.delivery,
      );
}

class UserSettings {
  final bool handDeliveryEnabled;
  final bool instantOfferAlerts;
  final bool priceDropDigest;
  final bool autoPayoutEnabled;
  final String defaultNeighborhood;

  const UserSettings({
    this.handDeliveryEnabled = true,
    this.instantOfferAlerts = true,
    this.priceDropDigest = true,
    this.autoPayoutEnabled = true,
    this.defaultNeighborhood = 'Paris 3ème · Le Marais',
  });

  UserSettings copyWith({
    bool? handDeliveryEnabled,
    bool? instantOfferAlerts,
    bool? priceDropDigest,
    bool? autoPayoutEnabled,
    String? defaultNeighborhood,
  }) =>
      UserSettings(
        handDeliveryEnabled: handDeliveryEnabled ?? this.handDeliveryEnabled,
        instantOfferAlerts: instantOfferAlerts ?? this.instantOfferAlerts,
        priceDropDigest: priceDropDigest ?? this.priceDropDigest,
        autoPayoutEnabled: autoPayoutEnabled ?? this.autoPayoutEnabled,
        defaultNeighborhood: defaultNeighborhood ?? this.defaultNeighborhood,
      );

  Map<String, dynamic> toJson() => {
        'handDeliveryEnabled': handDeliveryEnabled,
        'instantOfferAlerts': instantOfferAlerts,
        'priceDropDigest': priceDropDigest,
        'autoPayoutEnabled': autoPayoutEnabled,
        'defaultNeighborhood': defaultNeighborhood,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
        handDeliveryEnabled: (json['handDeliveryEnabled'] as bool?) ?? true,
        instantOfferAlerts: (json['instantOfferAlerts'] as bool?) ?? true,
        priceDropDigest: (json['priceDropDigest'] as bool?) ?? true,
        autoPayoutEnabled: (json['autoPayoutEnabled'] as bool?) ?? true,
        defaultNeighborhood:
            (json['defaultNeighborhood'] as String?) ?? 'Paris 3ème · Le Marais',
      );
}
