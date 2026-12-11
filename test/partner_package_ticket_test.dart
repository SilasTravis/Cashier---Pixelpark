import 'package:flutter_test/flutter_test.dart';

import 'package:cashier_app/core/printing/child_ticket_printer.dart';
import 'package:cashier_app/features/pos_sale/domain/discount.dart';
import 'package:cashier_app/features/pos_account/domain/partner_package.dart';
import 'package:cashier_app/features/pos_account/domain/pos_entry.dart';
import 'package:cashier_app/features/pos_account/domain/subscription.dart';
import 'package:cashier_app/features/pos_account/presentation/widgets/plan_entry_printing.dart';

PosEntry _entry({PassSubscription? subscription, PassPartnerPackage? pkg}) =>
    PosEntry(
      childId: 'c1',
      token: 'tok',
      expiresAt: null,
      priceUzs: 0,
      subscription: subscription,
      partnerPackage: pkg,
    );

void main() {
  test('package ticket line: "<NAME> x/y qoldi"', () {
    const pkg = PassPartnerPackage(
      packageId: 'p',
      name: 'Registon',
      entriesLeft: 1,
      entriesTotal: 3,
    );
    expect(partnerPackageTicketPlanName(pkg), 'REGISTON 1/3 qoldi');
    expect(freeEntryTicketPlanName(_entry(pkg: pkg)), 'REGISTON 1/3 qoldi');
  });

  test('the printed line is ASCII for any partner name', () {
    const pkg = PassPartnerPackage(
      packageId: 'p',
      name: 'Oʻzbekiston  Park ',
      entriesLeft: 0,
      entriesTotal: 3,
    );
    expect(
      ChildTicketPrinter.asciiText(partnerPackageTicketPlanName(pkg)),
      "O'ZBEKISTON PARK 0/3 qoldi",
    );
  });

  test('the subscription line is unchanged; a paid entry has none', () {
    const sub = PassSubscription(
      id: 's',
      name: 'VIP 5',
      entriesTotal: 5,
      entriesLeft: 2,
    );
    expect(
      freeEntryTicketPlanName(_entry(subscription: sub)),
      'OBUNA 2/5 qoldi',
    );
    expect(freeEntryTicketPlanName(_entry()), isNull);
  });

  test('counts unknown (total 0): the package name alone', () {
    const pkg = PassPartnerPackage(
      packageId: 'p',
      name: 'Registon',
      entriesLeft: 0,
      entriesTotal: 0,
    );
    expect(partnerPackageTicketPlanName(pkg), 'REGISTON');
  });

  group('planEntryTickets', () {
    PosEntryResult result(List<PosEntry> entries) =>
        PosEntryResult(entries: entries, failures: const []);
    PosEntry paid(String child, int? price) => PosEntry(
      childId: child,
      token: 't-$child',
      expiresAt: null,
      priceUzs: price,
    );

    test('package entry prints its line at 0, the paid one its price', () {
      final tickets = planEntryTickets(
        result([
          paid('a', 75000),
          PosEntry(
            childId: 'b',
            token: 't-b',
            expiresAt: null,
            priceUzs: 0,
            partnerPackage: const PassPartnerPackage(
              packageId: 'p',
              name: 'Registon',
              entriesLeft: 2,
              entriesTotal: 3,
            ),
          ),
        ]),
        const {'a': 'Ali', 'b': 'Bek'},
        planName: 'VIP',
        planPriceUzs: 75000,
      );
      expect(tickets[0].planName, 'VIP');
      expect(tickets[0].priceUzs, 75000);
      expect(tickets[1].planName, 'REGISTON 2/3 qoldi');
      expect(tickets[1].priceUzs, 0);
      expect(tickets[1].discountUzs, 0);
    });

    test('a 0-so\'m pass without a marker or discount never prints the '
        'list price', () {
      final tickets = planEntryTickets(
        result([paid('b', 0)]),
        const {'b': 'Bek'},
        planName: 'VIP',
        planPriceUzs: 75000,
      );
      expect(tickets.single.priceUzs, 0);
      expect(tickets.single.discountUzs, 0);
    });

    test('a 100% discount still shows the list price and the discount', () {
      const free = Discount(
        id: 'd',
        name: 'Tug\'ilgan kun',
        kind: DiscountKind.percent,
        value: 100,
      );
      final tickets = planEntryTickets(
        result([paid('b', 0)]),
        const {'b': 'Bek'},
        planName: 'VIP',
        planPriceUzs: 75000,
        entryDiscountsByChild: const {'b': free},
      );
      expect(tickets.single.priceUzs, 75000);
      expect(tickets.single.discountUzs, 75000);
    });

    test('Standard (no up-front price) is unchanged', () {
      final tickets = planEntryTickets(result([paid('b', 0)]), const {
        'b': 'Bek',
      }, planName: 'Standart');
      expect(tickets.single.priceUzs, isNull);
    });
  });
}
