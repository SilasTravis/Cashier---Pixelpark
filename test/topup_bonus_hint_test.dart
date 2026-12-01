import 'package:cashier_app/core/widgets/payment_method_selector.dart';
import 'package:cashier_app/features/pos_account/domain/top_up_bonus.dart';
import 'package:cashier_app/features/pos_account/presentation/widgets/topup_bonus_hint.dart';
import 'package:cashier_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// The live bonus preview in the "To'ldirish" panel: only the cash part
/// earns, the next tier is spelled out, card says it earns nothing.
void main() {
  group('topUpBonusCashUzs', () {
    test('cash: whole amount, card: nothing, mixed: the typed cash', () {
      int cash({bool card = false, bool mixed = false, int typed = 0}) =>
          topUpBonusCashUzs(
            card: card,
            mixed: mixed,
            amountUzs: 500000,
            typedCashUzs: typed,
          );
      expect(cash(), 500000);
      expect(cash(card: true, typed: 500000), 0);
      expect(cash(mixed: true, typed: 300000), 300000);
      // A typo above the total never earns more than the total.
      expect(cash(mixed: true, typed: 900000), 500000);
      expect(cash(mixed: true, typed: -5), 0);
    });
  });

  group('nextTopUpBonusTier', () {
    test('names the gap to the next tier and its bonus', () {
      expect(nextTopUpBonusTier(0), (moreUzs: 300000, bonus: 50000));
      expect(nextTopUpBonusTier(299999), (moreUzs: 1, bonus: 50000));
      expect(nextTopUpBonusTier(300000), (moreUzs: 200000, bonus: 200000));
      expect(nextTopUpBonusTier(1500000), (moreUzs: 500000, bonus: 2000000));
      expect(nextTopUpBonusTier(2000000), isNull);
    });
  });

  Future<void> pump(
    WidgetTester tester, {
    required PaymentMethod method,
    required int amount,
    int typedCash = 0,
  }) async {
    final cash = topUpBonusCashUzs(
      card: method == PaymentMethod.card,
      mixed: method == PaymentMethod.split,
      amountUzs: amount,
      typedCashUzs: typedCash,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uz'),
        localizationsDelegates: const [
          AppLocalization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalization.delegate.supportedLocales,
        home: Scaffold(
          body: TopupBonusHint(
            method: method,
            amountUzs: amount,
            bonusCashUzs: cash,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('nothing typed: nothing shown', (tester) async {
    await pump(tester, method: PaymentMethod.cash, amount: 0);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('cash 500 000: +200 000 and the 1 000 000 tier hint', (
    tester,
  ) async {
    await pump(tester, method: PaymentMethod.cash, amount: 500000);
    expect(find.byKey(const ValueKey('topup-bonus-row')), findsOneWidget);
    expect(find.text("+200 000 so'm"), findsOneWidget);
    expect(find.textContaining("Yana 500 000 so'm naqd"), findsOneWidget);
  });

  testWidgets('cash 250 000: no bonus row, 50 000 more reaches 300k', (
    tester,
  ) async {
    await pump(tester, method: PaymentMethod.cash, amount: 250000);
    expect(find.byKey(const ValueKey('topup-bonus-row')), findsNothing);
    expect(find.textContaining("Yana 50 000 so'm naqd"), findsOneWidget);
  });

  testWidgets('cash 2 000 000: top tier, no next hint', (tester) async {
    await pump(tester, method: PaymentMethod.cash, amount: 2000000);
    expect(find.text("+2 000 000 so'm"), findsOneWidget);
    expect(find.textContaining('Yana'), findsNothing);
  });

  testWidgets('mixed 300 000 + 200 000: +50 000 from the cash part', (
    tester,
  ) async {
    await pump(
      tester,
      method: PaymentMethod.split,
      amount: 500000,
      typedCash: 300000,
    );
    expect(find.text("+50 000 so'm"), findsOneWidget);
    expect(find.textContaining('faqat naqd qismiga'), findsOneWidget);
    expect(find.textContaining("Yana 200 000 so'm naqd"), findsOneWidget);
  });

  testWidgets('card 500 000: says card earns nothing, cash would +200 000', (
    tester,
  ) async {
    await pump(tester, method: PaymentMethod.card, amount: 500000);
    expect(find.byKey(const ValueKey('topup-bonus-row')), findsNothing);
    expect(find.byKey(const ValueKey('topup-bonus-card')), findsOneWidget);
    expect(find.textContaining("+200 000 so'm"), findsOneWidget);
  });

  testWidgets('card under 300 000: nothing to say', (tester) async {
    await pump(tester, method: PaymentMethod.card, amount: 100000);
    expect(find.byType(Text), findsNothing);
  });
}
