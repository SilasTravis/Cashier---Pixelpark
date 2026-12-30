import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cashier_app/core/utils/currency.dart';

import 'package:cashier_app/generated/l10n.dart';
import 'package:cashier_app/features/pos_account/data/pos_account_remote_data_source.dart';
import 'package:cashier_app/features/pos_account/data/pos_account_repository_impl.dart';
import 'package:cashier_app/features/pos_account/domain/active_pass.dart';
import 'package:cashier_app/features/pos_account/domain/customer.dart';
import 'package:cashier_app/features/pos_account/domain/kids_plan.dart';
import 'package:cashier_app/features/pos_account/domain/playing_child.dart';
import 'package:cashier_app/features/pos_account/domain/pos_entry.dart';
import 'package:cashier_app/features/pos_account/presentation/bloc/pos_account_bloc.dart';
import 'package:cashier_app/features/pos_account/presentation/widgets/customer_detail_panel.dart';

class _FakeRemote implements PosAccountRemoteDataSource {
  _FakeRemote({
    this.activePasses = const [],
    this.checkoutResult,
    this.extraPlans = const [],
    this.playing = const [],
  });

  final List<PlayingChild> playing;

  final List<KidsPlan> extraPlans;

  final List<ActivePass> activePasses;
  final PosEntryResult? checkoutResult;

  @override
  Future<PosEntryResult> planEntryCheckout({
    required int customerId,
    required String? planKey,
    required List<String> childIds,
    required List<CheckoutLine> products,
    required int cashUzs,
    required int cardUzs,
    Map<String, String> entryDiscounts = const {},
    Map<String, int> birthdayAges = const {},
    int companions = 0,
    String? discountId,
    ({String code, List<String> childIds})? promoCode,
    String? checkDiscountId,
    bool replacePlan = false,
    List<String> subscriptionChildIds = const [],
    List<String> partnerPackageChildIds = const [],
  }) async => checkoutResult!;

  @override
  Future<List<KidsPlan>> listPlans() async => [
    KidsPlan(
      key: 'standard',
      name: 'Standart',
      kind: KidsPlanKind.perMinuteTiers,
      firstMinuteUzs: 1000,
      secondMinuteUzs: 1000,
      extraMinuteUzs: 1000,
      flatUzs: null,
    ),
    KidsPlan(
      key: 'vip',
      name: 'VIP',
      kind: KidsPlanKind.flatDay,
      firstMinuteUzs: null,
      secondMinuteUzs: null,
      extraMinuteUzs: null,
      flatUzs: 75000,
    ),
    KidsPlan(
      key: 'hour',
      name: '1 soat',
      kind: KidsPlanKind.flatHour,
      firstMinuteUzs: null,
      secondMinuteUzs: null,
      extraMinuteUzs: null,
      flatUzs: 50000,
      durationMinutes: 60,
    ),
    ...extraPlans,
  ];

  @override
  Future<List<ActivePass>> listActivePasses(int customerId) async =>
      activePasses;

