import 'package:equatable/equatable.dart';

/// Partner packages ("N child entries for a family", sold by a partner
/// offer) — the POS contract of `GET /v1/pos/customers/:id/partner-packages`
/// and of `entries[].partnerPackage` in the plan-entry checkout answer.
///
/// Unlike a subscription, a package belongs to the FAMILY: one shared
/// counter for every child. Which selected children use the remaining
/// entries is decided by [allocatePartnerPackages], and every price on the
/// customer page comes from its result.
///
/// Parsers are defensive like the subscription ones: the feature is
/// additive, so a missing/odd field (or an older backend) degrades to "no
/// package" rather than breaking the customer page.

int? _int(Object? value) => switch (value) {
  int number => number,
  num number => number.toInt(),
  String text => int.tryParse(text.trim()),
  _ => null,
};

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

String _string(Object? value) => value is String ? value.trim() : '';

/// The label shown for a package — its own name snapshot, then the offer's
/// name; never a hard-coded partner.
String _label(String name, String offerName) =>
    name.isNotEmpty ? name : (offerName.isNotEmpty ? offerName : 'Paket');

/// One live package of the customer's family.
class CustomerPartnerPackage extends Equatable {
  const CustomerPartnerPackage({
    required this.id,
    required this.name,
    required this.offerName,
    required this.entriesTotal,
    required this.entriesUsed,
    required this.entriesLeft,
    this.expiresAt,
  });

  final String id;

  /// The package's name snapshot (what the pass is labelled with).
  final String name;
  final String offerName;
  final int entriesTotal;
  final int entriesUsed;
  final int entriesLeft;
  final DateTime? expiresAt;

  String get displayName => _label(name, offerName);

  /// Has an entry to give right now.
  bool usableAt(DateTime now) =>
      entriesLeft > 0 && (expiresAt == null || expiresAt!.isAfter(now));

  /// Null for an entry the till can't trust (no id) — dropped.
  static CustomerPartnerPackage? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    final total = _int(json['entriesTotal']) ?? 0;
    final used = _int(json['entriesUsed']) ?? 0;
    final left =
        _int(json['entriesLeft']) ?? (total - used).clamp(0, total).toInt();
    return CustomerPartnerPackage(
      id: id,
      name: _string(json['name']),
      offerName: _string(json['offerName']),
      entriesTotal: total,
      entriesUsed: used,
      entriesLeft: left < 0 ? 0 : left,
      expiresAt: _date(json['expiresAt']),
    );
  }

  /// In the order the backend returns them — `expiresAt` ascending, the
  /// order it spends them in.
  static List<CustomerPartnerPackage> listFromJson(Object? json) => [
    if (json is List)
      for (final item in json) ?tryFromJson(item),
  ];

  @override
  List<Object?> get props => [
    id,
    name,
    offerName,
    entriesTotal,
    entriesUsed,
    entriesLeft,
    expiresAt,
  ];
}

/// The package a gate pass was issued from (`entries[].partnerPackage`).
class PassPartnerPackage extends Equatable {
  const PassPartnerPackage({
    required this.packageId,
    required this.name,
    required this.entriesLeft,
    required this.entriesTotal,
  });

  final String packageId;
  final String name;

  /// Left in that package AFTER this sale.
  final int entriesLeft;
  final int entriesTotal;

  static PassPartnerPackage? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['packageId'] ?? json['id'];
    if (id is! String || id.isEmpty) return null;
    return PassPartnerPackage(
      packageId: id,
      name: _label(_string(json['name']), _string(json['offerName'])),
      entriesLeft: _int(json['entriesLeft']) ?? 0,
      entriesTotal: _int(json['entriesTotal']) ?? 0,
    );
  }

  @override
  List<Object?> get props => [packageId, name, entriesLeft, entriesTotal];
}

/// What one package gives in a sale.
class PartnerPackageUsage extends Equatable {
  const PartnerPackageUsage({required this.package, required this.used});

  final CustomerPartnerPackage package;

  /// Entries this sale takes from it.
  final int used;

  /// Entries it keeps after the sale.
  int get leftAfter => package.entriesLeft - used;

  @override
  List<Object?> get props => [package, used];
}

/// Which selected children enter on the family's packages in this sale.
class PartnerPackageAllocation extends Equatable {
  const PartnerPackageAllocation({
    this.childIds = const [],
    this.packageByChild = const {},
    this.usages = const [],
  });

  static const none = PartnerPackageAllocation();

  /// In selection order — sent as `partnerPackageChildIds`.
  final List<String> childIds;

  /// childId → the package its entry comes from.
  final Map<String, CustomerPartnerPackage> packageByChild;

  /// Only packages that give at least one entry, in spending order.
  final List<PartnerPackageUsage> usages;

  bool get isEmpty => childIds.isEmpty;

  @override
  List<Object?> get props => [childIds, packageByChild, usages];
}

/// The till's one allocation rule: among [selectedChildIds] (in the order
/// the cashier selected them), every child that is NOT on a usable
/// subscription ([subscriptionChildIds]) and not [excludedChildIds] takes a
/// package entry while any is left — packages spent in the order given
/// (oldest expiry first, as the backend spends them). The rest pay
/// normally. [usePackages] false ("Paketsiz sotish", offline) allocates
/// nothing. 5 children with 3 entries left → the first 3 free, 2 paid.
PartnerPackageAllocation allocatePartnerPackages({
  required Iterable<String> selectedChildIds,
  Set<String> subscriptionChildIds = const {},
  Set<String> excludedChildIds = const {},
  required List<CustomerPartnerPackage> packages,
  required bool usePackages,
  DateTime? now,
}) {
  if (!usePackages) return PartnerPackageAllocation.none;
  final at = now ?? DateTime.now();
  final usable = [
    for (final p in packages)
      if (p.usableAt(at)) p,
  ];
  if (usable.isEmpty) return PartnerPackageAllocation.none;

  final childIds = <String>[];
  final packageByChild = <String, CustomerPartnerPackage>{};
  final used = List<int>.filled(usable.length, 0);
  var index = 0;
  for (final id in selectedChildIds) {
    if (index >= usable.length) break;
    if (subscriptionChildIds.contains(id) ||
        excludedChildIds.contains(id) ||
        packageByChild.containsKey(id)) {
      continue;
    }
    childIds.add(id);
    packageByChild[id] = usable[index];
    used[index] += 1;
    if (used[index] >= usable[index].entriesLeft) index += 1;
  }
  if (childIds.isEmpty) return PartnerPackageAllocation.none;
  return PartnerPackageAllocation(
    childIds: List.unmodifiable(childIds),
    packageByChild: Map.unmodifiable(packageByChild),
    usages: List.unmodifiable([
      for (var i = 0; i < usable.length; i++)
        if (used[i] > 0) PartnerPackageUsage(package: usable[i], used: used[i]),
    ]),
  );
}
