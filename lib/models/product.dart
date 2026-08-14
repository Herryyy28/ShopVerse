class ProductVariant {
  final String id;
  final String name; // e.g., "Color", "Size"
  final List<String> options; // e.g., ["Red", "Blue"] or ["S", "M", "L"]

  ProductVariant({
    required this.id,
    required this.name,
    required this.options,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'options': options,
  };

  factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    options: (json['options'] is List) ? List<String>.from(json['options']) : [],
  );
}

class Pricing {
  final double currentPrice;
  final double originalPrice;
  final double discountPercentage;
  final String currency;

  Pricing({
    this.currentPrice = 0.0,
    this.originalPrice = 0.0,
    this.discountPercentage = 0.0,
    this.currency = 'INR',
  });

  factory Pricing.fromJson(Map<String, dynamic> json) => Pricing(
    currentPrice: (json['currentPrice'] ?? 0.0).toDouble(),
    originalPrice: (json['originalPrice'] ?? 0.0).toDouble(),
    discountPercentage: (json['discountPercentage'] ?? 0.0).toDouble(),
    currency: json['currency'] ?? 'INR',
  );

  Map<String, dynamic> toJson() => {
    'currentPrice': currentPrice,
    'originalPrice': originalPrice,
    'discountPercentage': discountPercentage,
    'currency': currency,
  };
}

class Inventory {
  final int stock;
  final String status; // "in_stock", "out_of_stock", "low_stock"
  final int lowStockThreshold;
  final String sku;

  Inventory({
    this.stock = 50,
    this.status = 'in_stock',
    this.lowStockThreshold = 5,
    this.sku = '',
  });

  factory Inventory.fromJson(Map<String, dynamic> json) => Inventory(
    stock: json['stock'] ?? 50,
    status: json['status'] ?? 'in_stock',
    lowStockThreshold: json['lowStockThreshold'] ?? 5,
    sku: json['sku'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'stock': stock,
    'status': status,
    'lowStockThreshold': lowStockThreshold,
    'sku': sku,
  };
}

class Media {
  final String thumbnail;
  final List<String> images;
  final List<String> videos;
  final List<String> threeSixtyImages;
  final String? arModel;

  Media({
    this.thumbnail = '',
    this.images = const [],
    this.videos = const [],
    this.threeSixtyImages = const [],
    this.arModel,
  });

  factory Media.fromJson(Map<String, dynamic> json) => Media(
    thumbnail: json['thumbnail'] ?? json['imageUrl'] ?? '',
    images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
    videos: (json['videos'] as List?)?.map((e) => e.toString()).toList() ?? [],
    threeSixtyImages: (json['threeSixtyImages'] as List?)?.map((e) => e.toString()).toList() ?? [],
    arModel: json['arModelUrl'] ?? json['arModel'],
  );

  Map<String, dynamic> toJson() => {
    'thumbnail': thumbnail,
    'images': images,
    'videos': videos,
    'threeSixtyImages': threeSixtyImages,
    if (arModel != null) 'arModel': arModel,
  };
}

class Ratings {
  final double average;
  final int count;

  Ratings({
    this.average = 4.5,
    this.count = 100,
  });

  factory Ratings.fromJson(Map<String, dynamic> json) => Ratings(
    average: (json['average'] ?? json['rating'] ?? 4.5).toDouble(),
    count: json['count'] ?? json['reviews'] ?? 100,
  );

  Map<String, dynamic> toJson() => {
    'average': average,
    'count': count,
  };
}

class SellerInfo {
  final String id;
  final String name;
  final double rating;
  final bool verified;

  SellerInfo({
    this.id = 'shopverse_seller',
    this.name = 'ShopVerse Official',
    this.rating = 4.8,
    this.verified = true,
  });

  factory SellerInfo.fromJson(Map<String, dynamic> json) => SellerInfo(
    id: json['id'] ?? json['vendorId'] ?? 'shopverse_seller',
    name: json['name'] ?? json['vendorName'] ?? 'ShopVerse Official',
    rating: (json['rating'] ?? 4.8).toDouble(),
    verified: json['verified'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'rating': rating,
    'verified': verified,
  };
}

class DeliveryInfo {
  final int estimatedMinDays;
  final int estimatedMaxDays;
  final bool freeDelivery;
  final String? originalDeliveryText; // fallback for old data

