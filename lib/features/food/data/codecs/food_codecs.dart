import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/food/domain/entities/cuisine.dart';
import 'package:cheering/features/food/domain/entities/feed_banner.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/home_feed.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/promotion.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';

/// JSON mapping for the food API and its cache. Other features (favorites,
/// search, cart) reuse these through the food barrel.
abstract final class FoodCodecs {
  static const restaurant = JsonCodec<Restaurant>(
    decode: _restaurant,
    encode: _restaurantJson,
  );
  static const promotion = JsonCodec<Promotion>(
    decode: _promotion,
    encode: _promotionJson,
  );
  static const category = JsonCodec<FoodCategory>(
    decode: _category,
    encode: _categoryJson,
  );
  static const menuItem = JsonCodec<MenuItem>(
    decode: _menuItem,
    encode: _menuItemJson,
  );
  static const menuCategory = JsonCodec<MenuCategory>(
    decode: _menuCategory,
    encode: _menuCategoryJson,
  );
  static const homeFeed = JsonCodec<HomeFeed>(
    decode: _homeFeed,
    encode: _homeFeedJson,
  );
  static const reelsPage = JsonCodec<ReelsPage>(
    decode: _reelsPage,
    encode: _reelsPageJson,
  );

  // ── Restaurant ─────────────────────────────────────────────────────────────

  static Restaurant _restaurant(Map<String, dynamic> json) {
    final offers = json.list('offers', _promotion);
    final promotions = offers.isNotEmpty
        ? offers
        : json.list('promotions', _promotion);
    final hours = json.object('business_hours');
    return Restaurant(
      id: json.string('id'),
      name: json.string('name'),
      slug: json.string('slug'),
      cuisineTypes: json.strings('cuisine_types'),
      logoUrl: json.stringOrNull('logo_url'),
      coverImageUrl: json.stringOrNull('cover_image_url'),
      ratingAvg: json.number('rating_avg'),
      ratingCount: json.integer('rating_count'),
      avgPrepTimeMins: json.integer('avg_prep_time_mins'),
      deliveryFee: json.number('delivery_fee'),
      minOrderAmount: json.number('min_order_amount'),
      isOpen: json.flag('is_open'),
      distanceKm: json.number('distance_km'),
      isFavorite: json.flag('is_favorite'),
      hasOffer: json.flag('has_offer') || offers.isNotEmpty,
      description: json.stringOrNull('description'),
      phone: json.stringOrNull('phone'),
      addressLine: json.stringOrNull('address_line'),
      latitude: json.numberOrNull('latitude'),
      longitude: json.numberOrNull('longitude'),
      businessHours: hours == null
          ? null
          : {
              for (final MapEntry(:key, :value) in hours.entries)
                if (value is Map<String, dynamic>)
                  key: BusinessHours(
                    isOpen: value.flag('is_open'),
                    opensAt: value.stringOrNull('opens_at'),
                    closesAt: value.stringOrNull('closes_at'),
                  ),
            },
      promotions: json.containsKey('offers') || json.containsKey('promotions')
          ? promotions
          : null,
    );
  }

  static Map<String, dynamic> _restaurantJson(Restaurant r) => {
    'id': r.id,
    'name': r.name,
    'slug': r.slug,
    'cuisine_types': r.cuisineTypes,
    'logo_url': r.logoUrl,
    'cover_image_url': r.coverImageUrl,
    'rating_avg': r.ratingAvg,
    'rating_count': r.ratingCount,
    'avg_prep_time_mins': r.avgPrepTimeMins,
    'delivery_fee': r.deliveryFee,
    'min_order_amount': r.minOrderAmount,
    'is_open': r.isOpen,
    'distance_km': r.distanceKm,
    'is_favorite': r.isFavorite,
    'has_offer': r.hasOffer,
    'description': r.description,
    'phone': r.phone,
    'address_line': r.addressLine,
    'latitude': r.latitude,
    'longitude': r.longitude,
    if (r.businessHours case final hours?)
      'business_hours': {
        for (final MapEntry(:key, :value) in hours.entries)
          key: {
            'is_open': value.isOpen,
            'opens_at': value.opensAt,
            'closes_at': value.closesAt,
          },
      },
    if (r.promotions case final promotions?)
      'promotions': [for (final p in promotions) _promotionJson(p)],
  };

