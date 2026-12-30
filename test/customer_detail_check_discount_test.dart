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
import 'package:cashier_app/features/pos_account/presentation/widgets/check_discount_sheet.dart';
import 'package:cashier_app/features/pos_account/presentation/widgets/customer_detail_panel.dart';
import 'package:cashier_app/features/pos_sale/domain/discount.dart';

class _FakeRemote implements PosAccountRemoteDataSource {
  _FakeRemote({this.activePasses = const [], this.checkDiscounts});

  final List<ActivePass> activePasses;

  /// Overrides the default two check discounts when set.
  final List<Discount>? checkDiscounts;

  String? lastCheckDiscountId;
  Map<String, String>? lastEntryDiscounts;
  Map<String, int>? lastBirthdayAges;
  ({String code, List<String> childIds})? lastPromoCode;
  List<String>? lastChildIds;
  int checkoutCalls = 0;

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
  }) async {
    checkoutCalls++;
    lastCheckDiscountId = checkDiscountId;
    lastEntryDiscounts = entryDiscounts;
    lastBirthdayAges = birthdayAges;
    lastPromoCode = promoCode;
    lastChildIds = childIds;
    return const PosEntryResult(entries: [], failures: [], conflicts: []);
  }

  @override
  Future<List<Discount>> fetchDiscounts({
    DiscountScope scope = DiscountScope.goods,
  }) async => switch (scope) {
    DiscountScope.check when checkDiscounts != null => checkDiscounts!,
    DiscountScope.check => const [
      Discount(
        id: 'c-fixed',
        name: 'Aksiya',
        kind: DiscountKind.fixed,
        value: 30000,
        scope: DiscountScope.check,
      ),
      Discount(
        id: 'c-pct',
        name: 'Oila',
        kind: DiscountKind.percent,
        value: 10,
        scope: DiscountScope.check,
      ),
    ],
    DiscountScope.entry => const [
      Discount(
        id: 'e-free',
        name: "Tug'ilgan kun",
        kind: DiscountKind.percent,
        value: 100,
        scope: DiscountScope.entry,
        marksBirthday: true,
      ),
      Discount(
        id: 'e-aile',
        name: 'AILE',
        kind: DiscountKind.percent,
        value: 50,
        scope: DiscountScope.entry,
      ),
    ],
    DiscountScope.goods => const [],
  };

  @override
  Future<List<KidsPlan>> listPlans() async => const [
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
      flatUzs: 100000,
    ),
  ];

  @override
  Future<List<ActivePass>> listActivePasses(int customerId) async =>
      activePasses;

  @override
  Future<List<PlayingChild>> listPlaying(int customerId) async => const [];

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

late _FakeRemote _remote;

/// Children in render order — `QR` buttons are found by this index.
const _childIds = ['k1', 'k2', 'k3'];

