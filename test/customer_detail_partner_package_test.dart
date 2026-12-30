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
import 'package:cashier_app/features/pos_account/domain/partner_package.dart';
import 'package:cashier_app/features/pos_account/domain/playing_child.dart';
import 'package:cashier_app/features/pos_account/domain/pos_entry.dart';
import 'package:cashier_app/features/pos_account/domain/subscription.dart';
import 'package:cashier_app/features/pos_account/presentation/bloc/pos_account_bloc.dart';
import 'package:cashier_app/features/pos_account/presentation/widgets/customer_detail_panel.dart';
import 'package:cashier_app/features/pos_sale/domain/discount.dart';

typedef _Checkout = ({
  String? planKey,
  List<String> childIds,
  List<String> subscriptionChildIds,
  List<String> partnerPackageChildIds,
  Map<String, String> entryDiscounts,
  Map<String, int> birthdayAges,
  String? checkDiscountId,
  int cashUzs,
  int cardUzs,
});

const _names = ['Ali', 'Bek', 'Dilya', 'Erik', 'Farida'];

Customer _customer() => Customer(
  id: 7,
  phoneNumber: '+998901234567',
  firstName: 'Aziza',
  lastName: null,
  balance: 0,
  children: [
    for (final name in _names)
      Child(
        id: 'c-${name.toLowerCase()}',
        firstName: name,
        lastName: null,
        birthDate: DateTime(2018, 1, 1),
      ),
  ],
);

CustomerPartnerPackage _pkg({
  String id = 'pkg-1',
  String name = 'Registon',
  int left = 3,
  int total = 3,
}) => CustomerPartnerPackage(
  id: id,
  name: name,
  offerName: name,
  entriesTotal: total,
  entriesUsed: total - left,
  entriesLeft: left,
  expiresAt: DateTime(2099, 1, 10),
);

CustomerSubscription _sub(String childId) => CustomerSubscription(
  id: 'sub-$childId',
  childId: childId,
  name: 'VIP 5 kirish',
  level: 'day',
  entriesTotal: 5,
  entriesUsed: 2,
  entriesLeft: 3,
  status: 'active',
  limitKind: SubscriptionLimitKind.perDay,
  usableHere: true,
  usableToday: true,
  activatedAt: DateTime(2026, 10, 18),
  expiresAt: DateTime(2099, 11, 17),
  kidsPlanHere: const SubscriptionKidsPlan(
    key: 'vip',
    name: 'VIP',
    priceUzs: 75000,
  ),
);

class _FakeRemote implements PosAccountRemoteDataSource {
  _FakeRemote({
    this.packages = const [],
    this.subscriptions = const [],
    this.activePasses = const [],
    this.packagesFail = false,
  });

  final List<CustomerPartnerPackage> packages;
  final List<CustomerSubscription> subscriptions;
  final List<ActivePass> activePasses;
  final bool packagesFail;
  final checkouts = <_Checkout>[];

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
      flatUzs: 75000,
    ),
  ];

  @override
  Future<List<ActivePass>> listActivePasses(int customerId) async =>
      activePasses;

  @override
  Future<List<PlayingChild>> listPlaying(int customerId) async => const [];

  @override
  Future<List<CustomerSubscription>> listCustomerSubscriptions(
    int customerId,
  ) async => subscriptions;

  @override
  Future<List<CustomerPartnerPackage>> listCustomerPartnerPackages(
    int customerId,
  ) async {
    if (packagesFail) throw Exception('partner-packages unavailable');
    return packages;
  }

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
    checkouts.add((
      planKey: planKey,
      childIds: childIds,
      subscriptionChildIds: subscriptionChildIds,
      partnerPackageChildIds: partnerPackageChildIds,
      entryDiscounts: entryDiscounts,
      birthdayAges: birthdayAges,
      checkDiscountId: checkDiscountId,
      cashUzs: cashUzs,
      cardUzs: cardUzs,
    ));
    return const PosEntryResult(entries: [], failures: []);
  }

  @override
  Future<List<Discount>> fetchDiscounts({
    DiscountScope scope = DiscountScope.goods,
  }) async => switch (scope) {
    DiscountScope.check => const [
      Discount(
        id: 'c-fixed',
        name: 'Aksiya',
        kind: DiscountKind.fixed,
        value: 30000,
        scope: DiscountScope.check,
      ),
    ],
    DiscountScope.entry => const [
      Discount(
        id: 'e-bday',
        name: "Tug'ilgan kun",
        kind: DiscountKind.percent,
        value: 100,
        scope: DiscountScope.entry,
        marksBirthday: true,
      ),
    ],
    _ => const [],
  };

  @override
  Future<List<Child>> ensureGroupSeats({
    required int customerId,
    required int count,
  }) async => [
    for (var i = 1; i <= count; i++)
      Child(
        id: 'seat-$i',
        firstName: 'Guruh',
        lastName: '$i',
        birthDate: DateTime(2018, 1, 1),
        groupSeat: i,
      ),
  ];

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PosAccountBloc _blocOf(WidgetTester tester) =>
    tester.element(find.byType(CustomerDetailPanel)).read<PosAccountBloc>();

