// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalization {
  AppLocalization();

  static AppLocalization? _current;

  static AppLocalization get current {
    assert(
      _current != null,
      'No instance of AppLocalization was loaded. Try to initialize the AppLocalization delegate before accessing AppLocalization.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalization> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalization();
      AppLocalization._current = instance;

      return instance;
    });
  }

  static AppLocalization of(BuildContext context) {
    final instance = AppLocalization.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalization present in the widget tree. Did you add AppLocalization.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalization? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalization>(context, AppLocalization);
  }

  /// `Bolajon — kassa`
  String get appTitle {
    return Intl.message(
      'Bolajon — kassa',
      name: 'appTitle',
      desc: '',
      args: [],
    );
  }

  /// `Kassaga kirish`
  String get loginTitle {
    return Intl.message(
      'Kassaga kirish',
      name: 'loginTitle',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get loginUsername {
    return Intl.message('Login', name: 'loginUsername', desc: '', args: []);
  }

  /// `Parol`
  String get loginPassword {
    return Intl.message('Parol', name: 'loginPassword', desc: '', args: []);
  }

  /// `Kirish`
  String get loginButton {
    return Intl.message('Kirish', name: 'loginButton', desc: '', args: []);
  }

  /// `Incorrect username or password`
  String get loginError {
    return Intl.message(
      'Incorrect username or password',
      name: 'loginError',
      desc: '',
      args: [],
    );
  }

  /// `Enter your username and password to access the register`
  String get loginSubtitle {
    return Intl.message(
      'Enter your username and password to access the register',
      name: 'loginSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Uzbek`
  String get languageUzbek {
    return Intl.message('Uzbek', name: 'languageUzbek', desc: '', args: []);
  }

  /// `Russian`
  String get languageRussian {
    return Intl.message('Russian', name: 'languageRussian', desc: '', args: []);
  }

  /// `Account & QR`
  String get tabAccount {
    return Intl.message('Account & QR', name: 'tabAccount', desc: '', args: []);
  }

  /// `Sales`
  String get tabSales {
    return Intl.message('Sales', name: 'tabSales', desc: '', args: []);
  }

  /// `Sales history`
  String get tabHistory {
    return Intl.message(
      'Sales history',
      name: 'tabHistory',
      desc: '',
      args: [],
    );
  }

  /// `Entry/exit history`
  String get tabVisitHistory {
    return Intl.message(
      'Entry/exit history',
      name: 'tabVisitHistory',
      desc: '',
      args: [],
    );
  }

  /// `Search by child, parent or phone`
  String get visitHistorySearchHint {
    return Intl.message(
      'Search by child, parent or phone',
      name: 'visitHistorySearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Current shift only`
  String get currentShiftOnly {
    return Intl.message(
      'Current shift only',
      name: 'currentShiftOnly',
      desc: '',
      args: [],
    );
  }

  /// `Entries`
  String get visitEntries {
    return Intl.message('Entries', name: 'visitEntries', desc: '', args: []);
  }

  /// `Exits`
  String get visitExits {
    return Intl.message('Exits', name: 'visitExits', desc: '', args: []);
  }

  /// `Still inside`
  String get visitStillInside {
    return Intl.message(
      'Still inside',
      name: 'visitStillInside',
      desc: '',
      args: [],
    );
  }

  /// `Inside`
  String get visitInside {
    return Intl.message('Inside', name: 'visitInside', desc: '', args: []);
  }

  /// `Entered`
  String get visitEntered {
    return Intl.message('Entered', name: 'visitEntered', desc: '', args: []);
  }

  /// `Exited`
  String get visitExited {
    return Intl.message('Exited', name: 'visitExited', desc: '', args: []);
  }

  /// `Manually exited`
  String get visitManualExit {
    return Intl.message(
      'Manually exited',
      name: 'visitManualExit',
      desc: '',
      args: [],
    );
  }

  /// `No entries or exits in the current shift`
  String get visitHistoryEmpty {
    return Intl.message(
      'No entries or exits in the current shift',
      name: 'visitHistoryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get tabSettings {
    return Intl.message('Settings', name: 'tabSettings', desc: '', args: []);
  }

  /// `Receipt`
  String get cartTitle {
    return Intl.message('Receipt', name: 'cartTitle', desc: '', args: []);
  }

  /// `Clear`
  String get cartClear {
    return Intl.message('Clear', name: 'cartClear', desc: '', args: []);
  }

  /// `Clear cart`
  String get cartClearTitle {
    return Intl.message(
      'Clear cart',
      name: 'cartClearTitle',
      desc: '',
      args: [],
    );
  }

  /// `All products will be removed from the cart. Continue?`
  String get cartClearMessage {
    return Intl.message(
      'All products will be removed from the cart. Continue?',
      name: 'cartClearMessage',
      desc: '',
      args: [],
    );
  }

  /// `Cart is empty`
  String get cartEmpty {
    return Intl.message('Cart is empty', name: 'cartEmpty', desc: '', args: []);
  }

  /// `Discount`
  String get discount {
    return Intl.message('Discount', name: 'discount', desc: '', args: []);
  }

  /// `No discount`
  String get noDiscount {
    return Intl.message('No discount', name: 'noDiscount', desc: '', args: []);
  }

  /// `How old today?`
  String get birthdayAgeTitle {
    return Intl.message(
      'How old today?',
      name: 'birthdayAgeTitle',
      desc: '',
      args: [],
    );
  }

  /// `It's {name}'s birthday. Pick the age — the date is saved on the child.`
  String birthdayAgeHint(Object name) {
    return Intl.message(
      'It\'s $name\'s birthday. Pick the age — the date is saved on the child.',
      name: 'birthdayAgeHint',
      desc: '',
      args: [name],
    );
  }

  /// `{age} y.o.`
  String birthdayAgeChip(Object age) {
    return Intl.message(
      '$age y.o.',
      name: 'birthdayAgeChip',
      desc: '',
      args: [age],
    );
  }

  /// `Free (100%)`
  String get discountGroupFree {
    return Intl.message(
      'Free (100%)',
      name: 'discountGroupFree',
      desc: '',
      args: [],
    );
  }

  /// `Percentage`
  String get discountGroupPercent {
    return Intl.message(
      'Percentage',
      name: 'discountGroupPercent',
      desc: '',
      args: [],
    );
  }

  /// `Fixed amount`
  String get discountGroupFixed {
    return Intl.message(
      'Fixed amount',
      name: 'discountGroupFixed',
      desc: '',
      args: [],
    );
  }

  /// `Search by name`
  String get discountSearchHint {
    return Intl.message(
      'Search by name',
      name: 'discountSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Check discount`
  String get checkDiscount {
    return Intl.message(
      'Check discount',
      name: 'checkDiscount',
      desc: '',
      args: [],
    );
  }

  /// `None`
  String get checkDiscountNone {
    return Intl.message('None', name: 'checkDiscountNone', desc: '', args: []);
  }

  /// `Check discount selected — child discounts and promo code are off`
  String get checkDiscountLocked {
    return Intl.message(
      'Check discount selected — child discounts and promo code are off',
      name: 'checkDiscountLocked',
      desc: '',
      args: [],
    );
  }

  /// `The discount is no longer available — pick again`
  String get discountUnavailableMessage {
    return Intl.message(
      'The discount is no longer available — pick again',
      name: 'discountUnavailableMessage',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get categoryAll {
    return Intl.message('All', name: 'categoryAll', desc: '', args: []);
  }

  /// `Product name or category`
  String get productSearchHint {
    return Intl.message(
      'Product name or category',
      name: 'productSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get total {
    return Intl.message('Total', name: 'total', desc: '', args: []);
  }

  /// `Cashback`
  String get cashback {
    return Intl.message('Cashback', name: 'cashback', desc: '', args: []);
  }

  /// `Pay`
  String get pay {
    return Intl.message('Pay', name: 'pay', desc: '', args: []);
  }

  /// `Cash`
  String get paymentCash {
    return Intl.message('Cash', name: 'paymentCash', desc: '', args: []);
  }

  /// `Card`
  String get paymentCard {
    return Intl.message('Card', name: 'paymentCard', desc: '', args: []);
  }

  /// `Split`
  String get paymentSplit {
    return Intl.message('Split', name: 'paymentSplit', desc: '', args: []);
  }

  /// `Amount matched`
  String get paymentMatched {
    return Intl.message(
      'Amount matched',
      name: 'paymentMatched',
      desc: '',
      args: [],
    );
  }

  /// `Amount remaining`
  String get paymentMissing {
    return Intl.message(
      'Amount remaining',
      name: 'paymentMissing',
      desc: '',
      args: [],
    );
  }

  /// `Amount exceeds total`
  String get paymentExcess {
    return Intl.message(
      'Amount exceeds total',
      name: 'paymentExcess',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Shift revenue`
  String get shiftRevenue {
    return Intl.message(
      'Shift revenue',
      name: 'shiftRevenue',
      desc: '',
      args: [],
    );
  }

  /// `Receipt`
  String get receipt {
    return Intl.message('Receipt', name: 'receipt', desc: '', args: []);
  }

  /// `Print receipt`
  String get printReceipt {
    return Intl.message(
      'Print receipt',
      name: 'printReceipt',
      desc: '',
      args: [],
    );
  }

  /// `Printing…`
  String get printing {
    return Intl.message('Printing…', name: 'printing', desc: '', args: []);
  }

  /// `Receipt could not be printed. Check the printer.`
  String get receiptPrintFailed {
    return Intl.message(
      'Receipt could not be printed. Check the printer.',
      name: 'receiptPrintFailed',
      desc: '',
      args: [],
    );
  }

  /// `Sale complete. The printer did not confirm the parking slip.`
  String get parkingReceiptUnconfirmed {
    return Intl.message(
      'Sale complete. The printer did not confirm the parking slip.',
      name: 'parkingReceiptUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Today`
  String get historyToday {
    return Intl.message('Today', name: 'historyToday', desc: '', args: []);
  }

  /// `7 days`
  String get history7Days {
    return Intl.message('7 days', name: 'history7Days', desc: '', args: []);
  }

  /// `30 days`
  String get history30Days {
    return Intl.message('30 days', name: 'history30Days', desc: '', args: []);
  }

  /// `This year`
  String get historyYear {
    return Intl.message('This year', name: 'historyYear', desc: '', args: []);
  }

  /// `Date range`
  String get historyDateRange {
    return Intl.message(
      'Date range',
      name: 'historyDateRange',
      desc: '',
      args: [],
    );
  }

  /// `Product`
  String get historyProduct {
    return Intl.message('Product', name: 'historyProduct', desc: '', args: []);
  }

  /// `All products`
  String get historyAllProducts {
    return Intl.message(
      'All products',
      name: 'historyAllProducts',
      desc: '',
      args: [],
    );
  }

  /// `No sales in this period`
  String get historyEmpty {
    return Intl.message(
      'No sales in this period',
      name: 'historyEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Sales`
  String get historySales {
    return Intl.message('Sales', name: 'historySales', desc: '', args: []);
  }

  /// `{count}`
  String historyCount(int count) {
    return Intl.message(
      '$count',
      name: 'historyCount',
      desc: '',
      args: [count],
    );
  }

  /// `Choose sales period`
  String get historyChoosePeriod {
    return Intl.message(
      'Choose sales period',
      name: 'historyChoosePeriod',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get historyChoose {
    return Intl.message('Select', name: 'historyChoose', desc: '', args: []);
  }

  /// `Product sale`
  String get saleGoods {
    return Intl.message('Product sale', name: 'saleGoods', desc: '', args: []);
  }

  /// `Entry ticket`
  String get saleGatePass {
    return Intl.message(
      'Entry ticket',
      name: 'saleGatePass',
      desc: '',
      args: [],
    );
  }

  /// `Account top-up`
  String get saleTopup {
    return Intl.message(
      'Account top-up',
      name: 'saleTopup',
      desc: '',
      args: [],
    );
  }

  /// `Sale`
  String get saleGeneric {
    return Intl.message('Sale', name: 'saleGeneric', desc: '', args: []);
  }

  /// `Cash: {value}`
  String paymentCashValue(String value) {
    return Intl.message(
      'Cash: $value',
      name: 'paymentCashValue',
      desc: '',
      args: [value],
    );
  }

  /// `Card: {value}`
  String paymentCardValue(String value) {
    return Intl.message(
      'Card: $value',
      name: 'paymentCardValue',
      desc: '',
      args: [value],
    );
  }

  /// `Balance-funded sales`
  String get paymentBalance {
    return Intl.message(
      'Balance-funded sales',
      name: 'paymentBalance',
      desc: '',
      args: [],
    );
  }

  /// `Balance: {value}`
  String paymentBalanceValue(String value) {
    return Intl.message(
      'Balance: $value',
      name: 'paymentBalanceValue',
      desc: '',
      args: [value],
    );
  }

  /// `Branch`
  String get branch {
    return Intl.message('Branch', name: 'branch', desc: '', args: []);
  }

  /// `Version`
  String get version {
    return Intl.message('Version', name: 'version', desc: '', args: []);
  }

  /// `Log out`
  String get logout {
    return Intl.message('Log out', name: 'logout', desc: '', args: []);
  }

  /// `Printers`
  String get printerSettings {
    return Intl.message(
      'Printers',
      name: 'printerSettings',
      desc: '',
      args: [],
    );
  }

  /// `QR and label printer`
  String get qrPrinter {
    return Intl.message(
      'QR and label printer',
      name: 'qrPrinter',
      desc: '',
      args: [],
    );
  }

  /// `Product receipt printer`
  String get receiptPrinter {
    return Intl.message(
      'Product receipt printer',
      name: 'receiptPrinter',
      desc: '',
      args: [],
    );
  }

  /// `Automatic — Godex`
  String get automaticGodex {
    return Intl.message(
      'Automatic — Godex',
      name: 'automaticGodex',
      desc: '',
      args: [],
    );
  }

  /// `Automatic — SLK`
  String get automaticSewoo {
    return Intl.message(
      'Automatic — SLK',
      name: 'automaticSewoo',
      desc: '',
      args: [],
    );
  }

  /// `No installed Windows printers found`
  String get noPrintersFound {
    return Intl.message(
      'No installed Windows printers found',
      name: 'noPrintersFound',
      desc: '',
      args: [],
    );
  }

  /// `Cash desk`
  String get cashDesk {
    return Intl.message('Cash desk', name: 'cashDesk', desc: '', args: []);
  }

  /// `Cash desk · {name}`
  String cashDeskCashier(String name) {
    return Intl.message(
      'Cash desk · $name',
      name: 'cashDeskCashier',
      desc: '',
      args: [name],
    );
  }

  /// `Open menu`
  String get menuOpen {
    return Intl.message('Open menu', name: 'menuOpen', desc: '', args: []);
  }

  /// `Close menu`
  String get menuClose {
    return Intl.message('Close menu', name: 'menuClose', desc: '', args: []);
  }

  /// `Close shift`
  String get shiftClose {
    return Intl.message('Close shift', name: 'shiftClose', desc: '', args: []);
  }

  /// `Shift opened at {time}`
  String shiftOpenedAt(String time) {
    return Intl.message(
      'Shift opened at $time',
      name: 'shiftOpenedAt',
      desc: '',
      args: [time],
    );
  }

  /// `Start shift`
  String get shiftStart {
    return Intl.message('Start shift', name: 'shiftStart', desc: '', args: []);
  }

  /// `Enter the opening cash amount in the register`
  String get shiftStartHint {
    return Intl.message(
      'Enter the opening cash amount in the register',
      name: 'shiftStartHint',
      desc: '',
      args: [],
    );
  }

  /// `Opening cash (UZS)`
  String get shiftOpeningCash {
    return Intl.message(
      'Opening cash (UZS)',
      name: 'shiftOpeningCash',
      desc: '',
      args: [],
    );
  }

  /// `Open shift`
  String get shiftOpen {
    return Intl.message('Open shift', name: 'shiftOpen', desc: '', args: []);
  }

  /// `Shift closed`
  String get shiftClosed {
    return Intl.message(
      'Shift closed',
      name: 'shiftClosed',
      desc: '',
      args: [],
    );
  }

  /// `Receipt count`
  String get receiptCount {
    return Intl.message(
      'Receipt count',
      name: 'receiptCount',
      desc: '',
      args: [],
    );
  }

  /// `Balance-funded sales (not income)`
  String get balanceSalesNotIncome {
    return Intl.message(
      'Balance-funded sales (not income)',
      name: 'balanceSalesNotIncome',
      desc: '',
      args: [],
    );
  }

  /// `Total shift income`
  String get shiftTotalIncome {
    return Intl.message(
      'Total shift income',
      name: 'shiftTotalIncome',
      desc: '',
      args: [],
    );
  }

  /// `Enter a phone number to find a customer`
  String get findCustomerHint {
    return Intl.message(
      'Enter a phone number to find a customer',
      name: 'findCustomerHint',
      desc: '',
      args: [],
    );
  }

  /// `Recent customers`
  String get recentCustomers {
    return Intl.message(
      'Recent customers',
      name: 'recentCustomers',
      desc: '',
      args: [],
    );
  }

  /// `Search history`
  String get searchHistory {
    return Intl.message(
      'Search history',
      name: 'searchHistory',
      desc: '',
      args: [],
    );
  }

  /// `All customers`
  String get allCustomers {
    return Intl.message(
      'All customers',
      name: 'allCustomers',
      desc: '',
      args: [],
    );
  }

  /// `Search by name or the last phone digits`
  String get customerDirectorySearchHint {
    return Intl.message(
      'Search by name or the last phone digits',
      name: 'customerDirectorySearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Search results`
  String get searchResult {
    return Intl.message(
      'Search results',
      name: 'searchResult',
      desc: '',
      args: [],
    );
  }

  /// `Similar numbers — other customers`
  String get similarNumbers {
    return Intl.message(
      'Similar numbers — other customers',
      name: 'similarNumbers',
      desc: '',
      args: [],
    );
  }

  /// `{count} customers`
  String customerCount(int count) {
    return Intl.message(
      '$count customers',
      name: 'customerCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} children`
  String childCount(int count) {
    return Intl.message(
      '$count children',
      name: 'childCount',
      desc: '',
      args: [count],
    );
  }

  /// `Number not found`
  String get phoneNotFound {
    return Intl.message(
      'Number not found',
      name: 'phoneNotFound',
      desc: '',
      args: [],
    );
  }

  /// `No account exists for {phone}.`
  String accountNotFoundForPhone(String phone) {
    return Intl.message(
      'No account exists for $phone.',
      name: 'accountNotFoundForPhone',
      desc: '',
      args: [phone],
    );
  }

  /// `Add customer`
  String get addCustomer {
    return Intl.message(
      'Add customer',
      name: 'addCustomer',
      desc: '',
      args: [],
    );
  }

  /// `Full name`
  String get fullName {
    return Intl.message('Full name', name: 'fullName', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Parent QR`
  String get parentQr {
    return Intl.message('Parent QR', name: 'parentQr', desc: '', args: []);
  }

  /// `Balance`
  String get balance {
    return Intl.message('Balance', name: 'balance', desc: '', args: []);
  }

  /// `Children`
  String get children {
    return Intl.message('Children', name: 'children', desc: '', args: []);
  }

  /// `selected: {count}`
  String selectedCount(int count) {
    return Intl.message(
      'selected: $count',
      name: 'selectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `no children`
  String get noChildren {
    return Intl.message('no children', name: 'noChildren', desc: '', args: []);
  }

  /// `Select for QR`
  String get selectForQr {
    return Intl.message(
      'Select for QR',
      name: 'selectForQr',
      desc: '',
      args: [],
    );
  }

  /// `Quick add`
  String get quickAdd {
    return Intl.message('Quick add', name: 'quickAdd', desc: '', args: []);
  }

  /// `Child name`
  String get childName {
    return Intl.message('Child name', name: 'childName', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Tariff`
  String get tariff {
    return Intl.message('Tariff', name: 'tariff', desc: '', args: []);
  }

  /// `No tariffs found.`
  String get tariffNotFound {
    return Intl.message(
      'No tariffs found.',
      name: 'tariffNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Products`
  String get products {
    return Intl.message('Products', name: 'products', desc: '', args: []);
  }

  /// `{price} each — unrestricted like parent QR`
  String companionDescription(String price) {
    return Intl.message(
      '$price each — unrestricted like parent QR',
      name: 'companionDescription',
      desc: '',
      args: [price],
    );
  }

  /// `«{name}» already has an active VIP tariff — no second charge.`
  String vipAlreadyActive(String name) {
    return Intl.message(
      '«$name» already has an active VIP tariff — no second charge.',
      name: 'vipAlreadyActive',
      desc: '',
      args: [name],
    );
  }

  /// `VIP tariff`
  String get vipTariff {
    return Intl.message('VIP tariff', name: 'vipTariff', desc: '', args: []);
  }

  /// `The VIP tariff is debited from the balance immediately when printed.`
  String get vipChargedImmediately {
    return Intl.message(
      'The VIP tariff is debited from the balance immediately when printed.',
      name: 'vipChargedImmediately',
      desc: '',
      args: [],
    );
  }

  /// `«{name}» already has an active 1 hour tariff — no second charge.`
  String hourAlreadyActive(String name) {
    return Intl.message(
      '«$name» already has an active 1 hour tariff — no second charge.',
      name: 'hourAlreadyActive',
      desc: '',
      args: [name],
    );
  }

  /// `1 hour tariff`
  String get hourTariff {
    return Intl.message(
      '1 hour tariff',
      name: 'hourTariff',
      desc: '',
      args: [],
    );
  }

  /// `The 1 hour tariff is debited from the balance immediately when printed.`
  String get hourChargedImmediately {
    return Intl.message(
      'The 1 hour tariff is debited from the balance immediately when printed.',
      name: 'hourChargedImmediately',
      desc: '',
      args: [],
    );
  }

  /// `«{name}» already has an active «{plan}» tariff — no second charge.`
  String planAlreadyActive(String name, String plan) {
    return Intl.message(
      '«$name» already has an active «$plan» tariff — no second charge.',
      name: 'planAlreadyActive',
      desc: '',
      args: [name, plan],
    );
  }

  /// `The «{plan}» tariff is debited from the balance immediately when printed.`
  String planChargedImmediately(String plan) {
    return Intl.message(
      'The «$plan» tariff is debited from the balance immediately when printed.',
      name: 'planChargedImmediately',
      desc: '',
      args: [plan],
    );
  }

  /// `Pay from balance`
  String get payFromBalance {
    return Intl.message(
      'Pay from balance',
      name: 'payFromBalance',
      desc: '',
      args: [],
    );
  }

  /// `Current balance: {value}`
  String currentBalanceValue(String value) {
    return Intl.message(
      'Current balance: $value',
      name: 'currentBalanceValue',
      desc: '',
      args: [value],
    );
  }

  /// `Insufficient balance — at least {value} must be paid.`
  String balanceInsufficient(String value) {
    return Intl.message(
      'Insufficient balance — at least $value must be paid.',
      name: 'balanceInsufficient',
      desc: '',
      args: [value],
    );
  }

  /// `Payment amount`
  String get paymentAmount {
    return Intl.message(
      'Payment amount',
      name: 'paymentAmount',
      desc: '',
      args: [],
    );
  }

  /// `At least {value} — excess remains on the balance`
  String paymentMinimumHint(String value) {
    return Intl.message(
      'At least $value — excess remains on the balance',
      name: 'paymentMinimumHint',
      desc: '',
      args: [value],
    );
  }

  /// `Also print parent QR`
  String get printParentQr {
    return Intl.message(
      'Also print parent QR',
      name: 'printParentQr',
      desc: '',
      args: [],
    );
  }

  /// `Free — unrestricted entry and exit`
  String get unlimitedFreeEntry {
    return Intl.message(
      'Free — unrestricted entry and exit',
      name: 'unlimitedFreeEntry',
      desc: '',
      args: [],
    );
  }

  /// `Currently inside`
  String get currentlyInside {
    return Intl.message(
      'Currently inside',
      name: 'currentlyInside',
      desc: '',
      args: [],
    );
  }

  /// `{plan} · entered {time} · {minutes} min`
  String enteredAtMinutes(String plan, String time, int minutes) {
    return Intl.message(
      '$plan · entered $time · $minutes min',
      name: 'enteredAtMinutes',
      desc: '',
      args: [plan, time, minutes],
    );
  }

  /// `Total bill`
  String get totalBill {
    return Intl.message('Total bill', name: 'totalBill', desc: '', args: []);
  }

  /// `Insufficient balance — top up at least {value} to exit.`
  String exitBalanceInsufficient(String value) {
    return Intl.message(
      'Insufficient balance — top up at least $value to exit.',
      name: 'exitBalanceInsufficient',
      desc: '',
      args: [value],
    );
  }

  /// `Free`
  String get free {
    return Intl.message('Free', name: 'free', desc: '', args: []);
  }

  /// `Available only on the birthday`
  String get birthdayFreeOnlyToday {
    return Intl.message(
      'Available only on the birthday',
      name: 'birthdayFreeOnlyToday',
      desc: '',
      args: [],
    );
  }

  /// `Top up balance`
  String get topupBalance {
    return Intl.message(
      'Top up balance',
      name: 'topupBalance',
      desc: '',
      args: [],
    );
  }

  /// `Amount`
  String get amount {
    return Intl.message('Amount', name: 'amount', desc: '', args: []);
  }

  /// `New balance`
  String get newBalance {
    return Intl.message('New balance', name: 'newBalance', desc: '', args: []);
  }

  /// `Top up`
  String get topup {
    return Intl.message('Top up', name: 'topup', desc: '', args: []);
  }

  /// `Sticker was not printed — check the printer`
  String get stickerPrintFailed {
    return Intl.message(
      'Sticker was not printed — check the printer',
      name: 'stickerPrintFailed',
      desc: '',
      args: [],
    );
  }

  /// `QR printer not found, so the QR code was printed with the receipt`
  String get qrPrinterFallbackNotice {
    return Intl.message(
      'QR printer not found, so the QR code was printed with the receipt',
      name: 'qrPrinterFallbackNotice',
      desc: '',
      args: [],
    );
  }

  /// `Failed to enter: {message}`
  String entryFailed(String message) {
    return Intl.message(
      'Failed to enter: $message',
      name: 'entryFailed',
      desc: '',
      args: [message],
    );
  }

  /// `Switch tariff`
  String get planSwitch {
    return Intl.message(
      'Switch tariff',
      name: 'planSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Switch to the «{plan}» tariff? The old sticker will be cancelled and a new QR printed.`
  String planSwitchQuestion(String plan) {
    return Intl.message(
      'Switch to the «$plan» tariff? The old sticker will be cancelled and a new QR printed.',
      name: 'planSwitchQuestion',
      desc: '',
      args: [plan],
    );
  }

  /// `Switch to the «{plan}» tariff? The {plan} price ({price}) will be debited immediately. The old sticker will be cancelled and a new QR printed.`
  String planSwitchVipQuestion(String plan, String price) {
    return Intl.message(
      'Switch to the «$plan» tariff? The $plan price ($price) will be debited immediately. The old sticker will be cancelled and a new QR printed.',
      name: 'planSwitchVipQuestion',
      desc: '',
      args: [plan, price],
    );
  }

  /// `The 1 hour tariff price is not refunded.`
  String get planSwitchHourToVipNote {
    return Intl.message(
      'The 1 hour tariff price is not refunded.',
      name: 'planSwitchHourToVipNote',
      desc: '',
      args: [],
    );
  }

  /// `«{child}» is on the «{plan}» tariff today{inside}.`
  String currentPlanToday(String child, String plan, String inside) {
    return Intl.message(
      '«$child» is on the «$plan» tariff today$inside.',
      name: 'currentPlanToday',
      desc: '',
      args: [child, plan, inside],
    );
  }

  /// ` (currently inside)`
  String get insideSuffix {
    return Intl.message(
      ' (currently inside)',
      name: 'insideSuffix',
      desc: '',
      args: [],
    );
  }

  /// `This tariff cannot be downgraded — if the sticker was lost, reprint the current tariff.`
  String get downgradeForbidden {
    return Intl.message(
      'This tariff cannot be downgraded — if the sticker was lost, reprint the current tariff.',
      name: 'downgradeForbidden',
      desc: '',
      args: [],
    );
  }

  /// `{value} will be debited for time already played.`
  String accruedDue(String value) {
    return Intl.message(
      '$value will be debited for time already played.',
      name: 'accruedDue',
      desc: '',
      args: [value],
    );
  }

  /// `Reprint`
  String get reprint {
    return Intl.message('Reprint', name: 'reprint', desc: '', args: []);
  }

  /// `Switch and print`
  String get switchAndPrint {
    return Intl.message(
      'Switch and print',
      name: 'switchAndPrint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a number to see results on the right. Select a customer to open details.`
  String get keypadHint {
    return Intl.message(
      'Enter a number to see results on the right. Select a customer to open details.',
      name: 'keypadHint',
      desc: '',
      args: [],
    );
  }

  /// `Product not found`
  String get productNotFound {
    return Intl.message(
      'Product not found',
      name: 'productNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Nothing is due now — played time will be debited from the balance at exit.`
  String get noPaymentNow {
    return Intl.message(
      'Nothing is due now — played time will be debited from the balance at exit.',
      name: 'noPaymentNow',
      desc: '',
      args: [],
    );
  }

  /// `Pay and print`
  String get paymentAndPrint {
    return Intl.message(
      'Pay and print',
      name: 'paymentAndPrint',
      desc: '',
      args: [],
    );
  }

  /// `Enter`
  String get enter {
    return Intl.message('Enter', name: 'enter', desc: '', args: []);
  }

  /// `Enter ({count})`
  String enterCount(int count) {
    return Intl.message(
      'Enter ($count)',
      name: 'enterCount',
      desc: '',
      args: [count],
    );
  }

  /// `{value} / day`
  String pricePerDay(String value) {
    return Intl.message(
      '$value / day',
      name: 'pricePerDay',
      desc: '',
      args: [value],
    );
  }

  /// `{value} / hour`
  String pricePerHour(String value) {
    return Intl.message(
      '$value / hour',
      name: 'pricePerHour',
      desc: '',
      args: [value],
    );
  }

  /// `from {value} / min`
  String priceFromPerMinute(String value) {
    return Intl.message(
      'from $value / min',
      name: 'priceFromPerMinute',
      desc: '',
      args: [value],
    );
  }

  /// `Inside park`
  String get tabInside {
    return Intl.message('Inside park', name: 'tabInside', desc: '', args: []);
  }

  /// `Search by child, parent or phone`
  String get insideSearchHint {
    return Intl.message(
      'Search by child, parent or phone',
      name: 'insideSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Inside: {count}`
  String insideCount(int count) {
    return Intl.message(
      'Inside: $count',
      name: 'insideCount',
      desc: '',
      args: [count],
    );
  }

  /// `There are no children inside the park`
  String get insideEmpty {
    return Intl.message(
      'There are no children inside the park',
      name: 'insideEmpty',
      desc: '',
      args: [],
    );
  }

  /// `No child matches your search`
  String get insideSearchEmpty {
    return Intl.message(
      'No child matches your search',
      name: 'insideSearchEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Entered at`
  String get enteredAt {
    return Intl.message('Entered at', name: 'enteredAt', desc: '', args: []);
  }

  /// `Elapsed`
  String get elapsedTime {
    return Intl.message('Elapsed', name: 'elapsedTime', desc: '', args: []);
  }

  /// `{count} min`
  String minutesCount(int count) {
    return Intl.message(
      '$count min',
      name: 'minutesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Current charge`
  String get accruedAmount {
    return Intl.message(
      'Current charge',
      name: 'accruedAmount',
      desc: '',
      args: [],
    );
  }

  /// `Mark as exited`
  String get markExited {
    return Intl.message(
      'Mark as exited',
      name: 'markExited',
      desc: '',
      args: [],
    );
  }

  /// `Lost QR code?`
  String get manualExitTitle {
    return Intl.message(
      'Lost QR code?',
      name: 'manualExitTitle',
      desc: '',
      args: [],
    );
  }

  /// `{child} will be marked as exited now. The visit will close at {amount} and be debited from the parent's balance. Continue?`
  String manualExitQuestion(String child, String amount) {
    return Intl.message(
      '$child will be marked as exited now. The visit will close at $amount and be debited from the parent\'s balance. Continue?',
      name: 'manualExitQuestion',
      desc: '',
      args: [child, amount],
    );
  }

  /// `The child was successfully marked as exited`
  String get manualExitSucceeded {
    return Intl.message(
      'The child was successfully marked as exited',
      name: 'manualExitSucceeded',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get updateTitle {
    return Intl.message('Update', name: 'updateTitle', desc: '', args: []);
  }

  /// `Check for updates`
  String get updateCheck {
    return Intl.message(
      'Check for updates',
      name: 'updateCheck',
      desc: '',
      args: [],
    );
  }

  /// `You're on the latest version`
  String get updateUpToDate {
    return Intl.message(
      'You\'re on the latest version',
      name: 'updateUpToDate',
      desc: '',
      args: [],
    );
  }

  /// `New version available: {version}`
  String updateAvailable(String version) {
    return Intl.message(
      'New version available: $version',
      name: 'updateAvailable',
      desc: '',
      args: [version],
    );
  }

  /// `Download & install`
  String get updateDownload {
    return Intl.message(
      'Download & install',
      name: 'updateDownload',
      desc: '',
      args: [],
    );
  }

  /// `Downloading…`
  String get updateDownloading {
    return Intl.message(
      'Downloading…',
      name: 'updateDownloading',
      desc: '',
      args: [],
    );
  }

  /// `Update ready`
  String get updateReady {
    return Intl.message(
      'Update ready',
      name: 'updateReady',
      desc: '',
      args: [],
    );
  }

  /// `Restart now`
  String get updateRestart {
    return Intl.message(
      'Restart now',
      name: 'updateRestart',
      desc: '',
      args: [],
    );
  }

  /// `Update the app`
  String get updateConfirmTitle {
    return Intl.message(
      'Update the app',
      name: 'updateConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `The app will close and reopen on the new version. Your shift stays open. Continue?`
  String get updateConfirmMessage {
    return Intl.message(
      'The app will close and reopen on the new version. Your shift stays open. Continue?',
      name: 'updateConfirmMessage',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get updateConfirm {
    return Intl.message('Continue', name: 'updateConfirm', desc: '', args: []);
  }

  /// `Cancel`
  String get updateCancel {
    return Intl.message('Cancel', name: 'updateCancel', desc: '', args: []);
  }

  /// `Update failed`
  String get updateFailed {
    return Intl.message(
      'Update failed',
      name: 'updateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Update failed. Check the internet connection and try again.`
  String get updateFailedGeneric {
    return Intl.message(
      'Update failed. Check the internet connection and try again.',
      name: 'updateFailedGeneric',
      desc: '',
      args: [],
    );
  }

  /// `To download manually:`
  String get updateManualHint {
    return Intl.message(
      'To download manually:',
      name: 'updateManualHint',
      desc: '',
      args: [],
    );
  }

  /// `Automatic updates work on Windows only`
  String get updateWindowsOnly {
    return Intl.message(
      'Automatic updates work on Windows only',
      name: 'updateWindowsOnly',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded file failed its checksum check`
  String get updateFailureChecksumMismatch {
    return Intl.message(
      'The downloaded file failed its checksum check',
      name: 'updateFailureChecksumMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Could not read the published checksum — refusing to install an unverified update`
  String get updateFailureChecksumUnreadable {
    return Intl.message(
      'Could not read the published checksum — refusing to install an unverified update',
      name: 'updateFailureChecksumUnreadable',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded archive is missing the app program`
  String get updateFailureExecutableMissing {
    return Intl.message(
      'The downloaded archive is missing the app program',
      name: 'updateFailureExecutableMissing',
      desc: '',
      args: [],
    );
  }

  /// `The update did not unpack completely. The download was discarded — please try again`
  String get updateFailureIncompleteExtraction {
    return Intl.message(
      'The update did not unpack completely. The download was discarded — please try again',
      name: 'updateFailureIncompleteExtraction',
      desc: '',
      args: [],
    );
  }

  /// `Account top-up details`
  String get topupDetails {
    return Intl.message(
      'Account top-up details',
      name: 'topupDetails',
      desc: '',
      args: [],
    );
  }

  /// `Account owner`
  String get accountOwner {
    return Intl.message(
      'Account owner',
      name: 'accountOwner',
      desc: '',
      args: [],
    );
  }

  /// `Open customer profile`
  String get openCustomerProfile {
    return Intl.message(
      'Open customer profile',
      name: 'openCustomerProfile',
      desc: '',
      args: [],
    );
  }

  /// `Transaction ID`
  String get transactionId {
    return Intl.message(
      'Transaction ID',
      name: 'transactionId',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get phoneNumber {
    return Intl.message(
      'Phone number',
      name: 'phoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get date {
    return Intl.message('Date', name: 'date', desc: '', args: []);
  }

  /// `Entry and exit details`
  String get visitDetails {
    return Intl.message(
      'Entry and exit details',
      name: 'visitDetails',
      desc: '',
      args: [],
    );
  }

  /// `Account ID`
  String get accountId {
    return Intl.message('Account ID', name: 'accountId', desc: '', args: []);
  }

  /// `Child in this visit`
  String get visitChild {
    return Intl.message(
      'Child in this visit',
      name: 'visitChild',
      desc: '',
      args: [],
    );
  }

  /// `Refund`
  String get refundAction {
    return Intl.message('Refund', name: 'refundAction', desc: '', args: []);
  }

  /// `Refund payment`
  String get refundTitle {
    return Intl.message(
      'Refund payment',
      name: 'refundTitle',
      desc: '',
      args: [],
    );
  }

  /// `Original payment`
  String get refundOriginalAmount {
    return Intl.message(
      'Original payment',
      name: 'refundOriginalAmount',
      desc: '',
      args: [],
    );
  }

  /// `Refunded`
  String get refundAlreadyAmount {
    return Intl.message(
      'Refunded',
      name: 'refundAlreadyAmount',
      desc: '',
      args: [],
    );
  }

  /// `Remaining amount`
  String get refundRemainingAmount {
    return Intl.message(
      'Remaining amount',
      name: 'refundRemainingAmount',
      desc: '',
      args: [],
    );
  }

  /// `Refund method`
  String get refundMethod {
    return Intl.message(
      'Refund method',
      name: 'refundMethod',
      desc: '',
      args: [],
    );
  }

  /// `Amount to refund`
  String get refundAmount {
    return Intl.message(
      'Amount to refund',
      name: 'refundAmount',
      desc: '',
      args: [],
    );
  }

  /// `Select all`
  String get refundMax {
    return Intl.message('Select all', name: 'refundMax', desc: '', args: []);
  }

  /// `Refund reason`
  String get refundReason {
    return Intl.message(
      'Refund reason',
      name: 'refundReason',
      desc: '',
      args: [],
    );
  }

  /// `For example: returned item or incorrect order`
  String get refundReasonHint {
    return Intl.message(
      'For example: returned item or incorrect order',
      name: 'refundReasonHint',
      desc: '',
      args: [],
    );
  }

  /// `The reason must contain at least 5 characters`
  String get refundReasonValidation {
    return Intl.message(
      'The reason must contain at least 5 characters',
      name: 'refundReasonValidation',
      desc: '',
      args: [],
    );
  }

  /// `A card refund must also be completed on the payment terminal. This action does not automatically reverse the terminal transaction.`
  String get refundCardWarning {
    return Intl.message(
      'A card refund must also be completed on the payment terminal. This action does not automatically reverse the terminal transaction.',
      name: 'refundCardWarning',
      desc: '',
      args: [],
    );
  }

  /// `Confirm refund`
  String get refundConfirmTitle {
    return Intl.message(
      'Confirm refund',
      name: 'refundConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `{amount} will be refunded via {method}. This action is permanently stored in the audit history.`
  String refundConfirmMessage(String amount, String method) {
    return Intl.message(
      '$amount will be refunded via $method. This action is permanently stored in the audit history.',
      name: 'refundConfirmMessage',
      desc: '',
      args: [amount, method],
    );
  }

  /// `{amount} was refunded successfully`
  String refundSuccess(String amount) {
    return Intl.message(
      '$amount was refunded successfully',
      name: 'refundSuccess',
      desc: '',
      args: [amount],
    );
  }

  /// `Partially refunded`
  String get refundPartialBadge {
    return Intl.message(
      'Partially refunded',
      name: 'refundPartialBadge',
      desc: '',
      args: [],
    );
  }

  /// `Fully refunded`
  String get refundFullBadge {
    return Intl.message(
      'Fully refunded',
      name: 'refundFullBadge',
      desc: '',
      args: [],
    );
  }

  /// `Refund history`
  String get refundHistory {
    return Intl.message(
      'Refund history',
      name: 'refundHistory',
      desc: '',
      args: [],
    );
  }

  /// `{date} · {name}`
  String refundAuditBy(String date, String name) {
    return Intl.message(
      '$date · $name',
      name: 'refundAuditBy',
      desc: '',
      args: [date, name],
    );
  }

  /// `To balance`
  String get refundBalanceMethod {
    return Intl.message(
      'To balance',
      name: 'refundBalanceMethod',
      desc: '',
      args: [],
    );
  }

  /// `Customer balance: {balance}`
  String refundCustomerBalance(Object balance) {
    return Intl.message(
      'Customer balance: $balance',
      name: 'refundCustomerBalance',
      desc: '',
      args: [balance],
    );
  }

  /// `Reversing a top-up takes the money back off the balance, so you cannot return more than it still holds.`
  String get refundBalanceLimitNote {
    return Intl.message(
      'Reversing a top-up takes the money back off the balance, so you cannot return more than it still holds.',
      name: 'refundBalanceLimitNote',
      desc: '',
      args: [],
    );
  }

  /// `Select the passes being handed back`
  String get refundSelectPasses {
    return Intl.message(
      'Select the passes being handed back',
      name: 'refundSelectPasses',
      desc: '',
      args: [],
    );
  }

  /// `Used`
  String get refundPassUsed {
    return Intl.message('Used', name: 'refundPassUsed', desc: '', args: []);
  }

  /// `Voided`
  String get refundPassVoided {
    return Intl.message('Voided', name: 'refundPassVoided', desc: '', args: []);
  }

  /// `No refundable passes remain on this receipt`
  String get refundNoRefundablePasses {
    return Intl.message(
      'No refundable passes remain on this receipt',
      name: 'refundNoRefundablePasses',
      desc: '',
      args: [],
    );
  }

  /// `Selected passes total`
  String get refundSelectedPassesTotal {
    return Intl.message(
      'Selected passes total',
      name: 'refundSelectedPassesTotal',
      desc: '',
      args: [],
    );
  }

  /// `Select at least one pass`
  String get refundSelectPassesValidation {
    return Intl.message(
      'Select at least one pass',
      name: 'refundSelectPassesValidation',
      desc: '',
      args: [],
    );
  }

  /// `Refunded`
  String get refundedTotal {
    return Intl.message('Refunded', name: 'refundedTotal', desc: '', args: []);
  }

  /// `Correct payment method`
  String get correctPaymentAction {
    return Intl.message(
      'Correct payment method',
      name: 'correctPaymentAction',
      desc: '',
      args: [],
    );
  }

  /// `Correct payment method`
  String get correctPaymentTitle {
    return Intl.message(
      'Correct payment method',
      name: 'correctPaymentTitle',
      desc: '',
      args: [],
    );
  }

  /// `The receipt total does not change. Only which column the money sits in — cash or card — is corrected, so the shift cash-up matches the drawer.`
  String get correctPaymentHint {
    return Intl.message(
      'The receipt total does not change. Only which column the money sits in — cash or card — is corrected, so the shift cash-up matches the drawer.',
      name: 'correctPaymentHint',
      desc: '',
      args: [],
    );
  }

  /// `Recorded wrongly as`
  String get correctPaymentFrom {
    return Intl.message(
      'Recorded wrongly as',
      name: 'correctPaymentFrom',
      desc: '',
      args: [],
    );
  }

  /// `Correct method`
  String get correctPaymentTo {
    return Intl.message(
      'Correct method',
      name: 'correctPaymentTo',
      desc: '',
      args: [],
    );
  }

  /// `Amount to move`
  String get correctPaymentAmount {
    return Intl.message(
      'Amount to move',
      name: 'correctPaymentAmount',
      desc: '',
      args: [],
    );
  }

  /// `Reason for the correction`
  String get correctPaymentReason {
    return Intl.message(
      'Reason for the correction',
      name: 'correctPaymentReason',
      desc: '',
      args: [],
    );
  }

  /// `For example: money taken in cash, rung up as card`
  String get correctPaymentReasonHint {
    return Intl.message(
      'For example: money taken in cash, rung up as card',
      name: 'correctPaymentReasonHint',
      desc: '',
      args: [],
    );
  }

  /// `Result: cash {cash}, card {card}`
  String correctPaymentResult(Object cash, Object card) {
    return Intl.message(
      'Result: cash $cash, card $card',
      name: 'correctPaymentResult',
      desc: '',
      args: [cash, card],
    );
  }

  /// `Confirm the correction`
  String get correctPaymentConfirmTitle {
    return Intl.message(
      'Confirm the correction',
      name: 'correctPaymentConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `{amount} moves from {from} to {to}. The change is kept in the audit history.`
  String correctPaymentConfirmMessage(Object amount, Object from, Object to) {
    return Intl.message(
      '$amount moves from $from to $to. The change is kept in the audit history.',
      name: 'correctPaymentConfirmMessage',
      desc: '',
      args: [amount, from, to],
    );
  }

  /// `Payment method corrected`
  String get correctPaymentSuccess {
    return Intl.message(
      'Payment method corrected',
      name: 'correctPaymentSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Payment method corrections`
  String get correctPaymentHistory {
    return Intl.message(
      'Payment method corrections',
      name: 'correctPaymentHistory',
      desc: '',
      args: [],
    );
  }

  /// `{amount}: {from} → {to}`
  String correctPaymentAudit(Object amount, Object from, Object to) {
    return Intl.message(
      '$amount: $from → $to',
      name: 'correctPaymentAudit',
      desc: '',
      args: [amount, from, to],
    );
  }

  /// `A receipt with a refund cannot have its payment method corrected`
  String get correctPaymentUnavailable {
    return Intl.message(
      'A receipt with a refund cannot have its payment method corrected',
      name: 'correctPaymentUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get editSaleAction {
    return Intl.message('Edit', name: 'editSaleAction', desc: '', args: []);
  }

  /// `Edit receipt`
  String get editSaleTitle {
    return Intl.message(
      'Edit receipt',
      name: 'editSaleTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter the correct total and the correct payment method. The steps are worked out for you: a changed method moves the columns, a lower total hands back the difference.`
  String get editSaleHint {
    return Intl.message(
      'Enter the correct total and the correct payment method. The steps are worked out for you: a changed method moves the columns, a lower total hands back the difference.',
      name: 'editSaleHint',
      desc: '',
      args: [],
    );
  }

  /// `Now: {cash} cash + {card} card`
  String editSaleCurrent(Object cash, Object card) {
    return Intl.message(
      'Now: $cash cash + $card card',
      name: 'editSaleCurrent',
      desc: '',
      args: [cash, card],
    );
  }

  /// `Correct total`
  String get editSaleTotal {
    return Intl.message(
      'Correct total',
      name: 'editSaleTotal',
      desc: '',
      args: [],
    );
  }

  /// `Correct payment method`
  String get editSaleMethod {
    return Intl.message(
      'Correct payment method',
      name: 'editSaleMethod',
      desc: '',
      args: [],
    );
  }

  /// `Reason for the edit`
  String get editSaleReason {
    return Intl.message(
      'Reason for the edit',
      name: 'editSaleReason',
      desc: '',
      args: [],
    );
  }

  /// `For example: wrong amount typed, money taken in cash`
  String get editSaleReasonHint {
    return Intl.message(
      'For example: wrong amount typed, money taken in cash',
      name: 'editSaleReasonHint',
      desc: '',
      args: [],
    );
  }

  /// `What will happen`
  String get editSalePlanTitle {
    return Intl.message(
      'What will happen',
      name: 'editSalePlanTitle',
      desc: '',
      args: [],
    );
  }

  /// `{amount} moves from {from} to {to}`
  String editSalePlanCorrection(Object amount, Object from, Object to) {
    return Intl.message(
      '$amount moves from $from to $to',
      name: 'editSalePlanCorrection',
      desc: '',
      args: [amount, from, to],
    );
  }

  /// `{amount} is handed back to the customer in {method}`
  String editSalePlanRefund(Object amount, Object method) {
    return Intl.message(
      '$amount is handed back to the customer in $method',
      name: 'editSalePlanRefund',
      desc: '',
      args: [amount, method],
    );
  }

  /// `Nothing changes — the receipt already says this`
  String get editSalePlanNoop {
    return Intl.message(
      'Nothing changes — the receipt already says this',
      name: 'editSalePlanNoop',
      desc: '',
      args: [],
    );
  }

  /// `The total cannot go up. If more money was taken, ring it up as its own payment.`
  String get editSaleBlockedIncrease {
    return Intl.message(
      'The total cannot go up. If more money was taken, ring it up as its own payment.',
      name: 'editSaleBlockedIncrease',
      desc: '',
      args: [],
    );
  }

  /// `Money has been handed back on this receipt, so the payment method can no longer change. Only the total can come down.`
  String get editSaleBlockedMethod {
    return Intl.message(
      'Money has been handed back on this receipt, so the payment method can no longer change. Only the total can come down.',
      name: 'editSaleBlockedMethod',
      desc: '',
      args: [],
    );
  }

  /// `The customer's balance no longer holds that much — it cannot be returned.`
  String get editSaleBlockedBalance {
    return Intl.message(
      'The customer\'s balance no longer holds that much — it cannot be returned.',
      name: 'editSaleBlockedBalance',
      desc: '',
      args: [],
    );
  }

  /// `This receipt cannot be edited here.`
  String get editSaleBlockedNotEditable {
    return Intl.message(
      'This receipt cannot be edited here.',
      name: 'editSaleBlockedNotEditable',
      desc: '',
      args: [],
    );
  }

  /// `Receipt edited`
  String get editSaleSuccess {
    return Intl.message(
      'Receipt edited',
      name: 'editSaleSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The edit did not finish. Reopen the receipt and edit again — only what is still missing will run.`
  String get editSalePartialFailure {
    return Intl.message(
      'The edit did not finish. Reopen the receipt and edit again — only what is still missing will run.',
      name: 'editSalePartialFailure',
      desc: '',
      args: [],
    );
  }

  /// `Confirm the top-up`
  String get topupConfirmTitle {
    return Intl.message(
      'Confirm the top-up',
      name: 'topupConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Customer`
  String get topupConfirmCustomer {
    return Intl.message(
      'Customer',
      name: 'topupConfirmCustomer',
      desc: '',
      args: [],
    );
  }

  /// `Top-up amount`
  String get topupConfirmAmount {
    return Intl.message(
      'Top-up amount',
      name: 'topupConfirmAmount',
      desc: '',
      args: [],
    );
  }

  /// `New balance`
  String get topupConfirmNewBalance {
    return Intl.message(
      'New balance',
      name: 'topupConfirmNewBalance',
      desc: '',
      args: [],
    );
  }

  /// `Bonus`
  String get topupConfirmBonus {
    return Intl.message('Bonus', name: 'topupConfirmBonus', desc: '', args: []);
  }

  /// `{amount} more in cash — bonus {bonus}`
  String topupBonusNext(String amount, String bonus) {
    return Intl.message(
      '$amount more in cash — bonus $bonus',
      name: 'topupBonusNext',
      desc: '',
      args: [amount, bonus],
    );
  }

  /// `Only the cash part earns the bonus`
  String get topupBonusCashPartOnly {
    return Intl.message(
      'Only the cash part earns the bonus',
      name: 'topupBonusCashPartOnly',
      desc: '',
      args: [],
    );
  }

  /// `No bonus for a card top-up. In cash: +{bonus}`
  String topupBonusCardNone(String bonus) {
    return Intl.message(
      'No bonus for a card top-up. In cash: +$bonus',
      name: 'topupBonusCardNone',
      desc: '',
      args: [bonus],
    );
  }

  /// `Top up`
  String get topupConfirmAction {
    return Intl.message(
      'Top up',
      name: 'topupConfirmAction',
      desc: '',
      args: [],
    );
  }

  /// `Once confirmed the amount is credited to the customer's balance. If it is wrong, the receipt can be put right with Edit.`
  String get topupConfirmWarning {
    return Intl.message(
      'Once confirmed the amount is credited to the customer\'s balance. If it is wrong, the receipt can be put right with Edit.',
      name: 'topupConfirmWarning',
      desc: '',
      args: [],
    );
  }

  /// `Payment method`
  String get topupConfirmMethod {
    return Intl.message(
      'Payment method',
      name: 'topupConfirmMethod',
      desc: '',
      args: [],
    );
  }

  /// `No internet connection`
  String get offlinePromptTitle {
    return Intl.message(
      'No internet connection',
      name: 'offlinePromptTitle',
      desc: '',
      args: [],
    );
  }

  /// `The connection to the server was lost. Switch to offline mode and keep selling? Sales are saved on this till and sent to the server when the internet is back.`
  String get offlinePromptBody {
    return Intl.message(
      'The connection to the server was lost. Switch to offline mode and keep selling? Sales are saved on this till and sent to the server when the internet is back.',
      name: 'offlinePromptBody',
      desc: '',
      args: [],
    );
  }

  /// `Yes, go offline`
  String get offlinePromptAccept {
    return Intl.message(
      'Yes, go offline',
      name: 'offlinePromptAccept',
      desc: '',
      args: [],
    );
  }

  /// `No`
  String get offlinePromptDecline {
    return Intl.message('No', name: 'offlinePromptDecline', desc: '', args: []);
  }

  /// `Internet is back`
  String get onlinePromptTitle {
    return Intl.message(
      'Internet is back',
      name: 'onlinePromptTitle',
      desc: '',
      args: [],
    );
  }

  /// `Switch to online mode and sync {count} sales?`
  String onlinePromptBody(int count) {
    return Intl.message(
      'Switch to online mode and sync $count sales?',
      name: 'onlinePromptBody',
      desc: '',
      args: [count],
    );
  }

  /// `Yes, sync`
  String get onlinePromptAccept {
    return Intl.message(
      'Yes, sync',
      name: 'onlinePromptAccept',
      desc: '',
      args: [],
    );
  }

  /// `Later`
  String get onlinePromptLater {
    return Intl.message('Later', name: 'onlinePromptLater', desc: '', args: []);
  }

  /// `OFFLINE · {count} sales waiting`
  String offlineBanner(int count) {
    return Intl.message(
      'OFFLINE · $count sales waiting',
      name: 'offlineBanner',
      desc: '',
      args: [count],
    );
  }

  /// `Syncing…`
  String get offlineBannerSyncing {
    return Intl.message(
      'Syncing…',
      name: 'offlineBannerSyncing',
      desc: '',
      args: [],
    );
  }

  /// `Check connection`
  String get checkOnline {
    return Intl.message(
      'Check connection',
      name: 'checkOnline',
      desc: '',
      args: [],
    );
  }

  /// `Still no internet`
  String get stillOffline {
    return Intl.message(
      'Still no internet',
      name: 'stillOffline',
      desc: '',
      args: [],
    );
  }

  /// `Reconnecting…`
  String get reconnectingTitle {
    return Intl.message(
      'Reconnecting…',
      name: 'reconnectingTitle',
      desc: '',
      args: [],
    );
  }

  /// `The connection to the server dropped. The till is waiting for the internet — as soon as it is back this window closes by itself and work carries on. Nothing to do.`
  String get reconnectingBody {
    return Intl.message(
      'The connection to the server dropped. The till is waiting for the internet — as soon as it is back this window closes by itself and work carries on. Nothing to do.',
      name: 'reconnectingBody',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for {seconds} s`
  String reconnectingElapsed(int seconds) {
    return Intl.message(
      'Waiting for $seconds s',
      name: 'reconnectingElapsed',
      desc: '',
      args: [seconds],
    );
  }

  /// `The internet is taking a while. To keep selling, you can switch to offline mode.`
  String get reconnectingLongHint {
    return Intl.message(
      'The internet is taking a while. To keep selling, you can switch to offline mode.',
      name: 'reconnectingLongHint',
      desc: '',
      args: [],
    );
  }

  /// `Go offline`
  String get reconnectingGoOffline {
    return Intl.message(
      'Go offline',
      name: 'reconnectingGoOffline',
      desc: '',
      args: [],
    );
  }

  /// `Hide`
  String get reconnectingHide {
    return Intl.message('Hide', name: 'reconnectingHide', desc: '', args: []);
  }

  /// `Internet is back — carrying on`
  String get connectionRestored {
    return Intl.message(
      'Internet is back — carrying on',
      name: 'connectionRestored',
      desc: '',
      args: [],
    );
  }

  /// `INTERNET IS BACK · {count} sales waiting to be sent`
  String offlineBannerNetworkBack(int count) {
    return Intl.message(
      'INTERNET IS BACK · $count sales waiting to be sent',
      name: 'offlineBannerNetworkBack',
      desc: '',
      args: [count],
    );
  }

  /// `Go online`
  String get goOnlineNow {
    return Intl.message('Go online', name: 'goOnlineNow', desc: '', args: []);
  }

  /// `Sync result`
  String get syncResultTitle {
    return Intl.message(
      'Sync result',
      name: 'syncResultTitle',
      desc: '',
      args: [],
    );
  }

  /// `{synced} sales synced, {failed} failed.`
  String syncResultBody(int synced, int failed) {
    return Intl.message(
      '$synced sales synced, $failed failed.',
      name: 'syncResultBody',
      desc: '',
      args: [synced, failed],
    );
  }

  /// `Could not sync: {reason}. Staying offline.`
  String syncTransportFailed(String reason) {
    return Intl.message(
      'Could not sync: $reason. Staying offline.',
      name: 'syncTransportFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `View`
  String get syncViewFailures {
    return Intl.message('View', name: 'syncViewFailures', desc: '', args: []);
  }

  /// `Needs internet`
  String get needsInternet {
    return Intl.message(
      'Needs internet',
      name: 'needsInternet',
      desc: '',
      args: [],
    );
  }

  /// `Unsynced`
  String get tabUnsynced {
    return Intl.message('Unsynced', name: 'tabUnsynced', desc: '', args: []);
  }

  /// `All sales are synced`
  String get unsyncedEmpty {
    return Intl.message(
      'All sales are synced',
      name: 'unsyncedEmpty',
      desc: '',
      args: [],
    );
  }

  /// `For a failed sale, call support and read them the code.`
  String get unsyncedHint {
    return Intl.message(
      'For a failed sale, call support and read them the code.',
      name: 'unsyncedHint',
      desc: '',
      args: [],
    );
  }

  /// `Waiting`
  String get unsyncedPending {
    return Intl.message('Waiting', name: 'unsyncedPending', desc: '', args: []);
  }

  /// `Failed`
  String get unsyncedFailed {
    return Intl.message('Failed', name: 'unsyncedFailed', desc: '', args: []);
  }

  /// `Code: {code}`
  String unsyncedSupportCode(String code) {
    return Intl.message(
      'Code: $code',
      name: 'unsyncedSupportCode',
      desc: '',
      args: [code],
    );
  }

  /// `Code copied`
  String get unsyncedCodeCopied {
    return Intl.message(
      'Code copied',
      name: 'unsyncedCodeCopied',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get unsyncedRetry {
    return Intl.message('Retry', name: 'unsyncedRetry', desc: '', args: []);
  }

  /// `Resend all`
  String get unsyncedRetryAll {
    return Intl.message(
      'Resend all',
      name: 'unsyncedRetryAll',
      desc: '',
      args: [],
    );
  }

  /// `Switch to online mode to resend`
  String get unsyncedRetryNeedsOnline {
    return Intl.message(
      'Switch to online mode to resend',
      name: 'unsyncedRetryNeedsOnline',
      desc: '',
      args: [],
    );
  }

  /// `Not synced`
  String get notSyncedBadge {
    return Intl.message(
      'Not synced',
      name: 'notSyncedBadge',
      desc: '',
      args: [],
    );
  }

  /// `Offline mode: only sales not yet synced are shown`
  String get historyOfflineNotice {
    return Intl.message(
      'Offline mode: only sales not yet synced are shown',
      name: 'historyOfflineNotice',
      desc: '',
      args: [],
    );
  }

  /// `{count} sales are not synced. Sync them in online mode before signing out.`
  String logoutBlockedUnsynced(int count) {
    return Intl.message(
      '$count sales are not synced. Sync them in online mode before signing out.',
      name: 'logoutBlockedUnsynced',
      desc: '',
      args: [count],
    );
  }

  /// `{count} sales failed to sync. Contact support before closing the shift.`
  String closeShiftUnsyncedWarning(int count) {
    return Intl.message(
      '$count sales failed to sync. Contact support before closing the shift.',
      name: 'closeShiftUnsyncedWarning',
      desc: '',
      args: [count],
    );
  }

  /// `A shift can't be closed in offline mode`
  String get closeShiftOffline {
    return Intl.message(
      'A shift can\'t be closed in offline mode',
      name: 'closeShiftOffline',
      desc: '',
      args: [],
    );
  }

  /// `{count} sales failed to sync. They stay saved on this till. Sign out anyway?`
  String logoutFailedSalesConfirm(int count) {
    return Intl.message(
      '$count sales failed to sync. They stay saved on this till. Sign out anyway?',
      name: 'logoutFailedSalesConfirm',
      desc: '',
      args: [count],
    );
  }

  /// `Sign out anyway`
  String get logoutAnyway {
    return Intl.message(
      'Sign out anyway',
      name: 'logoutAnyway',
      desc: '',
      args: [],
    );
  }

  /// `Promo code`
  String get promoCode {
    return Intl.message('Promo code', name: 'promoCode', desc: '', args: []);
  }

  /// `Scan or type`
  String get promoCodeHint {
    return Intl.message(
      'Scan or type',
      name: 'promoCodeHint',
      desc: '',
      args: [],
    );
  }

  /// `Check`
  String get promoCodeCheck {
    return Intl.message('Check', name: 'promoCodeCheck', desc: '', args: []);
  }

  /// `Active promo codes`
  String get promoCodeActive {
    return Intl.message(
      'Active promo codes',
      name: 'promoCodeActive',
      desc: '',
      args: [],
    );
  }

  /// `No active promo codes`
  String get promoCodeActiveEmpty {
    return Intl.message(
      'No active promo codes',
      name: 'promoCodeActiveEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Match the code with the one in the customer's SMS`
  String get promoCodeActiveHint {
    return Intl.message(
      'Match the code with the one in the customer\'s SMS',
      name: 'promoCodeActiveHint',
      desc: '',
      args: [],
    );
  }

  /// `until {date}`
  String promoCodeValidUntil(String date) {
    return Intl.message(
      'until $date',
      name: 'promoCodeValidUntil',
      desc: '',
      args: [date],
    );
  }

  /// `Couldn't load promo codes`
  String get promoCodeLoadFailed {
    return Intl.message(
      'Couldn\'t load promo codes',
      name: 'promoCodeLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get promoCodeRetry {
    return Intl.message('Retry', name: 'promoCodeRetry', desc: '', args: []);
  }

  /// `Invalid promo code — check the code`
  String get promoCodeInvalid {
    return Intl.message(
      'Invalid promo code — check the code',
      name: 'promoCodeInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The promo code owner was not found`
  String get promoCodeOwnerNotFound {
    return Intl.message(
      'The promo code owner was not found',
      name: 'promoCodeOwnerNotFound',
      desc: '',
      args: [],
    );
  }

  /// `This promo code belongs to another customer`
  String get promoCodeWrongCustomer {
    return Intl.message(
      'This promo code belongs to another customer',
      name: 'promoCodeWrongCustomer',
      desc: '',
      args: [],
    );
  }

  /// `For child`
  String get promoCodeForChild {
    return Intl.message(
      'For child',
      name: 'promoCodeForChild',
      desc: '',
      args: [],
    );
  }

  /// `All selected children: {count}`
  String promoCodeAllChildren(int count) {
    return Intl.message(
      'All selected children: $count',
      name: 'promoCodeAllChildren',
      desc: '',
      args: [count],
    );
  }

  /// `Promo code applied to {count} (up to {max} children)`
  String promoCodeLimitedChildren(int count, int max) {
    return Intl.message(
      'Promo code applied to $count (up to $max children)',
      name: 'promoCodeLimitedChildren',
      desc: '',
      args: [count, max],
    );
  }

  /// `Select a child for the promo code`
  String get promoCodeNoChild {
    return Intl.message(
      'Select a child for the promo code',
      name: 'promoCodeNoChild',
      desc: '',
      args: [],
    );
  }

  /// `This child already has a pass today — the promo code only applies to a new entry or a VIP upgrade`
  String get promoCodeChildHasPass {
    return Intl.message(
      'This child already has a pass today — the promo code only applies to a new entry or a VIP upgrade',
      name: 'promoCodeChildHasPass',
      desc: '',
      args: [],
    );
  }

  /// `Remove promo code`
  String get promoCodeRemove {
    return Intl.message(
      'Remove promo code',
      name: 'promoCodeRemove',
      desc: '',
      args: [],
    );
  }

  /// `Promo code not applied, code returned: {reason}`
  String promoCodeReleased(String reason) {
    return Intl.message(
      'Promo code not applied, code returned: $reason',
      name: 'promoCodeReleased',
      desc: '',
      args: [reason],
    );
  }

  /// `Blogger`
  String get promoCodeBlogger {
    return Intl.message(
      'Blogger',
      name: 'promoCodeBlogger',
      desc: '',
      args: [],
    );
  }

  /// `Blogger promo code {code} accepted — select a customer`
  String promoCodeBloggerPending(String code) {
    return Intl.message(
      'Blogger promo code $code accepted — select a customer',
      name: 'promoCodeBloggerPending',
      desc: '',
      args: [code],
    );
  }

  /// `This promo code is not active yet`
  String get promoCodeNotStarted {
    return Intl.message(
      'This promo code is not active yet',
      name: 'promoCodeNotStarted',
      desc: '',
      args: [],
    );
  }

  /// `This promo code has reached its usage limit`
  String get promoCodeLimitReached {
    return Intl.message(
      'This promo code has reached its usage limit',
      name: 'promoCodeLimitReached',
      desc: '',
      args: [],
    );
  }

  /// `This customer has already used this promo code`
  String get promoCodeAlreadyUsedByCustomer {
    return Intl.message(
      'This customer has already used this promo code',
      name: 'promoCodeAlreadyUsedByCustomer',
      desc: '',
      args: [],
    );
  }

  /// `Who's entering?`
  String get accountStepWho {
    return Intl.message(
      'Who\'s entering?',
      name: 'accountStepWho',
      desc: '',
      args: [],
    );
  }

  /// `Extras`
  String get accountStepExtras {
    return Intl.message(
      'Extras',
      name: 'accountStepExtras',
      desc: '',
      args: [],
    );
  }

  /// `optional`
  String get accountOptional {
    return Intl.message(
      'optional',
      name: 'accountOptional',
      desc: '',
      args: [],
    );
  }

  /// `Amount still due`
  String get accountDueShortfall {
    return Intl.message(
      'Amount still due',
      name: 'accountDueShortfall',
      desc: '',
      args: [],
    );
  }

  /// `Customer pays`
  String get accountDueFull {
    return Intl.message(
      'Customer pays',
      name: 'accountDueFull',
      desc: '',
      args: [],
    );
  }

  /// `Taken from balance`
  String get accountFromBalance {
    return Intl.message(
      'Taken from balance',
      name: 'accountFromBalance',
      desc: '',
      args: [],
    );
  }

  /// `Fully covered by balance · {value} left`
  String accountCoveredByBalance(String value) {
    return Intl.message(
      'Fully covered by balance · $value left',
      name: 'accountCoveredByBalance',
      desc: '',
      args: [value],
    );
  }

  /// `{count} inside`
  String accountInsideCount(int count) {
    return Intl.message(
      '$count inside',
      name: 'accountInsideCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} y.o.`
  String accountAgeYears(int count) {
    return Intl.message(
      '$count y.o.',
      name: 'accountAgeYears',
      desc: '',
      args: [count],
    );
  }

  /// `Inside · {minutes} min`
  String accountInsideMinutes(int minutes) {
    return Intl.message(
      'Inside · $minutes min',
      name: 'accountInsideMinutes',
      desc: '',
      args: [minutes],
    );
  }

  /// `Paid now`
  String get accountPayNow {
    return Intl.message('Paid now', name: 'accountPayNow', desc: '', args: []);
  }

  /// `Billed at exit`
  String get accountPayAtExit {
    return Intl.message(
      'Billed at exit',
      name: 'accountPayAtExit',
      desc: '',
      args: [],
    );
  }

  /// `at exit`
  String get accountAtExit {
    return Intl.message('at exit', name: 'accountAtExit', desc: '', args: []);
  }

  /// `{plan} × {count}`
  String accountPlanTimesKids(String plan, int count) {
    return Intl.message(
      '$plan × $count',
      name: 'accountPlanTimesKids',
      desc: '',
      args: [plan, count],
    );
  }

  /// `Child`
  String get accountColChild {
    return Intl.message('Child', name: 'accountColChild', desc: '', args: []);
  }

  /// `Time`
  String get accountColTime {
    return Intl.message('Time', name: 'accountColTime', desc: '', args: []);
  }

  /// `So far`
  String get accountColSoFar {
    return Intl.message('So far', name: 'accountColSoFar', desc: '', args: []);
  }

  /// `{value} goes to the balance`
  String accountExcessToBalance(String value) {
    return Intl.message(
      '$value goes to the balance',
      name: 'accountExcessToBalance',
      desc: '',
      args: [value],
    );
  }

  /// `To pay`
  String get accountToPay {
    return Intl.message('To pay', name: 'accountToPay', desc: '', args: []);
  }

  /// `From balance`
  String get accountFromBalanceLine {
    return Intl.message(
      'From balance',
      name: 'accountFromBalanceLine',
      desc: '',
      args: [],
    );
  }

  /// `Left on balance`
  String get accountLeftOnBalance {
    return Intl.message(
      'Left on balance',
      name: 'accountLeftOnBalance',
      desc: '',
      args: [],
    );
  }

  /// `Take a different amount`
  String get accountOtherAmount {
    return Intl.message(
      'Take a different amount',
      name: 'accountOtherAmount',
      desc: '',
      args: [],
    );
  }

  /// `No active check discounts`
  String get accountNoCheckDiscounts {
    return Intl.message(
      'No active check discounts',
      name: 'accountNoCheckDiscounts',
      desc: '',
      args: [],
    );
  }

  /// `Select a child first`
  String get accountPickChildFirst {
    return Intl.message(
      'Select a child first',
      name: 'accountPickChildFirst',
      desc: '',
      args: [],
    );
  }

  /// `Today's QR codes`
  String get accountTodayQrs {
    return Intl.message(
      'Today\'s QR codes',
      name: 'accountTodayQrs',
      desc: '',
      args: [],
    );
  }

  /// `Reprint a lost or damaged sticker: nothing is charged and the old sticker keeps working.`
  String get accountTodayQrsHint {
    return Intl.message(
      'Reprint a lost or damaged sticker: nothing is charged and the old sticker keeps working.',
      name: 'accountTodayQrsHint',
      desc: '',
      args: [],
    );
  }

  /// `until {time}`
  String accountValidUntil(String time) {
    return Intl.message(
      'until $time',
      name: 'accountValidUntil',
      desc: '',
      args: [time],
    );
  }

  /// `Reprint all`
  String get reprintAll {
    return Intl.message('Reprint all', name: 'reprintAll', desc: '', args: []);
  }

  /// `Night mode`
  String get themeNight {
    return Intl.message('Night mode', name: 'themeNight', desc: '', args: []);
  }

  /// `Day mode`
  String get themeDay {
    return Intl.message('Day mode', name: 'themeDay', desc: '', args: []);
  }

  /// `A soft dark-blue background that is easy on the eyes. Remembered on this till.`
  String get themeNightHint {
    return Intl.message(
      'A soft dark-blue background that is easy on the eyes. Remembered on this till.',
      name: 'themeNightHint',
      desc: '',
      args: [],
    );
  }

  /// `Transaction history`
  String get accountTxTitle {
    return Intl.message(
      'Transaction history',
      name: 'accountTxTitle',
      desc: '',
      args: [],
    );
  }

  /// `{count}`
  String accountTxCount(int count) {
    return Intl.message(
      '$count',
      name: 'accountTxCount',
      desc: '',
      args: [count],
    );
  }

  /// `No transactions for this customer yet`
  String get accountTxEmpty {
    return Intl.message(
      'No transactions for this customer yet',
      name: 'accountTxEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load the transactions`
  String get accountTxFailed {
    return Intl.message(
      'Couldn\'t load the transactions',
      name: 'accountTxFailed',
      desc: '',
      args: [],
    );
  }

  /// `{from}–{to} / {total}`
  String accountTxRange(int from, int to, int total) {
    return Intl.message(
      '$from–$to / $total',
      name: 'accountTxRange',
      desc: '',
      args: [from, to, total],
    );
  }

  /// `Previous`
  String get accountTxPrev {
    return Intl.message('Previous', name: 'accountTxPrev', desc: '', args: []);
  }

  /// `Next`
  String get accountTxNext {
    return Intl.message('Next', name: 'accountTxNext', desc: '', args: []);
  }

  /// `Other`
  String get accountTxMore {
    return Intl.message('Other', name: 'accountTxMore', desc: '', args: []);
  }

  /// `Bonus`
  String get txBonus {
    return Intl.message('Bonus', name: 'txBonus', desc: '', args: []);
  }

  /// `App top-up`
  String get txPayment {
    return Intl.message('App top-up', name: 'txPayment', desc: '', args: []);
  }

  /// `Manual adjustment`
  String get txManualAdjustment {
    return Intl.message(
      'Manual adjustment',
      name: 'txManualAdjustment',
      desc: '',
      args: [],
    );
  }

  /// `Tariff (entry)`
  String get txKidsCharge {
    return Intl.message(
      'Tariff (entry)',
      name: 'txKidsCharge',
      desc: '',
      args: [],
    );
  }

  /// `Cash-desk top-up`
  String get txCashierTopup {
    return Intl.message(
      'Cash-desk top-up',
      name: 'txCashierTopup',
      desc: '',
      args: [],
    );
  }

  /// `Cash-desk purchase`
  String get txPosPurchase {
    return Intl.message(
      'Cash-desk purchase',
      name: 'txPosPurchase',
      desc: '',
      args: [],
    );
  }

  /// `Top-up refunded`
  String get txCashierTopupRefund {
    return Intl.message(
      'Top-up refunded',
      name: 'txCashierTopupRefund',
      desc: '',
      args: [],
    );
  }

  /// `Purchase refunded`
  String get txPosPurchaseRefund {
    return Intl.message(
      'Purchase refunded',
      name: 'txPosPurchaseRefund',
      desc: '',
      args: [],
    );
  }

  /// `Legacy record`
  String get txLegacy {
    return Intl.message('Legacy record', name: 'txLegacy', desc: '', args: []);
  }

  /// `Game reward`
  String get txGameReward {
    return Intl.message(
      'Game reward',
      name: 'txGameReward',
      desc: '',
      args: [],
    );
  }

  /// `Market purchase`
  String get txMarketPurchase {
    return Intl.message(
      'Market purchase',
      name: 'txMarketPurchase',
      desc: '',
      args: [],
    );
  }

  /// `Market refund`
  String get txMarketRefund {
    return Intl.message(
      'Market refund',
      name: 'txMarketRefund',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get txStatusPending {
    return Intl.message('Pending', name: 'txStatusPending', desc: '', args: []);
  }

  /// `Failed`
  String get txStatusFailed {
    return Intl.message('Failed', name: 'txStatusFailed', desc: '', args: []);
  }

  /// `Cancelled`
  String get txStatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'txStatusCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Switch to «{plan}»? Only the surcharge ({price}) is debited from the balance. The old sticker is stopped and the new QR prints as an upgrade.`
  String planSwitchUpgradeQuestion(String plan, String price) {
    return Intl.message(
      'Switch to «$plan»? Only the surcharge ($price) is debited from the balance. The old sticker is stopped and the new QR prints as an upgrade.',
      name: 'planSwitchUpgradeQuestion',
      desc: '',
      args: [plan, price],
    );
  }

  /// `{paid} already paid — surcharge: {due}.`
  String upgradeCredit(String paid, String due) {
    return Intl.message(
      '$paid already paid — surcharge: $due.',
      name: 'upgradeCredit',
      desc: '',
      args: [paid, due],
    );
  }

  /// `All`
  String get insideFilterAll {
    return Intl.message('All', name: 'insideFilterAll', desc: '', args: []);
  }

  /// `Timed`
  String get insideFilterHour {
    return Intl.message('Timed', name: 'insideFilterHour', desc: '', args: []);
  }

  /// `Time is up`
  String get insideFilterOvertime {
    return Intl.message(
      'Time is up',
      name: 'insideFilterOvertime',
      desc: '',
      args: [],
    );
  }

  /// `{count} children are past their time — call the parents`
  String hourOvertimeBanner(int count) {
    return Intl.message(
      '$count children are past their time — call the parents',
      name: 'hourOvertimeBanner',
      desc: '',
      args: [count],
    );
  }

  /// `Show`
  String get hourOvertimeShow {
    return Intl.message('Show', name: 'hourOvertimeShow', desc: '', args: []);
  }

  /// `+{count} min over`
  String hourOvertimeBy(int count) {
    return Intl.message(
      '+$count min over',
      name: 'hourOvertimeBy',
      desc: '',
      args: [count],
    );
  }

  /// `{count} min left`
  String hourRemaining(int count) {
    return Intl.message(
      '$count min left',
      name: 'hourRemaining',
      desc: '',
      args: [count],
    );
  }

  /// `Ends`
  String get hourEndsAtLabel {
    return Intl.message('Ends', name: 'hourEndsAtLabel', desc: '', args: []);
  }

  /// `Ended`
  String get hourEndedAtLabel {
    return Intl.message('Ended', name: 'hourEndedAtLabel', desc: '', args: []);
  }

  /// `No children on a timed tariff right now`
  String get insideHourEmpty {
    return Intl.message(
      'No children on a timed tariff right now',
      name: 'insideHourEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Nobody is over time`
  String get insideOvertimeEmpty {
    return Intl.message(
      'Nobody is over time',
      name: 'insideOvertimeEmpty',
      desc: '',
      args: [],
    );
  }

  /// `VIP sold today`
  String get insideSoldVip {
    return Intl.message(
      'VIP sold today',
      name: 'insideSoldVip',
      desc: '',
      args: [],
    );
  }

  /// `Timed sold today`
  String get insideSoldHour {
    return Intl.message(
      'Timed sold today',
      name: 'insideSoldHour',
      desc: '',
      args: [],
    );
  }

  /// `Timed inside`
  String get insideHourInside {
    return Intl.message(
      'Timed inside',
      name: 'insideHourInside',
      desc: '',
      args: [],
    );
  }

  /// `Ending in 10 min`
  String get insideHourEndingSoon {
    return Intl.message(
      'Ending in 10 min',
      name: 'insideHourEndingSoon',
      desc: '',
      args: [],
    );
  }

  /// `No turnstile: a child with a timed ticket (1 hour and others) is checked in when the ticket prints and their time starts then — check them out here when they leave.`
  String get insideNoTurnstileNote {
    return Intl.message(
      'No turnstile: a child with a timed ticket (1 hour and others) is checked in when the ticket prints and their time starts then — check them out here when they leave.',
      name: 'insideNoTurnstileNote',
      desc: '',
      args: [],
    );
  }

  /// `Tickets sold`
  String get shiftTicketsSold {
    return Intl.message(
      'Tickets sold',
      name: 'shiftTicketsSold',
      desc: '',
      args: [],
    );
  }

  /// `of which VIP`
  String get shiftVipTickets {
    return Intl.message(
      'of which VIP',
      name: 'shiftVipTickets',
      desc: '',
      args: [],
    );
  }

  /// `Unique children`
  String get shiftUniqueChildren {
    return Intl.message(
      'Unique children',
      name: 'shiftUniqueChildren',
      desc: '',
      args: [],
    );
  }

  /// `Went inside`
  String get shiftEnteredChildren {
    return Intl.message(
      'Went inside',
      name: 'shiftEnteredChildren',
      desc: '',
      args: [],
    );
  }

  /// `Print the shift check`
  String get shiftPrintReport {
    return Intl.message(
      'Print the shift check',
      name: 'shiftPrintReport',
      desc: '',
      args: [],
    );
  }

  /// `{count}`
  String shiftCountUnit(int count) {
    return Intl.message(
      '$count',
      name: 'shiftCountUnit',
      desc: '',
      args: [count],
    );
  }

  /// `Switch to «{plan}»? Only the surcharge ({price}) is collected now, in cash or by card — nothing extra lands on the balance. The old sticker is stopped and the new QR prints as an upgrade.`
  String planSwitchUpgradeCollectQuestion(String plan, String price) {
    return Intl.message(
      'Switch to «$plan»? Only the surcharge ($price) is collected now, in cash or by card — nothing extra lands on the balance. The old sticker is stopped and the new QR prints as an upgrade.',
      name: 'planSwitchUpgradeCollectQuestion',
      desc: '',
      args: [plan, price],
    );
  }

  /// `Collect now`
  String get planSwitchCollectNow {
    return Intl.message(
      'Collect now',
      name: 'planSwitchCollectNow',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get planSwitchContinue {
    return Intl.message(
      'Continue',
      name: 'planSwitchContinue',
      desc: '',
      args: [],
    );
  }

  /// `A selected child already has another tariff today — the amount due (only the surcharge) is shown in the next window.`
  String get planSwitchPayInDialog {
    return Intl.message(
      'A selected child already has another tariff today — the amount due (only the surcharge) is shown in the next window.',
      name: 'planSwitchPayInDialog',
      desc: '',
      args: [],
    );
  }

  /// `Passes bought with this top-up`
  String get refundFundedTitle {
    return Intl.message(
      'Passes bought with this top-up',
      name: 'refundFundedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Tick the passes the customer is handing back: their price returns to the balance first, then goes out as cash or card. Ticked passes are voided at once.`
  String get refundFundedHint {
    return Intl.message(
      'Tick the passes the customer is handing back: their price returns to the balance first, then goes out as cash or card. Ticked passes are voided at once.',
      name: 'refundFundedHint',
      desc: '',
      args: [],
    );
  }

  /// `{count} pass(es) will also be voided and stop working at the gate.`
  String refundFundedConfirm(int count) {
    return Intl.message(
      '$count pass(es) will also be voided and stop working at the gate.',
      name: 'refundFundedConfirm',
      desc: '',
      args: [count],
    );
  }

  /// `Sell subscription`
  String get subscriptionSell {
    return Intl.message(
      'Sell subscription',
      name: 'subscriptionSell',
      desc: '',
      args: [],
    );
  }

  /// `One child · not transferable · unused entries burn · no refunds`
  String get subscriptionSellSubtitle {
    return Intl.message(
      'One child · not transferable · unused entries burn · no refunds',
      name: 'subscriptionSellSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Which child?`
  String get subscriptionWhichChild {
    return Intl.message(
      'Which child?',
      name: 'subscriptionWhichChild',
      desc: '',
      args: [],
    );
  }

  /// `Subscription type`
  String get subscriptionType {
    return Intl.message(
      'Subscription type',
      name: 'subscriptionType',
      desc: '',
      args: [],
    );
  }

  /// `has · {left}/{total}`
  String subscriptionHas(int left, int total) {
    return Intl.message(
      'has · $left/$total',
      name: 'subscriptionHas',
      desc: '',
      args: [left, total],
    );
  }

  /// `{count} entries`
  String subscriptionEntries(int count) {
    return Intl.message(
      '$count entries',
      name: 'subscriptionEntries',
      desc: '',
      args: [count],
    );
  }

  /// `{count} days`
  String subscriptionDays(int count) {
    return Intl.message(
      '$count days',
      name: 'subscriptionDays',
      desc: '',
      args: [count],
    );
  }

  /// `once a day`
  String get subscriptionLimitPerDay {
    return Intl.message(
      'once a day',
      name: 'subscriptionLimitPerDay',
      desc: '',
      args: [],
    );
  }

  /// `{count} a week`
  String subscriptionLimitPerWeek(int count) {
    return Intl.message(
      '$count a week',
      name: 'subscriptionLimitPerWeek',
      desc: '',
      args: [count],
    );
  }

  /// `no limit`
  String get subscriptionLimitNone {
    return Intl.message(
      'no limit',
      name: 'subscriptionLimitNone',
      desc: '',
      args: [],
    );
  }

  /// `here: {plan}`
  String subscriptionHere(String plan) {
    return Intl.message(
      'here: $plan',
      name: 'subscriptionHere',
      desc: '',
      args: [plan],
    );
  }

  /// `1 entry {price}`
  String subscriptionPerEntry(String price) {
    return Intl.message(
      '1 entry $price',
      name: 'subscriptionPerEntry',
      desc: '',
      args: [price],
    );
  }

  /// `Enter today`
  String get subscriptionUseToday {
    return Intl.message(
      'Enter today',
      name: 'subscriptionUseToday',
      desc: '',
      args: [],
    );
  }

  /// `The 1st entry is used now, validity starts today`
  String get subscriptionUseTodayHint {
    return Intl.message(
      'The 1st entry is used now, validity starts today',
      name: 'subscriptionUseTodayHint',
      desc: '',
      args: [],
    );
  }

  /// `Left to collect`
  String get subscriptionShortfall {
    return Intl.message(
      'Left to collect',
      name: 'subscriptionShortfall',
      desc: '',
      args: [],
    );
  }

  /// `Sell · collect {amount}`
  String subscriptionSellSubmit(String amount) {
    return Intl.message(
      'Sell · collect $amount',
      name: 'subscriptionSellSubmit',
      desc: '',
      args: [amount],
    );
  }

  /// `No subscriptions are sold at this branch`
  String get subscriptionNoPlans {
    return Intl.message(
      'No subscriptions are sold at this branch',
      name: 'subscriptionNoPlans',
      desc: '',
      args: [],
    );
  }

  /// `This child already has a live subscription`
  String get subscriptionAlreadyActive {
    return Intl.message(
      'This child already has a live subscription',
      name: 'subscriptionAlreadyActive',
      desc: '',
      args: [],
    );
  }

  /// `Balance plus payment does not cover the price`
  String get subscriptionInsufficient {
    return Intl.message(
      'Balance plus payment does not cover the price',
      name: 'subscriptionInsufficient',
      desc: '',
      args: [],
    );
  }

  /// `Subscriptions need an internet connection`
  String get subscriptionOffline {
    return Intl.message(
      'Subscriptions need an internet connection',
      name: 'subscriptionOffline',
      desc: '',
      args: [],
    );
  }

  /// `{name} · {left}/{total} left`
  String subscriptionChip(String name, int left, int total) {
    return Intl.message(
      '$name · $left/$total left',
      name: 'subscriptionChip',
      desc: '',
      args: [name, left, total],
    );
  }

  /// `until {date} · free today`
  String subscriptionUntilFree(String date) {
    return Intl.message(
      'until $date · free today',
      name: 'subscriptionUntilFree',
      desc: '',
      args: [date],
    );
  }

  /// `Activates today`
  String get subscriptionActivatesToday {
    return Intl.message(
      'Activates today',
      name: 'subscriptionActivatesToday',
      desc: '',
      args: [],
    );
  }

  /// `Activates today → {count} days`
  String subscriptionActivatesTodayDays(int count) {
    return Intl.message(
      'Activates today → $count days',
      name: 'subscriptionActivatesTodayDays',
      desc: '',
      args: [count],
    );
  }

  /// `not valid at this branch`
  String get subscriptionBlockedNotHere {
    return Intl.message(
      'not valid at this branch',
      name: 'subscriptionBlockedNotHere',
      desc: '',
      args: [],
    );
  }

  /// `used today`
  String get subscriptionBlockedUsedToday {
    return Intl.message(
      'used today',
      name: 'subscriptionBlockedUsedToday',
      desc: '',
      args: [],
    );
  }

  /// `weekly limit reached`
  String get subscriptionBlockedWeekly {
    return Intl.message(
      'weekly limit reached',
      name: 'subscriptionBlockedWeekly',
      desc: '',
      args: [],
    );
  }

  /// `can't be used now`
  String get subscriptionBlockedOther {
    return Intl.message(
      'can\'t be used now',
      name: 'subscriptionBlockedOther',
      desc: '',
      args: [],
    );
  }

  /// `subscription`
  String get subscriptionTag {
    return Intl.message(
      'subscription',
      name: 'subscriptionTag',
      desc: '',
      args: [],
    );
  }

  /// `Taken from the subscription:`
  String get subscriptionDeducts {
    return Intl.message(
      'Taken from the subscription:',
      name: 'subscriptionDeducts',
      desc: '',
      args: [],
    );
  }

  /// `{name} {from} → {to} left`
  String subscriptionDeductLine(String name, int from, int to) {
    return Intl.message(
      '$name $from → $to left',
      name: 'subscriptionDeductLine',
      desc: '',
      args: [name, from, to],
    );
  }

  /// `validity starts today`
  String get subscriptionStartsToday {
    return Intl.message(
      'validity starts today',
      name: 'subscriptionStartsToday',
      desc: '',
      args: [],
    );
  }

  /// `{names} — on subscription (0 so'm). No tariff needed.`
  String subscriptionTariffHintAll(String names) {
    return Intl.message(
      '$names — on subscription (0 so\'m). No tariff needed.',
      name: 'subscriptionTariffHintAll',
      desc: '',
      args: [names],
    );
  }

  /// `{names} — on subscription (0 so'm). Tariff only for: {others}.`
  String subscriptionTariffHintSome(String names, String others) {
    return Intl.message(
      '$names — on subscription (0 so\'m). Tariff only for: $others.',
      name: 'subscriptionTariffHintSome',
      desc: '',
      args: [names, others],
    );
  }

  /// `Sell without subscription`
  String get subscriptionSellWithout {
    return Intl.message(
      'Sell without subscription',
      name: 'subscriptionSellWithout',
      desc: '',
      args: [],
    );
  }

  /// `Use subscription`
  String get subscriptionUseAgain {
    return Intl.message(
      'Use subscription',
      name: 'subscriptionUseAgain',
      desc: '',
      args: [],
    );
  }

  /// `Subscription off — regular sale`
  String get subscriptionSkipped {
    return Intl.message(
      'Subscription off — regular sale',
      name: 'subscriptionSkipped',
      desc: '',
      args: [],
    );
  }

  /// `Subscription sold`
  String get subscriptionSold {
    return Intl.message(
      'Subscription sold',
      name: 'subscriptionSold',
      desc: '',
      args: [],
    );
  }

  /// `Subscription sold, but today's entry failed: {reason}`
  String subscriptionPassFailed(String reason) {
    return Intl.message(
      'Subscription sold, but today\'s entry failed: $reason',
      name: 'subscriptionPassFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `{name} · free`
  String partnerPackageChildFree(String name) {
    return Intl.message(
      '$name · free',
      name: 'partnerPackageChildFree',
      desc: '',
      args: [name],
    );
  }

  /// `free`
  String get partnerPackageFreeTag {
    return Intl.message(
      'free',
      name: 'partnerPackageFreeTag',
      desc: '',
      args: [],
    );
  }

  /// `{name}: {count} entries deducted, {left} left`
  String partnerPackageDeductLine(String name, int count, int left) {
    return Intl.message(
      '$name: $count entries deducted, $left left',
      name: 'partnerPackageDeductLine',
      desc: '',
      args: [name, count, left],
    );
  }

  /// `{names} — free with {package}. No tariff needed.`
  String partnerPackageTariffHintAll(String names, String package) {
    return Intl.message(
      '$names — free with $package. No tariff needed.',
      name: 'partnerPackageTariffHintAll',
      desc: '',
      args: [names, package],
    );
  }

  /// `{names} — free with {package}. Tariff only for: {others}.`
  String partnerPackageTariffHintSome(
    String names,
    String package,
    String others,
  ) {
    return Intl.message(
      '$names — free with $package. Tariff only for: $others.',
      name: 'partnerPackageTariffHintSome',
      desc: '',
      args: [names, package, others],
    );
  }

  /// `Use package entries`
  String get partnerPackageUseToggle {
    return Intl.message(
      'Use package entries',
      name: 'partnerPackageUseToggle',
      desc: '',
      args: [],
    );
  }

  /// `Package off — regular sale`
  String get partnerPackageSkipped {
    return Intl.message(
      'Package off — regular sale',
      name: 'partnerPackageSkipped',
      desc: '',
      args: [],
    );
  }

  /// `Current tariff`
  String get currentTariff {
    return Intl.message(
      'Current tariff',
      name: 'currentTariff',
      desc: '',
      args: [],
    );
  }

  /// `paid`
  String get paidLabel {
    return Intl.message('paid', name: 'paidLabel', desc: '', args: []);
  }

  /// `«{name}»: can't switch {from} → {to}`
  String planSwitchBlocked(String name, String from, String to) {
    return Intl.message(
      '«$name»: can\'t switch $from → $to',
      name: 'planSwitchBlocked',
      desc: '',
      args: [name, from, to],
    );
  }

  /// `Foreign number`
  String get foreignPhone {
    return Intl.message(
      'Foreign number',
      name: 'foreignPhone',
      desc: '',
      args: [],
    );
  }

  /// `Type the number with its country code, e.g. 7 916 123 45 67. No SMS is sent to foreign numbers.`
  String get foreignPhoneHint {
    return Intl.message(
      'Type the number with its country code, e.g. 7 916 123 45 67. No SMS is sent to foreign numbers.',
      name: 'foreignPhoneHint',
      desc: '',
      args: [],
    );
  }

  /// `998… is an Uzbek number — turn off "Foreign number" and type it after +998.`
  String get foreignPhoneIsUzbek {
    return Intl.message(
      '998… is an Uzbek number — turn off "Foreign number" and type it after +998.',
      name: 'foreignPhoneIsUzbek',
      desc: '',
      args: [],
    );
  }

  /// `Remote session active`
  String get lanBridgeActive {
    return Intl.message(
      'Remote session active',
      name: 'lanBridgeActive',
      desc: '',
      args: [],
    );
  }

  /// `Remote access`
  String get lanBridgeControl {
    return Intl.message(
      'Remote access',
      name: 'lanBridgeControl',
      desc: '',
      args: [],
    );
  }

  /// `connected`
  String get lanBridgeConnected {
    return Intl.message(
      'connected',
      name: 'lanBridgeConnected',
      desc: '',
      args: [],
    );
  }

  /// `connecting`
  String get lanBridgeConnecting {
    return Intl.message(
      'connecting',
      name: 'lanBridgeConnecting',
      desc: '',
      args: [],
    );
  }

  /// `off`
  String get lanBridgeDisabled {
    return Intl.message('off', name: 'lanBridgeDisabled', desc: '', args: []);
  }

  /// `Upgrade plan`
  String get planUpgradeAndPrint {
    return Intl.message(
      'Upgrade plan',
      name: 'planUpgradeAndPrint',
      desc: '',
      args: [],
    );
  }

  /// `{child}: {from} → {to}. {paid} already paid — surcharge: {due}`
  String planUpgradeLine(
    String child,
    String from,
    String to,
    String paid,
    String due,
  ) {
    return Intl.message(
      '$child: $from → $to. $paid already paid — surcharge: $due',
      name: 'planUpgradeLine',
      desc: '',
      args: [child, from, to, paid, due],
    );
  }

  /// `Group (school)`
  String get groupEntry {
    return Intl.message(
      'Group (school)',
      name: 'groupEntry',
      desc: '',
      args: [],
    );
  }

  /// `Count only — no names`
  String get groupEntryHint {
    return Intl.message(
      'Count only — no names',
      name: 'groupEntryHint',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get moreActions {
    return Intl.message('More', name: 'moreActions', desc: '', args: []);
  }

  /// `Group: {count} kids`
  String groupSelected(int count) {
    return Intl.message(
      'Group: $count kids',
      name: 'groupSelected',
      desc: '',
      args: [count],
    );
  }

  /// `Group (school) — how many kids?`
  String get groupDialogTitle {
    return Intl.message(
      'Group (school) — how many kids?',
      name: 'groupDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Kids enter without names: the receipt shows only the count, statistics count each one.`
  String get groupDialogHint {
    return Intl.message(
      'Kids enter without names: the receipt shows only the count, statistics count each one.',
      name: 'groupDialogHint',
      desc: '',
      args: [],
    );
  }

  /// `Number of kids`
  String get groupCountLabel {
    return Intl.message(
      'Number of kids',
      name: 'groupCountLabel',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get groupApply {
    return Intl.message('Select', name: 'groupApply', desc: '', args: []);
  }

  /// `Remove group`
  String get groupRemove {
    return Intl.message(
      'Remove group',
      name: 'groupRemove',
      desc: '',
      args: [],
    );
  }

  /// `of which birthday parties`
  String get shiftBirthdayIncome {
    return Intl.message(
      'of which birthday parties',
      name: 'shiftBirthdayIncome',
      desc: '',
      args: [],
    );
  }

  /// `Sell birthday party`
  String get birthdaySell {
    return Intl.message(
      'Sell birthday party',
      name: 'birthdaySell',
      desc: '',
      args: [],
    );
  }

  /// `Package`
  String get birthdayPlan {
    return Intl.message('Package', name: 'birthdayPlan', desc: '', args: []);
  }

  /// `Number of children`
  String get birthdayChildCount {
    return Intl.message(
      'Number of children',
      name: 'birthdayChildCount',
      desc: '',
      args: [],
    );
  }

  /// `Extra child`
  String get birthdayExtraChild {
    return Intl.message(
      'Extra child',
      name: 'birthdayExtraChild',
      desc: '',
      args: [],
    );
  }

  /// `Party date`
  String get birthdayDate {
    return Intl.message('Party date', name: 'birthdayDate', desc: '', args: []);
  }

  /// `Total`
  String get birthdayTotal {
    return Intl.message('Total', name: 'birthdayTotal', desc: '', args: []);
  }

  /// `Full payment`
  String get birthdayPayFull {
    return Intl.message(
      'Full payment',
      name: 'birthdayPayFull',
      desc: '',
      args: [],
    );
  }

  /// `Deposit`
  String get birthdayDeposit {
    return Intl.message('Deposit', name: 'birthdayDeposit', desc: '', args: []);
  }

  /// `Due before the party`
  String get birthdayPaidBeforeParty {
    return Intl.message(
      'Due before the party',
      name: 'birthdayPaidBeforeParty',
      desc: '',
      args: [],
    );
  }

  /// `Book and print receipt`
  String get birthdayBookAndReceipt {
    return Intl.message(
      'Book and print receipt',
      name: 'birthdayBookAndReceipt',
      desc: '',
      args: [],
    );
  }

  /// `Included`
  String get birthdayIncludes {
    return Intl.message(
      'Included',
      name: 'birthdayIncludes',
      desc: '',
      args: [],
    );
  }

  /// `from {price}`
  String birthdayFromPrice(String price) {
    return Intl.message(
      'from $price',
      name: 'birthdayFromPrice',
      desc: '',
      args: [price],
    );
  }

  /// `+1 child: {price}`
  String birthdayExtraPlusPrice(String price) {
    return Intl.message(
      '+1 child: $price',
      name: 'birthdayExtraPlusPrice',
      desc: '',
      args: [price],
    );
  }

  /// `children`
  String get birthdayChildrenUnit {
    return Intl.message(
      'children',
      name: 'birthdayChildrenUnit',
      desc: '',
      args: [],
    );
  }

  /// `Deposit amount`
  String get birthdayDepositAmount {
    return Intl.message(
      'Deposit amount',
      name: 'birthdayDepositAmount',
      desc: '',
      args: [],
    );
  }

  /// `Reset to 0`
  String get birthdayResetExtra {
    return Intl.message(
      'Reset to 0',
      name: 'birthdayResetExtra',
      desc: '',
      args: [],
    );
  }

  /// `{plan} for {size} · each {price}`
  String birthdayExtraHint(String size, String plan, String price) {
    return Intl.message(
      '$plan for $size · each $price',
      name: 'birthdayExtraHint',
      desc: '',
      args: [size, plan, price],
    );
  }

  /// `Price changed by hand — reported as a {amount} discount.`
  String birthdayDiscountNote(String amount) {
    return Intl.message(
      'Price changed by hand — reported as a $amount discount.',
      name: 'birthdayDiscountNote',
      desc: '',
      args: [amount],
    );
  }

  /// `Birthday sales need an internet connection`
  String get birthdayOffline {
    return Intl.message(
      'Birthday sales need an internet connection',
      name: 'birthdayOffline',
      desc: '',
      args: [],
    );
  }

  /// `Pick a package first`
  String get birthdayPickPlanFirst {
    return Intl.message(
      'Pick a package first',
      name: 'birthdayPickPlanFirst',
      desc: '',
      args: [],
    );
  }

  /// `No birthday packages at this branch`
  String get birthdayNoPlans {
    return Intl.message(
      'No birthday packages at this branch',
      name: 'birthdayNoPlans',
      desc: '',
      args: [],
    );
  }

  /// `Birthday action failed`
  String get birthdayErrGeneric {
    return Intl.message(
      'Birthday action failed',
      name: 'birthdayErrGeneric',
      desc: '',
      args: [],
    );
  }

  /// `This package is not available here`
  String get birthdayErrPlanNotAvailable {
    return Intl.message(
      'This package is not available here',
      name: 'birthdayErrPlanNotAvailable',
      desc: '',
      args: [],
    );
  }

  /// `This child count is not in the package`
  String get birthdayErrSizeNotFound {
    return Intl.message(
      'This child count is not in the package',
      name: 'birthdayErrSizeNotFound',
      desc: '',
      args: [],
    );
  }

  /// `No payment amount entered`
  String get birthdayErrPaymentEmpty {
    return Intl.message(
      'No payment amount entered',
      name: 'birthdayErrPaymentEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Party not found`
  String get birthdayErrPartyNotFound {
    return Intl.message(
      'Party not found',
      name: 'birthdayErrPartyNotFound',
      desc: '',
      args: [],
    );
  }

  /// `The party is already completed or cancelled`
  String get birthdayErrNotBooked {
    return Intl.message(
      'The party is already completed or cancelled',
      name: 'birthdayErrNotBooked',
      desc: '',
      args: [],
    );
  }

  /// `Cannot complete before the party date`
  String get birthdayErrCompleteTooEarly {
    return Intl.message(
      'Cannot complete before the party date',
      name: 'birthdayErrCompleteTooEarly',
      desc: '',
      args: [],
    );
  }

  /// `Payment`
  String get birthdayPayment {
    return Intl.message('Payment', name: 'birthdayPayment', desc: '', args: []);
  }

  /// `Events`
  String get tabEvents {
    return Intl.message('Events', name: 'tabEvents', desc: '', args: []);
  }

  /// `Upcoming`
  String get eventsBooked {
    return Intl.message('Upcoming', name: 'eventsBooked', desc: '', args: []);
  }

  /// `Completed`
  String get eventsCompleted {
    return Intl.message(
      'Completed',
      name: 'eventsCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get eventsCancelled {
    return Intl.message(
      'Cancelled',
      name: 'eventsCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Overdue`
  String get eventsOverdue {
    return Intl.message('Overdue', name: 'eventsOverdue', desc: '', args: []);
  }

  /// `Today`
  String get eventsToday {
    return Intl.message('Today', name: 'eventsToday', desc: '', args: []);
  }

  /// `Tomorrow`
  String get eventsTomorrow {
    return Intl.message('Tomorrow', name: 'eventsTomorrow', desc: '', args: []);
  }

  /// `This week`
  String get eventsThisWeek {
    return Intl.message(
      'This week',
      name: 'eventsThisWeek',
      desc: '',
      args: [],
    );
  }

  /// `Next week`
  String get eventsNextWeek {
    return Intl.message(
      'Next week',
      name: 'eventsNextWeek',
      desc: '',
      args: [],
    );
  }

  /// `Later`
  String get eventsLater {
    return Intl.message('Later', name: 'eventsLater', desc: '', args: []);
  }

  /// `Paid`
  String get eventsPaid {
    return Intl.message('Paid', name: 'eventsPaid', desc: '', args: []);
  }

  /// `Debt {amount}`
  String eventsDebt(String amount) {
    return Intl.message(
      'Debt $amount',
      name: 'eventsDebt',
      desc: '',
      args: [amount],
    );
  }

  /// `Unpaid`
  String get eventsUnpaid {
    return Intl.message('Unpaid', name: 'eventsUnpaid', desc: '', args: []);
  }

  /// `+ Payment`
  String get eventsAddPayment {
    return Intl.message(
      '+ Payment',
      name: 'eventsAddPayment',
      desc: '',
      args: [],
    );
  }

  /// `Complete`
  String get eventsComplete {
    return Intl.message('Complete', name: 'eventsComplete', desc: '', args: []);
  }

  /// `children`
  String get eventsChildUnit {
    return Intl.message(
      'children',
      name: 'eventsChildUnit',
      desc: '',
      args: [],
    );
  }

  /// `No events`
  String get eventsEmpty {
    return Intl.message('No events', name: 'eventsEmpty', desc: '', args: []);
  }

  /// `Retry`
  String get eventsRetry {
    return Intl.message('Retry', name: 'eventsRetry', desc: '', args: []);
  }

  /// `Unable to load events`
  String get eventsLoadError {
    return Intl.message(
      'Unable to load events',
      name: 'eventsLoadError',
      desc: '',
      args: [],
    );
  }

  /// `+ Add payment`
  String get bdAddPaymentFull {
    return Intl.message(
      '+ Add payment',
      name: 'bdAddPaymentFull',
      desc: '',
      args: [],
    );
  }

  /// `Left`
  String get bdLeft {
    return Intl.message('Left', name: 'bdLeft', desc: '', args: []);
  }

  /// `Paid`
  String get bdPaidNet {
    return Intl.message('Paid', name: 'bdPaidNet', desc: '', args: []);
  }

  /// `Payments`
  String get bdPayments {
    return Intl.message('Payments', name: 'bdPayments', desc: '', args: []);
  }

  /// `No payments yet`
  String get bdNoPayments {
    return Intl.message(
      'No payments yet',
      name: 'bdNoPayments',
      desc: '',
      args: [],
    );
  }

  /// `Refunded to balance`
  String get bdRefundToBalance {
    return Intl.message(
      'Refunded to balance',
      name: 'bdRefundToBalance',
      desc: '',
      args: [],
    );
  }

  /// `Refunded in cash`
  String get bdRefundToCash {
    return Intl.message(
      'Refunded in cash',
      name: 'bdRefundToCash',
      desc: '',
      args: [],
    );
  }

  /// `+ child`
  String get bdMoreChild {
    return Intl.message('+ child', name: 'bdMoreChild', desc: '', args: []);
  }

  /// `Change date`
  String get bdChangeDate {
    return Intl.message(
      'Change date',
      name: 'bdChangeDate',
      desc: '',
      args: [],
    );
  }

  /// `Cancel party`
  String get bdCancelParty {
    return Intl.message(
      'Cancel party',
      name: 'bdCancelParty',
      desc: '',
      args: [],
    );
  }

  /// `Can be completed on {date}`
  String bdCompleteFrom(String date) {
    return Intl.message(
      'Can be completed on $date',
      name: 'bdCompleteFrom',
      desc: '',
      args: [date],
    );
  }

  /// `Debt left: {amount} UZS. Complete anyway?`
  String bdCompleteDebt(String amount) {
    return Intl.message(
      'Debt left: $amount UZS. Complete anyway?',
      name: 'bdCompleteDebt',
      desc: '',
      args: [amount],
    );
  }

  /// `Complete`
  String get bdCompleteAnyway {
    return Intl.message(
      'Complete',
      name: 'bdCompleteAnyway',
      desc: '',
      args: [],
    );
  }

  /// `Comments`
  String get bdComments {
    return Intl.message('Comments', name: 'bdComments', desc: '', args: []);
  }

  /// `No comments`
  String get bdNoComments {
    return Intl.message(
      'No comments',
      name: 'bdNoComments',
      desc: '',
      args: [],
    );
  }

  /// `Write a comment`
  String get bdCommentHint {
    return Intl.message(
      'Write a comment',
      name: 'bdCommentHint',
      desc: '',
      args: [],
    );
  }

  /// `Extra children`
  String get bdAddChildTitle {
    return Intl.message(
      'Extra children',
      name: 'bdAddChildTitle',
      desc: '',
      args: [],
    );
  }

  /// `+{amount} UZS`
  String bdAddChildPrice(String amount) {
    return Intl.message(
      '+$amount UZS',
      name: 'bdAddChildPrice',
      desc: '',
      args: [amount],
    );
  }

  /// `Add`
  String get bdAddChildSubmit {
    return Intl.message('Add', name: 'bdAddChildSubmit', desc: '', args: []);
  }

  /// `Add payment`
  String get bdPayTitle {
    return Intl.message('Add payment', name: 'bdPayTitle', desc: '', args: []);
  }

  /// `Payment amount`
  String get bdPayAmount {
    return Intl.message(
      'Payment amount',
      name: 'bdPayAmount',
      desc: '',
      args: [],
    );
  }

  /// `Amount cannot exceed the debt`
  String get bdPayOverDebt {
    return Intl.message(
      'Amount cannot exceed the debt',
      name: 'bdPayOverDebt',
      desc: '',
      args: [],
    );
  }

  /// `Take payment`
  String get bdPaySubmit {
    return Intl.message(
      'Take payment',
      name: 'bdPaySubmit',
      desc: '',
      args: [],
    );
  }

  /// `Cancel the party`
  String get bdCancelTitle {
    return Intl.message(
      'Cancel the party',
      name: 'bdCancelTitle',
      desc: '',
      args: [],
    );
  }

  /// `Reason`
  String get bdCancelReason {
    return Intl.message('Reason', name: 'bdCancelReason', desc: '', args: []);
  }

  /// `At least 3 characters`
  String get bdCancelReasonShort {
    return Intl.message(
      'At least 3 characters',
      name: 'bdCancelReasonShort',
      desc: '',
      args: [],
    );
  }

  /// `Refund`
  String get bdRefund {
    return Intl.message('Refund', name: 'bdRefund', desc: '', args: []);
  }

  /// `Keep the money`
  String get bdNoRefund {
    return Intl.message(
      'Keep the money',
      name: 'bdNoRefund',
      desc: '',
      args: [],
    );
  }

  /// `To balance`
  String get bdToBalance {
    return Intl.message('To balance', name: 'bdToBalance', desc: '', args: []);
  }

  /// `Cash`
  String get bdToCash {
    return Intl.message('Cash', name: 'bdToCash', desc: '', args: []);
  }

  /// `Cash cannot exceed {max}`
  String bdCashTooLarge(String max) {
    return Intl.message(
      'Cash cannot exceed $max',
      name: 'bdCashTooLarge',
      desc: '',
      args: [max],
    );
  }

  /// `Total cannot exceed {net}`
  String bdTotalTooLarge(String net) {
    return Intl.message(
      'Total cannot exceed $net',
      name: 'bdTotalTooLarge',
      desc: '',
      args: [net],
    );
  }

  /// `Enter an amount`
  String get bdRefundEmpty {
    return Intl.message(
      'Enter an amount',
      name: 'bdRefundEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Kept: {amount}`
  String bdKept(String amount) {
    return Intl.message(
      'Kept: $amount',
      name: 'bdKept',
      desc: '',
      args: [amount],
    );
  }

  /// `Cancel party`
  String get bdCancelConfirm {
    return Intl.message(
      'Cancel party',
      name: 'bdCancelConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get bdBack {
    return Intl.message('Back', name: 'bdBack', desc: '', args: []);
  }

  /// `Net paid: {amount}`
  String bdNetPaid(String amount) {
    return Intl.message(
      'Net paid: $amount',
      name: 'bdNetPaid',
      desc: '',
      args: [amount],
    );
  }

  /// `Reason: {reason}`
  String bdCancelledReason(String reason) {
    return Intl.message(
      'Reason: $reason',
      name: 'bdCancelledReason',
      desc: '',
      args: [reason],
    );
  }

  /// `This action was already done — the event was refreshed`
  String get bdRequestConflict {
    return Intl.message(
      'This action was already done — the event was refreshed',
      name: 'bdRequestConflict',
      desc: '',
      args: [],
    );
  }

  /// `Another till changed the number of children. Refreshed — check and add again if needed.`
  String get bdExtraChildrenConflict {
    return Intl.message(
      'Another till changed the number of children. Refreshed — check and add again if needed.',
      name: 'bdExtraChildrenConflict',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get bdClose {
    return Intl.message('Close', name: 'bdClose', desc: '', args: []);
  }

  /// `No response received. Amounts are locked — try again or close.`
  String get bdUnclearHint {
    return Intl.message(
      'No response received. Amounts are locked — try again or close.',
      name: 'bdUnclearHint',
      desc: '',
      args: [],
    );
  }

  /// `No network — try again`
  String get bdOfflineHint {
    return Intl.message(
      'No network — try again',
      name: 'bdOfflineHint',
      desc: '',
      args: [],
    );
  }

  /// `Collect now`
  String get bdTakeNow {
    return Intl.message('Collect now', name: 'bdTakeNow', desc: '', args: []);
  }

  /// `From balance −{amount}`
  String bdFromBalanceLine(String amount) {
    return Intl.message(
      'From balance −$amount',
      name: 'bdFromBalanceLine',
      desc: '',
      args: [amount],
    );
  }

  /// `Split {cash} + {card}`
  String bdSplitMethod(String cash, String card) {
    return Intl.message(
      'Split $cash + $card',
      name: 'bdSplitMethod',
      desc: '',
      args: [cash, card],
    );
  }

  /// `Kept {amount}`
  String bdKeptChip(String amount) {
    return Intl.message(
      'Kept $amount',
      name: 'bdKeptChip',
      desc: '',
      args: [amount],
    );
  }

  /// `Cancelled`
  String get bdCancelledChip {
    return Intl.message(
      'Cancelled',
      name: 'bdCancelledChip',
      desc: '',
      args: [],
    );
  }

  /// `Birthday refunded`
  String get shiftBirthdayRefunded {
    return Intl.message(
      'Birthday refunded',
      name: 'shiftBirthdayRefunded',
      desc: '',
      args: [],
    );
  }

  /// `Balance unknown`
  String get bdBalanceUnknown {
    return Intl.message(
      'Balance unknown',
      name: 'bdBalanceUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Kept`
  String get bdKeptLabel {
    return Intl.message('Kept', name: 'bdKeptLabel', desc: '', args: []);
  }

  /// `Services`
  String get servicesTitle {
    return Intl.message('Services', name: 'servicesTitle', desc: '', args: []);
  }

  /// `Package, deposit, pay from balance`
  String get servicesBirthdaySubtitle {
    return Intl.message(
      'Package, deposit, pay from balance',
      name: 'servicesBirthdaySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Pick by colour`
  String get birthdayStepPlanHint {
    return Intl.message(
      'Pick by colour',
      name: 'birthdayStepPlanHint',
      desc: '',
      args: [],
    );
  }

  /// `Children in the package`
  String get birthdayStepSizeHint {
    return Intl.message(
      'Children in the package',
      name: 'birthdayStepSizeHint',
      desc: '',
      args: [],
    );
  }

  /// `Children on top of the package`
  String get birthdayStepExtraHint {
    return Intl.message(
      'Children on top of the package',
      name: 'birthdayStepExtraHint',
      desc: '',
      args: [],
    );
  }

  /// `The day of the party`
  String get birthdayStepDateHint {
    return Intl.message(
      'The day of the party',
      name: 'birthdayStepDateHint',
      desc: '',
      args: [],
    );
  }

  /// `{plan} includes`
  String birthdayIncludesTier(String plan) {
    return Intl.message(
      '$plan includes',
      name: 'birthdayIncludesTier',
      desc: '',
      args: [plan],
    );
  }

  /// `each {price}`
  String birthdayExtraEach(String price) {
    return Intl.message(
      'each $price',
      name: 'birthdayExtraEach',
      desc: '',
      args: [price],
    );
  }

  /// `Remove one`
  String get birthdayExtraRemove {
    return Intl.message(
      'Remove one',
      name: 'birthdayExtraRemove',
      desc: '',
      args: [],
    );
  }

  /// `Add one`
  String get birthdayExtraAdd {
    return Intl.message(
      'Add one',
      name: 'birthdayExtraAdd',
      desc: '',
      args: [],
    );
  }

  /// `+7 days`
  String get birthdayInAWeek {
    return Intl.message('+7 days', name: 'birthdayInAWeek', desc: '', args: []);
  }

  /// `Other date`
  String get birthdayOtherDate {
    return Intl.message(
      'Other date',
      name: 'birthdayOtherDate',
      desc: '',
      args: [],
    );
  }

  /// `Summary`
  String get birthdaySummary {
    return Intl.message('Summary', name: 'birthdaySummary', desc: '', args: []);
  }

  /// `Discount`
  String get birthdayDiscountLine {
    return Intl.message(
      'Discount',
      name: 'birthdayDiscountLine',
      desc: '',
      args: [],
    );
  }

  /// `The price can be edited`
  String get birthdayTotalEditHint {
    return Intl.message(
      'The price can be edited',
      name: 'birthdayTotalEditHint',
      desc: '',
      args: [],
    );
  }

  /// `Pick a plan and the child count — the summary shows here`
  String get birthdaySummaryEmpty {
    return Intl.message(
      'Pick a plan and the child count — the summary shows here',
      name: 'birthdaySummaryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Balance: {amount} usable`
  String bdWalletUsable(String amount) {
    return Intl.message(
      'Balance: $amount usable',
      name: 'bdWalletUsable',
      desc: '',
      args: [amount],
    );
  }

  /// `Bonus {amount} — can’t be used`
  String bdWalletBonus(String amount) {
    return Intl.message(
      'Bonus $amount — can’t be used',
      name: 'bdWalletBonus',
      desc: '',
      args: [amount],
    );
  }

  /// `No real money on the balance — take cash or card`
  String get bdWalletNoUsable {
    return Intl.message(
      'No real money on the balance — take cash or card',
      name: 'bdWalletNoUsable',
      desc: '',
      args: [],
    );
  }

  /// `Balance unknown — take cash or card`
  String get bdWalletFailed {
    return Intl.message(
      'Balance unknown — take cash or card',
      name: 'bdWalletFailed',
      desc: '',
      args: [],
    );
  }

  /// `Left · before the party`
  String get bdLeftBeforeParty {
    return Intl.message(
      'Left · before the party',
      name: 'bdLeftBeforeParty',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get bdRequestsTitle {
    return Intl.message(
      'Requests',
      name: 'bdRequestsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Paid in the app`
  String get bdRequestPaidInApp {
    return Intl.message(
      'Paid in the app',
      name: 'bdRequestPaidInApp',
      desc: '',
      args: [],
    );
  }

  /// `Cash remaining`
  String get bdRequestCashLeft {
    return Intl.message(
      'Cash remaining',
      name: 'bdRequestCashLeft',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get bdRequestConfirm {
    return Intl.message(
      'Confirm',
      name: 'bdRequestConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Reject`
  String get bdRequestReject {
    return Intl.message('Reject', name: 'bdRequestReject', desc: '', args: []);
  }

  /// `Confirm the request`
  String get bdRequestConfirmTitle {
    return Intl.message(
      'Confirm the request',
      name: 'bdRequestConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pick a time`
  String get bdRequestPickTime {
    return Intl.message(
      'Pick a time',
      name: 'bdRequestPickTime',
      desc: '',
      args: [],
    );
  }

  /// `Reject the request`
  String get bdRequestRejectTitle {
    return Intl.message(
      'Reject the request',
      name: 'bdRequestRejectTitle',
      desc: '',
      args: [],
    );
  }

  /// `Reason for rejection`
  String get bdRequestRejectReason {
    return Intl.message(
      'Reason for rejection',
      name: 'bdRequestRejectReason',
      desc: '',
      args: [],
    );
  }

  /// `{amount} will be returned to the customer’s balance`
  String bdRequestRefundNote(String amount) {
    return Intl.message(
      '$amount will be returned to the customer’s balance',
      name: 'bdRequestRefundNote',
      desc: '',
      args: [amount],
    );
  }

  /// `This request has already been decided`
  String get bdRequestAlreadyDecided {
    return Intl.message(
      'This request has already been decided',
      name: 'bdRequestAlreadyDecided',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get bdSourceApp {
    return Intl.message('App', name: 'bdSourceApp', desc: '', args: []);
  }

  /// `Details`
  String get bdRequestDetails {
    return Intl.message(
      'Details',
      name: 'bdRequestDetails',
      desc: '',
      args: [],
    );
  }

  /// `Awaiting confirmation`
  String get bdDetailsAwaiting {
    return Intl.message(
      'Awaiting confirmation',
      name: 'bdDetailsAwaiting',
      desc: '',
      args: [],
    );
  }

  /// `from the app`
  String get bdDetailsFromApp {
    return Intl.message(
      'from the app',
      name: 'bdDetailsFromApp',
      desc: '',
      args: [],
    );
  }

  /// `from the till`
  String get bdDetailsFromTill {
    return Intl.message(
      'from the till',
      name: 'bdDetailsFromTill',
      desc: '',
      args: [],
    );
  }

  /// `just now`
  String get bdAgoJustNow {
    return Intl.message('just now', name: 'bdAgoJustNow', desc: '', args: []);
  }

  /// `{count} min ago`
  String bdAgoMinutes(int count) {
    return Intl.message(
      '$count min ago',
      name: 'bdAgoMinutes',
      desc: '',
      args: [count],
    );
  }

  /// `{count} h ago`
  String bdAgoHours(int count) {
    return Intl.message(
      '$count h ago',
      name: 'bdAgoHours',
      desc: '',
      args: [count],
    );
  }

  /// `{count} days ago`
  String bdAgoDays(int count) {
    return Intl.message(
      '$count days ago',
      name: 'bdAgoDays',
      desc: '',
      args: [count],
    );
  }

  /// `in {count} days`
  String bdInDays(int count) {
    return Intl.message(
      'in $count days',
      name: 'bdInDays',
      desc: '',
      args: [count],
    );
  }

  /// `Party`
  String get bdDetailsParty {
    return Intl.message('Party', name: 'bdDetailsParty', desc: '', args: []);
  }

  /// `Package`
  String get bdDetailsPackage {
    return Intl.message(
      'Package',
      name: 'bdDetailsPackage',
      desc: '',
      args: [],
    );
  }

  /// `Payment`
  String get bdDetailsPayment {
    return Intl.message(
      'Payment',
      name: 'bdDetailsPayment',
      desc: '',
      args: [],
    );
  }

  /// `Note`
  String get bdDetailsNote {
    return Intl.message('Note', name: 'bdDetailsNote', desc: '', args: []);
  }

  /// `Born {date}`
  String bdChildBirthDate(String date) {
    return Intl.message(
      'Born $date',
      name: 'bdChildBirthDate',
      desc: '',
      args: [date],
    );
  }

  /// `turns {age}`
  String bdTurnsAge(int age) {
    return Intl.message(
      'turns $age',
      name: 'bdTurnsAge',
      desc: '',
      args: [age],
    );
  }

  /// `{count} kids`
  String bdKidsCount(int count) {
    return Intl.message(
      '$count kids',
      name: 'bdKidsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} kids + {extra} extra`
  String bdKidsWithExtra(int count, int extra) {
    return Intl.message(
      '$count kids + $extra extra',
      name: 'bdKidsWithExtra',
      desc: '',
      args: [count, extra],
    );
  }

  /// `Package ({count} kids)`
  String bdPackageLine(int count) {
    return Intl.message(
      'Package ($count kids)',
      name: 'bdPackageLine',
      desc: '',
      args: [count],
    );
  }

  /// `Extra kids {count} × {price}`
  String bdExtraChildLine(int count, String price) {
    return Intl.message(
      'Extra kids $count × $price',
      name: 'bdExtraChildLine',
      desc: '',
      args: [count, price],
    );
  }

  /// `Discount`
  String get bdDiscountLine {
    return Intl.message('Discount', name: 'bdDiscountLine', desc: '', args: []);
  }

  /// `Total`
  String get bdTotalLine {
    return Intl.message('Total', name: 'bdTotalLine', desc: '', args: []);
  }

  /// `From balance`
  String get bdPaidFromBalance {
    return Intl.message(
      'From balance',
      name: 'bdPaidFromBalance',
      desc: '',
      args: [],
    );
  }

  /// `Card`
  String get bdPaidCard {
    return Intl.message('Card', name: 'bdPaidCard', desc: '', args: []);
  }

  /// `Cash at the till`
  String get bdCashAtTill {
    return Intl.message(
      'Cash at the till',
      name: 'bdCashAtTill',
      desc: '',
      args: [],
    );
  }

  /// `Nothing paid in the app`
  String get bdNothingPaidInApp {
    return Intl.message(
      'Nothing paid in the app',
      name: 'bdNothingPaidInApp',
      desc: '',
      args: [],
    );
  }

  /// `JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC`
  String get bdMonthsShort {
    return Intl.message(
      'JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC',
      name: 'bdMonthsShort',
      desc: '',
      args: [],
    );
  }

  /// `January,February,March,April,May,June,July,August,September,October,November,December`
  String get bdMonthsLong {
    return Intl.message(
      'January,February,March,April,May,June,July,August,September,October,November,December',
      name: 'bdMonthsLong',
      desc: '',
      args: [],
    );
  }

  /// `Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday`
  String get bdWeekdays {
    return Intl.message(
      'Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday',
      name: 'bdWeekdays',
      desc: '',
      args: [],
    );
  }

  /// `{month} {day}`
  String bdDayMonth(String day, String month) {
    return Intl.message(
      '$month $day',
      name: 'bdDayMonth',
      desc: '',
      args: [day, month],
    );
  }

  /// `Pick the party time`
  String get bdTimeTitle {
    return Intl.message(
      'Pick the party time',
      name: 'bdTimeTitle',
      desc: '',
      args: [],
    );
  }

  /// `That day at {branch}`
  String bdTimeDayAt(String branch) {
    return Intl.message(
      'That day at $branch',
      name: 'bdTimeDayAt',
      desc: '',
      args: [branch],
    );
  }

  /// `{count} parties`
  String bdTimeDayCount(int count) {
    return Intl.message(
      '$count parties',
      name: 'bdTimeDayCount',
      desc: '',
      args: [count],
    );
  }

  /// `No other parties`
  String get bdTimeDayEmpty {
    return Intl.message(
      'No other parties',
      name: 'bdTimeDayEmpty',
      desc: '',
      args: [],
    );
  }

  /// `The day’s schedule did not load`
  String get bdTimeDayFailed {
    return Intl.message(
      'The day’s schedule did not load',
      name: 'bdTimeDayFailed',
      desc: '',
      args: [],
    );
  }

  /// `Morning`
  String get bdTimeMorning {
    return Intl.message('Morning', name: 'bdTimeMorning', desc: '', args: []);
  }

  /// `Afternoon and evening`
  String get bdTimeAfternoon {
    return Intl.message(
      'Afternoon and evening',
      name: 'bdTimeAfternoon',
      desc: '',
      args: [],
    );
  }

  /// `selected`
  String get bdTimeLegendSelected {
    return Intl.message(
      'selected',
      name: 'bdTimeLegendSelected',
      desc: '',
      args: [],
    );
  }

  /// `another party`
  String get bdTimeLegendBusy {
    return Intl.message(
      'another party',
      name: 'bdTimeLegendBusy',
      desc: '',
      args: [],
    );
  }

  /// `close, within an hour`
  String get bdTimeLegendNear {
    return Intl.message(
      'close, within an hour',
      name: 'bdTimeLegendNear',
      desc: '',
      args: [],
    );
  }

  /// `Other time`
  String get bdTimeOther {
    return Intl.message('Other time', name: 'bdTimeOther', desc: '', args: []);
  }

  /// `HH:MM, 00:00–23:59`
  String get bdTimeOtherInvalid {
    return Intl.message(
      'HH:MM, 00:00–23:59',
      name: 'bdTimeOtherInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Another party at this time: {party}`
  String bdTimeBusyWarning(String party) {
    return Intl.message(
      'Another party at this time: $party',
      name: 'bdTimeBusyWarning',
      desc: '',
      args: [party],
    );
  }

  /// `A busy time can still be chosen — it only warns.`
  String get bdTimeHint {
    return Intl.message(
      'A busy time can still be chosen — it only warns.',
      name: 'bdTimeHint',
      desc: '',
      args: [],
    );
  }

  /// `Confirm for {time}`
  String bdTimeConfirmAt(String time) {
    return Intl.message(
      'Confirm for $time',
      name: 'bdTimeConfirmAt',
      desc: '',
      args: [time],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'uz'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalization> load(Locale locale) => AppLocalization.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
