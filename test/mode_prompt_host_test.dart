import 'dart:async';
import 'dart:typed_data';

import 'package:cashier_app/core/connectivity/connectivity_monitor.dart';
import 'package:cashier_app/core/offline/app_mode_cubit.dart';
import 'package:cashier_app/core/offline/widgets/mode_prompt_host.dart';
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
  late AppModeCubit cubit;

  AppModeCubit buildCubit() => AppModeCubit(
    connectivity: events.stream,
    checkNow: () async => true,
    store: store,
    sync: ({Set<String>? onlyIds, bool includeFailed = false}) async =>
        const SyncReport(syncedCount: 2),
    currentCashierId: () => 'cashier-1',
  );

  setUp(() async {
    // In-memory box: real Hive file I/O inside testWidgets' FakeAsync zone
    // deadlocks (see global constraints).
    store = OfflineStore(
      await Hive.openBox<dynamic>(OfflineStore.boxName, bytes: Uint8List(0)),
    );
    events = StreamController<ConnectivityEvent>.broadcast();
  });

  tearDown(() async {
    await events.close();
    await Hive.close();
  });

  // The cubit is built inside the test body, not setUp: a bloc created
  // outside testWidgets' FakeAsync zone delivers its states on real
  // microtasks, which pump() never flushes.
  Future<void> pump(WidgetTester tester) async {
    cubit = buildCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalization.delegate],
        supportedLocales: AppLocalization.delegate.supportedLocales,
        locale: const Locale('en'),
        home: BlocProvider.value(
          value: cubit,
          child: const ModePromptHost(child: Scaffold(body: Text('till'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The reconnecting dialog's progress bar never settles: pump a few frames
  // instead of pumpAndSettle while it is up.
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void outage() => events.add(
    const ConnectivityEvent(reachable: false, fromUserRequest: true),
  );

  testWidgets('an outage waits for the internet and carries on by itself', (
    tester,
  ) async {
    await pump(tester);

    outage();
    await frames(tester);
    expect(find.text('Reconnecting…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Waiting for 3 s'), findsOneWidget);

    // The internet comes back: the dialog closes on its own, still online.
    events.add(const ConnectivityEvent(reachable: true));
    await frames(tester);
    expect(find.text('Reconnecting…'), findsNothing);
    expect(cubit.state.mode, AppMode.online);
    expect(cubit.state.prompt, ModePrompt.none);
    expect(find.text('Internet is back — carrying on'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('a long wait suggests offline mode; the cashier can go offline', (
    tester,
  ) async {
    await pump(tester);

    outage();
    await frames(tester);
    expect(
      find.text(
        'The internet is taking a while. To keep selling, you can '
        'switch to offline mode.',
      ),
      findsNothing,
    );

    await tester.pump(const Duration(seconds: 11));
    expect(
      find.text(
        'The internet is taking a while. To keep selling, you can '
        'switch to offline mode.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Go offline'));
    await frames(tester);
    expect(cubit.state.mode, AppMode.offline);
    expect(find.text('Reconnecting…'), findsNothing);
  });

  testWidgets('hiding keeps the till online', (tester) async {
    await pump(tester);

    outage();
    await frames(tester);
    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();

    expect(cubit.state.mode, AppMode.online);
    expect(find.text('Reconnecting…'), findsNothing);
  });

  testWidgets(
    'a sync report that arrives while the reconnecting dialog is open is '
    'shown once it closes',
    (tester) async {
      await pump(tester);

      outage();
      await frames(tester);
      expect(find.text('Reconnecting…'), findsOneWidget);

      // The Unsynced page's Retry finishes behind the dialog.
      await cubit.retry();
      await frames(tester);
      expect(cubit.state.lastReport, isNotNull);
      expect(find.text('2 sales synced, 0 failed.'), findsNothing);

      events.add(const ConnectivityEvent(reachable: true));
      await frames(tester);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('2 sales synced, 0 failed.'), findsOneWidget);
    },
  );

  testWidgets('back online: confirm, sync, then show the result', (
    tester,
  ) async {
    await store.setOfflineMode(true);
    await pump(tester);

    events.add(const ConnectivityEvent(reachable: true));
    await tester.pumpAndSettle();
    expect(find.text('Internet is back'), findsOneWidget);

    await tester.tap(find.text('Yes, sync'));
    await tester.pumpAndSettle();

    expect(cubit.state.mode, AppMode.online);
    expect(find.text('2 sales synced, 0 failed.'), findsOneWidget);
  });
}