  @override
  Future<List<PlayingChild>> listPlaying(int customerId) async => playing;

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<PosAccountBloc> _pumpPanel(
  WidgetTester tester, {
  int balance = 0,
  List<ActivePass> activePasses = const [],
  PosEntryResult? checkoutResult,
  List<KidsPlan> extraPlans = const [],
  List<PlayingChild> playing = const [],
}) async {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final bloc =
      PosAccountBloc(
          PosAccountRepository(
            _FakeRemote(
              activePasses: activePasses,
              checkoutResult: checkoutResult,
              extraPlans: extraPlans,
              playing: playing,
            ),
          ),
        )
        ..add(const PosAccountPlansRequested())
        ..add(
          PosAccountCustomerSelected(
            Customer(
              id: 7,
              phoneNumber: '+998901234567',
              firstName: 'Dil',
              lastName: null,
              balance: balance,
              children: [
                Child(
                  id: 'child-1',
                  firstName: 'Aziza',
                  lastName: null,
                  birthDate: DateTime(2018, 1, 1),
                ),
              ],
            ),
          ),
        );
  addTearDown(bloc.close);

  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [AppLocalization.delegate],
      supportedLocales: AppLocalization.delegate.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: const Scaffold(body: CustomerDetailPanel()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return bloc;
}

Future<void> _pickChildAndPlan(WidgetTester tester, String planName) async {
  await tester.tap(find.byKey(const ValueKey('child-select')));
  await tester.pump();
  await tester.tap(find.text(planName));
  await tester.pumpAndSettle();
}

// The test MaterialApp resolves to the first supported locale (en), so the
// copy asserted below is the English ARB text.
const _birthday = KidsPlan(
  key: 'c-ab12',
  name: 'Birthday 90 min',
  kind: KidsPlanKind.flatHour,
  firstMinuteUzs: null,
  secondMinuteUzs: null,
  extraMinuteUzs: null,
  flatUzs: 120000,
  durationMinutes: 90,
  isVip: true,
);
const _short = KidsPlan(
  key: 'c-cd34',
  name: 'Quick 30',
  kind: KidsPlanKind.flatHour,
  firstMinuteUzs: null,
  secondMinuteUzs: null,
  extraMinuteUzs: null,
  flatUzs: 30000,
  durationMinutes: 30,
);

const _weekend = KidsPlan(
  key: 'c-ef56',
  name: 'Weekend pass',
  kind: KidsPlanKind.flatDay,
  firstMinuteUzs: null,
  secondMinuteUzs: null,
  extraMinuteUzs: null,
  flatUzs: 150000,
  isVip: true,
);

void _multiDayTests() {
  testWidgets('a custom day plan gets its own pill, name, price and badge', (
    tester,
  ) async {
    await _pumpPanel(tester, extraPlans: [_weekend]);

    expect(find.text('Weekend pass'), findsOneWidget);
    expect(find.text("150 000 so'm / day"), findsOneWidget);
    expect(find.text("75 000 so'm / day"), findsOneWidget);
    // Built-in VIP pill + the custom plan's VIP badge.
    expect(find.text('VIP'), findsNWidgets(2));
  });

  testWidgets('selling a custom day plan charges its price and name', (
    tester,
  ) async {
    await _pumpPanel(tester, extraPlans: [_weekend]);

    await _pickChildAndPlan(tester, 'Weekend pass');

    expect(_due(150000), findsOneWidget);
    expect(find.text('Weekend pass × 1'), findsOneWidget);
    expect(find.text('VIP × 1'), findsNothing);
  });

  testWidgets('a live custom day pass is not charged again for itself', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      extraPlans: [_weekend],
      activePasses: [_livePass('c-ef56', 'Weekend pass', 150000)],
    );

    await _pickChildAndPlan(tester, 'Weekend pass');

    expect(_due(150000), findsNothing);
    expect(
      find.text(
        '«Aziza» already has an active «Weekend pass» tariff — no second charge.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a live custom day pass covers a 1 soat sale', (tester) async {
    await _pumpPanel(
      tester,
      extraPlans: [_weekend],
      activePasses: [_livePass('c-ef56', 'Weekend pass', 150000)],
    );

    await _pickChildAndPlan(tester, '1 soat');

    expect(_due(50000), findsNothing);
    expect(
      find.text(
        '«Aziza» already has an active «Weekend pass» tariff — no second charge.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a live VIP-flagged hour plan sold 1 soat is a plan switch', (
    tester,
  ) async {
    // The backend hands back as-is only a flat-DAY pass; a VIP-flagged hour
    // pass on another plan is a (refused) switch — nothing collected here.
    await _pumpPanel(
      tester,
      extraPlans: [_birthday],
      activePasses: [_livePass('c-ab12', 'Birthday 90 min', 120000)],
    );

    await _pickChildAndPlan(tester, '1 soat');

    expect(_due(50000), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('a live non-VIP custom hour pass does not cover a 1 soat sale', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      extraPlans: [_short],
      activePasses: [_livePass('c-cd34', 'Quick 30', 30000)],
    );

    await _pickChildAndPlan(tester, '1 soat');

    // Not covered → a plan switch: the modal prices it, not this press.
    expect(_due(50000), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('a live VIP sold a PRICIER day plan goes through the switch '
      '(only the difference)', (tester) async {
    await _pumpPanel(
      tester,
      extraPlans: [_weekend],
      activePasses: [_livePass('vip', 'VIP', 75000)],
    );

    await _pickChildAndPlan(tester, 'Weekend pass');

    expect(_due(150000), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
    expect(
      find.text('«Aziza» already has an active VIP tariff — no second charge.'),
      findsNothing,
    );
  });

  testWidgets('a live pricier day pass sold the cheaper VIP is re-printed', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      extraPlans: [_weekend],
      activePasses: [_livePass('c-ef56', 'Weekend pass', 150000)],
    );

    await tester.tap(find.byKey(const ValueKey('child-select')));
    await tester.pump();
    // The built-in VIP card's title (the custom plan also wears a VIP badge).
    await tester.tap(find.text('VIP').first);
    await tester.pumpAndSettle();

    expect(_due(75000), findsNothing);
    expect(find.text('Continue'), findsNothing);
  });
}

void main() {
  _multiDayTests();
  testWidgets('custom plans each get a pill with duration, price, VIP badge', (
    tester,
  ) async {
    await _pumpPanel(tester, extraPlans: [_birthday, _short]);

    expect(find.text('Birthday 90 min'), findsOneWidget);
    expect(find.text("90 min · 120 000 so'm"), findsOneWidget);
    expect(find.text('Quick 30'), findsOneWidget);
    expect(find.text("30 min · 30 000 so'm"), findsOneWidget);
    // Only the VIP-flagged custom plan carries a badge (plus the VIP plan).
    expect(find.text('VIP'), findsNWidgets(2));
    // Built-in pills unchanged.
    expect(find.text("50 000 so'm / hour"), findsOneWidget);
  });

  testWidgets('a custom plan is prepaid and labelled by its own name', (
    tester,
  ) async {
    await _pumpPanel(tester, extraPlans: [_short]);

    await _pickChildAndPlan(tester, 'Quick 30');

    expect(_due(30000), findsOneWidget);
    expect(find.text('Quick 30 × 1'), findsOneWidget);
    expect(find.text('1 hour tariff'), findsNothing);
  });

  testWidgets('shows a third "1 soat" pill next to the unchanged two', (
    tester,
  ) async {
    await _pumpPanel(tester);

    expect(find.text('1 soat'), findsOneWidget);
    expect(find.text('Standart'), findsOneWidget);
    expect(find.text('VIP'), findsOneWidget);
  });

  testWidgets('the hour pill shows its flat price per hour', (tester) async {
    await _pumpPanel(tester);

    expect(find.text("50 000 so'm / hour"), findsOneWidget);
    // VIP and Standard price lines are unchanged.
    expect(find.text("75 000 so'm / day"), findsOneWidget);
    expect(find.text("from 1 000 so'm / min"), findsOneWidget);
  });

  testWidgets('the hour plan is prepaid: its price is required up front', (
    tester,
  ) async {
    await _pumpPanel(tester);

    await _pickChildAndPlan(tester, '1 soat');

    expect(_due(50000), findsOneWidget);
    // Prepaid: no "nothing is paid now" Standard note.
    expect(find.text(AppLocalization.current.noPaymentNow), findsNothing);
  });

  testWidgets('the hour total is labelled as the hour tariff, not VIP', (
    tester,
  ) async {
    await _pumpPanel(tester);

    await _pickChildAndPlan(tester, '1 soat');

    expect(find.text('1 soat × 1'), findsOneWidget);
    expect(find.text('VIP × 1'), findsNothing);
  });

  testWidgets('VIP keeps its own wording', (tester) async {
    await _pumpPanel(tester);

    await _pickChildAndPlan(tester, 'VIP');

    expect(find.text('VIP × 1'), findsOneWidget);
  });

  testWidgets('a child with a live hour pass is not charged again', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      activePasses: [
        ActivePass(
          childId: 'child-1',
          planKey: 'hour',
          planLabel: '1 soat',
          expiresAt: DateTime.now().add(const Duration(minutes: 30)),
          dueTodayUzs: 50000,
        ),
      ],
    );

    await _pickChildAndPlan(tester, '1 soat');

    expect(_due(50000), findsNothing);
    expect(
      find.text(
        '«Aziza» already has an active 1 hour tariff — no second charge.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a child on a live VIP pass sold 1 soat is not charged', (
    tester,
  ) async {
    // Spec decision 7: VIP → hour re-prints the VIP sticker, no charge.
    await _pumpPanel(tester, activePasses: [_livePass('vip', 'VIP', 75000)]);

    await _pickChildAndPlan(tester, '1 soat');

    expect(_due(50000), findsNothing);
    expect(
      find.text('«Aziza» already has an active VIP tariff — no second charge.'),
      findsOneWidget,
    );
    expect(
      find.text(
        '«Aziza» already has an active 1 hour tariff — no second charge.',
      ),
      findsNothing,
    );
  });

  testWidgets('a child on a live VIP pass sold VIP keeps today\'s note', (
    tester,
  ) async {
    await _pumpPanel(tester, activePasses: [_livePass('vip', 'VIP', 75000)]);

    await _pickChildAndPlan(tester, 'VIP');

    expect(_due(75000), findsNothing);
    expect(
      find.text('«Aziza» already has an active VIP tariff — no second charge.'),
      findsOneWidget,
    );
  });

  testWidgets('a child on a live 1 soat pass sold VIP is not asked the '
      'full VIP price', (tester) async {
    await _pumpPanel(
      tester,
      activePasses: [_livePass('hour', '1 soat', 50000)],
    );

    await _pickChildAndPlan(tester, 'VIP');

    // The press only asks the server; the switch modal collects the
    // surcharge.
    expect(_due(75000), findsNothing);
    expect(find.text('Pay and print'), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
  });

  // The backend also lists a 1 soat pass whose hour ran out today.
  ActivePass expiredHour() => ActivePass(
    childId: 'child-1',
    planKey: 'hour',
    planLabel: '1 soat',
    expiresAt: DateTime.now().subtract(const Duration(minutes: 45)),
    dueTodayUzs: 50000,
    hourEnded: true,
  );

  testWidgets('an hour that ran out today sold VIP goes through the switch, '
      'not the full VIP price', (tester) async {
    await _pumpPanel(tester, activePasses: [expiredHour()]);

    await _pickChildAndPlan(tester, 'VIP');

    expect(_due(75000), findsNothing);
    expect(find.text('Pay and print'), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('an hour that ran out today sold 1 soat again is a fresh, '
      'paid hour', (tester) async {
    await _pumpPanel(tester, activePasses: [expiredHour()]);

    await _pickChildAndPlan(tester, '1 soat');

    expect(_due(50000), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(
      find.text(
        '«Aziza» already has an active 1 hour tariff — no second charge.',
      ),
      findsNothing,
    );
  });

  testWidgets('a child inside still shows today\'s tariff and its cost', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      activePasses: [expiredHour()],
      playing: [
        PlayingChild(
          childId: 'child-1',
          childName: 'Aziza',
          planName: '1 soat',
          planKind: 'flat_hour',
          enteredAt: DateTime.now().subtract(const Duration(minutes: 80)),
          minutes: 80,
          dueUzs: 0,
        ),
      ],
    );

    expect(find.text("1 soat · 50 000 so'm"), findsOneWidget);
  });

  testWidgets('the child\'s current plan is marked on its tariff card', (
    tester,
  ) async {
    await _pumpPanel(tester, activePasses: [expiredHour()]);

    await tester.tap(find.byKey(const ValueKey('child-select')));
    await tester.pumpAndSettle();

    expect(find.text('Current tariff'), findsOneWidget);
  });

  testWidgets('a prepaid hour inside shows what was paid, not 0', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      activePasses: [expiredHour()],
      playing: [
        PlayingChild(
          childId: 'child-1',
          childName: 'Aziza',
          planName: '1 soat',
          planKind: 'flat_hour',
          enteredAt: DateTime.now().subtract(const Duration(minutes: 80)),
          minutes: 80,
          dueUzs: 0,
        ),
      ],
    );

    expect(find.text('paid'), findsOneWidget);
    // The row and the card's total both read the paid hour.
    expect(find.text("50 000 so'm"), findsNWidgets(2));
  });

  // The checkout press ("Pay and print", or "Continue" for a switch).
  bool payEnabled(WidgetTester tester) {
    final button = find.ancestor(
      of: find.byWidgetPredicate(
        (w) =>
            w is Text &&
            ((w.data ?? '').startsWith('Pay and print') ||
                w.data == 'Continue'),
      ),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    return tester.widget<ButtonStyleButton>(button.first).onPressed != null;
  }

  testWidgets('an hour that ran out today never turns into Standard', (
    tester,
  ) async {
    await _pumpPanel(tester, activePasses: [expiredHour()]);

    await _pickChildAndPlan(tester, 'Standart');

    expect(
      find.text("«Aziza»: can't switch 1 soat → Standart"),
      findsOneWidget,
    );
    expect(payEnabled(tester), isFalse);
  });

  testWidgets('a live hour never turns into Standard', (tester) async {
    await _pumpPanel(
      tester,
      activePasses: [_livePass('hour', '1 soat', 50000)],
    );

    await _pickChildAndPlan(tester, 'Standart');

    expect(
      find.text("«Aziza»: can't switch 1 soat → Standart"),
      findsOneWidget,
    );
    expect(payEnabled(tester), isFalse);
  });

  testWidgets('a live Standard never turns into 1 soat', (tester) async {
    await _pumpPanel(
      tester,
      activePasses: [_livePass('standard', 'Standart', 12000)],
    );

    await _pickChildAndPlan(tester, '1 soat');

    expect(
      find.text("«Aziza»: can't switch Standart → 1 soat"),
      findsOneWidget,
    );
    expect(payEnabled(tester), isFalse);
  });

  testWidgets('an ended hour goes to a LONGER hourly plan through the switch', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      activePasses: [expiredHour()],
      extraPlans: [_birthday],
    );

    await _pickChildAndPlan(tester, 'Birthday 90 min');

    expect(find.textContaining("can't switch"), findsNothing);
    expect(_due(120000), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('a live hour cannot go to a SHORTER hourly plan', (tester) async {
    await _pumpPanel(
      tester,
      activePasses: [_livePass('hour', '1 soat', 50000)],
      extraPlans: [_short],
    );

    await _pickChildAndPlan(tester, 'Quick 30');

    expect(
      find.text("«Aziza»: can't switch 1 soat → Quick 30"),
      findsOneWidget,
    );
    expect(payEnabled(tester), isFalse);
  });

  testWidgets('the hour → VIP conflict from the panel says no refund', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      activePasses: [_livePass('hour', '1 soat', 50000)],
      checkoutResult: const PosEntryResult(
        entries: [],
        failures: [],
        conflicts: [
          PosEntryConflict(
            childId: 'child-1',
            currentPlanKey: 'hour',
            currentPlanLabel: '1 soat',
            requestedPlanKey: 'vip',
            isInside: false,
            accruedDueUzs: 0,
            switchable: true,
          ),
        ],
      ),
    );

    await _pickChildAndPlan(tester, 'VIP');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The 1 hour tariff price is not refunded.'),
      findsOneWidget,
    );
  });

  testWidgets('the Standart → VIP conflict from the panel has no hour note', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      activePasses: [_livePass('standard', 'Standart', 0)],
      checkoutResult: const PosEntryResult(
        entries: [],
        failures: [],
        conflicts: [
          PosEntryConflict(
            childId: 'child-1',
            currentPlanKey: 'standard',
            currentPlanLabel: 'Standart',
            requestedPlanKey: 'vip',
            isInside: false,
            accruedDueUzs: 0,
            switchable: true,
          ),
        ],
      ),
    );

    await _pickChildAndPlan(tester, 'VIP');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // The dialog is up (VIP prepay question) but without the hour note.
    expect(find.textContaining('75 000'), findsWidgets);
    expect(
      find.textContaining('The 1 hour tariff price is not refunded.'),
      findsNothing,
    );
  });
}

ActivePass _livePass(String planKey, String label, int dueTodayUzs) =>
    ActivePass(
      childId: 'child-1',
      planKey: planKey,
      planLabel: label,
      expiresAt: DateTime.now().add(const Duration(minutes: 30)),
      dueTodayUzs: dueTodayUzs,
    );

/// The "To'lanadi" amount on the account checkout's receipt.
Finder _due(int uzs) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      w.key == const ValueKey('pay-due') &&
      w.data == formatUzs(uzs),
);
