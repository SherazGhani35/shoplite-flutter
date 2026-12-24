import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/features/products/domain/entities/category.dart';

part 'category_dto.freezed.dart';
part 'category_dto.g.dart';

/// One item from GET /products/categories.
@freezed
abstract class CategoryDto with _$CategoryDto {
  const CategoryDto._();

  // "url" is left out: the app builds its own URLs from the slug.
  const factory CategoryDto({required String slug, required String name}) =
      _CategoryDto;

  factory CategoryDto.fromJson(Map<String, dynamic> json) =>
      _$CategoryDtoFromJson(json);

  /// Maps API data to the domain entity.
  Category toEntity() => Category(slug: slug, name: name);
}
