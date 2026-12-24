import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/features/products/domain/entities/review.dart';

part 'review_dto.freezed.dart';
part 'review_dto.g.dart';

/// One review inside a product's JSON.
@freezed
abstract class ReviewDto with _$ReviewDto {
  // Private constructor: lets this freezed class have toEntity().
  const ReviewDto._();

  // reviewerEmail is left out: the app never shows it.
  const factory ReviewDto({
    required int rating,
    required String comment,
    required DateTime date,
    required String reviewerName,
  }) = _ReviewDto;

  factory ReviewDto.fromJson(Map<String, dynamic> json) =>
      _$ReviewDtoFromJson(json);

  /// Maps API data to the domain entity.
  Review toEntity() => Review(
    rating: rating,
    comment: comment,
    date: date,
    reviewerName: reviewerName,
  );
}
