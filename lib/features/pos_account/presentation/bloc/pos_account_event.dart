part of 'pos_account_bloc.dart';

sealed class PosAccountEvent extends Equatable {
  const PosAccountEvent();

  @override
  List<Object?> get props => [];
}

class PosAccountDigitPressed extends PosAccountEvent {
  const PosAccountDigitPressed(this.digit);

  final String digit;

  @override
  List<Object?> get props => [digit];
}

class PosAccountBackspacePressed extends PosAccountEvent {
  const PosAccountBackspacePressed();
}

/// Switches the keypad between an Uzbek number (fixed `+998` + 9 digits)
/// and a foreign one typed with its own country code. Clears the number.
class PosAccountForeignPhoneToggled extends PosAccountEvent {
  const PosAccountForeignPhoneToggled();
}

class PosAccountSearchRequested extends PosAccountEvent {
  const PosAccountSearchRequested();
}

class PosAccountQueryChanged extends PosAccountEvent {
  const PosAccountQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Fired once on page load — populates the browsable "latest customers"
/// list shown before the cashier has typed a phone number.
class PosAccountRecentCustomersRequested extends PosAccountEvent {
  const PosAccountRecentCustomersRequested();
}

class PosAccountMoreCustomersRequested extends PosAccountEvent {
  const PosAccountMoreCustomersRequested();
}

class PosAccountCustomerSelected extends PosAccountEvent {
  const PosAccountCustomerSelected(this.customer);

  final Customer customer;

  @override
  List<Object?> get props => [customer];
}

class PosAccountSelectionCleared extends PosAccountEvent {
  const PosAccountSelectionCleared();
}

class PosAccountCustomerRefreshRequested extends PosAccountEvent {
  const PosAccountCustomerRefreshRequested();
}

class PosAccountNewCustomerRequested extends PosAccountEvent {
  const PosAccountNewCustomerRequested(this.fullName);

  final String fullName;

  @override
  List<Object?> get props => [fullName];
}

class PosAccountChildAddRequested extends PosAccountEvent {
  const PosAccountChildAddRequested({
    required this.firstName,
    this.lastName,
    required this.birthDate,
  });

  final String firstName;
  final String? lastName;

  /// ISO `YYYY-MM-DD`.
  final String birthDate;

  @override
  List<Object?> get props => [firstName, lastName, birthDate];
}

/// A school class by count: the bloc makes sure the customer has [count]
/// anonymous group seats, puts them into the customer's children and hands
/// their ids to [onSeats] so the panel can select exactly those.
class PosAccountGroupSeatsRequested extends PosAccountEvent {
  const PosAccountGroupSeatsRequested({
    required this.count,
    required this.onSeats,
  });

  final int count;
  final void Function(List<String> seatIds) onSeats;

  @override
  List<Object?> get props => [count];
}

class PosAccountCustomerNameUpdateRequested extends PosAccountEvent {
  const PosAccountCustomerNameUpdateRequested(this.fullName);
  final String fullName;
  @override
  List<Object?> get props => [fullName];
}

class PosAccountChildNameUpdateRequested extends PosAccountEvent {
  const PosAccountChildNameUpdateRequested(this.childId, this.fullName);
  final String childId;
  final String fullName;
  @override
  List<Object?> get props => [childId, fullName];
}

class PosAccountTopupRequested extends PosAccountEvent {
  const PosAccountTopupRequested({
    required this.amountUzs,
    required this.cashUzs,
    required this.cardUzs,
    required this.requestId,
  });

  final int amountUzs;
  final int cashUzs;
  final int cardUzs;

  /// Minted once per confirmed top-up, so the server records ONE even if the
  /// request is delivered twice — a retry after a lost response, say.
  final String requestId;

  @override
  List<Object?> get props => [amountUzs, cashUzs, cardUzs, requestId];
}

/// Fired once on page load, alongside [PosAccountRecentCustomersRequested]
/// — Standard/VIP tariffs.
class PosAccountPlansRequested extends PosAccountEvent {
  const PosAccountPlansRequested();
}

/// Starts a visit (Standard or VIP — whichever [planKey] is) for each
/// selected child — no payment involved, both are billed from the
/// customer's balance at exit. See `PosController.issuePlanEntry` on the
/// backend.
class PosAccountPlanEntryRequested extends PosAccountEvent {
  const PosAccountPlanEntryRequested({
    required this.planKey,
    required this.childIds,
    this.replacePlan = false,
  });

  final String planKey;
  final List<String> childIds;

  /// Cashier-confirmed plan switch — set only by the conflict modal's
  /// "Almashtirish" retry, never on a first attempt.
  final bool replacePlan;