Future<_FakeRemote> _pump(WidgetTester tester, _FakeRemote remote) async {
  tester.view.physicalSize = const Size(1600, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final bloc = PosAccountBloc(PosAccountRepository(remote))
    ..add(const PosAccountPlansRequested())
    ..add(const PosAccountDiscountsRequested(scope: DiscountScope.entry))
    ..add(const PosAccountDiscountsRequested(scope: DiscountScope.check))
    ..add(PosAccountCustomerSelected(_customer()));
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
  return remote;
}

/// Selects children by their index in [_names], in that order.
Future<void> _select(WidgetTester tester, List<int> indexes) async {
  for (final index in indexes) {
    await tester.tap(find.byKey(const ValueKey('child-select')).at(index));
    await tester.pump();
  }
}

Future<void> _pickVip(WidgetTester tester) async {
  await tester.tap(find.text('VIP').last);
  await tester.pumpAndSettle();
}

Finder _payDue(int amount) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      w.key == const ValueKey('pay-due') &&
      w.data == formatUzs(amount),
);

Future<void> _submit(WidgetTester tester) async {
  final button = find.ancestor(
    of: find.textContaining('Enter ('),
    matching: find.byType(FilledButton),
  );
  final pay = find.ancestor(
    of: find.text('Pay and print'),
    matching: find.byType(FilledButton),
  );
  await tester.tap(button.evaluate().isNotEmpty ? button : pay);
  await tester.pumpAndSettle();
}

String _id(int index) => 'c-${_names[index].toLowerCase()}';

