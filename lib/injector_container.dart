import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce/hive.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'constants/app_constants.dart';
import 'core/connectivity/connectivity_monitor.dart';
import 'core/connectivity/outage_tracker.dart';
import 'core/lan_bridge/lan_bridge_control_client.dart';
import 'core/lan_bridge/terminal_token_issuer.dart';
import 'core/local_source/local_source.dart';
import 'core/localization/locale_cubit.dart';
import 'core/network/api_client.dart';
import 'core/network/token_refresher.dart';
import 'core/offline/app_mode_cubit.dart';
import 'core/printing/parking_receipt_dispatcher.dart';
import 'core/printing/parking_receipt_notice.dart';
import 'core/printing/parking_receipt_printer.dart';
import 'core/terminal/terminal_heartbeat_service.dart';
import 'core/update/release_source.dart';
import 'core/update/update_failure_log.dart';
import 'core/update/update_service.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/presentation/bloc/login_bloc.dart';
import 'features/offline/application/offline_checkout.dart';
import 'features/offline/application/offline_sync_service.dart';
import 'features/offline/data/offline_store.dart';
import 'features/offline/data/offline_sync_remote_data_source.dart';
import 'features/pos_account/data/pos_account_remote_data_source.dart';
import 'features/birthday_parties/data/birthday_parties_repository.dart';
import 'features/inside/data/inside_repository.dart';
import 'features/inside/presentation/bloc/inside_cubit.dart';
import 'features/pos_account/data/pos_account_repository_impl.dart';
import 'features/pos_account/presentation/bloc/pos_account_bloc.dart';
import 'features/pos_sale/data/pos_sale_remote_data_source.dart';
import 'features/pos_sale/data/pos_sale_repository_impl.dart';
import 'features/pos_sale/presentation/bloc/pos_sale_bloc.dart';
import 'features/products/data/products_remote_data_source.dart';
import 'features/products/data/products_repository_impl.dart';
import 'features/products/presentation/bloc/products_bloc.dart';
import 'features/sales_history/data/sales_history_remote_data_source.dart';
import 'features/sales_history/data/sales_history_repository.dart';
import 'features/sales_history/presentation/bloc/sales_history_bloc.dart';
import 'features/shift/data/shift_remote_data_source.dart';
import 'features/shift/data/shift_repository_impl.dart';
import 'features/shift/presentation/bloc/shift_bloc.dart';
import 'features/visit_history/data/visit_history_repository.dart';
import 'features/visit_history/presentation/bloc/visit_history_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  await _initHive();
  sl.registerLazySingleton<ParkingReceiptDispatcher>(
    () => ParkingReceiptDispatcher(
      sl(),
      printReceipt: ParkingReceiptPrinter.printReceipt,
      onUnconfirmed: showParkingReceiptNotice,
    ),
  );

  sl.registerLazySingleton<TokenRefresher>(() => TokenRefresher(sl()));
  sl.registerLazySingleton<ConnectivityMonitor>(
    () => ConnectivityMonitor(
      probe: httpHealthProbe(
        () =>
            sl<LocalSource>().getApiBaseUrl() ?? AppConstants.defaultApiBaseUrl,
      ),
    ),
  );
  sl.registerLazySingleton<Dio>(
    () => buildDio(
      sl(),
      sl(),
      onConnectionFailure: sl<ConnectivityMonitor>().reportRequestFailure,
    ),
  );

  // Read once at startup: the version is fixed for the process lifetime, and
  // reading it eagerly keeps every consumer synchronous.
  final packageInfo = await PackageInfo.fromPlatform();
  sl.registerSingleton<UpdateService>(
    UpdateService(
      // Park networks block github.com: the backend mirror comes first,
      // GitHub stays as the fallback for an older backend without it.
      source: FallbackReleaseSource(
        primary: BackendReleaseSource(
          api: sl<Dio>(),
          hasSession: () => sl<LocalSource>().getAccessToken() != null,
        ),
        fallback: GithubReleaseSource(),
      ),
      currentVersion: packageInfo.version,
      supportDirectory: getApplicationSupportDirectory,
    ),
  );

  sl.registerSingleton<UpdateFailureLog>(
    UpdateFailureLog(localSource: sl(), currentVersion: packageInfo.version),
  );

  sl.registerFactory<LocaleCubit>(() => LocaleCubit(sl()));

  _authFeature();
  _offlineFeature();
  _shiftFeature();
  _productsFeature();
  _posAccountFeature();
  _posSaleFeature();
  _salesHistoryFeature();
  _insideFeature();
  _visitHistoryFeature();
  _birthdayPartiesFeature();
  _terminalFeature(packageInfo.version);
  _connectivityFeature(packageInfo.version);
  _lanBridgeFeature(packageInfo.version);
}

