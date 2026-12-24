import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/core/network/dio_client.dart';
import 'package:shoplite/features/products/data/datasources/product_remote_data_source.dart';
import 'package:shoplite/features/products/data/repositories/product_repository_impl.dart';
import 'package:shoplite/features/products/domain/repositories/product_repository.dart';

/// Gives the remote data source the shared Dio instance.
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>(
  (ref) => ProductRemoteDataSource(ref.watch(dioProvider)),
);

/// The repository notifiers use. Tests override it with a mock.
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(productRemoteDataSourceProvider)),
);