  @override
  List<Object?> get props => [planKey, childIds, replacePlan];
}

class PosAccountEntryAcknowledged extends PosAccountEvent {
  const PosAccountEntryAcknowledged();
}

/// Fired once on page load — the ticket-type products (socks etc.) that can
/// be added to a plan-entry checkout.
class PosAccountProductsRequested extends PosAccountEvent {
  const PosAccountProductsRequested();
}

/// Loads one page of the selected customer's balance ledger (the "Amallar"
/// accordion: on first open, on page change, and again after the balance
/// moved).
class PosAccountTransactionsRequested extends PosAccountEvent {
  const PosAccountTransactionsRequested({this.page = 1});

  final int page;

  @override
  List<Object?> get props => [page];
}

/// Refreshes the selected customer's currently-inside children (fired on
/// selection and after a checkout enters new children).
class PosAccountPlayingRequested extends PosAccountEvent {
  const PosAccountPlayingRequested();
}

/// Refreshes the children's active day-pass badges (fired on selection and
/// after every plan-entry/checkout result).
class PosAccountActivePassesRequested extends PosAccountEvent {
  const PosAccountActivePassesRequested();
}

/// Prices the plan switch of [childIds] onto [planKey] (see
/// [PlanSwitchQuote]); [key] identifies the panel selection it answers.
class PosAccountSwitchQuoteRequested extends PosAccountEvent {
  const PosAccountSwitchQuoteRequested({
    required this.key,
    required this.planKey,
    required this.childIds,
  });

  final String key;
  final String planKey;
  final List<String> childIds;

  @override
  List<Object?> get props => [key, planKey, childIds];
}

/// The one-stop "to'lov + chop etish": optional collected cash/card (topped
/// onto the balance first), optional products (debited FROM the balance),
/// and the Standard/VIP day passes. The plan itself is billed at exit.
class PosAccountCheckoutRequested extends PosAccountEvent {
  const PosAccountCheckoutRequested({
    required this.planKey,
    required this.childIds,
    required this.products,
    required this.cashUzs,
    required this.cardUzs,
    this.withParentQr = false,
    this.entryDiscounts = const {},
    this.birthdayAges = const {},
    this.companions = 0,
    this.discountId,
    this.promoCode,
    this.checkDiscountId,
    this.replacePlan = false,
    this.subscriptionChildIds = const [],
    this.partnerPackageChildIds = const [],
  });

  /// Null with no children — a HAMROH / "Qo'shimcha"-products-only sale —
  /// and when every selected child enters on a subscription.
  final String? planKey;
  final List<String> childIds;
  final List<CheckoutLine> products;
  final int cashUzs;
  final int cardUzs;

  /// Also issue + print the free parent QR after a successful entry.
  final bool withParentQr;

  /// childId → an entry-scoped `Discount.id` — that child's pass is
  /// discounted (100% reproduces the old free-pass behavior) and the
  /// catalog name is recorded for statistics.
  final Map<String, String> entryDiscounts;

  /// childId → the age the child turns today, picked with a birthday
  /// discount from [entryDiscounts].
  final Map<String, int> birthdayAges;

  /// Paid HAMROH stickers to buy (companion price each, from the balance).
  final int companions;

  /// Applies ONLY to [products] (the goods leg) — never to the plan/VIP or
  /// companion price. Null when no discount is selected.
  final String? discountId;

  /// A verified partner promo code and the ONE child it discounts (that
  /// child is left out of [entryDiscounts]). Claimed server-side before any
  /// money moves.
  final ({String code, List<String> childIds})? promoCode;

  /// "Chek chegirmasi" (Butun chek): a check-scope discount for every
  /// child. When set, [entryDiscounts] is empty and [promoCode] null.
  final String? checkDiscountId;

  /// The cashier confirmed a plan-switch conflict — the backend settles the
  /// old pass and issues the new plan (with [promoCode] on the upgrade).
  final bool replacePlan;

  /// The subset of [childIds] entering on their usable subscription (0
  /// so'm, one entry consumed) — no plan, discount, promo or check share.
  final List<String> subscriptionChildIds;

  /// The subset of [childIds] entering on the family's partner package (0
  /// so'm, one family entry each) — never also in [subscriptionChildIds];
  /// no plan, discount, promo or check share.
  final List<String> partnerPackageChildIds;