  static Promotion _promotion(Map<String, dynamic> json) => Promotion(
    code: json.string('code'),
    title: json.string('title'),
    discountType: json.string('discount_type'),
    discountValue: json.number('discount_value'),
    minOrderAmount: json.number('min_order_amount'),
    maxDiscount: json.numberOrNull('max_discount'),
    validUntil: json.date('valid_until') ?? DateTime.now(),
  );

  static Map<String, dynamic> _promotionJson(Promotion p) => {
    'code': p.code,
    'title': p.title,
    'discount_type': p.discountType,
    'discount_value': p.discountValue,
    'min_order_amount': p.minOrderAmount,
    'max_discount': p.maxDiscount,
    'valid_until': p.validUntil.toIso8601String(),
  };

  // ── Categories, cuisines, banners ──────────────────────────────────────────

  static FoodCategory _category(Map<String, dynamic> json) => FoodCategory(
    id: json.string('id'),
    name: json.string('name'),
    slug: json.string('slug'),
    imageUrl: json.stringOrNull('image_url'),
    restaurantCount: json.integer('restaurant_count'),
  );

  static Map<String, dynamic> _categoryJson(FoodCategory c) => {
    'id': c.id,
    'name': c.name,
    'slug': c.slug,
    'image_url': c.imageUrl,
    'restaurant_count': c.restaurantCount,
  };

  static Cuisine _cuisine(Map<String, dynamic> json) => Cuisine(
    name: json.string('name'),
    restaurantCount: json.integer('restaurant_count'),
    imageUrl: json.stringOrNull('image_url'),
  );

  static FeedBanner _banner(Map<String, dynamic> json) => FeedBanner(
    id: json.string('id'),
    title: json.string('title'),
    mediaUrl: json.string('media_url'),
    mediaType: json.string('media_type', 'IMAGE'),
    placement: json.string('placement', 'HOME'),
    actionType: json.string('action_type', 'NONE'),
    actionValue: json.stringOrNull('action_value'),
    sortOrder: json.integer('sort_order'),
  );

  // ── Home feed ──────────────────────────────────────────────────────────────

  static HomeFeed _homeFeed(Map<String, dynamic> json) {
    final free = json.object('free_delivery');
    return HomeFeed(
      banners: json.list('banners', _banner),
      freeDelivery: free == null
          ? null
          : HomeFreeDelivery(
              title: free.string('title'),
              minOrderAmount: free.number('min_order_amount'),
              endsAt: free.date('ends_at'),
            ),
      cuisines: json.list('cuisines', _cuisine),
      categories: json.list('categories', _category),
      promoted: json.list('promoted', _restaurant),
      nearby: json.list('nearby', _restaurant),
      topRated: json.list('top_rated', _restaurant),
    );
  }

  static Map<String, dynamic> _homeFeedJson(HomeFeed f) => {
    'banners': [
      for (final b in f.banners)
        {
          'id': b.id,
          'title': b.title,
          'media_url': b.mediaUrl,
          'media_type': b.mediaType,
          'placement': b.placement,
          'action_type': b.actionType,
          'action_value': b.actionValue,
          'sort_order': b.sortOrder,
        },
    ],
    if (f.freeDelivery case final free?)
      'free_delivery': {
        'title': free.title,
        'min_order_amount': free.minOrderAmount,
        'ends_at': free.endsAt?.toIso8601String(),
      },
    'cuisines': [
      for (final c in f.cuisines)
        {
          'name': c.name,
          'restaurant_count': c.restaurantCount,
          'image_url': c.imageUrl,
        },
    ],
    'categories': [for (final c in f.categories) _categoryJson(c)],
    'promoted': [for (final r in f.promoted) _restaurantJson(r)],
    'nearby': [for (final r in f.nearby) _restaurantJson(r)],
    'top_rated': [for (final r in f.topRated) _restaurantJson(r)],
  };

  // ── Menu ───────────────────────────────────────────────────────────────────

