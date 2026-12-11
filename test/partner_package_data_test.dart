import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cashier_app/features/pos_account/data/pos_account_remote_data_source.dart';
import 'package:cashier_app/features/pos_account/data/pos_account_repository_impl.dart';
import 'package:cashier_app/features/pos_account/domain/customer.dart';
import 'package:cashier_app/features/pos_account/presentation/bloc/pos_account_bloc.dart';
import 'package:cashier_app/features/pos_account/presentation/widgets/plan_conflict_dialog.dart';

/// Answers by path; anything unrouted is a 404 (an older backend).
class _RoutedAdapter implements HttpClientAdapter {
  _RoutedAdapter(this.routes);

  final Map<String, ({Object payload, int status})> routes;
  final requests = <RequestOptions>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final route =
        routes[options.path] ??
        (payload: {'message': 'Not Found'}, status: 404);
    return ResponseBody.fromString(
      jsonEncode(route.payload),
      route.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

PosAccountRemoteDataSourceImpl _source(_RoutedAdapter adapter) =>
    PosAccountRemoteDataSourceImpl(
      Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = adapter,
    );

const _packagesPath = '/v1/pos/customers/7/partner-packages';
const _checkoutPath = '/v1/pos/customers/7/plan-entry-checkout';

final _packageJson = {
  'id': 'pkg-1',
  'offerName': 'Registon',
  'name': 'Registon',
  'entriesTotal': 3,
  'entriesUsed': 0,
  'entriesLeft': 3,
  'expiresAt': '2099-01-10T00:00:00.000Z',
};

final _customer = Customer(
  id: 7,
  phoneNumber: '+998901234567',
  firstName: 'Aziza',
  lastName: null,
  balance: 0,
  children: [
    Child(
      id: 'child-1',
      firstName: 'Samira',
      lastName: null,
      birthDate: DateTime(2020, 1, 1),
    ),
  ],
);

void main() {
  group('data source', () {
    test('GET partner packages hits the contract path', () async {
      final adapter = _RoutedAdapter({
        _packagesPath: (payload: [_packageJson], status: 200),
      });
      final list = await _source(adapter).listCustomerPartnerPackages(7);
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, _packagesPath);
      expect(list.single.id, 'pkg-1');
      expect(list.single.entriesLeft, 3);
    });

    test(
      'checkout sends partnerPackageChildIds and parses the answer',
      () async {
        final adapter = _RoutedAdapter({
          _checkoutPath: (
            payload: {
              'entries': [
                {
                  'childId': 'child-1',
                  'token': 'T1',
                  'priceUzs': 0,
                  'subscription': null,
                  'partnerPackage': {
                    'packageId': 'pkg-1',
                    'name': 'Registon',
                    'entriesLeft': 2,
                    'entriesTotal': 3,
                  },
                },
              ],
              'failures': [],
            },
            status: 200,
          ),
        });
        final result = await _source(adapter).planEntryCheckout(
          customerId: 7,
          planKey: null,
          childIds: const ['child-1'],
          products: const [],
          cashUzs: 0,
          cardUzs: 0,
          partnerPackageChildIds: const ['child-1'],
        );
        final body = adapter.requests.single.data as Map<String, dynamic>;
        expect(body.containsKey('planKey'), isFalse);
        expect(body['childIds'], ['child-1']);
        expect(body['partnerPackageChildIds'], ['child-1']);
        expect(body.containsKey('subscriptionChildIds'), isFalse);
        final pkg = result.entries.single.partnerPackage!;
        expect(pkg.packageId, 'pkg-1');
        expect(pkg.entriesLeft, 2);
        expect(pkg.entriesTotal, 3);
      },
    );

    test('checkout without package children never sends the field', () async {
      final adapter = _RoutedAdapter({
        _checkoutPath: (payload: {'entries': [], 'failures': []}, status: 200),
      });
      await _source(adapter).planEntryCheckout(
        customerId: 7,
        planKey: 'vip',
        childIds: const ['child-1'],
        products: const [],
        cashUzs: 0,
        cardUzs: 0,
      );
      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(body.containsKey('partnerPackageChildIds'), isFalse);
    });

    test(
      'a per-child PARTNER_PACKAGE_NOT_USABLE gets an Uzbek message',
      () async {
        final adapter = _RoutedAdapter({
          _checkoutPath: (
            payload: {
              'entries': [],
              'failures': [
                {
                  'childId': 'child-1',
                  'code': 'PARTNER_PACKAGE_NOT_USABLE',
                  'message': 'This package cannot be used (no_entries_left)',
                },
              ],
            },
            status: 200,
          ),
        });
        final result = await _source(adapter).planEntryCheckout(
          customerId: 7,
          planKey: null,
          childIds: const ['child-1'],
          products: const [],
          cashUzs: 0,
          cardUzs: 0,
          partnerPackageChildIds: const ['child-1'],
        );
        expect(result.failures.single.message, contains('Paket'));
      },
    );
  });

  group('bloc', () {
    PosAccountBloc blocFor(_RoutedAdapter adapter) =>
        PosAccountBloc(PosAccountRepository(_source(adapter)));

    test('opening the customer loads the family packages', () async {
      final adapter = _RoutedAdapter({
        _packagesPath: (payload: [_packageJson], status: 200),
      });
      final bloc = blocFor(adapter)..add(PosAccountCustomerSelected(_customer));
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.partnerPackages.isNotEmpty);
      expect(bloc.state.partnerPackages.single.id, 'pkg-1');
    });

    test('a failing / unknown endpoint leaves no packages', () async {
      final adapter = _RoutedAdapter({
        _packagesPath: (payload: {'message': 'boom'}, status: 500),
      });
      final bloc = blocFor(adapter)..add(PosAccountCustomerSelected(_customer));
      addTearDown(bloc.close);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.partnerPackages, isEmpty);
      expect(bloc.state.selectedCustomer, _customer);
    });

    test('a package entry sold refreshes the counter', () async {
      final adapter = _RoutedAdapter({
        _packagesPath: (payload: [_packageJson], status: 200),
        _checkoutPath: (
          payload: {
            'entries': [
              {
                'childId': 'child-1',
                'token': 'T1',
                'priceUzs': 0,
                'partnerPackage': {
                  'packageId': 'pkg-1',
                  'name': 'Registon',
                  'entriesLeft': 2,
                  'entriesTotal': 3,
                },
              },
            ],
            'failures': [],
          },
          status: 200,
        ),
      });
      final bloc = blocFor(adapter)..add(PosAccountCustomerSelected(_customer));
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.partnerPackages.isNotEmpty);
      final before = adapter.requests
          .where((r) => r.path == _packagesPath)
          .length;
      bloc.add(
        const PosAccountCheckoutRequested(
          planKey: null,
          childIds: ['child-1'],
          products: [],
          cashUzs: 0,
          cardUzs: 0,
          partnerPackageChildIds: ['child-1'],
        ),
      );
      await bloc.stream.firstWhere((s) => s.lastEntryResult != null);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final checkout = adapter.requests.singleWhere(
        (r) => r.path == _checkoutPath,
      );
      expect(
        (checkout.data as Map<String, dynamic>)['partnerPackageChildIds'],
        ['child-1'],
      );
      expect(
        adapter.requests.where((r) => r.path == _packagesPath).length,
        before + 1,
      );
    });

