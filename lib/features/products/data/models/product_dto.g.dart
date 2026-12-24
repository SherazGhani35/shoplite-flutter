// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductDto _$ProductDtoFromJson(Map<String, dynamic> json) => _ProductDto(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String,
  category: json['category'] as String,
  price: (json['price'] as num).toDouble(),
  discountPercentage: (json['discountPercentage'] as num).toDouble(),
  rating: (json['rating'] as num).toDouble(),
  stock: (json['stock'] as num).toInt(),
  brand: json['brand'] as String?,
  availabilityStatus: json['availabilityStatus'] as String,
  thumbnail: json['thumbnail'] as String,
  images:
      (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  shippingInformation: json['shippingInformation'] as String,
  warrantyInformation: json['warrantyInformation'] as String,
  returnPolicy: json['returnPolicy'] as String,
  reviews:
      (json['reviews'] as List<dynamic>?)
          ?.map((e) => ReviewDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ProductDtoToJson(_ProductDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'category': instance.category,
      'price': instance.price,
      'discountPercentage': instance.discountPercentage,
      'rating': instance.rating,
      'stock': instance.stock,
      'brand': instance.brand,
      'availabilityStatus': instance.availabilityStatus,
      'thumbnail': instance.thumbnail,
      'images': instance.images,
      'shippingInformation': instance.shippingInformation,
      'warrantyInformation': instance.warrantyInformation,
      'returnPolicy': instance.returnPolicy,
      'reviews': instance.reviews,
    };
