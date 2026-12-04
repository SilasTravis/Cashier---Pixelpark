import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../generated/l10n.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/nocturne_colors.dart';
import '../app_mode_cubit.dart';

/// How the cashier left the [ReconnectingDialog].
enum ReconnectingResult {
  /// The connection came back on its own: nothing changes.
  reconnected,

  /// "Offline rejimga o‘tish".
  goOffline,

  /// "Yashirish": keep working online and ask again on the next failure.
  hide,
}

/// Shown instead of an immediate "go offline?" question. While it is up the
/// monitor polls every couple of seconds; the moment the server answers,
/// [AppModeCubit] clears [ModePrompt.goOffline] and this dialog closes
/// itself with [ReconnectingResult.reconnected] — a short blip never makes
/// the cashier touch anything. The offline button stays available, and
/// after [longWait] a hint suggests it.
class ReconnectingDialog extends StatefulWidget {
  const ReconnectingDialog({
    super.key,
    this.longWait = const Duration(seconds: 10),
  });

  final Duration longWait;

  static Future<ReconnectingResult> show(BuildContext context) async {
    final cubit = context.read<AppModeCubit>();
    final result = await showDialog<ReconnectingResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const ReconnectingDialog()),
    );
    return result ?? ReconnectingResult.hide;
  }

  @override
  State<ReconnectingDialog> createState() => _ReconnectingDialogState();
}

class _ReconnectingDialogState extends State<ReconnectingDialog> {
  late final Timer _ticker;
  int _seconds = 0;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
    // The connection may already be back by the time the dialog mounts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          context.read<AppModeCubit>().state.prompt != ModePrompt.goOffline) {
        _close(ReconnectingResult.reconnected);
      }
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  void _close(ReconnectingResult result) {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final long = _seconds >= widget.longWait.inSeconds;
    return BlocListener<AppModeCubit, AppModeState>(
      listenWhen: (previous, current) =>
          previous.prompt != current.prompt &&
          current.prompt != ModePrompt.goOffline,
      listener: (_, _) => _close(ReconnectingResult.reconnected),
      child: AlertDialog(
        backgroundColor: NocturneColors.surface,
        icon: Icon(
          PhosphorIconsRegular.wifiSlash,
          color: NocturneColors.warning,
          size: 32,
        ),
        title: Text(l10n.reconnectingTitle, style: AppTextStyles.h4),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.reconnectingBody, style: AppTextStyles.body),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  color: NocturneColors.warning,
                  backgroundColor: NocturneColors.warning.withValues(
                    alpha: .15,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.reconnectingElapsed(_seconds),
                key: const Key('reconnecting-elapsed'),
                style: AppTextStyles.body.copyWith(
                  color: NocturneColors.neutral500,
                ),
              ),
              if (long) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.reconnectingLongHint,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: NocturneColors.warning,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _close(ReconnectingResult.hide),
            child: Text(l10n.reconnectingHide),
          ),
          long
              ? FilledButton(
                  onPressed: () => _close(ReconnectingResult.goOffline),
                  child: Text(l10n.reconnectingGoOffline),
                )
              : OutlinedButton(
                  onPressed: () => _close(ReconnectingResult.goOffline),
                  child: Text(l10n.reconnectingGoOffline),
                ),
        ],
      ),
    );
  }
}
