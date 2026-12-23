import 'package:tapni_app/models/loyalty_card_design.dart';
import 'package:tapni_app/models/reward.dart';

class ExploreBusiness {
  final String id;
  final String name;
  final String username;
  final String? profilePhoto;
  final String? coverPhoto;
  final String businessName;
  final String businessCategory;
  final String bio;
  final double? latitude;
  final double? longitude;
  final String businessAddress;
  final String city;
  final String area;
  final double avgRating;
  final int reviewCount;
  final double? distanceKm;
  final String currency;
  final String businessType;
  final bool? openNow;
  final bool delivers;

  const ExploreBusiness({
    required this.id,
    required this.name,
    required this.username,
    this.profilePhoto,
    this.coverPhoto,
    required this.businessName,
    required this.businessCategory,
    this.bio = '',
    this.latitude,
    this.longitude,
    this.businessAddress = '',
    this.city = '',
    this.area = '',
    this.avgRating = 0,
    this.reviewCount = 0,
    this.distanceKm,
    this.currency = 'PKR',
    this.businessType = '',
    this.openNow,
    this.delivers = false,
  });

  factory ExploreBusiness.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ExploreBusiness(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      profilePhoto: json['profilePhoto']?.toString(),
      coverPhoto: json['coverPhoto']?.toString(),
      businessName: json['businessName']?.toString() ?? '',
      businessCategory: json['businessCategory']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      latitude: toDouble(json['latitude']),
      longitude: toDouble(json['longitude']),
      businessAddress: json['businessAddress']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
      avgRating: toDouble(json['avgRating']) ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      distanceKm: toDouble(json['distanceKm']),
      currency: (json['currency']?.toString().trim().isNotEmpty ?? false)
          ? json['currency'].toString().toUpperCase()
          : 'PKR',
      businessType: json['businessType']?.toString() ?? '',
      openNow: json['openNow'] as bool?,
      delivers: json['delivers'] == true,
    );
  }

  String get displayName =>
      businessName.trim().isNotEmpty ? businessName.trim() : name;

  String get locationLabel {
    if (businessAddress.trim().isNotEmpty) return businessAddress.trim();
    if (area.trim().isNotEmpty && city.trim().isNotEmpty) {
      return '${area.trim()}, ${city.trim()}';
    }
    if (city.trim().isNotEmpty) return city.trim();
    if (area.trim().isNotEmpty) return area.trim();
    return '';
  }
}

class ExploreOffer {
  final String id;
  final String title;
  final String label;
  final String description;
  final String? logo;
  final String? stampIcon;
  final String? unstampIcon;
  final int stamps;
  final RewardTheme theme;
  final LoyaltyCardDesign? design;
  final String businessId;
  final String businessName;
  final String businessUsername;
  final String? businessPhoto;
  final double? distanceKm;
  final String eligibleItemName;
  final String earnDescription;
  final String rewardTitle;

  const ExploreOffer({
    required this.id,
    required this.title,
    this.label = '',
    this.description = '',
    this.logo,
    this.stampIcon,
    this.unstampIcon,
    this.stamps = 0,
    required this.theme,
    this.design,
    required this.businessId,
    required this.businessName,
    required this.businessUsername,
    this.businessPhoto,
    this.distanceKm,
    this.eligibleItemName = '',
    this.earnDescription = '',
    this.rewardTitle = '',
  });

  String get earnRule {
    if (eligibleItemName.trim().isNotEmpty) {
      return 'Order ${eligibleItemName.trim()}, get 1 stamp';
    }
    if (earnDescription.trim().isNotEmpty) return earnDescription.trim();
    return 'Collect a stamp on every visit';
  }

  String get rewardName =>
      rewardTitle.trim().isNotEmpty ? rewardTitle.trim() : 'a reward';

  bool get hasDesign => design != null && design!.hasLayers;

  RewardProgram toRewardProgram() {
    return RewardProgram(
      id: id,
      logo: logo ?? '',
      stampIcon: stampIcon ?? '',
      unstampIcon: unstampIcon ?? '',
      label: label,
      title: title,
      description: description,
      stamps: stamps,
      theme: theme,
      isActive: true,
      businessId: businessId,
      businessName: businessName,
      businessUsername: businessUsername,
      businessPhoto: businessPhoto,
      design: design,
    );
  }

