import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/pos_palette.dart';
import '../../../../core/utils/currency.dart';
import '../../../../generated/l10n.dart';
import '../../domain/partner_package.dart';
import 'subscription_widgets.dart';

/// Small partner-package pieces of the customer page, shaped like the
/// "Obuna" ones (same violet look). A family without a live package renders
/// none of them, so the page stays exactly as before. Every label is the
/// package's own name — nothing is tied to one partner.

/// On a child's tile that enters on the package: "`<name>` · bepul".
class PartnerPackageChildBadge extends StatelessWidget {
  const PartnerPackageChildBadge({
    super.key,
    required this.childId,
    required this.packageName,
  });

  final String childId;
  final String packageName;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SubscriptionPill(
        key: ValueKey('partner-package-badge-$childId'),
        label: AppLocalization.of(context).partnerPackageChildFree(packageName),
      ),
    );
  }
}

/// The tariff step's violet line while package children are selected —
/// who enters free and who still needs a tariff — with the "Paketsiz
/// sotish" toggle for this stop.
class PartnerPackageTariffHint extends StatelessWidget {
  const PartnerPackageTariffHint({
    super.key,
    required this.packageNames,
    required this.freeNames,
    required this.paidNames,
    required this.skipped,
    required this.onToggleSkipped,
  });

  /// The packages this sale takes entries from.
  final List<String> packageNames;

  /// Selected children who enter on the package.
  final List<String> freeNames;

  /// Selected children who still need a tariff.
  final List<String> paidNames;
  final bool skipped;
  final VoidCallback onToggleSkipped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final p = PosPalette.of(context);
    final package = packageNames.join(', ');
    final text = skipped
        ? l10n.partnerPackageSkipped
        : paidNames.isEmpty
        ? l10n.partnerPackageTariffHintAll(freeNames.join(', '), package)
        : l10n.partnerPackageTariffHintSome(
            freeNames.join(', '),
            package,
            paidNames.join(', '),
          );
    final color = skipped ? p.textMuted : p.subscription;
    return Row(
      key: const ValueKey('partner-package-tariff-hint'),
      children: [
        Icon(PhosphorIconsRegular.gift, size: 15, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
        TextButton(
          key: const ValueKey('partner-package-skip-toggle'),
          onPressed: onToggleSkipped,
          style: TextButton.styleFrom(
            foregroundColor: p.subscription,
            visualDensity: VisualDensity.compact,
          ),
          child: Text(
            skipped
                ? l10n.partnerPackageUseAgain
                : l10n.partnerPackageSellWithout,
            style: const TextStyle(fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}

/// One package child of the checkout.
typedef PartnerPackageCheckoutLine = ({String childName, String packageName});

/// The checkout lines of package children — "Ali · Oila paketi [bepul]
/// 0 so'm" — and the box "Oila paketi: 3 ta kirish yechiladi, 0 ta qoladi"
/// (one part per package the sale takes entries from).
class PartnerPackageCheckoutBlock extends StatelessWidget {
  const PartnerPackageCheckoutBlock({
    super.key,
    required this.lines,
    required this.usages,
  });

  final List<PartnerPackageCheckoutLine> lines;
  final List<PartnerPackageUsage> usages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final p = PosPalette.of(context);
    return Column(
      key: const ValueKey('partner-package-checkout-block'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    '${line.childName} · ${line.packageName}',
                    overflow: TextOverflow.ellipsis,
                    style: p.bodyMuted.copyWith(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 6),
                SubscriptionPill(
                  label: l10n.partnerPackageFreeTag,
                  icon: false,
                ),
                const Spacer(),
                Text(
                  formatUzs(0),
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
          decoration: BoxDecoration(
            color: p.subscriptionSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.subscriptionBorder),
          ),
          child: Text(
            [
              for (final usage in usages)
                l10n.partnerPackageDeductLine(
                  usage.package.displayName,
                  usage.used,
                  usage.leftAfter,
                ),
            ].join(' · '),
            style: AppTextStyles.body.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: p.subscription,
            ),
          ),
        ),
      ],
    );
  }
}
