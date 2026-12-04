import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../generated/l10n.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/nocturne_colors.dart';
import '../app_mode_cubit.dart';

/// Amber strip above the header whenever the till isn't online: how many
/// sales wait, and the manual "Onlaynni tekshirish" button (spec D12).
/// Offline with the server answering again, it turns into a pulsing green
/// [NetworkBackStrip] so the cashier goes back online as soon as possible.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    final reachable = await context.read<AppModeCubit>().checkOnlineNow();
    if (!mounted) return;
    setState(() => _checking = false);
    if (!reachable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalization.of(context).stillOffline)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return BlocBuilder<AppModeCubit, AppModeState>(
      builder: (context, state) {
        if (!state.isOffline) return const SizedBox.shrink();
        final syncing = state.mode == AppMode.syncing;
        if (state.networkBack && !syncing) {
          return NetworkBackStrip(count: state.queuedCount);
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: NocturneColors.warning.withValues(alpha: .14),
            border: Border(bottom: BorderSide(color: NocturneColors.warning)),
          ),
          child: Row(
            children: [
              syncing
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: NocturneColors.warning,
                      ),
                    )
                  : Icon(
                      PhosphorIconsRegular.wifiSlash,
                      size: 16,
                      color: NocturneColors.warning,
                    ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  syncing
                      ? l10n.offlineBannerSyncing
                      : l10n.offlineBanner(state.queuedCount),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: NocturneColors.warning,
                  ),
                ),
              ),
              if (!syncing)
                TextButton.icon(
                  onPressed: _checking ? null : _check,
                  icon: _checking
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          PhosphorIconsRegular.arrowClockwise,
                          size: 16,
                        ),
                  label: Text(l10n.checkOnline),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// "Internet qaytdi" — pulses until the cashier goes back online.
class NetworkBackStrip extends StatefulWidget {
  const NetworkBackStrip({super.key, required this.count});

  final int count;

  @override
  State<NetworkBackStrip> createState() => _NetworkBackStripState();
}

class _NetworkBackStripState extends State<NetworkBackStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final green = NocturneColors.success;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_pulse.value);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: green.withValues(alpha: .12 + .16 * t),
            border: Border(
              bottom: BorderSide(color: green, width: 1 + t),
            ),
          ),
          child: Row(
            children: [
              Transform.scale(
                scale: 1 + .25 * t,
                child: Icon(PhosphorIconsBold.wifiHigh, size: 16, color: green),
              ),
              const SizedBox(width: 8),
              Expanded(child: child!),
              FilledButton.icon(
                key: const Key('go-online-now'),
                style: FilledButton.styleFrom(backgroundColor: green),
                onPressed: () => context.read<AppModeCubit>().acceptOnline(),
                icon: const Icon(PhosphorIconsRegular.cloudArrowUp, size: 16),
                label: Text(l10n.goOnlineNow),
              ),
            ],
          ),
        );
      },
      child: Text(
        l10n.offlineBannerNetworkBack(widget.count),
        style: AppTextStyles.body.copyWith(
          fontWeight: FontWeight.w700,
          color: green,
        ),
      ),
    );
  }
}
