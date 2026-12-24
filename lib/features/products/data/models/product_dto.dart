import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/features/products/data/models/review_dto.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

/// A product exactly as DummyJSON sends it.
@freezed
abstract class ProductDto with _$ProductDto {
  // Private constructor: lets this freezed class have toEntity().
  const ProductDto._();

  // Keys match the JSON; fields the app doesn't use (sku, meta...) are skipped.
  const factory ProductDto({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required double discountPercentage,
    required double rating,
    required int stock,
    // Missing for some categories (e.g. groceries).
    String? brand,
    required String availabilityStatus,
    required String thumbnail,
    @Default([]) List<String> images,
    required String shippingInformation,
    required String warrantyInformation,
    required String returnPolicy,
    @Default([]) List<ReviewDto> reviews,
  }) = _ProductDto;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  /// Maps API data to the domain entity.
  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    category: category,
    // The only place a price double becomes cents.
    priceCents: (price * 100).round(),
    discountPercentage: discountPercentage,
    rating: rating,
    stock: stock,
    brand: brand,
    availabilityStatus: _parseStatus(availabilityStatus),
    thumbnail: thumbnail,
    images: images,
    shippingInformation: shippingInformation,
    warrantyInformation: warrantyInformation,
    returnPolicy: returnPolicy,
    reviews: reviews.map((review) => review.toEntity()).toList(),
  );

  // Unknown text falls back to inStock, so one odd value can't break a list.
  static AvailabilityStatus _parseStatus(String value) => switch (value) {
    'Low Stock' => AvailabilityStatus.lowStock,
    'Out of Stock' => AvailabilityStatus.outOfStock,
    _ => AvailabilityStatus.inStock,
  };
}