  DeliveryInfo({
    this.estimatedMinDays = 1,
    this.estimatedMaxDays = 3,
    this.freeDelivery = true,
    this.originalDeliveryText,
  });

  factory DeliveryInfo.fromJson(Map<String, dynamic> json) => DeliveryInfo(
    estimatedMinDays: json['estimatedMinDays'] ?? 1,
    estimatedMaxDays: json['estimatedMaxDays'] ?? 3,
    freeDelivery: json['freeDelivery'] ?? true,
    originalDeliveryText: json['deliveryInfo'],
  );

  Map<String, dynamic> toJson() => {
    'estimatedMinDays': estimatedMinDays,
    'estimatedMaxDays': estimatedMaxDays,
    'freeDelivery': freeDelivery,
    if (originalDeliveryText != null) 'deliveryInfo': originalDeliveryText,
  };
}

class ReturnPolicy {
  final bool eligible;
  final int days;
  final String? originalText;

  ReturnPolicy({
    this.eligible = true,
    this.days = 7,
    this.originalText,
  });

  String get displayText => originalText ?? (eligible ? '$days Days Return Policy' : 'No Returns');

  factory ReturnPolicy.fromJson(Map<String, dynamic> json) => ReturnPolicy(
    eligible: json['eligible'] ?? true,
    days: json['days'] ?? 7,
    originalText: json['returnPolicy'],
  );

  Map<String, dynamic> toJson() => {
    'eligible': eligible,
    'days': days,
    if (originalText != null) 'returnPolicy': originalText,
  };
}

class WarrantyInfo {
  final bool available;
  final int durationMonths;
  final String? originalText;

  WarrantyInfo({
    this.available = true,
    this.durationMonths = 12,
    this.originalText,
  });

  String get displayText => originalText ?? (available ? '$durationMonths Months Warranty' : 'No Warranty');

  factory WarrantyInfo.fromJson(Map<String, dynamic> json) => WarrantyInfo(
    available: json['available'] ?? true,
    durationMonths: json['durationMonths'] ?? 12,
    originalText: json['warranty'],
  );

  Map<String, dynamic> toJson() => {
    'available': available,
    'durationMonths': durationMonths,
    if (originalText != null) 'warranty': originalText,
  };
}

class ProductFlags {
  final bool featured;
  final bool bestSeller;
  final bool newArrival;

  ProductFlags({
    this.featured = false,
    this.bestSeller = false,
    this.newArrival = false,
  });

  factory ProductFlags.fromJson(Map<String, dynamic> json) => ProductFlags(
    featured: json['featured'] ?? false,
    bestSeller: json['bestSeller'] ?? false,
    newArrival: json['newArrival'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'featured': featured,
    'bestSeller': bestSeller,
    'newArrival': newArrival,
  };
}

class ProductCompatibility {
  final String productId;
  final String type; // e.g. "case", "charger", "accessory"

  ProductCompatibility({
    required this.productId,
    required this.type,
  });

  factory ProductCompatibility.fromJson(Map<String, dynamic> json) => ProductCompatibility(
    productId: json['productId'] ?? '',
    type: json['type'] ?? 'accessory',
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'type': type,
  };
}

class Product {
  final String id;
  final String name;
  final String slug;
  final String brand;
  final String categoryId;
  final String subcategoryId;

  final String description;
  final String shortDescription;

  final Pricing pricing;
  final Inventory inventory;
  final Media media;
  final Ratings ratings;
  final SellerInfo seller;
  final DeliveryInfo delivery;
  final ReturnPolicy returnPolicy;
  final WarrantyInfo warranty;
  
  final Map<String, dynamic> attributes; 
  final List<ProductCompatibility> compatibility;
  final List<String> tags;
  final ProductFlags flags;
  final List<ProductVariant> variants;