/// Lazy and not started here (see [_terminalFeature]): `main()` starts it.
void _connectivityFeature(String appVersion) {
  String apiBaseUrl() =>
      sl<LocalSource>().getApiBaseUrl() ?? AppConstants.defaultApiBaseUrl;
  sl.registerLazySingleton<OutageTracker>(
    () => OutageTracker(
      events: sl<ConnectivityMonitor>().events,
      modeStates: sl<AppModeCubit>().stream,
      box: sl<LocalSource>().box,
      api: sl<Dio>(),
      hasSession: () => sl<LocalSource>().getAccessToken() != null,
      terminalId: sl<LocalSource>().getTerminalId,
      appVersion: appVersion,
      hostname: () => Platform.localHostname,
      apiHost: () => Uri.tryParse(apiBaseUrl())?.host,
    ),
    dispose: (tracker) => tracker.dispose(),
  );
}

/// Lazy and not started here: `main()` starts it, so `init()` in tests
/// never leaves a periodic timer behind. `sl.reset()` disposes it.
void _terminalFeature(String appVersion) {
  sl.registerLazySingleton<TerminalHeartbeatService>(
    () => TerminalHeartbeatService(
      api: sl<Dio>(),
      hasSession: () => sl<LocalSource>().getAccessToken() != null,
      sessionChanges: sl<LocalSource>().watchAccessToken(),
      terminalId: sl<LocalSource>().getTerminalId,
      appVersion: appVersion,
      modeState: () => sl<AppModeCubit>().state,
      modeStates: sl<AppModeCubit>().stream,
      // Every cashier's queue on this till, failed sales included.
      unsyncedSales: () => sl<OfflineStore>().sales().length,
      lastUpdateFailure: sl<UpdateFailureLog>().current,
      hostname: () => Platform.localHostname,
      osVersion: () => Platform.operatingSystemVersion,
      branchId: sl<LocalSource>().getBranchId,
      onPrintParkingReceipt: (value) =>
          unawaited(sl<LocalSource>().setPrintParkingReceipt(value)),
      onPrintEntryQr: (value) =>
          unawaited(sl<LocalSource>().setPrintEntryQr(value)),
    ),
    dispose: (service) => service.dispose(),
  );
}

void _birthdayPartiesFeature() {
  sl.registerLazySingleton<BirthdayPartiesRepository>(
    () => BirthdayPartiesRepository(sl()),
  );
}

/// LAN bridge: the token issuer (needs a cashier session to mint the
/// terminal token) and the control client (needs only that token, so it
/// stays connected after a logout). Lazy and started by `main()`, like the
/// heartbeat; `sl.reset()` disposes both.
void _lanBridgeFeature(String appVersion) {
  sl.registerLazySingleton<TerminalTokenIssuer>(
    () => TerminalTokenIssuer(
      api: sl<Dio>(),
      hasSession: () => sl<LocalSource>().getAccessToken() != null,
      sessionChanges: sl<LocalSource>().watchAccessToken(),
      terminalId: sl<LocalSource>().getTerminalId,
      saveToken: sl<LocalSource>().setTerminalToken,
    ),
    dispose: (issuer) => issuer.dispose(),
  );
  sl.registerLazySingleton<LanBridgeControlClient>(
    () => LanBridgeControlClient(
      apiBaseUrl: () =>
          sl<LocalSource>().getApiBaseUrl() ?? AppConstants.defaultApiBaseUrl,
      terminalToken: sl<LocalSource>().getTerminalToken,
      tokenChanges: sl<LocalSource>().watchTerminalToken(),
      forgetToken: () => sl<LocalSource>().setTerminalToken(null),
      terminalId: sl<LocalSource>().getTerminalId,
      appVersion: appVersion,
      hostname: () => Platform.localHostname,
      // `syncing` is online (the queue is draining): keep the control socket.
      isOnline: () => sl<AppModeCubit>().state.mode != AppMode.offline,
      onlineChanges: sl<AppModeCubit>().stream,
    ),
    dispose: (client) => client.dispose(),
  );
}

