import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/theme/pos_palette.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/payment_method_selector.dart';
import '../../../../generated/l10n.dart';
import '../../domain/top_up_bonus.dart';

/// The bonus the top-up being typed will earn, shown live under the payment
/// method so the cashier can tell the customer before confirming:
/// - the bonus row itself (only the cash part earns it);
/// - how much more cash reaches the next tier;
/// - for card, that it earns nothing (and what cash would have earned).
class TopupBonusHint extends StatelessWidget {
  const TopupBonusHint({
    super.key,
    required this.method,
    required this.amountUzs,
    required this.bonusCashUzs,
  });

  final PaymentMethod method;
  final int amountUzs;

  /// See [topUpBonusCashUzs].
  final int bonusCashUzs;

  @override
  Widget build(BuildContext context) {
    if (amountUzs <= 0) return const SizedBox.shrink();
    final l10n = AppLocalization.of(context);
    final p = PosPalette.of(context);
    final bonus = topUpBonusFor(bonusCashUzs);

    if (method == PaymentMethod.card) {
      final cashBonus = topUpBonusFor(amountUzs);
      if (cashBonus == 0) return const SizedBox.shrink();
      return _Note(
        key: const ValueKey('topup-bonus-card'),
        icon: PhosphorIconsRegular.info,
        color: p.warning,
        background: p.warningSoft,
        text: l10n.topupBonusCardNone(formatUzs(cashBonus)),
      );
    }

    final next = nextTopUpBonusTier(bonusCashUzs);
    final hints = <String>[
      if (method == PaymentMethod.split) l10n.topupBonusCashPartOnly,
      if (next != null)
        l10n.topupBonusNext(formatUzs(next.moreUzs), formatUzs(next.bonus)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bonus > 0)
          Container(
            key: const ValueKey('topup-bonus-row'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.positiveSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(PhosphorIconsRegular.gift, size: 18, color: p.positive),
                const SizedBox(width: 8),
                Text(
                  l10n.topupConfirmBonus,
                  style: p.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: p.positive,
                  ),
                ),
                const Spacer(),
                Text(
                  '+${formatUzs(bonus)}',
                  style: p.body.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.positive,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        for (final hint in hints) ...[
          const SizedBox(height: 6),
          Text(hint, style: p.bodyMuted.copyWith(fontSize: 12)),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = PosPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: p.body.copyWith(fontSize: 12.5))),
        ],
      ),
    );
  }
}