  // Added for old structure compatibility during migration
  final bool isVeg;
  final String unit;

  Product({
    required this.id,
    required this.name,
    String? slug,
    String? brand,
    String? categoryId,
    String? subcategoryId,
    String? subcategory,
    String? description,
    String? shortDescription,
    Pricing? pricing,
    Inventory? inventory,
    Media? media,
    Ratings? ratings,
    SellerInfo? seller,
    DeliveryInfo? delivery,
    dynamic returnPolicy,
    dynamic warranty,
    Map<String, dynamic>? attributes,
    Map<String, dynamic>? specifications,
    this.compatibility = const [],
    this.tags = const [],
    ProductFlags? flags,
    this.variants = const [],
    this.isVeg = true,
    this.unit = 'unit',
    // Optional legacy parameters
    double? price,
    double? oldPrice,
    String? imageUrl,
    List<String>? images,
    String? category,
    String? vendorId,
    String? vendorName,
    double? rating,
    int? reviews,
    int? stock,
    String? sku,
    int? lowStockThreshold,
    bool? isFeatured,
    bool? isBestSeller,
    bool? isNew,
    String? arModelUrl,
    String? videoUrl,
    String? view360Url,
    String? deliveryInfo,
  }) : slug = slug ?? id.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'),
       brand = brand ?? vendorName ?? 'ShopVerse',
       categoryId = categoryId ?? category ?? 'General',
       subcategoryId = subcategoryId ?? subcategory ?? '',
       description = description ?? '',
       shortDescription = shortDescription ?? '',
       pricing = pricing ?? Pricing(currentPrice: price ?? 0.0, originalPrice: oldPrice ?? 0.0),
       inventory = inventory ?? Inventory(stock: stock ?? 50, lowStockThreshold: lowStockThreshold ?? 5, sku: sku ?? ''),
       media = media ?? Media(
         thumbnail: imageUrl ?? '',
         images: images ?? [],
         videos: videoUrl != null && videoUrl.isNotEmpty ? [videoUrl] : const [],
         threeSixtyImages: view360Url != null && view360Url.isNotEmpty ? [view360Url] : const [],
         arModel: arModelUrl ?? '',
       ),
       ratings = ratings ?? Ratings(average: rating ?? 4.5, count: reviews ?? 100),
       seller = seller ?? SellerInfo(id: vendorId ?? 'shopverse_seller', name: vendorName ?? 'ShopVerse Official'),
       delivery = delivery ?? (deliveryInfo != null ? DeliveryInfo(originalDeliveryText: deliveryInfo) : DeliveryInfo()),
       returnPolicy = returnPolicy is ReturnPolicy
           ? returnPolicy
           : ReturnPolicy(originalText: returnPolicy is String ? returnPolicy : null),
       warranty = warranty is WarrantyInfo
           ? warranty
           : WarrantyInfo(originalText: warranty is String ? warranty : null),
       attributes = attributes ?? specifications ?? const {},
       flags = flags ?? ProductFlags(featured: isFeatured ?? false, bestSeller: isBestSeller ?? false, newArrival: isNew ?? false);

  // --- Backwards Compatibility Getters ---
  double get price => pricing.currentPrice;
  double get oldPrice => pricing.originalPrice;
  String get imageUrl => media.thumbnail;
  List<String> get images => media.images;
  String get category => categoryId;
  String get subcategory => subcategoryId;
  double get rating => ratings.average;
  int get reviews => ratings.count;
  int get stock => inventory.stock;
  int get lowStockThreshold => inventory.lowStockThreshold;
  String get sku => inventory.sku;
  String get vendorName => seller.name;
  String get vendorId => seller.id;
  bool get isFeatured => flags.featured;
  bool get isBestSeller => flags.bestSeller;
  bool get isNew => flags.newArrival;
  Map<String, dynamic> get specifications => attributes;
  String? get arModelUrl => media.arModel != null && media.arModel!.isNotEmpty ? media.arModel : null;
  String? get videoUrl => media.videos.isNotEmpty ? media.videos.first : null;
  String? get view360Url => media.threeSixtyImages.isNotEmpty ? media.threeSixtyImages.first : null;
  String? get deliveryInfo => delivery.originalDeliveryText;

