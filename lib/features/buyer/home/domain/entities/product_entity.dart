import 'package:equatable/equatable.dart';

/// Pure domain entity representing a Bazaarly marketplace product listing.
class ProductEntity extends Equatable {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.imagePath,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final double price;
  final int stock;
  final String imagePath;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isInStock => stock > 0;

  @override
  List<Object?> get props => [
        id,
        name,
        price,
        stock,
        imagePath,
        ownerId,
        createdAt,
        updatedAt,
      ];
}
