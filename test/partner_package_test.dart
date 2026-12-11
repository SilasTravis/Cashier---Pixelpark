import 'package:flutter_test/flutter_test.dart';

import 'package:cashier_app/features/pos_account/domain/partner_package.dart';
import 'package:cashier_app/features/pos_account/domain/pos_entry.dart';

final _now = DateTime(2026, 12, 11, 12);

CustomerPartnerPackage _pkg({
  String id = 'pkg-1',
  String name = 'Registon',
  int total = 3,
  int left = 3,
  DateTime? expiresAt,
}) => CustomerPartnerPackage(
  id: id,
  name: name,
  offerName: name,
  entriesTotal: total,
  entriesUsed: total - left,
  entriesLeft: left,
  expiresAt: expiresAt ?? DateTime(2027, 1, 10),
);

void main() {
  group('allocatePartnerPackages', () {
    test('5 children, 3 entries left → the first 3 go free, 2 pay', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'b', 'c', 'd', 'e'],
        packages: [_pkg()],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['a', 'b', 'c']);
      expect(allocation.packageByChild.keys, ['a', 'b', 'c']);
      expect(allocation.usages.single.used, 3);
      expect(allocation.usages.single.leftAfter, 0);
      expect(allocation.isEmpty, isFalse);
    });

    test('keeps the selection order, not the alphabet', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['z', 'a', 'm'],
        packages: [_pkg(left: 2)],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['z', 'a']);
    });

    test('fewer children than entries: all free, the rest stays', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a'],
        packages: [_pkg()],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['a']);
      expect(allocation.usages.single.used, 1);
      expect(allocation.usages.single.leftAfter, 2);
    });

    test('a child on a usable subscription is skipped', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'b', 'c'],
        subscriptionChildIds: {'a'},
        packages: [_pkg(left: 1)],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['b']);
      expect(allocation.childIds, isNot(contains('a')));
    });

    test('an excluded child (live pass today) is skipped', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'b'],
        excludedChildIds: {'a'},
        packages: [_pkg()],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['b']);
    });

    test('two packages: the first (oldest expiry) runs out, then the next', () {
      final first = _pkg(id: 'p1', name: 'Registon', left: 1);
      final second = _pkg(id: 'p2', name: 'Magic City', left: 3);
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'b', 'c'],
        packages: [first, second],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['a', 'b', 'c']);
      expect(allocation.packageByChild['a'], first);
      expect(allocation.packageByChild['b'], second);
      expect(allocation.packageByChild['c'], second);
      expect(
        [
          for (final u in allocation.usages)
            (u.package.id, u.used, u.leftAfter),
        ],
        [('p1', 1, 0), ('p2', 2, 1)],
      );
    });

    test('a package that gives nothing is not listed in usages', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a'],
        packages: [
          _pkg(id: 'p1'),
          _pkg(id: 'p2'),
        ],
        usePackages: true,
        now: _now,
      );
      expect([for (final u in allocation.usages) u.package.id], ['p1']);
    });

    test('switch off ("Paketsiz sotish") → nothing allocated', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'b'],
        packages: [_pkg()],
        usePackages: false,
        now: _now,
      );
      expect(allocation.isEmpty, isTrue);
      expect(allocation.childIds, isEmpty);
      expect(allocation.usages, isEmpty);
    });

    test('zero entries left → nothing allocated', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'b'],
        packages: [_pkg(left: 0)],
        usePackages: true,
        now: _now,
      );
      expect(allocation.isEmpty, isTrue);
    });

    test('no packages → nothing allocated', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a'],
        packages: const [],
        usePackages: true,
        now: _now,
      );
      expect(allocation.isEmpty, isTrue);
    });

    test('an expired package is never used', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a'],
        packages: [_pkg(expiresAt: DateTime(2026, 12, 1))],
        usePackages: true,
        now: _now,
      );
      expect(allocation.isEmpty, isTrue);
    });

    test('a child selected twice counts once', () {
      final allocation = allocatePartnerPackages(
        selectedChildIds: ['a', 'a', 'b'],
        packages: [_pkg()],
        usePackages: true,
        now: _now,
      );
      expect(allocation.childIds, ['a', 'b']);
      expect(allocation.usages.single.used, 2);
    });
  });

  group('CustomerPartnerPackage.listFromJson', () {
    test('parses the GET partner-packages contract', () {
      final list = CustomerPartnerPackage.listFromJson([
        {
          'id': 'pkg-1',
          'offerName': 'Registon',
          'name': 'Registon paketi',
          'entriesTotal': 3,
          'entriesUsed': 1,
          'entriesLeft': 2,
          'expiresAt': '2027-01-10T00:00:00.000Z',
        },
      ]);
      final pkg = list.single;
      expect(pkg.id, 'pkg-1');
      expect(pkg.name, 'Registon paketi');
      expect(pkg.offerName, 'Registon');
      expect(pkg.displayName, 'Registon paketi');
      expect(pkg.entriesTotal, 3);
      expect(pkg.entriesUsed, 1);
      expect(pkg.entriesLeft, 2);
      expect(pkg.expiresAt, DateTime.utc(2027, 1, 10).toLocal());
    });

    test('keeps the order the backend returns', () {
      final list = CustomerPartnerPackage.listFromJson([
        {'id': 'b', 'name': 'B', 'entriesTotal': 3, 'entriesLeft': 3},
        {'id': 'a', 'name': 'A', 'entriesTotal': 3, 'entriesLeft': 3},
      ]);
      expect([for (final p in list) p.id], ['b', 'a']);
    });

    test('defensive: no id dropped, odd shapes → empty, name falls back', () {
      expect(CustomerPartnerPackage.listFromJson(null), isEmpty);
      expect(CustomerPartnerPackage.listFromJson({'id': 'x'}), isEmpty);
      final list = CustomerPartnerPackage.listFromJson([
        {'name': 'no id'},
        'junk',
        {
          'id': 'p',
          'offerName': 'Offer',
          'entriesTotal': '3',
          'entriesUsed': 1,
        },
      ]);
      final pkg = list.single;
      expect(pkg.displayName, 'Offer');
      expect(pkg.entriesTotal, 3);
      expect(pkg.entriesLeft, 2);
    });
  });

  group('PosEntry.partnerPackage', () {
    test('parsed from the checkout response', () {
      final entry = PosEntry.fromJson({
        'childId': 'c1',
        'token': 'tok',
        'expiresAt': null,
        'priceUzs': 0,
        'partnerPackage': {
          'packageId': 'pkg-1',
          'name': 'Registon',
          'entriesLeft': 1,
          'entriesTotal': 3,
        },
      });
      expect(
        entry.partnerPackage,
        const PassPartnerPackage(
          packageId: 'pkg-1',
          name: 'Registon',
          entriesLeft: 1,
          entriesTotal: 3,
        ),
      );
    });

    test('null / absent → no package (older backends)', () {
      expect(
        PosEntry.fromJson({
          'childId': 'c1',
          'token': 'tok',
          'partnerPackage': null,
        }).partnerPackage,
        isNull,
      );
      expect(
        PosEntry.fromJson({'childId': 'c1', 'token': 'tok'}).partnerPackage,
        isNull,
      );
    });
  });
}
