import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shoplite/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:shoplite/core/network/dio_client.dart';
import 'package:shoplite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:shoplite/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:shoplite/features/auth/domain/repositories/auth_repository.dart';

/// One secure storage instance for the app.
/// Tests can override this provider with a mock.
final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

/// Gives the local data source its storage.
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSource(ref.watch(secureStorageProvider)),
);

// Gives the Remote auth data source provider to login
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(dioProvider)),
);

/// Gives the remote data source the shared Dio instance.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    remote: ref.watch(authRemoteDataSourceProvider),
    local: ref.watch(authLocalDataSourceProvider),
  ),
);
