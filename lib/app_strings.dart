import 'models.dart';

enum AppLanguage {
  en('en', 'English', 'EN'),
  it('it', 'Italiano', 'IT');

  final String code;
  final String label;
  final String shortCode;
  const AppLanguage(this.code, this.label, this.shortCode);

  static AppLanguage fromCode(String? raw) {
    if (raw == 'it') return AppLanguage.it;
    return AppLanguage.en;
  }
}

const String kAppVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '1.0.1+2',
);
const String kBuildNumber = String.fromEnvironment(
  'BUILD_NUMBER',
  defaultValue: '2',
);
const String kBuildTimestamp = String.fromEnvironment(
  'BUILD_TIMESTAMP',
  defaultValue: '2026-12-30 15:12 UTC',
);

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  bool get isIt => lang == AppLanguage.it;
  String _t(String en, String it) => isIt ? it : en;

  String get appVersionLabel => _t('Version', 'Versione');

  // Navigation & App Shell
  String tabTitle(RouteTab tab) {
    switch (tab) {
      case RouteTab.discover:
        return _t('Discover', 'Scopri');
      case RouteTab.browse:
        return _t('Browse', 'Esplora');
      case RouteTab.inbox:
        return _t('Inbox', 'Messaggi');
      case RouteTab.alerts:
        return _t('Alerts', 'Avvisi');
      case RouteTab.profile:
        return _t('Profile', 'Profilo');
    }
  }

  String get productDetails => _t('Product Details', 'Dettagli prodotto');
  String get sellButton => _t('Sell', 'Vendi');
  String get shareLinkCopied =>
      _t('Share link copied to clipboard', 'Link copiato negli appunti');
  String get languageLabel => _t('Language', 'Lingua');
  String get switchLanguageTooltip =>
      _t('Switch language to Italian', 'Passa la lingua all\'inglese');

  // Shared
  String get savedToFavorites =>
      _t('Saved to favorites', 'Salvato nei preferiti');
  String get removedFromFavorites =>
      _t('Removed from favorites', 'Rimosso dai preferiti');
  String get seeAll => _t('See all', 'Vedi tutto');
  String addedToBag(String title) =>
      _t('Added $title to your bag', '$title aggiunto alla borsa');

  // Categories, Conditions, Neighborhoods, Sort & Badges
  String categoryLabel(String key) {
    switch (key) {
      case 'All':
        return _t('All', 'Tutti');
      case 'All Items':
        return _t('All Items', 'Tutti i capi');
      case 'All Listings':
        return _t('All Listings', 'Tutti gli annunci');
      case 'Vintage Denim':
        return _t('Vintage Denim', 'Denim Vintage');
      case 'Designer Handbags':
        return _t('Designer Handbags', 'Borse Firmate');
      case 'Footwear':
        return _t('Footwear', 'Calzature');
      case 'Outerwear':
        return _t('Outerwear', 'Capispalla');
      case 'Jewelry':
        return _t('Jewelry', 'Gioielli');
      default:
        return key;
    }
  }

  String shortTagLabel(String? tag) {
    if (tag == null) return '';
    switch (tag) {
      case 'Vintage Denim':
        return _t('Vintage Denim', 'Denim Vintage');
      case 'Designer Handbags':
        return _t('Designer Handbags', 'Borse Firmate');
      case 'Footwear':
        return _t('Footwear', 'Calzature');
      case 'Outerwear':
        return _t('Outerwear', 'Capispalla');
      case 'Jewelry':
        return _t('Jewelry', 'Gioielli');
      case 'Handbag':
        return _t('Handbag', 'Borsa');
      case 'Verified':
        return _t('Verified', 'Verificato');
      case 'Authentic':
        return _t('Authentic', 'Autentico');
      case 'Auth.':
        return _t('Auth.', 'Aut.');
      case 'Box & Dustbag':
        return _t('Box & Dustbag', 'Scatola e Dustbag');
      case 'Med Wash':
        return _t('Med Wash', 'Lavaggio medio');
      case 'Hot':
        return _t('Hot', 'Tendenza');
      case 'Archive':
        return _t('Archive', 'Archivio');
      case 'Luxe':
        return _t('Luxe', 'Lusso');
      default:
        return tag;
    }
  }

  String conditionLabel(String value) {
    switch (value) {
      case 'Excellent Vintage':
        return _t('Excellent Vintage', 'Vintage eccellente');
      case 'Mint Condition':
      case 'Mint Cond.':
        return _t(value, 'Come nuovo');
      case 'Very Good':
        return _t('Very Good', 'Ottime condizioni');
      case 'Pristine':
        return _t('Pristine', 'Impeccabile');
      case 'Good Condition':
      case 'Good':
        return _t(value, 'Buone condizioni');
      case 'Unworn':
        return _t('Unworn', 'Mai indossato');
      case 'Like New':
        return _t('Like New', 'Pari al nuovo');
      case 'Pre-loved':
        return _t('Pre-loved', 'Usato curato');
      case 'Archival':
        return _t('Archival', 'D\'archivio');
      case 'Distressed':
        return _t('Distressed', 'Effetto vissuto');
      case 'Excellent':
        return _t('Excellent', 'Eccellente');
      case 'NWT':
        return _t('NWT', 'Nuovo con etichetta');
      default:
        return value;
    }
  }

  String badgeLabel(String? badge) {
    if (badge == null) return '';
    switch (badge) {
      case 'Verified':
        return _t('Verified', 'Verificato');
      case 'Verified 501®':
        return _t('Verified 501®', '501® Verificato');
      case 'Mint':
        return _t('Mint', 'Perfetto');
      case 'Rare':
        return _t('Rare', 'Raro');
      case 'Rare Find':
        return _t('Rare Find', 'Pezzo raro');
      case 'Pristine':
        return _t('Pristine', 'Impeccabile');
      case 'Archival':
      case 'Archive':
        return _t(badge, 'Archivio');
      case 'Runway':
        return _t('Runway', 'Sfilata');
      case 'Oversized':
        return _t('Oversized', 'Oversize');
      case 'Designer':
        return _t('Designer', 'Firmato');
      case 'Footwear':
        return _t('Footwear', 'Calzature');
      case 'Handbag':
        return _t('Handbag', 'Borsa');
      case 'Luxe':
        return _t('Luxe', 'Lusso');
      case 'Active':
        return _t('Active', 'Attivo');
      default:
        return badge;
    }
  }

  String neighborhoodLabel(String value) {
    if (value == 'All Paris') return _t('All Paris', 'Tutta Parigi');
    return value;
  }

  String sortLabel(String key) {
    switch (key) {
      case 'Relevance':
        return _t('Relevance', 'Rilevanza');
      case 'Price: Low':
        return _t('Price: Low', 'Prezzo: crescente');
      case 'Price: High':
        return _t('Price: High', 'Prezzo: decrescente');
      case 'Top Rated':
        return _t('Top Rated', 'Più valutati');
      default:
        return key;
    }
  }

  String monthLabel(String key) {
    switch (key) {
      case 'Jun':
        return _t('Jun', 'Giu');
      case 'Jul':
        return _t('Jul', 'Lug');
      case 'Aug':
        return _t('Aug', 'Ago');
      case 'Sep':
        return _t('Sep', 'Set');
      case 'Oct':
        return _t('Oct', 'Ott');
      case 'Nov':
        return _t('Nov', 'Nov');
      default:
        return key;
    }
  }

  String relativeTime(String value) {
    if (!isIt) return value;
    switch (value) {
      case 'Just now':
        return 'Proprio ora';
      case 'Now':
        return 'Ora';
      case 'Yesterday':
        return 'Ieri';
      case 'Today':
        return 'Oggi';
      case '12m ago':
        return '12m fa';
      case '18m ago':
        return '18m fa';
      case '2h ago':
        return '2h fa';
      case '5h ago':
        return '5h fa';
      default:
        return value;
    }
  }

  String offerStatusBadge(String status) {
    switch (status) {
      case 'accepted':
        return _t('ACCEPTED', 'ACCETTATA');
      case 'declined':
        return _t('DECLINED', 'RIFIUTATA');
      default:
        return _t('PENDING', 'IN ATTESA');
    }
  }

  // Discover Screen
  String activeListingsCount(int count) =>
      _t('$count active listings', '$count annunci attivi');
  String earnedAmount(String amount) => _t('$amount earned', '$amount guadagnati');
  String get discoverSearchHint => _t(
        'Search vintage denim, bags, archival brands...',
        'Cerca denim vintage, borse, brand d\'archivio...',
      );
  String get boostBadge =>
      _t('SECONDHAND MERCATINO BOOST', 'BOOST SECONDHAND MERCATINO');
  String get priorityOne => _t('Priority #1', 'Priorità #1');
  String walletReached(String amount) =>
      _t('Your wallet reached $amount', 'Il tuo saldo ha raggiunto $amount');
  String boostDescription(int count) => _t(
        'Keep your $count active listings updated for priority placement in local searches across Paris.',
        'Mantieni aggiornati i tuoi $count annunci attivi per comparire in cima alle ricerche locali a Parigi.',
      );
  String get viewAnalytics => _t('View Analytics', 'Vedi statistiche');
  String get boostNow => _t('Boost Now', 'Potenzia ora');
  String get boostActiveToast => _t(
        'Your Paris closet boost is active!',
        'Il boost del tuo armadio parigino è attivo!',
      );
  String get favoriteSellersTitle =>
      _t('Favorite Parisian Sellers', 'Venditori parigini preferiti');
  String get favoriteSellersSubtitle => _t(
        'Curated tastemakers from Saint-Germain to Montmartre',
        'Selezionatori curati da Saint-Germain a Montmartre',
      );
  String get viewDirectory => _t('View Directory', 'Vedi elenco');
  String sellerPieces(String neighborhood, int count) =>
      _t('$neighborhood · $count pieces', '$neighborhood · $count capi');
  String listingsCountLabel(int count) =>
      _t('$count listings', '$count annunci');
  String get recentlyAdded => _t('Recently Added', 'Aggiunti di recente');
  String get manage => _t('Manage', 'Gestisci');
  String get allCategoriesParisAvailable => _t(
        'All Categories · Paris · Available',
        'Tutte le categorie · Parigi · Disponibili',
      );
  String get listNewItem => _t('List New Item', 'Pubblica capo');
  String get trendingDesignerDrops =>
      _t('Trending Designer Drops', 'Nuovi arrivi firmati');
  String get trendingDesignerDropsSubtitle => _t(
        'Authenticated archival bags curated in Paris',
        'Borse d\'archivio autenticate selezionate a Parigi',
      );
  String get vintageDenimFavorites =>
      _t('Vintage Denim Favorites', 'Preferiti Denim Vintage');
  String get vintageDenimFavoritesSubtitle => _t(
        'Archival cuts sourced directly from Paris vintage hubs',
        'Tagli d\'archivio scelti direttamente nei mercati di Parigi',
      );
  String get handDeliveryBannerTitle =>
      _t('Hand delivery in central Paris', 'Consegna a mano nel centro di Parigi');
  String get handDeliveryBannerSubtitle => _t(
        'Opt for zero-waste in-person pickup via secure metro lockers.',
        'Scegli il ritiro di persona a zero rifiuti tramite locker sicuri in metro.',
      );

  // Browse Screen
  String get parisVestiaireHub => 'Paris Vestiaire Hub';
  String hubSubtitle(int count, String earned) =>
      _t('$count active listings · $earned earned', '$count annunci attivi · $earned guadagnati');
  String get payoutReady => _t('PAYOUT READY', 'BONIFICO PRONTO');
  String get browseSearchHint => _t(
        'Search designers, denim, or handbags',
        'Cerca designer, denim o borse',
      );
  String get totalListingsPrefix => _t('1,420 listings ', '1.420 annunci ');
  String get inParisSuffix => _t('in Paris', 'a Parigi');
  String get filterCapsuleMain => _t(
        'Category · Size · Condition · Price',
        'Categoria · Taglia · Condizioni · Prezzo',
      );
  String get filterCloset => _t('Filter closet...', 'Filtra armadio...');
  String get listShort => _t('List', 'Vendi');
  String get buyShort => _t('Buy', 'Acquista');
  String get curatingFreshDrops => _t(
        'Curating fresh Paris wardrobe drops...',
        'Selezioniamo nuovi capi parigini...',
      );

  // Inbox Screen
  String get selectConversation =>
      _t('Select a conversation', 'Seleziona una conversazione');
  String offerLine(String amount, String status) =>
      _t('Offer: $amount · ${offerStatusBadge(status)}', 'Offerta: $amount · ${offerStatusBadge(status)}');
  String get decline => _t('Decline', 'Rifiuta');
  String get accept => _t('Accept', 'Accetta');
  String get offerDeclinedToast => _t('Offer declined', 'Offerta rifiutata');
  String get offerAcceptedToast => _t('Offer accepted!', 'Offerta accettata!');
  String get writeMessageHint => _t('Write a message...', 'Scrivi un messaggio...');

  // Alerts Screen
  String get activityAndAlerts => _t('Activity & Alerts', 'Attività e Avvisi');
  String unreadUpdates(int count) => _t(
        '$count unread updates',
        count == 1 ? '1 aggiornamento non letto' : '$count aggiornamenti non letti',
      );
  String get markAllRead => _t('Mark all read', 'Segna tutti letti');
  String get allAlertsMarkedRead => _t(
        'All alerts marked as read',
        'Tutti gli avvisi segnati come letti',
      );

  String alertTitle(AlertItem alert) {
    if (!isIt) return alert.title;
    switch (alert.id) {
      case 'al-1':
        return 'Nuova offerta per Miu Miu Leather Loafers';
      case 'al-2':
        return 'Annuncio autenticato da SecondHand Mercatino';
      case 'al-3':
        return 'Ribasso su Celine Classic Box Bag';
      case 'al-4':
        return 'Consegna confermata: Celine Triomphe Bag';
      case 'al-5':
        return '12 acquirenti hanno salvato i tuoi Levi 501';
      default:
        return alert.title;
    }
  }

  String alertDescription(AlertItem alert) {
    if (!isIt) return alert.description;
    switch (alert.id) {
      case 'al-1':
        return 'Un acquirente verificato a Paris 11ème ha inviato un\'offerta di €160 (scade tra 12h).';
      case 'al-2':
        return 'La tua Prada Re-Edition 2000 Nylon Pouch ha superato il controllo e ha ottenuto il badge Verificato.';
      case 'al-3':
        return 'Manon ha ridotto il prezzo di €140 — ora €950 con €5 di spedizione.';
      case 'al-4':
        return 'Accredito di +€780 programmato sul tuo IBAN verificato.';
      case 'al-5':
        return 'Consiglio: attiva la consegna a mano a Parigi per aumentare la visibilità locale.';
      default:
        return alert.description;
    }
  }

  String? alertActionLabel(String? label) {
    if (label == null || !isIt) return label;
    switch (label) {
      case 'Review Offer':
        return 'Esamina offerta';
      case 'View Listing':
        return 'Vedi annuncio';
      case 'Inspect Piece':
        return 'Esplora capo';
      case 'View Payout':
        return 'Vedi accredito';
      case 'Manage Item':
        return 'Gestisci capo';
      default:
        return label;
    }
  }

  // Listing Detail Screen
  String get viewedToday => _t('3 viewed today', '3 visualizzazioni oggi');
  String sizeBadge(String size) => _t('Size $size', 'Taglia $size');
  String verifiedStudio(String location) =>
      _t('$location · Verified Studio', '$location · Studio verificato');
  String get follow => _t('Follow', 'Segui');
  String get following => _t('Following', 'Seguito');
  String followingToast(String name) => _t('Following $name', 'Ora segui $name');
  String unfollowedToast(String name) =>
      _t('Unfollowed $name', 'Non segui più $name');
  String get closetStat => _t('CLOSET', 'ARMADIO');
  String get lifetimeStat => _t('LIFETIME', 'TOTALE');
  String get ratingStat58 => _t('RATING (58)', 'VALUTAZIONI (58)');
  String get itemSpecifications =>
      _t('Item Specifications', 'Specifiche del capo');
  String get brandLabel => _t('BRAND', 'MARCA');
  String get materialLabel => _t('MATERIAL', 'MATERIALE');
  String get conditionUpperLabel => _t('CONDITION', 'CONDIZIONI');
  String get colorLabel => _t('COLOR', 'COLORE');
  String get shippingTitle =>
      _t('Relais Colis or Courier', 'Punto ritiro o Corriere');
  String shippingSubtitle(String fee, String location) => _t(
        'From €$fee · Hand delivery available in $location',
        'Da €$fee · Consegna a mano disponibile a $location',
      );
  String get descriptionHeading =>
      _t('Seller Description & Fit Notes', 'Descrizione del venditore e vestibilità');
  String get checkAuthenticated => _t(
        'Authenticated by SecondHand Mercatino specialists',
        'Autenticato dagli specialisti SecondHand Mercatino',
      );
  String get checkPackaged => _t(
        'Freshly steamed & packaged in recycled kraft',
        'Igienizzato a vapore e imballato in carta kraft riciclata',
      );
  String get checkInspection => _t(
        '48h buyer inspection window after delivery',
        '48h di garanzia di verifica dopo la consegna',
      );
  String moreInParis(String category) => _t(
        'More ${categoryLabel(category)} in Paris',
        'Altri capi ${categoryLabel(category)} a Parigi',
      );
  String get protectionTitle => _t(
        'SecondHand Mercatino Protection',
        'Protezione SecondHand Mercatino',
      );
  String get protectionBody => _t(
        'Escrow payment protection, verified authenticity checks, and full refund if item differs from description.',
        'Pagamento protetto, verifica di autenticità e rimborso completo se il capo non corrisponde alla descrizione.',
      );
  String get makeOffer => _t('Make Offer', 'Fai offerta');
  String buyNowPrice(String price) => _t('Buy Now · $price', 'Acquista · $price');

  // Profile Screen
  String profileLinkCopied(String handle) =>
      _t('Profile link copied: $handle', 'Link profilo copiato: $handle');
  String get wardrobeStat => _t('WARDROBE', 'ARMADIO');
  String get salesStat => _t('SALES', 'VENDITE');
  String get reviewsStat => _t('REVIEWS', 'RECENSIONI');
  String get guestName => _t('Guest', 'Ospite');
  String get guestBadge => _t('GUEST', 'OSPITE');
  String get verifiedMemberBadge => _t('GOOGLE', 'GOOGLE');
  String get guestSubtitle =>
      _t('Guest mode · Saved locally', 'Modalità ospite · Salvato in locale');
  String get localOnlyBadge => _t('Local', 'Locale');
  String get syncedWithFirebase =>
      _t('Synced with Firebase', 'Sincronizzato con Firebase');
  String get cloudSync => _t('Cloud Sync', 'Sincronizzazione Cloud');
  String get refreshingCloset =>
      _t('Refreshing your closet...', 'Aggiornamento armadio in corso...');
  String get backedUpSubtitle => _t(
        'Closet, favorites & inbox backed up',
        'Armadio, preferiti e messaggi salvati nel cloud',
      );
  String get signInPrompt => _t(
        'Using a Guest profile. Sign in with Google to sync across devices.',
        'Stai usando un profilo Ospite. Accedi con Google per sincronizzare tra dispositivi.',
      );
  String get signInWithGoogleBtn =>
      _t('Sign in with Google', 'Accedi con Google');
  String get signOut => _t('Sign out', 'Esci');
  String get signedOutToast =>
      _t('Signed out — browsing as Guest', 'Disconnesso — navighi come Ospite');
  String get signingIn => _t('Signing in...', 'Accesso...');
  String get signInRedirectingToast =>
      _t('Redirecting to Google...', 'Reindirizzamento a Google...');
  String get signedInToast => _t(
        'Signed in and syncing with Firebase',
        'Accesso effettuato e sincronizzazione attiva',
      );
  String get signInCanceledToast => _t('Sign-in canceled', 'Accesso annullato');
  String get shopOverview => _t('Shop Overview', 'Riepilogo boutique');
  String get liveSync => _t('Live Sync', 'Sync live');
  String get currentMonth => _t('Current month', 'Mese in corso');
  String get revenueGenerated => _t('Revenue Generated', 'Ricavi generati');
  String get growthThisMonth => _t('Lifetime total', 'Totale complessivo');
  String get activePieces => _t('Active Pieces', 'Capi attivi');
  String get syncedParis => _t('In your closet', 'Nel tuo armadio');
  String get responseRate => _t('Response Rate', 'Tasso di risposta');
  String get expressBadge => _t('NEW ACCOUNT', 'NUOVO ACCOUNT');
  String get parisPayouts =>
      _t('Wardrobe Payouts', 'Accrediti Armadio');
  String payoutsBannerSub(String balance) => _t(
        '$balance available · Manage payouts',
        '$balance disponibili · Gestisci accrediti',
      );
  String get activeWardrobe => _t('Active Wardrobe', 'Armadio attivo');
  String onlineCount(int count) => _t('$count online', '$count online');
  String get history => _t('Sell', 'Vendi');
  String get noWardrobeTitle =>
      _t('Your closet is empty', 'Il tuo armadio è vuoto');
  String get noWardrobeSubtitle => _t(
        'Publish your first listing to start selling.',
        'Pubblica il tuo primo annuncio per iniziare a vendere.',
      );
  String get noActivityTitle =>
      _t('No activity yet', 'Ancora nessuna attività');
  String get noActivitySubtitle => _t(
        'Sales, offers, and price drops will appear here.',
        'Vendite, offerte e ribassi appariranno qui.',
      );
  String get noInboxTitle =>
      _t('No messages yet', 'Ancora nessun messaggio');
  String get noInboxSubtitle => _t(
        'Start a conversation from any listing.',
        'Inizia una conversazione da qualsiasi annuncio.',
      );
  String get noAlertsTitle =>
      _t('No alerts yet', 'Ancora nessun avviso');
  String get noAlertsSubtitle => _t(
        'Order updates, offers, and reminders will show up here.',
        'Aggiornamenti sugli ordini, offerte e promemoria appariranno qui.',
      );
  String likesAndViews(int likes, int views) =>
      _t('$likes likes · $views views', '$likes mi piace · $views visite');
  String get recentActivity => _t('Recent Activity', 'Attività recente');
  String get last24h => _t('Latest', 'Ultime');
  String get counterOffer => _t('Counter', 'Contro-offerta');
  String offerAcceptedEarnings(String amount) => _t(
        'Offer accepted (+$amount added to earnings)',
        'Offerta accettata (+$amount aggiunti ai ricavi)',
      );
  String get offerAcceptedTag => _t('Offer accepted', 'Offerta accettata');
  String get offerDeclinedTag => _t('Offer declined', 'Offerta rifiutata');

  String activityTitle(ActivityItem act) {
    if (!isIt) return act.title;
    switch (act.id) {
      case 'act-1':
        return 'Vendita: Céline Triomphe';
      case 'act-2':
        return 'Ribasso: Acne Studios';
      case 'act-3':
        return 'NUOVA OFFERTA';
      default:
        return act.title;
    }
  }

  String activitySubtitle(ActivityItem act) {
    if (!isIt) return act.subtitle;
    switch (act.id) {
      case 'act-1':
        return 'Spedito con Colissimo €5';
      case 'act-2':
        return 'Ridotto di €15';
      case 'act-3':
        return 'Miu Miu Leather Loafers';
      default:
        return act.subtitle;
    }
  }

  String activityAmount(ActivityItem act) {
    if (!isIt) return act.amountLabel;
    switch (act.id) {
      case 'act-1':
        return '+€780 accredito';
      case 'act-2':
        return '€95 attivo';
      case 'act-3':
        return '€160 offerta';
      default:
        return act.amountLabel;
    }
  }

  // Modals
  String get shopAnalytics => _t('Shop Analytics', 'Statistiche negozio');
  String get activeUpper => _t('ACTIVE', 'ATTIVI');
  String get responseUpper => _t('RESPONSE', 'RISPOSTA');
  String get monthlyRevenue => _t('Monthly Revenue (EUR)', 'Ricavi mensili (EUR)');
  String get availableForTransfer =>
      _t('AVAILABLE FOR TRANSFER', 'DISPONIBILE PER IL BONIFICO');
  String lifetimeEarnedLine(String amount) => _t(
        'Lifetime earned: $amount · BNP Paribas •••• 4821',
        'Totale guadagnato: $amount · BNP Paribas •••• 4821',
      );
  String get transferSepaBtn =>
      _t('Transfer €780.00 via SEPA', 'Trasferisci €780,00 via SEPA');
  String get transferToast => _t(
        'Transfer of €780.00 initiated to BNP Paribas •••• 4821',
        'Bonifico di €780,00 avviato verso BNP Paribas •••• 4821',
      );
  String get shareClosetQr => _t('Share Closet QR', 'Condividi QR armadio');
  String get copyClosetLink => _t('Copy Closet Link', 'Copia link armadio');

  String get listNewPieceTitle => _t('List a New Piece', 'Pubblica un nuovo capo');
  String get titleLabel => _t('Title', 'Titolo');
  String get titleHint =>
      _t('e.g. Vintage Levi\'s 501 Jeans', 'es. Jeans Levi\'s 501 Vintage');
  String get brandFieldLabel => _t('Brand', 'Marca');
  String get priceFieldLabel => _t('Price (€)', 'Prezzo (€)');
  String get categoryFieldLabel => _t('Category', 'Categoria');
  String get sizeFieldLabel => _t('Size', 'Taglia');
  String get neighborhoodFieldLabel =>
      _t('Paris Neighborhood', 'Quartiere di Parigi');
  String get descriptionFieldLabel => _t('Description', 'Descrizione');
  String get publishBtn => _t(
        'Publish to SecondHand Mercatino',
        'Pubblica su SecondHand Mercatino',
      );
  String get enterTitleToast =>
      _t('Please enter a listing title', 'Inserisci un titolo per l\'annuncio');
  String get defaultListingDesc => _t(
        'Authenticated Parisian piece ready for shipping or hand delivery.',
        'Capo parigino autenticato, pronto per spedizione o consegna a mano.',
      );
  String publishedToast(String title) => _t(
        '$title published to SecondHand Mercatino',
        '$title pubblicato su SecondHand Mercatino',
      );

  String get makeAnOffer => _t('Make an Offer', 'Fai un\'offerta');
  String listedAt(String price) => _t('Listed at $price', 'In vendita a $price');
  String get yourOfferLabel => _t('Your offer (€)', 'La tua offerta (€)');
  String get messageOptional =>
      _t('Message (optional)', 'Messaggio (facoltativo)');
  String get pickupHint => _t(
        'Available for Le Marais pickup...',
        'Disponibile per ritiro a Le Marais...',
      );
  String get sendOfferBtn => _t('Send Offer', 'Invia offerta');
  String offerSentToast(String amount, String seller) => _t(
        'Offer of $amount sent to $seller',
        'Offerta di $amount inviata a $seller',
      );

  String shoppingBagCount(int count) =>
      _t('Shopping Bag ($count)', 'Borsa ($count)');
  String get emptyBag => _t(
        'Your Paris shopping bag is empty.',
        'La tua borsa parigina è vuota.',
      );
  String get totalWithShipping =>
      _t('Total (incl. €5 shipping)', 'Totale (incl. €5 spedizione)');
  String checkoutBtn(String total) => _t('Checkout · $total', 'Paga · $total');
  String orderConfirmedToast(String total) =>
      _t('Order confirmed for $total', 'Ordine confermato per $total');

  String get filterListingsTitle =>
      _t('Filter Paris Listings', 'Filtra annunci a Parigi');
  String get neighborhoodSimple => _t('Neighborhood', 'Quartiere');
  String maxPriceLabel(String price) =>
      _t('Max price: $price', 'Prezzo massimo: $price');
  String get applyFiltersBtn => _t('Apply Filters', 'Applica filtri');
  String get filtersAppliedToast => _t('Filters applied', 'Filtri applicati');

  String get closetPreferences =>
      _t('Closet Preferences', 'Preferenze armadio');
  String get prefHandDelivery =>
      _t('Paris Hand Delivery', 'Consegna a mano a Parigi');
  String get prefOfferAlerts =>
      _t('Instant Offer Alerts', 'Avvisi offerte istantanei');
  String get prefPriceDrop =>
      _t('Price Drop Digest', 'Riepilogo ribassi prezzo');
  String get prefAutoPayouts =>
      _t('Auto SEPA Payouts', 'Accrediti SEPA automatici');
  String get savePreferencesBtn => _t('Save Preferences', 'Salva preferenze');
  String get prefsSavedToast =>
      _t('Closet preferences saved', 'Preferenze salvate');

  // Dynamic entries generated by AppState
  String orderConfirmedTitle(int count) => isIt
      ? 'Ordine confermato ($count ${count == 1 ? 'capo' : 'capi'})'
      : 'Order confirmed ($count ${count == 1 ? 'piece' : 'pieces'})';
  String orderConfirmedDesc(String total) => isIt
      ? 'Totale pagato €$total inclusa spedizione fissa a Parigi.'
      : 'Total paid €$total including flat-rate Paris shipping.';
  String listedAlertTitle(String title) =>
      isIt ? 'Pubblicato: $title' : 'Listed: $title';
  String listedAlertDesc(String location, String price) => isIt
      ? 'Pubblicato a $location per €$price.'
      : 'Published in $location for €$price.';
  String firstMessageText(String seller, String title, String location) => isIt
      ? 'Ciao $seller, il capo $title è ancora disponibile a $location?'
      : 'Hello $seller, is the $title still available in $location?';
  String sentOfferText(String amount, String title) => isIt
      ? 'Offerta inviata di €$amount per $title.'
      : 'Sent an offer of €$amount for $title.';
  String offerSentAlertTitle(String amount) =>
      isIt ? 'Offerta inviata: €$amount' : 'Offer sent: €$amount';
  String offerSentAlertDesc(String seller, String title) => isIt
      ? 'In attesa della risposta di $seller per $title.'
      : 'Waiting for $seller to reply on $title.';
}