void _visitHistoryFeature() {
  sl.registerFactory<VisitHistoryCubit>(() => VisitHistoryCubit(sl()));
  sl.registerLazySingleton<VisitHistoryRepository>(
    () => VisitHistoryRepository(sl()),
  );
}

void _insideFeature() {
  sl.registerFactory<InsideCubit>(() => InsideCubit(sl()));
  sl.registerLazySingleton<InsideRepository>(() => InsideRepository(sl()));
}

void _salesHistoryFeature() {
  sl.registerFactory<SalesHistoryBloc>(() => SalesHistoryBloc(sl(), sl()));
  sl.registerLazySingleton<SalesHistoryRepository>(
    () => SalesHistoryRepository(sl()),
  );
  sl.registerLazySingleton<SalesHistoryRemoteDataSource>(
    () => SalesHistoryRemoteDataSource(sl()),
  );
}

Future<void> _initHive() async {
  final dir = await getApplicationSupportDirectory();
  Hive.init(dir.path);
  final box = await Hive.openBox<dynamic>('cashier_app_box');
  sl.registerSingleton<LocalSource>(LocalSource(box));

  // Separate box: logout's clearSession() must never touch queued sales.
  final offlineBox = await Hive.openBox<dynamic>(OfflineStore.boxName);
  sl.registerSingleton<OfflineStore>(OfflineStore(offlineBox));
}

void _offlineFeature() {
  sl.registerLazySingleton<OfflineSyncRemoteDataSource>(
    () => OfflineSyncRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<OfflineSyncService>(
    () =>
        OfflineSyncService(sl(), sl(), () => sl<LocalSource>().getCashierId()),
  );
  // App-wide, like the connection itself — survives login/logout routes.
  sl.registerLazySingleton<AppModeCubit>(
    () => AppModeCubit(
      connectivity: sl<ConnectivityMonitor>().events,
      checkNow: sl<ConnectivityMonitor>().checkNow,
      store: sl(),
      sync: sl<OfflineSyncService>().sync,
      currentCashierId: () => sl<LocalSource>().getCashierId(),
      setFastPolling: sl<ConnectivityMonitor>().setFastPolling,
    ),
  );
}

void _authFeature() {
  sl.registerFactory<LoginBloc>(() => LoginBloc(sl()));

  sl.registerLazySingleton<LoginUseCase>(() => LoginUseCase(sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
}

void _shiftFeature() {
  sl.registerFactory<ShiftBloc>(() => ShiftBloc(sl()));

  sl.registerLazySingleton<ShiftRepository>(
    () => ShiftRepository(sl(), sl(), sl()),
  );

  sl.registerLazySingleton<ShiftRemoteDataSource>(
    () => ShiftRemoteDataSourceImpl(sl()),
  );
}

void _productsFeature() {
  sl.registerFactory<ProductsBloc>(() => ProductsBloc(sl()));

  sl.registerLazySingleton<ProductsRepository>(
    () => ProductsRepository(sl(), sl(), sl()),
  );

  sl.registerLazySingleton<ProductsRemoteDataSource>(
    () => ProductsRemoteDataSourceImpl(sl()),
  );
}

void _posAccountFeature() {
  sl.registerFactory<PosAccountBloc>(() => PosAccountBloc(sl(), sl(), sl()));

  sl.registerLazySingleton<PosAccountRepository>(
    () => PosAccountRepository(sl()),
  );

  sl.registerLazySingleton<PosAccountRemoteDataSource>(
    () => PosAccountRemoteDataSourceImpl(sl()),
  );
}

void _posSaleFeature() {
  sl.registerFactory<PosSaleBloc>(
    () => PosSaleBloc(
      sl(),
      sl(),
      sl(),
      offlineMode: sl<OfflineStore>().isOfflineMode,
      parkingReceipts: sl(),
    ),
  );
  sl.registerLazySingleton<OfflineCheckout>(() => OfflineCheckout(sl(), sl()));

  sl.registerLazySingleton<PosSaleRepository>(
    () => PosSaleRepository(sl(), sl()),
  );

  sl.registerLazySingleton<PosSaleRemoteDataSource>(
    () => PosSaleRemoteDataSourceImpl(sl()),
  );
}