  int get discount {
    if (pricing.discountPercentage > 0) return pricing.discountPercentage.toInt();
    if (pricing.originalPrice > pricing.currentPrice) {
       return (((pricing.originalPrice - pricing.currentPrice) / pricing.originalPrice) * 100).round();
    }
    return 0;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      brand: json['brand'] ?? json['vendorName'] ?? 'ShopVerse',
      categoryId: json['categoryId'] ?? json['category'] ?? '', 
      subcategoryId: json['subcategoryId'] ?? json['subcategory'] ?? '',
      description: json['description'] ?? '',
      shortDescription: json['shortDescription'] ?? '',
      pricing: json['pricing'] != null 
          ? Pricing.fromJson(json['pricing']) 
          : Pricing(currentPrice: (json['price'] ?? 0.0).toDouble(), originalPrice: (json['oldPrice'] ?? 0.0).toDouble()),
      inventory: json['inventory'] != null 
          ? Inventory.fromJson(json['inventory']) 
          : Inventory(stock: json['stock'] ?? 50, lowStockThreshold: json['lowStockThreshold'] ?? 5),
      media: json['media'] != null 
          ? Media.fromJson(json['media']) 
          : Media(thumbnail: json['imageUrl'] ?? '', images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? []),
      ratings: json['ratings'] != null 
          ? Ratings.fromJson(json['ratings']) 
          : Ratings(average: (json['rating'] ?? 4.5).toDouble(), count: json['reviews'] ?? 100),
      seller: json['seller'] != null 
          ? SellerInfo.fromJson(json['seller']) 
          : SellerInfo(id: json['vendorId'] ?? 'shopverse_official', name: json['vendorName'] ?? 'ShopVerse Official'),
      delivery: json['delivery'] != null 
          ? DeliveryInfo.fromJson(json['delivery']) 
          : DeliveryInfo(originalDeliveryText: json['deliveryInfo']),
      returnPolicy: json['returnPolicy'] != null 
          ? ReturnPolicy.fromJson(json['returnPolicy']) 
          : ReturnPolicy(originalText: json['returnPolicy']),
      warranty: json['warranty'] != null 
          ? WarrantyInfo.fromJson(json['warranty']) 
          : WarrantyInfo(originalText: json['warranty']),
      attributes: (json['attributes'] is Map) 
          ? Map<String, dynamic>.from(json['attributes']) 
          : (json['specifications'] is Map ? Map<String, dynamic>.from(json['specifications']) : {}),
      compatibility: (json['compatibility'] as List?)?.map((e) => ProductCompatibility.fromJson(e)).toList() ?? [],
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      flags: json['flags'] != null 
          ? ProductFlags.fromJson(json['flags']) 
          : ProductFlags(featured: json['isFeatured'] ?? false, bestSeller: json['isBestSeller'] ?? false, newArrival: json['isNew'] ?? true),
      variants: (json['variants'] as List?)?.map((e) => ProductVariant.fromJson(e)).toList() ?? [],
      isVeg: json['isVeg'] ?? true,
      unit: json['unit'] ?? 'unit',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'brand': brand,
      'categoryId': categoryId,
      'subcategoryId': subcategoryId,
      'description': description,
      'shortDescription': shortDescription,
      'pricing': pricing.toJson(),
      'inventory': inventory.toJson(),
      'media': media.toJson(),
      'ratings': ratings.toJson(),
      'seller': seller.toJson(),
      'delivery': delivery.toJson(),
      'returnPolicy': returnPolicy.toJson(),
      'warranty': warranty.toJson(),
      'attributes': attributes,
      'compatibility': compatibility.map((e) => e.toJson()).toList(),
      'tags': tags,
      'flags': flags.toJson(),
      'variants': variants.map((e) => e.toJson()).toList(),
      // Legacy fields
      'isVeg': isVeg,
      'unit': unit,
    };
  }
}