  factory ExploreOffer.fromJson(Map<String, dynamic> json) {
    LoyaltyCardDesign? design;
    final rawDesign = json['design'];
    if (rawDesign is Map) {
      try {
        design = LoyaltyCardDesign.fromJson(
          Map<String, dynamic>.from(rawDesign),
        );
      } catch (_) {
        design = null;
      }
    }

    return ExploreOffer(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Reward offer',
      label: json['label']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      logo: json['logo']?.toString(),
      stampIcon: json['stampIcon']?.toString(),
      unstampIcon: json['unstampIcon']?.toString(),
      stamps: (json['stamps'] as num?)?.toInt() ?? 0,
      theme: json['theme'] is Map
          ? RewardTheme.fromJson(Map<String, dynamic>.from(json['theme'] as Map))
          : RewardTheme(),
      design: design,
      businessId: json['businessId']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? '',
      businessUsername: json['businessUsername']?.toString() ?? '',
      businessPhoto: json['businessPhoto']?.toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      eligibleItemName: json['eligibleCatalogItemName']?.toString() ?? '',
      earnDescription: json['earnDescription']?.toString() ?? '',
      rewardTitle: json['rewardTitle']?.toString() ?? '',
    );
  }
}

class ExploreItem {
  final String id;
  final String name;
  final double price;
  final String description;
  final String? image;
  final String category;
  final String catalogType;
  final String businessId;
  final String businessName;
  final String businessUsername;
  final String businessAddress;
  final double avgRating;
  final int reviewCount;
  final double? distanceKm;
  final String currency;
  final double? originalPrice;
  final String section;
  final bool? openNow;

  const ExploreItem({
    required this.id,
    required this.name,
    this.price = 0,
    this.description = '',
    this.image,
    this.category = '',
    this.catalogType = 'catalog',
    required this.businessId,
    required this.businessName,
    required this.businessUsername,
    this.businessAddress = '',
    this.avgRating = 0,
    this.reviewCount = 0,
    this.distanceKm,
    this.currency = 'PKR',
    this.originalPrice,
    this.section = '',
    this.openNow,
  });

  factory ExploreItem.fromJson(Map<String, dynamic> json) {
    return ExploreItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString(),
      category: json['category']?.toString() ?? '',
      catalogType: json['catalogType']?.toString() ?? 'catalog',
      businessId: json['businessId']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? '',
      businessUsername: json['businessUsername']?.toString() ?? '',
      businessAddress: json['businessAddress']?.toString() ?? '',
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      currency: (json['currency']?.toString().trim().isNotEmpty ?? false)
          ? json['currency'].toString().toUpperCase()
          : 'PKR',
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      section: json['section']?.toString() ?? '',
      openNow: json['openNow'] as bool?,
    );
  }

  bool get isService => catalogType == 'services';

  int get discountPercent {
    final original = originalPrice ?? 0;
    if (original <= 0 || price >= original) return 0;
    return ((original - price) / original * 100).round();
  }
}

class ExploreDrawCard {
  ExploreDrawCard({
    required this.id,
    required this.title,
    this.businessName = '',
    this.businessUsername = '',
    this.businessPhoto,
    this.coverImage,
    this.endsAt,
    this.joinedCount = 0,
    this.distanceKm,
  });

  final String id;
  final String title;
  final String businessName;
  final String businessUsername;
  final String? businessPhoto;
  final String? coverImage;
  final DateTime? endsAt;
  final int joinedCount;
  final double? distanceKm;

