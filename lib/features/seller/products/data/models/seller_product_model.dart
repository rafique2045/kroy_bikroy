import '../../domain/entities/seller_product.dart';

/// Data model for owned seller product payloads (`/products`).
class SellerProductModel {
  const SellerProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.image,
    required this.user,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final double price;
  final int stock;
  final String image;
  final String user;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory SellerProductModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    final ownerId = rawUser is Map<String, dynamic>
        ? (rawUser['id'] ?? rawUser['_id'] ?? '').toString()
        : (rawUser ?? '').toString();

    return SellerProductModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      image: json['image'] as String? ?? '',
      user: ownerId,
      createdAt: _parseDate(json['createdAt'] as String?),
      updatedAt: _parseDate(json['updatedAt'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'image': image,
      'user': user,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  SellerProduct toEntity() {
    return SellerProduct(
      id: id,
      name: name,
      price: price,
      stock: stock,
      imagePath: image,
      ownerId: user,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static DateTime _parseDate(String? value) {
    if (value == null || value.isEmpty) {
      return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    }
    return DateTime.tryParse(value) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
}
