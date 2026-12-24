import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';

part 'home_products_state.freezed.dart';

@freezed
abstract class HomeProductsState with _$HomeProductsState {
  const HomeProductsState._();

  const factory HomeProductsState({
    required List<Product> products,
    required int total,
    @Default(false) bool isLoadingMore,
    Failure? loadMoreFailure,
  }) = _HomeProductsState;

  bool get hasMore => products.length < total;
}
