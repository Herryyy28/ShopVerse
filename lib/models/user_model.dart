import 'package:shopverse/models/address_model.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? profileImageUrl;
  final String role; // 'customer' or 'admin'
  final double walletBalance;
  final List<String> wishlist;
  final DateTime createdAt;
  final String? storeName;
  final String? storeBannerUrl;
  final List<AddressModel> addresses;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.profileImageUrl,
    this.role = 'customer',
    this.walletBalance = 0.0,
    this.wishlist = const [],
    required this.createdAt,
    this.storeName,
    this.storeBannerUrl,
    this.addresses = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'role': role,
      'walletBalance': walletBalance,
      'wishlist': wishlist,
      'createdAt': createdAt.toIso8601String(),
      'storeName': storeName,
      'storeBannerUrl': storeBannerUrl,
      'addresses': addresses.map((a) => a.toJson()).toList(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      profileImageUrl: json['profileImageUrl'],
      role: json['role'] ?? 'customer',
      walletBalance: (json['walletBalance'] ?? 0.0).toDouble(),
      wishlist: (json['wishlist'] is List) ? List<String>.from(json['wishlist']) : [],
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt']) ?? DateTime.now())
          : DateTime.now(),
      storeName: json['storeName'],
      storeBannerUrl: json['storeBannerUrl'],
      addresses: (json['addresses'] is List)
          ? (json['addresses'] as List)
              .map((x) => AddressModel.fromJson(x as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? profileImageUrl,
    double? walletBalance,
    List<String>? wishlist,
    String? storeName,
    String? storeBannerUrl,
    List<AddressModel>? addresses,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role,
      walletBalance: walletBalance ?? this.walletBalance,
      wishlist: wishlist ?? this.wishlist,
      createdAt: createdAt,
      storeName: storeName ?? this.storeName,
      storeBannerUrl: storeBannerUrl ?? this.storeBannerUrl,
      addresses: addresses ?? this.addresses,
    );
  }
}
