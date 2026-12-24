import 'package:shoplite/features/products/domain/entities/review.dart';

/// The three values DummyJSON sends in availabilityStatus.
enum AvailabilityStatus { inStock, lowStock, outOfStock }

/// A product as the app uses it (pure Dart, no JSON here).
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priceCents,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.availabilityStatus,
    required this.thumbnail,
    required this.images,
    required this.shippingInformation,
    required this.warrantyInformation,
    required this.returnPolicy,
    required this.reviews,
  });

  final int id;
  final String title;
  final String description;

  /// Category slug, e.g. "beauty".
  final String category;

  /// Original price in cents (9.99 -> 999), so money is never a double.
  final int priceCents;

  /// 10.48 means 10.48% off.
  final double discountPercentage;

  /// 0-5 with 2 decimals; the UI shows 1 (4.94 -> 4.9).
  final double rating;
  final int stock;

  /// Missing for some categories (e.g. groceries), so the UI hides it.
  final String? brand;
  final AvailabilityStatus availabilityStatus;
  final String thumbnail;
  final List<String> images;
  final String shippingInformation;
  final String warrantyInformation;
  final String returnPolicy;
  final List<Review> reviews;

  // Pricing rule: price × (1 − discount / 100), rounded to whole cents.
  int get discountedPriceCents =>
      (priceCents * (1 - discountPercentage / 100)).round();

  // Money saved on one item; the cart's Discount line adds these up.
  int get discountCents => priceCents - discountedPriceCents;

  bool get isOutOfStock => availabilityStatus == AvailabilityStatus.outOfStock;
}
