import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/offline/application/offline_sync_service.dart';
import '../../features/offline/data/offline_store.dart';
import '../../features/offline/domain/offline_sale.dart';
import '../connectivity/connectivity_monitor.dart';

part 'app_mode_state.dart';

typedef RunSync =
    Future<SyncReport> Function({Set<String>? onlyIds, bool includeFailed});

/// App-wide online/offline mode. Never switches on its own: it raises a
/// [ModePrompt] and waits for the cashier to confirm (spec D13).
///
/// [ModePrompt.goOffline] is shown as a "reconnecting" dialog: while it is up
/// the monitor polls fast, and the first reachable answer clears the prompt,
/// so a short blip passes without the cashier doing anything. Offline, the
/// monitor polls fast too and [AppModeState.networkBack] lights the banner
/// the moment the server answers again.
class AppModeCubit extends Cubit<AppModeState> {
  AppModeCubit({
    required Stream<ConnectivityEvent> connectivity,
    required Future<bool> Function() checkNow,
    required OfflineStore store,
    required RunSync sync,
    required String? Function() currentCashierId,
    DateTime Function()? clock,
    void Function(bool fast)? setFastPolling,
    this.postponeFor = const Duration(minutes: 5),
  }) : _checkNow = checkNow, // ignore: prefer_initializing_formals
       _setFastPolling = setFastPolling, // ignore: prefer_initializing_formals
       _store = store,
       _sync = sync, // ignore: prefer_initializing_formals
       _cashierId = currentCashierId, // ignore: prefer_initializing_formals
       _clock = clock ?? DateTime.now,
       super(
         AppModeState(
           mode: store.isOfflineMode ? AppMode.offline : AppMode.online,
         ),
       ) {
    _subscription = connectivity.listen(_onConnectivity);
    _store.addListener(refreshCounts);
    refreshCounts();
    _syncPolling(state);
  }

  final void Function(bool fast)? _setFastPolling;
  bool? _fastPolling;

  final Duration postponeFor;
  final Future<bool> Function() _checkNow;
  final OfflineStore _store;
  final RunSync _sync;
  final String? Function() _cashierId;
  final DateTime Function() _clock;
  late final StreamSubscription<ConnectivityEvent> _subscription;

  DateTime? _declinedAt;
  DateTime? _postponedAt;

  /// Fast polling while waiting for the connection: the reconnecting dialog
  /// is up, or the till is offline and the network is not back yet.
  static bool _wantsFastPolling(AppModeState state) =>
      state.prompt == ModePrompt.goOffline ||
      (state.mode == AppMode.offline && !state.networkBack);

  void _syncPolling(AppModeState state) {
    final fast = _wantsFastPolling(state);
    if (fast == _fastPolling) return;
    _fastPolling = fast;
    _setFastPolling?.call(fast);
  }

  @override
  void onChange(Change<AppModeState> change) {
    super.onChange(change);
    _syncPolling(change.nextState);
  }

  void _onConnectivity(ConnectivityEvent event) {
    switch (state.mode) {
      case AppMode.online:
        if (event.reachable) {
          _declinedAt = null;
          if (state.prompt == ModePrompt.goOffline) {
            emit(state.copyWith(prompt: ModePrompt.none));
          }
          return;
        }
        if (state.prompt != ModePrompt.none) return;
        if (_declinedAt != null && !event.fromUserRequest) return;
        emit(state.copyWith(prompt: ModePrompt.goOffline));
      case AppMode.offline:
        if (!event.reachable) {
          emit(
            state.copyWith(
              networkBack: false,
              prompt: state.prompt == ModePrompt.goOnline
                  ? ModePrompt.none
                  : null,
            ),
          );
          return;
        }
        if (state.prompt != ModePrompt.none || _isPostponed) {
          emit(state.copyWith(networkBack: true));
          return;
        }
        emit(state.copyWith(networkBack: true, prompt: ModePrompt.goOnline));
      case AppMode.syncing:
        return;
    }
  }

  bool get _isPostponed =>
      _postponedAt != null && _clock().difference(_postponedAt!) < postponeFor;

  Future<void> acceptOffline() async {
    _declinedAt = null;
    await _store.setOfflineMode(true);
    emit(
      state.copyWith(
        mode: AppMode.offline,
        prompt: ModePrompt.none,
        networkBack: false,
      ),
    );
  }

  void declineOffline() {
    _declinedAt = _clock();
    emit(state.copyWith(prompt: ModePrompt.none));
  }

  /// "Onlaynni tekshirish". Ignores the postpone window on purpose.
  Future<bool> checkOnlineNow() async {
    final reachable = await _checkNow();
    if (state.mode == AppMode.offline) {
      emit(
        state.copyWith(
          networkBack: reachable,
          prompt: reachable ? ModePrompt.goOnline : null,
        ),
      );
    }
    return reachable;
  }

  void postponeOnline() {
    _postponedAt = _clock();
    emit(state.copyWith(prompt: ModePrompt.none));
  }

  Future<void> acceptOnline() async {
    emit(
      state.copyWith(
        mode: AppMode.syncing,
        prompt: ModePrompt.none,
        clearReport: true,
      ),
    );
    var report = await _sync();
    if (report.transportFailed && !report.serverReachable) {
      // The connection itself failed: genuinely still offline.
      _postponedAt = _clock();
      emit(
        state.copyWith(
          mode: AppMode.offline,
          lastReport: report,
          networkBack: false,
        ),
      );
      return;
    }
    // Any HTTP answer (even a 5xx) proves the server is reachable. Locking
    // the till offline on a persistent server error would also block
    // logout forever, so go online; the sales stay pending (Unsynced tab)
    // and the report tells the cashier what went wrong.
    _postponedAt = null;
    await _store.setOfflineMode(false);
    if (!report.transportFailed && _hasPendingSales()) {
      // Sales rung up while the queue was replaying (mode `syncing` still
      // sells offline) missed that run. Switch online first so no new sale
      // can be queued, then give them exactly one more run.
      emit(state.copyWith(mode: AppMode.online));
      report = _merge(report, await _sync());
    }
    emit(
      state.copyWith(
        mode: AppMode.online,
        lastReport: report,
        networkBack: false,
      ),
    );
  }

  bool _hasPendingSales() {
    final cashierId = _cashierId();
    if (cashierId == null) return false;
    return _store.sales(cashierId: cashierId).any((sale) => !sale.isFailed);
  }

  static SyncReport _merge(SyncReport first, SyncReport second) => SyncReport(
    syncedCount: first.syncedCount + second.syncedCount,
    failed: [...first.failed, ...second.failed],
    transportError: second.transportError,
    serverReachable: second.serverReachable,
  );

  /// The Unsynced page's Retry. Resends failed sales too; online only.
  Future<SyncReport> retry({Set<String>? ids}) async {
    if (state.mode != AppMode.online) return SyncReport.empty;
    final report = await _sync(onlyIds: ids, includeFailed: true);
    emit(state.copyWith(lastReport: report));
    return report;
  }

  void reportShown() => emit(state.copyWith(clearReport: true));

  /// Also called by the shell after login — the counts belong to whoever is
  /// signed in.
  void refreshCounts() {
    if (isClosed) return;
    final cashierId = _cashierId();
    final sales = cashierId == null
        ? const <OfflineSale>[]
        : _store.sales(cashierId: cashierId);
    final failed = sales.where((sale) => sale.isFailed).length;
    emit(
      state.copyWith(pendingCount: sales.length - failed, failedCount: failed),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    _store.removeListener(refreshCounts);
    return super.close();
  }
}