Future<void> pumpPanel(
  WidgetTester tester, {
  bool thirdChild = false,
  List<ActivePass> activePasses = const [],
  List<Discount>? checkDiscounts,
}) async {
  tester.view.physicalSize = const Size(1600, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  _remote = _FakeRemote(
    activePasses: activePasses,
    checkDiscounts: checkDiscounts,
  );
  final bloc = PosAccountBloc(PosAccountRepository(_remote))
    ..add(const PosAccountPlansRequested())
    ..add(const PosAccountDiscountsRequested(scope: DiscountScope.entry))
    ..add(const PosAccountDiscountsRequested(scope: DiscountScope.check))
    ..add(
      PosAccountCustomerSelected(
        Customer(
          id: 7,
          phoneNumber: '+998901234567',
          firstName: 'Dil',
          lastName: null,
          balance: 1000000,
          children: [
            Child(
              id: 'k1',
              firstName: 'Ali',
              lastName: null,
              birthDate: DateTime(2018, 1, 1),
            ),
            Child(
              id: 'k2',
              firstName: 'Vali',
              lastName: null,
              birthDate: DateTime(2019, 1, 1),
            ),
            if (thirdChild)
              Child(
                id: 'k3',
                firstName: 'Sami',
                lastName: null,
                birthDate: DateTime(2020, 1, 1),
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
}

Future<void> tapChildRow(WidgetTester tester, String childId) async {
  await tester.tap(
    find.byKey(const ValueKey('child-select')).at(_childIds.indexOf(childId)),
  );
  await tester.pump();
}

Future<void> selectChildrenAndPlan(
  WidgetTester tester,
  List<String> childIds,
  String planName,
) async {
  for (final id in childIds) {
    await tapChildRow(tester, id);
  }
  await tester.tap(find.text(planName));
  await tester.pumpAndSettle();
}

// The test MaterialApp resolves to the first supported locale (en), so the
// copy below is the English ARB text ("Chek chegirmasi" → "Check discount",
// "Chegirmasiz" → "No discount").
const _checkDiscount = 'Check discount';
const _noDiscount = 'No discount';
const _locked =
    'Check discount selected — child discounts and promo code are off';
const _payAndPrint = 'Pay and print';
const _total = 'Total';
const _free = 'Free';

Discount _fixedCheck(String id, String name, int value) => Discount(
  id: id,
  name: name,
  kind: DiscountKind.fixed,
  value: value,
  scope: DiscountScope.check,
);

/// The value in the "Total" row of the checkout card.
Finder totalValue(String text) => find.descendant(
  of: find.ancestor(of: find.text(_total), matching: find.byType(Row)).first,
  matching: find.text(text),
);

Future<void> pickCheckDiscount(WidgetTester tester, String name) async {
  await tester.tap(find.text(_checkDiscount));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a fixed check discount nets the VIP total and is sent', (
    tester,
  ) async {
    await pumpPanel(tester);
    await selectChildrenAndPlan(tester, ['k1', 'k2'], 'VIP');

    await pickCheckDiscount(tester, 'Aksiya');

    expect(find.textContaining('Aksiya'), findsWidgets);
    expect(find.text(formatUzs(-30000)), findsOneWidget);
    expect(find.text(formatUzs(170000)), findsWidgets);

    await tester.tap(find.text(_payAndPrint));
    await tester.pumpAndSettle();
    expect(_remote.checkoutCalls, 1);
    expect(_remote.lastCheckDiscountId, 'c-fixed');
    expect(_remote.lastEntryDiscounts, isEmpty);
    expect(_remote.lastPromoCode, isNull);
    expect(_remote.lastChildIds, ['k1', 'k2']);
  });

  testWidgets('dropping a child recomputes the shares', (tester) async {
    await pumpPanel(tester);
    await selectChildrenAndPlan(tester, ['k1', 'k2'], 'VIP');
    await pickCheckDiscount(tester, 'Aksiya');

    await tapChildRow(tester, 'k2'); // deselect
    await tester.pumpAndSettle();
    // one child: the whole 30 000 on k1 → 100 000 − 30 000
    expect(find.text(formatUzs(70000)), findsWidgets);
  });

  testWidgets('Chegirmasiz clears the pick', (tester) async {
    await pumpPanel(tester);
    await selectChildrenAndPlan(tester, ['k1'], 'VIP');
    await pickCheckDiscount(tester, 'Oila');
    expect(find.text(formatUzs(-10000)), findsOneWidget);

    await pickCheckDiscount(tester, _noDiscount);

    expect(find.text(formatUzs(-10000)), findsNothing);
    await tester.tap(find.text(_payAndPrint));
    await tester.pumpAndSettle();
    expect(_remote.checkoutCalls, 1);
    expect(_remote.lastCheckDiscountId, isNull);
    expect(_remote.lastChildIds, ['k1']);
  });

  testWidgets('a check discount hides the per-child menu and the promo field', (
    tester,
  ) async {
    await pumpPanel(tester);
    await selectChildrenAndPlan(tester, ['k1'], 'VIP');
    expect(find.byKey(const ValueKey('child-discount-button')), findsWidgets);

    await pickCheckDiscount(tester, 'Oila');

    expect(find.byKey(const ValueKey('child-discount-button')), findsNothing);
    expect(find.text(_locked), findsOneWidget);
  });

  testWidgets('the picker stays greyed until a child is selected', (
    tester,
  ) async {
    await pumpPanel(tester);
    expect(find.byType(CheckDiscountButton), findsNothing);
    expect(find.text('Select a child first'), findsOneWidget);

    await tapChildRow(tester, 'k1');
    await tester.pumpAndSettle();
    expect(find.byType(CheckDiscountButton), findsOneWidget);
    expect(find.text('Select a child first'), findsNothing);
  });
  testWidgets('a child heading for a plan-switch conflict gets no share', (
    tester,
  ) async {
    // k2 already plays on Standard today: VIP doesn't cover it, so the
    // server answers k2 with a conflict and issues no pass in this request
    // — the switch modal collects its surcharge, so the panel doesn't
    // charge it. The shares are still split over BOTH children.
    await pumpPanel(
      tester,
      activePasses: [
        ActivePass(
          childId: 'k2',
          planKey: 'standard',
          planLabel: 'Standart',
          expiresAt: DateTime(2100),
          dueTodayUzs: 5000,
        ),
      ],
    );
    await selectChildrenAndPlan(tester, ['k1', 'k2'], 'VIP');

    await pickCheckDiscount(tester, 'Aksiya');

    expect(find.text(formatUzs(-15000)), findsOneWidget);
    expect(find.text(formatUzs(-30000)), findsNothing);
    // k1: 100 000 − 15 000; k2 is priced in the switch modal.
    expect(totalValue(formatUzs(85000)), findsOneWidget);
    expect(totalValue(formatUzs(185000)), findsNothing);
    // Nothing is collected on this press.
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text(_payAndPrint), findsNothing);
  });

  testWidgets('a fixed remainder lands on the first child', (tester) async {
    await pumpPanel(
      tester,
      thirdChild: true,
      checkDiscounts: [_fixedCheck('c-odd', 'Toq', 30001)],
    );
    await selectChildrenAndPlan(tester, ['k1', 'k2', 'k3'], 'VIP');

    await pickCheckDiscount(tester, 'Toq');

    // 10 001 + 10 000 + 10 000
    expect(find.text(formatUzs(-30001)), findsOneWidget);
    expect(totalValue(formatUzs(300000 - 30001)), findsOneWidget);
  });

  testWidgets('each fixed share clamps to its own pass price', (tester) async {
    await pumpPanel(
      tester,
      thirdChild: true,
      checkDiscounts: [_fixedCheck('c-big', 'Katta', 400000)],
    );
    await selectChildrenAndPlan(tester, ['k1', 'k2', 'k3'], 'VIP');

    await pickCheckDiscount(tester, 'Katta');

    // 133 334 / 133 333 / 133 333 → each clamped to 100 000.
    expect(find.text(formatUzs(-300000)), findsOneWidget);
    expect(totalValue(_free), findsOneWidget);
  });

  testWidgets('each child row shows its own share of a fixed amount', (
    tester,
  ) async {
    await pumpPanel(tester, thirdChild: true);
    await selectChildrenAndPlan(tester, ['k1', 'k2', 'k3'], 'VIP');

    await pickCheckDiscount(tester, 'Aksiya');

    // 30 000 over three children: 10 000 each on its row.
    expect(find.text('−${formatUzs(10000)}'), findsNWidgets(3));
  });

  testWidgets('on Standard each child row shows the percent share', (
    tester,
  ) async {
    await pumpPanel(tester);
    await selectChildrenAndPlan(tester, ['k1', 'k2'], 'Standart');

    await pickCheckDiscount(tester, 'Oila');

    expect(find.text('−10%'), findsNWidgets(2));
  });

  testWidgets('dropping a child moves its share badge to the others', (
    tester,
  ) async {
    await pumpPanel(tester);
    await selectChildrenAndPlan(tester, ['k1', 'k2'], 'VIP');

    await pickCheckDiscount(tester, 'Aksiya');
    expect(find.text('−${formatUzs(15000)}'), findsNWidgets(2));

    await tapChildRow(tester, 'k2');
    await tester.pumpAndSettle();
    expect(find.text('−${formatUzs(15000)}'), findsNothing);
    expect(find.text('−${formatUzs(30000)}'), findsOneWidget);
  });

  group('birthday age', () {
    Future<void> pickEntryDiscount(WidgetTester tester, String name) async {
      await tester.tap(
        find.byKey(const ValueKey('child-discount-button')).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    testWidgets('a birthday discount asks the age and sends it', (
      tester,
    ) async {
      await pumpPanel(tester);
      await selectChildrenAndPlan(tester, ['k1'], 'VIP');
      await pickEntryDiscount(tester, "Tug'ilgan kun");

      expect(find.text('How old today?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('birthday-age-6')));
      await tester.pumpAndSettle();

      expect(find.textContaining('6 y.o.'), findsOneWidget);
      // Free entry: the action button reads "Enter (1)" instead.
      await tester.tap(find.textContaining('(1)').last);
      await tester.pumpAndSettle();
      expect(_remote.lastEntryDiscounts, {'k1': 'e-free'});
      expect(_remote.lastBirthdayAges, {'k1': 6});
    });

    testWidgets('closing the age dialog leaves the discount off', (
      tester,
    ) async {
      await pumpPanel(tester);
      await selectChildrenAndPlan(tester, ['k1'], 'VIP');
      await pickEntryDiscount(tester, "Tug'ilgan kun");

      await tester.tap(find.byTooltip('Cancel').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text(_payAndPrint));
      await tester.pumpAndSettle();
      expect(_remote.lastEntryDiscounts, isEmpty);
      expect(_remote.lastBirthdayAges, isEmpty);
    });

    testWidgets('another discount never asks the age', (tester) async {
      await pumpPanel(tester);
      await selectChildrenAndPlan(tester, ['k1'], 'VIP');
      await pickEntryDiscount(tester, 'AILE');

      expect(find.text('How old today?'), findsNothing);
      await tester.tap(find.text(_payAndPrint));
      await tester.pumpAndSettle();
      expect(_remote.lastEntryDiscounts, {'k1': 'e-aile'});
      expect(_remote.lastBirthdayAges, isEmpty);
    });
  });
}
