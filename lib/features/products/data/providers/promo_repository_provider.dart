import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/features/products/data/datasources/promo_local_data_source.dart';
import 'package:shoplite/features/products/data/repositories/promo_repository_impl.dart';
import 'package:shoplite/features/products/domain/repositories/promo_repository.dart';

final promoRepositoryProvider = Provider<PromoRepository>(
  (ref) => const PromoRepositoryImpl(PromoLocalDataSource()),
);
