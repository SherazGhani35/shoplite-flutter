import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/features/products/data/models/product_dto.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';

part 'product_page_dto.freezed.dart';
part 'product_page_dto.g.dart';

/// The list response of /products, /products/category/{slug} and /products/search.
@freezed
abstract class ProductPageDto with _$ProductPageDto {
  const ProductPageDto._();

  const factory ProductPageDto({
    required List<ProductDto> products,
    required int total,
    required int skip,
    required int limit,
  }) = _ProductPageDto;

  factory ProductPageDto.fromJson(Map<String, dynamic> json) =>
      _$ProductPageDtoFromJson(json);

  /// Maps API data to the domain entity.
  ProductPage toEntity() => ProductPage(
    products: products.map((product) => product.toEntity()).toList(),
    total: total,
    skip: skip,
    limit: limit,
  );
}