  @override
  List<Object?> get props => [
    subscriptionChildIds,
    partnerPackageChildIds,
    planKey,
    childIds,
    products,
    cashUzs,
    cardUzs,
    withParentQr,
    entryDiscounts,
    birthdayAges,
    companions,
    discountId,
    promoCode,
    checkDiscountId,
    replacePlan,
  ];
}

/// Fired once on page load — pulls server-owned pricing (HAMROH price).
class PosAccountConfigRequested extends PosAccountEvent {
  const PosAccountConfigRequested();
}

/// Fired once on page load (once per [scope]) — the active discount catalog
/// for the goods-cart picker (`DiscountScope.goods`), the per-child entry
/// picker (`DiscountScope.entry`) or the whole-check sheet
/// (`DiscountScope.check`); [force] re-fetches even if a (possibly
/// stale) list is already held, used after a `DISCOUNT_NOT_AVAILABLE` /
/// `GATE_PASS_DISCOUNT_CONFLICT` checkout failure.
class PosAccountDiscountsRequested extends PosAccountEvent {
  const PosAccountDiscountsRequested({
    this.scope = DiscountScope.goods,
    this.force = false,
  });

  final DiscountScope scope;
  final bool force;

  @override
  List<Object?> get props => [scope, force];
}

/// Cashier tapped "Ota-ona QR" — issue (or re-issue) the free parent
/// sticker for the selected customer and hand it to the UI to print.
class PosAccountParentQrRequested extends PosAccountEvent {
  const PosAccountParentQrRequested();
}

/// UI has printed the parent sticker — clear it from state.
class PosAccountParentQrAcknowledged extends PosAccountEvent {
  const PosAccountParentQrAcknowledged();
}

/// A promo code was scanned (the gun types it + Enter) or typed — verify
/// it; for a partner code, open its owner's account when another (or no)
/// customer is on screen; a blogger code applies to the open customer or
/// waits for one to be opened.
class PosAccountPromoCodeSubmitted extends PosAccountEvent {
  const PosAccountPromoCodeSubmitted(this.rawCode);

  final String rawCode;

  @override
  List<Object?> get props => [rawCode];
}

/// "Faol promokodlar" was opened: load the open customer's redeemable codes
/// into [PosAccountState.customerPromoCodes].
class PosAccountPromoCodesRequested extends PosAccountEvent {
  const PosAccountPromoCodesRequested();
}

/// The cashier picked a code from that list — verify it by id for the open
/// customer; on success it sits in [PosAccountState.promo] like a typed one.
class PosAccountPromoCodePicked extends PosAccountEvent {
  const PosAccountPromoCodePicked(this.codeId);

  final String codeId;

  @override
  List<Object?> get props => [codeId];
}

class PosAccountPromoCodeCleared extends PosAccountEvent {
  const PosAccountPromoCodeCleared();
}

/// Internal: a held blogger code rode into a freshly opened/created
/// customer — verify it again with that customer's id.
class _PosAccountPromoCodeRechecked extends PosAccountEvent {
  const _PosAccountPromoCodeRechecked();
}

/// Reloads the selected customer's family partner packages (on selection,
/// refresh, and after a sale that may have consumed an entry).
class PosAccountPartnerPackagesRequested extends PosAccountEvent {
  const PosAccountPartnerPackagesRequested();
}

/// Reloads the selected customer's children's live subscriptions (on
/// selection, refresh, and after anything that may consume or create one).
class PosAccountSubscriptionsRequested extends PosAccountEvent {
  const PosAccountSubscriptionsRequested();
}

/// The "Obuna sotish" modal opened — (re)load the subscription types
/// sellable at this branch.
class PosAccountSellableSubscriptionsRequested extends PosAccountEvent {
  const PosAccountSellableSubscriptionsRequested();
}

/// Sell [subscriptionPlanId] to [childId]: [topupCashUzs]/[topupCardUzs]
/// are what the cashier collects (computed like the checkout's top-up from
/// the balance toggle + Naqd/Karta/Aralash), credited before the price is
/// debited from the balance.
class PosAccountSubscriptionSellRequested extends PosAccountEvent {
  const PosAccountSubscriptionSellRequested({
    required this.childId,
    required this.subscriptionPlanId,
    required this.topupCashUzs,
    required this.topupCardUzs,
    required this.useToday,
  });

  final String childId;
  final String subscriptionPlanId;
  final int topupCashUzs;
  final int topupCardUzs;
  final bool useToday;

  @override
  List<Object?> get props => [
    childId,
    subscriptionPlanId,
    topupCashUzs,
    topupCardUzs,
    useToday,
  ];
}

/// The UI printed the subscription receipt/sticker — clear it from state.
class PosAccountSubscriptionSaleAcknowledged extends PosAccountEvent {
  const PosAccountSubscriptionSaleAcknowledged();
}
