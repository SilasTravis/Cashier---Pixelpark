import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:cashier_app/features/pos_account/data/pos_account_remote_data_source.dart';
import 'package:cashier_app/features/pos_account/data/pos_account_repository_impl.dart';
import 'package:cashier_app/features/pos_account/domain/active_pass.dart';
import 'package:cashier_app/features/pos_account/domain/customer.dart';
import 'package:cashier_app/features/pos_account/domain/playing_child.dart';
import 'package:cashier_app/features/pos_account/domain/promo_code_check.dart';
import 'package:cashier_app/features/pos_account/domain/partner_package.dart';
import 'package:cashier_app/features/pos_account/domain/subscription.dart';
import 'package:cashier_app/features/pos_account/presentation/bloc/pos_account_bloc.dart';

Customer _customer(int id) => Customer(
  id: id,
  phoneNumber: '+99890123456$id',
  firstName: 'Family $id',
  lastName: null,
  balance: 0,
  children: [
    Child(
      id: 'child-$id',
      firstName: 'Kid $id',
      lastName: null,
      birthDate: DateTime(2020, 1, 1),
    ),
  ],
);

CustomerPartnerPackage _pkg(String id) => CustomerPartnerPackage(
  id: id,
  name: 'Package $id',
  offerName: 'Package $id',
  entriesTotal: 3,
  entriesUsed: 0,
  entriesLeft: 3,
  expiresAt: DateTime(2099),
);

CustomerSubscription _sub(String childId) => CustomerSubscription(
  id: 'sub-$childId',
  childId: childId,
  name: 'VIP 5',
  level: 'day',
  entriesTotal: 5,
  entriesUsed: 0,
  entriesLeft: 5,
  status: 'active',
  limitKind: SubscriptionLimitKind.perDay,
  usableHere: true,
  usableToday: true,
);

/// Package answers are handed out by the test through completers, in
/// whatever order it wants.
class _FakeRemote implements PosAccountRemoteDataSource {
  final packageCalls =
      <({int customerId, Completer<List<CustomerPartnerPackage>> answer})>[];
  Customer created = _customer(9);
  List<CustomerSubscription> subscriptions = const [];

  @override
  Future<List<CustomerPartnerPackage>> listCustomerPartnerPackages(
    int customerId,
  ) {
    final answer = Completer<List<CustomerPartnerPackage>>();
    packageCalls.add((customerId: customerId, answer: answer));
    return answer.future;
  }

  @override
  Future<List<CustomerSubscription>> listCustomerSubscriptions(
    int customerId,
  ) async => subscriptions;

  @override
  Future<List<Customer>> searchCustomers(String query, {int page = 1}) =>
      Completer<List<Customer>>().future; // never answers

  @override
  Future<Customer> createCustomer({
    required String phoneNumber,
    required String fullName,
  }) async => created;

  @override
  Future<List<PlayingChild>> listPlaying(int customerId) async => const [];

  @override
  Future<List<ActivePass>> listActivePasses(int customerId) async => const [];

  @override
  Future<List<CustomerPromoCode>> fetchCustomerPromoCodes(
    int customerId,
  ) async => const [];

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _FakeRemote remote;
  late PosAccountBloc bloc;

  setUp(() {
    remote = _FakeRemote();
    bloc = PosAccountBloc(PosAccountRepository(remote));
  });
  tearDown(() => bloc.close());

  Future<void> openWithPackages(
    int id,
    List<CustomerPartnerPackage> list,
  ) async {
    remote.subscriptions = [_sub('child-$id')];
    bloc.add(PosAccountCustomerSelected(_customer(id)));
    await _settle();
    remote.packageCalls.last.answer.complete(list);
    await _settle();
    expect(bloc.state.partnerPackages, list);
    expect(bloc.state.subscriptions, isNotEmpty);
  }

  test('a new search drops the previous family\'s packages', () async {
    await openWithPackages(7, [_pkg('a')]);
    bloc.emit(bloc.state.copyWith(searchQuery: '9012'));
    bloc.add(const PosAccountSearchRequested());
    await _settle();
    expect(bloc.state.selectedCustomer, isNull);
    expect(bloc.state.partnerPackages, isEmpty);
    expect(bloc.state.subscriptions, isEmpty);
  });

  test('a created customer starts empty and loads its own packages', () async {
    await openWithPackages(7, [_pkg('a')]);
    remote.subscriptions = const [];
    bloc.add(const PosAccountNewCustomerRequested('New Family'));
    await _settle();
    expect(bloc.state.selectedCustomer?.id, 9);
    expect(bloc.state.partnerPackages, isEmpty);
    expect(bloc.state.subscriptions, isEmpty);
    expect(remote.packageCalls.last.customerId, 9);
    remote.packageCalls.last.answer.complete([_pkg('new')]);
    await _settle();
    expect(bloc.state.partnerPackages, [_pkg('new')]);
  });

  test('an older reload answering last never wins', () async {
    await openWithPackages(7, [_pkg('a')]);
    bloc.add(const PosAccountPartnerPackagesRequested());
    await _settle();
    bloc.add(const PosAccountPartnerPackagesRequested());
    await _settle();
    final calls = remote.packageCalls;
    final older = calls[calls.length - 2];
    final newer = calls.last;
    newer.answer.complete([_pkg('fresh')]);
    await _settle();
    older.answer.complete([_pkg('stale')]);
    await _settle();
    expect(bloc.state.partnerPackages, [_pkg('fresh')]);
  });

  test('an answer for the previous customer never lands', () async {
    remote.subscriptions = const [];
    bloc.add(PosAccountCustomerSelected(_customer(7)));
    await _settle();
    final first = remote.packageCalls.last;
    bloc.add(PosAccountCustomerSelected(_customer(8)));
    await _settle();
    final second = remote.packageCalls.last;
    expect(second.customerId, 8);
    second.answer.complete(const []);
    await _settle();
    first.answer.complete([_pkg('of-7')]);
    await _settle();
    expect(bloc.state.selectedCustomer?.id, 8);
    expect(bloc.state.partnerPackages, isEmpty);
  });
}