void main() {
  testWidgets('5 children, 3 entries left → 3 free, only 2 paid', (
    tester,
  ) async {
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg()]));
    // Selection order: Erik, Ali, Farida, Bek, Dilya.
    await _select(tester, [3, 0, 4, 1, 2]);
    await _pickVip(tester);

    // The first three selected wear the package badge.
    for (final i in [3, 0, 4]) {
      expect(
        find.byKey(ValueKey('partner-package-badge-${_id(i)}')),
        findsOneWidget,
      );
    }
    for (final i in [1, 2]) {
      expect(
        find.byKey(ValueKey('partner-package-badge-${_id(i)}')),
        findsNothing,
      );
    }
    expect(find.text('Registon · free'), findsNWidgets(3));
    expect(
      find.text(
        'Erik, Ali, Farida — free with Registon. Tariff only for: '
        'Bek, Dilya.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('partner-package-checkout-block')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Registon: 3 entries deducted, 0 left'),
      findsOneWidget,
    );
    // Only Bek's and Dilya's VIP is collected.
    expect(_payDue(150000), findsOneWidget);

    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.planKey, 'vip');
    expect(sent.partnerPackageChildIds, [_id(3), _id(0), _id(4)]);
    expect(sent.childIds, [_id(1), _id(2), _id(3), _id(0), _id(4)]);
    expect(sent.subscriptionChildIds, isEmpty);
    expect(sent.cashUzs, 150000);
  });

  testWidgets('every child on the package: no tariff, 0 so\'m', (tester) async {
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg()]));
    await _select(tester, [0, 1]);
    expect(
      find.text('Ali, Bek — free with Registon. No tariff needed.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Registon: 2 entries deducted, 1 left'),
      findsOneWidget,
    );
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.planKey, isNull);
    expect(sent.childIds, [_id(0), _id(1)]);
    expect(sent.partnerPackageChildIds, [_id(0), _id(1)]);
    expect(sent.cashUzs, 0);
    expect(sent.cardUzs, 0);
  });

  testWidgets('a subscription child keeps its subscription, not the package', (
    tester,
  ) async {
    final remote = await _pump(
      tester,
      _FakeRemote(packages: [_pkg(left: 1)], subscriptions: [_sub(_id(0))]),
    );
    await _select(tester, [0, 1, 2]);
    await _pickVip(tester);
    expect(_payDue(75000), findsOneWidget);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.subscriptionChildIds, [_id(0)]);
    expect(sent.partnerPackageChildIds, [_id(1)]);
    expect(sent.childIds, [_id(2), _id(0), _id(1)]);
    expect(sent.cashUzs, 75000);
  });

  testWidgets('two packages: the box says what each one gives', (tester) async {
    await _pump(
      tester,
      _FakeRemote(
        packages: [
          _pkg(id: 'p1', name: 'Registon', left: 1),
          _pkg(id: 'p2', name: 'Magic City', left: 2),
        ],
      ),
    );
    await _select(tester, [0, 1]);
    expect(
      find.textContaining('Registon: 1 entries deducted, 0 left'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Magic City: 1 entries deducted, 1 left'),
      findsOneWidget,
    );
  });

  testWidgets('"Sell without package" turns it off for the stop', (
    tester,
  ) async {
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg()]));
    await _select(tester, [0, 1]);
    await tester.tap(find.byKey(const ValueKey('partner-package-skip-toggle')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('partner-package-checkout-block')),
      findsNothing,
    );
    expect(find.text('Package off — regular sale'), findsOneWidget);
    await _pickVip(tester);
    expect(_payDue(150000), findsOneWidget);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.planKey, 'vip');
    expect(sent.partnerPackageChildIds, isEmpty);
    expect(sent.cashUzs, 150000);
  });

  testWidgets('the checkout switch turns the package off and back on', (
    tester,
  ) async {
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg()]));
    await _select(tester, [0, 1]);
    final checkoutToggle = find.byKey(
      const ValueKey('partner-package-checkout-toggle'),
    );
    expect(checkoutToggle, findsOneWidget);
    expect(
      find.byKey(const ValueKey('partner-package-checkout-block')),
      findsOneWidget,
    );

    await tester.ensureVisible(checkoutToggle);
    await tester.tap(checkoutToggle);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('partner-package-checkout-block')),
      findsNothing,
    );
    expect(find.text('Package off — regular sale'), findsOneWidget);
    // Still there (muted) so the package can come back from the checkout.
    expect(checkoutToggle, findsOneWidget);

    await tester.ensureVisible(checkoutToggle);
    await tester.tap(checkoutToggle);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('partner-package-checkout-block')),
      findsOneWidget,
    );
    await _submit(tester);
    expect(remote.checkouts.single.partnerPackageChildIds, hasLength(2));
  });

  testWidgets('a child with a live pass today does not take an entry', (
    tester,
  ) async {
    final remote = await _pump(
      tester,
      _FakeRemote(
        packages: [_pkg()],
        activePasses: [
          ActivePass(
            childId: _id(0),
            planKey: 'vip',
            planLabel: 'VIP',
            expiresAt: DateTime(2099, 1, 1),
            dueTodayUzs: 75000,
          ),
        ],
      ),
    );
    await _select(tester, [0, 1]);
    await _pickVip(tester);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.partnerPackageChildIds, [_id(1)]);
  });

  testWidgets('packages failing to load: the old sale, field not sent', (
    tester,
  ) async {
    final remote = await _pump(tester, _FakeRemote(packagesFail: true));
    await _select(tester, [0]);
    expect(
      find.byKey(const ValueKey('partner-package-tariff-hint')),
      findsNothing,
    );
    await _pickVip(tester);
    expect(_payDue(75000), findsOneWidget);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.planKey, 'vip');
    expect(sent.childIds, [_id(0)]);
    expect(sent.partnerPackageChildIds, isEmpty);
    expect(sent.cashUzs, 75000);
  });

  testWidgets('"Sell without subscription" never moves that child onto the '
      'package', (tester) async {
    // Ali has a usable subscription, Bek none; 1 package entry; order Ali,
    // Bek; the cashier sells Ali without his subscription.
    final remote = await _pump(
      tester,
      _FakeRemote(packages: [_pkg(left: 1)], subscriptions: [_sub(_id(0))]),
    );
    await _select(tester, [0, 1]);
    await tester.tap(find.byKey(const ValueKey('subscription-skip-toggle')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(ValueKey('partner-package-badge-${_id(1)}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('partner-package-badge-${_id(0)}')),
      findsNothing,
    );
    await _pickVip(tester);
    expect(_payDue(75000), findsOneWidget);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.planKey, 'vip');
    expect(sent.partnerPackageChildIds, [_id(1)]);
    expect(sent.subscriptionChildIds, isEmpty);
    expect(sent.childIds, [_id(0), _id(1)]);
    expect(sent.cashUzs, 75000);
  });

  testWidgets('a check discount splits over the paid children only', (
    tester,
  ) async {
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg(left: 1)]));
    await _select(tester, [0, 1, 2]);
    await _pickVip(tester);
    await tester.tap(find.text('Check discount'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aksiya'));
    await tester.pumpAndSettle();
    // Bek + Dilya: 2 × 75 000 − 30 000 (15 000 each, not 10 000 × 3).
    expect(find.text('−${formatUzs(15000)}'), findsNWidgets(2));
    expect(_payDue(120000), findsOneWidget);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.checkDiscountId, 'c-fixed');
    expect(sent.partnerPackageChildIds, [_id(0)]);
    expect(sent.cashUzs, 120000);
  });

  testWidgets('a package child sends no birthday age', (tester) async {
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg(left: 1)]));
    await _select(tester, [0, 1]);
    // Ali (on the package) got a birthday discount picked anyway.
    await tester.tap(find.byKey(const ValueKey('child-discount-button')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text("Tug'ilgan kun"));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('birthday-age-6')));
    await tester.pumpAndSettle();
    await _pickVip(tester);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.partnerPackageChildIds, [_id(0)]);
    expect(sent.entryDiscounts, isEmpty);
    expect(sent.birthdayAges, isEmpty);
  });

  testWidgets('"Sell without package" resets when the customer changes', (
    tester,
  ) async {
    await _pump(tester, _FakeRemote(packages: [_pkg()]));
    await _select(tester, [0]);
    await tester.tap(find.byKey(const ValueKey('partner-package-skip-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Package off — regular sale'), findsOneWidget);

    final other = Customer(
      id: 8,
      phoneNumber: '+998901234568',
      firstName: 'Other',
      lastName: null,
      balance: 0,
      children: _customer().children,
    );
    _blocOf(tester).add(PosAccountCustomerSelected(other));
    await tester.pumpAndSettle();
    await _select(tester, [0]);
    expect(find.text('Package off — regular sale'), findsNothing);
    expect(
      find.byKey(ValueKey('partner-package-badge-${_id(0)}')),
      findsOneWidget,
    );
  });

  testWidgets('a group (school) sale never uses the family package', (
    tester,
  ) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      onError?.call(details);
    };
    addTearDown(() => FlutterError.onError = onError);
    final remote = await _pump(tester, _FakeRemote(packages: [_pkg()]));
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Group (school)'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      ),
      '3',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    // A named child picked too — still a group sale.
    await _select(tester, [0]);
    expect(
      find.byKey(const ValueKey('partner-package-tariff-hint')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('partner-package-checkout-block')),
      findsNothing,
    );
    await _pickVip(tester);
    await _submit(tester);
    final sent = remote.checkouts.single;
    expect(sent.partnerPackageChildIds, isEmpty);
    expect(sent.childIds, hasLength(4));
  });
}
