import 'package:equatable/equatable.dart';

import '../../pos_sale/domain/sale_receipt.dart';
import 'partner_package.dart';
import 'promo_code_check.dart';
import 'subscription.dart';

/// One issued Standard-plan entrance QR — the same kind of token the mobile
/// app itself generates, just triggered by the cashier for a walk-in.
class PosEntry extends Equatable {
  const PosEntry({
    required this.childId,
    required this.token,
    required this.expiresAt,
    this.durationMinutes,
    this.priceUzs,
    this.upgrade = false,
    this.upgradeCreditUzs = 0,
    this.subscription,
    this.partnerPackage,
  });

  /// One `entries[]` / `pass` item of the plan-entry and subscription APIs.
  factory PosEntry.fromJson(Map<String, dynamic> json) => PosEntry(
    childId: json['childId'] as String,
    token: json['token'] as String,
    expiresAt: json['expiresAt'] == null
        ? null
        : DateTime.parse(json['expiresAt'] as String),
    durationMinutes: json['durationMinutes'] as int?,
    priceUzs: json['priceUzs'] as int?,
    upgrade: json['upgrade'] == true,
    upgradeCreditUzs: (json['upgradeCreditUzs'] as int?) ?? 0,
    // Absent on backends without subscriptions — parsed as "none".
    subscription: PassSubscription.tryFromJson(json['subscription']),
    // Absent/null on backends without till package entries.
    partnerPackage: PassPartnerPackage.tryFromJson(json['partnerPackage']),
  );

  final String childId;
  final String token;
  final DateTime? expiresAt;

  /// 1 soat stickers only: the plan's duration, printed on the name line.
  final int? durationMinutes;

  /// What the register charged for this pass (null on older backends). For
  /// an [upgrade] it is only the surcharge.
  final int? priceUzs;

  /// The pass replaced a live 1 soat / Standard pass (1 soat 60 000 → VIP
  /// 75 000 charges 15 000): the ticket prints "UPGRADE" and [priceUzs].
  final bool upgrade;

  /// What the replaced pass had already paid (credited).
  final int upgradeCreditUzs;

  /// Set when the pass was issued from the child's subscription (0 so'm,
  /// one entry consumed) — null for a regular sale.
  final PassSubscription? subscription;

  /// Set when the pass was issued from the family's partner package (0
  /// so'm, one family entry consumed) — null for a regular sale.
  final PassPartnerPackage? partnerPackage;

  @override
  List<Object?> get props => [
    childId,
    token,
    expiresAt,
    durationMinutes,
    priceUzs,
    upgrade,
    upgradeCreditUzs,
    subscription,
    partnerPackage,
  ];
}

/// One child that failed to enter — surfaced alongside any successes in the
/// same batch rather than failing the whole request (see
/// `PosController.issuePlanEntry` on the backend).
class PosEntryFailure extends Equatable {
  const PosEntryFailure({
    required this.childId,
    required this.code,
    required this.message,
  });

  final String childId;
  final String code;
  final String message;

  @override
  List<Object?> get props => [childId, code, message];
}

/// One child whose live day pass is on ANOTHER plan than the cashier just
/// picked — the backend printed nothing and expects a confirmed retry with
/// `replacePlan` before it settles the old pass and reissues.
class PosEntryConflict extends Equatable {
  const PosEntryConflict({
    required this.childId,
    required this.currentPlanKey,
    required this.currentPlanLabel,
    required this.requestedPlanKey,
    required this.isInside,
    required this.accruedDueUzs,
    required this.switchable,
    this.upgradeCreditUzs = 0,
    this.upgradeDueUzs,
  });

  final String childId;
  final String? currentPlanKey;
  final String currentPlanLabel;
  final String requestedPlanKey;

  /// The old pass currently owns the child's open in-park cycle.
  final bool isInside;

  /// What settling that cycle costs the balance at switch time.
  final int accruedDueUzs;

  /// False for downgrades (VIP → Standart) — no switch is offered.
  final bool switchable;

  /// What the current pass already paid today (1 soat price, or Standard
  /// time billed) — credited against the new plan's price.
  final int upgradeCreditUzs;

  /// The surcharge the switch costs (new price − credit). Null on older
  /// backends, which still charge the full new price.
  final int? upgradeDueUzs;

  @override
  List<Object?> get props => [
    childId,
    currentPlanKey,
    currentPlanLabel,
    requestedPlanKey,
    isInside,
    accruedDueUzs,
    switchable,
    upgradeCreditUzs,
    upgradeDueUzs,
  ];
}

/// One paid HAMROH companion sticker minted by a checkout — parent-QR door
/// semantics (both lanes, unlimited, free at the door, dead at 22:00).
class CompanionPass extends Equatable {
  const CompanionPass({required this.code, required this.expiresAt});

  final String code;
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [code, expiresAt];
}

class PosEntryResult extends Equatable {
  const PosEntryResult({
    required this.entries,
    required this.failures,
    this.conflicts = const [],
    this.companionPasses = const [],
    this.balance,
    this.productSale,
    this.productsTotalUzs = 0,
    this.promoCode,
    this.cashback,
    this.entrySale,
    this.paidAdmission = false,
  });

  /// The checkout charged for at least one new admission, including a
  /// balance-funded pass. A reissued pass can still have a positive face value.
  final bool paidAdmission;
  final List<PosEntry> entries;
  final List<PosEntryFailure> failures;

  /// Children needing the plan-switch confirmation modal — see
  /// [PosEntryConflict].
  final List<PosEntryConflict> conflicts;

  /// Paid HAMROH stickers bought with this checkout, print-ready.
  final List<CompanionPass> companionPasses;

  /// The customer's balance after a combined checkout (top-up + products) —
  /// null for the plain plan-entry path, which moves no money.
  final int? balance;
  final SaleReceipt? productSale;
  final int productsTotalUzs;

  /// Null when no partner promo code was sent.
  final PromoCodeOutcome? promoCode;

  /// The cashback QR the money paid for these ENTRIES earned — printed on
  /// an SLK entry receipt. Null when cashback is off or on older backends.
  final SaleCashback? cashback;

  /// The top-up receipt that collected this checkout's cash/card.
  final EntrySalePayment? entrySale;

  @override
  List<Object?> get props => [
    entries,
    failures,
    conflicts,
    companionPasses,
    balance,
    productSale,
    productsTotalUzs,
    promoCode,
    cashback,
    entrySale,
    paidAdmission,
  ];
}

/// What a plan-entry checkout collected in cash/card, on its top-up
/// receipt ([id]) — the totals of the SLK entry receipt.
class EntrySalePayment extends Equatable {
  const EntrySalePayment({
    required this.id,
    required this.cashUzs,
    required this.cardUzs,
  });

  final String id;
  final int cashUzs;
  final int cardUzs;

  int get totalUzs => cashUzs + cardUzs;

  /// Null for an absent or malformed block — the entry itself stands.
  static EntrySalePayment? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final cash = json['cashUzs'];
    final card = json['cardUzs'];
    if (id is! String || cash is! num || card is! num) return null;
    return EntrySalePayment(
      id: id,
      cashUzs: cash.toInt(),
      cardUzs: card.toInt(),
    );
  }

  @override
  List<Object?> get props => [id, cashUzs, cardUzs];
}
