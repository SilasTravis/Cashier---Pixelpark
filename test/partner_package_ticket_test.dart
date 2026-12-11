import 'package:flutter_test/flutter_test.dart';

import 'package:cashier_app/core/printing/child_ticket_printer.dart';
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
}
