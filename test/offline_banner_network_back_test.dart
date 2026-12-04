import 'dart:async';
import 'dart:typed_data';

import 'package:cashier_app/core/connectivity/connectivity_monitor.dart';
import 'package:cashier_app/core/offline/app_mode_cubit.dart';
import 'package:cashier_app/core/offline/widgets/offline_banner.dart';
import 'package:cashier_app/features/offline/application/offline_sync_service.dart';
import 'package:cashier_app/features/offline/data/offline_store.dart';
import 'package:cashier_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late OfflineStore store;
  late StreamController<ConnectivityEvent> events;

  setUp(() async {
    store = OfflineStore(
      await Hive.openBox<dynamic>(OfflineStore.boxName, bytes: Uint8List(0)),
    );
    events = StreamController<ConnectivityEvent>.broadcast();
  });

  tearDown(() async {
    await events.close();
    await Hive.close();
  });

  testWidgets('offline banner turns into a pulsing "internet is back" strip '
      'that takes the till online', (tester) async {
    await store.setOfflineMode(true);
    final cubit = AppModeCubit(
      connectivity: events.stream,
      checkNow: () async => true,
      store: store,
      sync: ({Set<String>? onlyIds, bool includeFailed = false}) async =>
          SyncReport.empty,
      currentCashierId: () => 'cashier-1',
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalization.delegate],
        supportedLocales: AppLocalization.delegate.supportedLocales,
        locale: const Locale('en'),
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: OfflineBanner()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('OFFLINE · 0 sales waiting'), findsOneWidget);
    expect(find.byType(NetworkBackStrip), findsNothing);

    events.add(const ConnectivityEvent(reachable: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(NetworkBackStrip), findsOneWidget);
    expect(
      find.text('INTERNET IS BACK · 0 sales waiting to be sent'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('go-online-now')));
    await tester.pumpAndSettle();
    expect(cubit.state.mode, AppMode.online);
    expect(find.byType(NetworkBackStrip), findsNothing);
  });
}
