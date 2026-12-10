import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches_controller.dart';
import '../../../core/network/connectivity_checker.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../../../core/time/clock.dart';
import '../domain/repositories/notice_repository.dart';
import 'api/notice_api_paths.dart';
import 'datasources/notice_read_state_store.dart';
import 'datasources/notice_remote_data_source.dart';
import 'mock/mock_api_config.dart';
import 'mock/mock_notice_api_adapter.dart';
import 'mock/mock_notice_database.dart';
import 'repositories/notice_repository_impl.dart';

part 'notice_data_providers.g.dart';

// Dependency graph of the data layer. Only the composition root
// (app/bootstrap.dart) reads these; presentation sees `NoticeRepository`.

@Riverpod(keepAlive: true)
MockApiConfig mockApiConfig(Ref ref) => const MockApiConfig();

@Riverpod(keepAlive: true)
MockNoticeDatabase mockNoticeDatabase(Ref ref) => MockNoticeDatabase(
  loadSeed: () => rootBundle.loadString(MockApiConfig.seedAsset),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
Dio noticeDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: NoticeApiPaths.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  dio.httpClientAdapter = MockNoticeApiAdapter(
    database: ref.watch(mockNoticeDatabaseProvider),
    failurePlan: ref.watch(debugSwitchesControllerProvider.notifier),
    connectivity: ref.watch(connectivityCheckerProvider),
    config: ref.watch(mockApiConfigProvider),
  );
  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
NoticeRemoteDataSource noticeRemoteDataSource(Ref ref) =>
    DioNoticeRemoteDataSource(ref.watch(noticeDioProvider));

@Riverpod(keepAlive: true)
NoticeReadStateStore noticeReadStateStore(Ref ref) =>
    SharedPrefsNoticeReadStateStore(ref.watch(sharedPreferencesProvider));

@Riverpod(keepAlive: true)
NoticeRepository noticeRepositoryImpl(Ref ref) => NoticeRepositoryImpl(
  remote: ref.watch(noticeRemoteDataSourceProvider),
  readStateStore: ref.watch(noticeReadStateStoreProvider),
);