  static MenuItem _menuItem(Map<String, dynamic> json) => MenuItem(
    id: json.string('id'),
    categoryId: json.stringOrNull('category_id'),
    name: json.string('name'),
    description: json.stringOrNull('description'),
    basePrice: json.number('base_price'),
    imageUrl: json.stringOrNull('image_url'),
    isAvailable: json.flag('is_available'),
    isVeg: switch (json['is_veg']) {
      final bool value => value,
      _ => null,
    },
    prepTimeMins: json.numberOrNull('prep_time_mins')?.toInt(),
    variants: json['variants'] is List
        ? json.list(
            'variants',
            (v) => MenuVariant(
              id: v.string('id'),
              name: v.string('name'),
              price: v.number('price'),
              isDefault: v.flag('is_default'),
              isAvailable: v.flag('is_available'),
            ),
          )
        : null,
    addOns: json['add_ons'] is List
        ? json.list(
            'add_ons',
            (a) => MenuAddOn(
              id: a.string('id'),
              name: a.string('name'),
              price: a.number('price'),
              isAvailable: a.flag('is_available'),
            ),
          )
        : null,
    restaurantId: json.stringOrNull('restaurant_id'),
    restaurantName: json.stringOrNull('restaurant_name'),
  );

  static Map<String, dynamic> _menuItemJson(MenuItem m) => {
    'id': m.id,
    'category_id': m.categoryId,
    'name': m.name,
    'description': m.description,
    'base_price': m.basePrice,
    'image_url': m.imageUrl,
    'is_available': m.isAvailable,
    'is_veg': m.isVeg,
    'prep_time_mins': m.prepTimeMins,
    if (m.variants case final variants?)
      'variants': [
        for (final v in variants)
          {
            'id': v.id,
            'name': v.name,
            'price': v.price,
            'is_default': v.isDefault,
            'is_available': v.isAvailable,
          },
      ],
    if (m.addOns case final addOns?)
      'add_ons': [
        for (final a in addOns)
          {
            'id': a.id,
            'name': a.name,
            'price': a.price,
            'is_available': a.isAvailable,
          },
      ],
    'restaurant_id': m.restaurantId,
    'restaurant_name': m.restaurantName,
  };

  static MenuCategory _menuCategory(Map<String, dynamic> json) => MenuCategory(
    id: json.string('id'),
    name: json.string('name'),
    sortOrder: json.integer('sort_order'),
    items: json.list('items', _menuItem),
  );

  static Map<String, dynamic> _menuCategoryJson(MenuCategory c) => {
    'id': c.id,
    'name': c.name,
    'sort_order': c.sortOrder,
    'items': [for (final i in c.items) _menuItemJson(i)],
  };

  // ── Reels ──────────────────────────────────────────────────────────────────

  static Reel _reel(Map<String, dynamic> json) => Reel(
    id: json.string('id'),
    videoUrl: json.string('video_url'),
    thumbnailUrl: json.stringOrNull('thumbnail_url'),
    caption: json.stringOrNull('caption'),
    durationSeconds: json.integer('duration_seconds'),
    restaurant: _restaurant(json.object('restaurant') ?? const {}),
    menuItem: switch (json.object('menu_item')) {
      final item? => _menuItem(item),
      null => null,
    },
    createdAt: json.date('created_at') ?? DateTime.now(),
  );

  static ReelsPage _reelsPage(Map<String, dynamic> json) {
    final meta = json.object('meta') ?? const {};
    return ReelsPage(
      reels: json.list('data', _reel),
      meta: ReelsPageInfo(
        total: meta.integer('total'),
        limit: meta.integer('limit', 20),
        offset: meta.integer('offset'),
        page: meta.integer('page', 1),
        hasMore: meta.flag('has_more'),
      ),
    );
  }

  static Map<String, dynamic> _reelsPageJson(ReelsPage p) => {
    'data': [
      for (final r in p.reels)
        {
          'id': r.id,
          'video_url': r.videoUrl,
          'thumbnail_url': r.thumbnailUrl,
          'caption': r.caption,
          'duration_seconds': r.durationSeconds,
          'restaurant': _restaurantJson(r.restaurant),
          if (r.menuItem case final item?) 'menu_item': _menuItemJson(item),
          'created_at': r.createdAt.toIso8601String(),
        },
    ],
    'meta': {
      'total': p.meta.total,
      'limit': p.meta.limit,
      'offset': p.meta.offset,
      'page': p.meta.page,
      'has_more': p.meta.hasMore,
    },
  };
}
