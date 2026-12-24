import 'package:shoplite/features/products/data/datasources/promo_local_data_source.dart';
import 'package:shoplite/features/products/domain/entities/promo_banner.dart';
import 'package:shoplite/features/products/domain/repositories/promo_repository.dart';

/// Real PromoRepository: reads the banner from the local data source.
class PromoRepositoryImpl implements PromoRepository {
  const PromoRepositoryImpl(this._local);

  final PromoLocalDataSource _local;

  @override
  PromoBanner getBanner() => _local.getBanner();
}