    test('a refused package checkout reloads the packages', () async {
      final adapter = _RoutedAdapter({
        _packagesPath: (payload: [_packageJson], status: 200),
        _checkoutPath: (
          payload: {
            'code': 'PARTNER_PACKAGE_NOT_USABLE',
            'message': 'This package cannot be used (no_entries_left)',
          },
          status: 409,
        ),
      });
      final bloc = blocFor(adapter)..add(PosAccountCustomerSelected(_customer));
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.partnerPackages.isNotEmpty);
      final before = adapter.requests
          .where((r) => r.path == _packagesPath)
          .length;
      bloc.add(
        const PosAccountCheckoutRequested(
          planKey: null,
          childIds: ['child-1'],
          products: [],
          cashUzs: 0,
          cardUzs: 0,
          partnerPackageChildIds: ['child-1'],
        ),
      );
      await bloc.stream.firstWhere((s) => s.errorCode != null);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.errorCode, 'PARTNER_PACKAGE_NOT_USABLE');
      expect(
        adapter.requests.where((r) => r.path == _packagesPath).length,
        before + 1,
      );
    });
  });

  group('plan-switch re-send', () {
    test('the confirmed switch keeps the free children free', () {
      const checkout = PlanSwitchCheckout(
        request: PosAccountCheckoutRequested(
          planKey: 'vip',
          childIds: ['paid', 'sub', 'pkg'],
          products: [],
          cashUzs: 0,
          cardUzs: 0,
          subscriptionChildIds: ['sub'],
          partnerPackageChildIds: ['pkg'],
        ),
      );
      final confirmed = checkout.confirmed(cashUzs: 15000, cardUzs: 0);
      expect(confirmed.replacePlan, isTrue);
      expect(confirmed.childIds, ['paid', 'sub', 'pkg']);
      expect(confirmed.subscriptionChildIds, ['sub']);
      expect(confirmed.partnerPackageChildIds, ['pkg']);
      expect(confirmed.cashUzs, 15000);
    });
  });
}