  factory ExploreDrawCard.fromJson(Map<String, dynamic> json) {
    DateTime? ends;
    final raw = json['endsAt'];
    if (raw != null) {
      ends = DateTime.tryParse('$raw')?.toLocal();
    }
    return ExploreDrawCard(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}'.trim(),
      businessName: '${json['businessName'] ?? ''}'.trim(),
      businessUsername: '${json['businessUsername'] ?? ''}'.trim(),
      businessPhoto: json['businessPhoto']?.toString(),
      coverImage: json['coverImage']?.toString(),
      endsAt: ends,
      joinedCount: (json['joinedCount'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

class ExploreNearbyResult {
  final List<ExploreBusiness> businesses;
  final List<ExploreOffer> offers;
  final List<ExploreItem> items;
  final List<ExploreItem> deals;
  final List<ExploreCoupon> coupons;
  final List<ExploreDrawCard> draws;
  final int page;
  final int total;
  final bool hasMore;

  const ExploreNearbyResult({
    required this.businesses,
    this.offers = const [],
    this.items = const [],
    this.deals = const [],
    this.coupons = const [],
    this.draws = const [],
    required this.page,
    required this.total,
    required this.hasMore,
  });
}

class ExploreCoupon {
  final String id;
  final String title;
  final String description;
  final String code;
  final String discountType;
  final double discountValue;
  final String currency;
  final String businessName;
  final String businessUsername;
  final String? businessPhoto;
  final double? distanceKm;

  const ExploreCoupon({
    required this.id,
    required this.title,
    this.description = '',
    this.code = '',
    this.discountType = 'percentage',
    this.discountValue = 0,
    this.currency = 'PKR',
    this.businessName = '',
    this.businessUsername = '',
    this.businessPhoto,
    this.distanceKm,
  });

  factory ExploreCoupon.fromJson(Map<String, dynamic> json) {
    return ExploreCoupon(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      discountType: json['discountType']?.toString() ?? 'percentage',
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? 'PKR',
      businessName: json['businessName']?.toString() ?? '',
      businessUsername: json['businessUsername']?.toString() ?? '',
      businessPhoto: json['businessPhoto']?.toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

class ExplorePlace {
  final String city;
  final int count;
  final double latitude;
  final double longitude;

  const ExplorePlace({
    required this.city,
    required this.count,
    required this.latitude,
    required this.longitude,
  });

  factory ExplorePlace.fromJson(Map<String, dynamic> json) {
    return ExplorePlace(
      city: json['city']?.toString() ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      latitude: (json['lat'] as num?)?.toDouble() ?? 0,
      longitude: (json['lng'] as num?)?.toDouble() ?? 0,
    );
  }
}

class ExploreBanner {
  final String id;
  final String tag;
  final String title;
  final String subtitle;
  final String buttonText;
  final String image;
  final String gradientStart;
  final String gradientEnd;
  final String actionType;
  final String actionUrl;
  final int sortOrder;
  final bool isActive;
  final String status;
  final String source;
  final String planId;
  final int planDays;
  final double planPrice;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final DateTime? createdAt;
  final String businessName;
  final String businessUsername;

  const ExploreBanner({
    required this.id,
    this.tag = '',
    this.title = '',
    this.subtitle = '',
    this.buttonText = '',
    this.image = '',
    this.gradientStart = '#0F766E',
    this.gradientEnd = '#EA580C',
    this.actionType = 'none',
    this.actionUrl = '',
    this.sortOrder = 0,
    this.isActive = true,
    this.status = 'live',
    this.source = 'admin',
    this.planId = '',
    this.planDays = 0,
    this.planPrice = 0,
    this.startsAt,
    this.endsAt,
    this.createdAt,
    this.businessName = '',
    this.businessUsername = '',
  });

  bool get isLive {
    if (!isActive) return false;
    if (status == 'paused' || status == 'expired') return false;
    if (endsAt != null && endsAt!.isBefore(DateTime.now())) return false;
    return true;
  }

  factory ExploreBanner.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return ExploreBanner(
      id: json['id']?.toString() ?? '',
      tag: json['tag']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      buttonText: json['buttonText']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      gradientStart: json['gradientStart']?.toString() ?? '#0F766E',
      gradientEnd: json['gradientEnd']?.toString() ?? '#EA580C',
      actionType: json['actionType']?.toString() ?? 'none',
      actionUrl: json['actionUrl']?.toString() ?? '',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      status: json['status']?.toString() ?? 'live',
      source: json['source']?.toString() ?? 'admin',
      planId: json['planId']?.toString() ?? '',
      planDays: (json['planDays'] as num?)?.toInt() ?? 0,
      planPrice: (json['planPrice'] as num?)?.toDouble() ?? 0,
      startsAt: parseDate(json['startsAt']),
      endsAt: parseDate(json['endsAt']),
      createdAt: parseDate(json['createdAt']),
      businessName: json['businessName']?.toString() ?? '',
      businessUsername: json['businessUsername']?.toString() ?? '',
    );
  }
}

class BannerAdPlan {
  final String id;
  final int days;
  final double price;
  final String label;
  final bool popular;
  final String feature;

  const BannerAdPlan({
    required this.id,
    required this.days,
    required this.price,
    required this.label,
    this.popular = false,
    this.feature = '',
  });

  factory BannerAdPlan.fromJson(Map<String, dynamic> json) {
    return BannerAdPlan(
      id: json['id']?.toString() ?? '',
      days: (json['days'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      label: json['label']?.toString() ?? '',
      popular: json['popular'] as bool? ?? false,
      feature: json['feature']?.toString() ?? '',
    );
  }

  static const defaults = <BannerAdPlan>[
    BannerAdPlan(
      id: '3d',
      days: 3,
      price: 29,
      label: '3 Days',
      popular: true,
      feature: 'Promote profile for 3 full days',
    ),
    BannerAdPlan(
      id: '5d',
      days: 5,
      price: 35,
      label: '5 Days',
      feature: 'Maximize reach for 5 consecutive days',
    ),
    BannerAdPlan(
      id: '7d',
      days: 7,
      price: 45,
      label: '7 Days',
      feature: 'Ultimate exposure for 1 week',
    ),
  ];
}

class ExploreCategoryItem {
  final String id;
  final String name;
  final String label;
  final String icon;
  final String iconUrl;
  final int sortOrder;

  const ExploreCategoryItem({
    required this.id,
    required this.name,
    required this.label,
    this.icon = 'category_rounded',
    this.iconUrl = '',
    this.sortOrder = 0,
  });

  factory ExploreCategoryItem.fromJson(Map<String, dynamic> json) {
    return ExploreCategoryItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      label: json['label']?.toString() ?? json['name']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'category_rounded',
      iconUrl: json['iconUrl']?.toString() ?? '',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
