// Entry point of the Bolajon cashier terminal (Windows POS).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'constants/app_constants.dart';
import 'core/connectivity/connectivity_monitor.dart';
import 'core/connectivity/outage_tracker.dart';
import 'core/offline/app_mode_cubit.dart';
import 'core/lan_bridge/lan_bridge_control_client.dart';
import 'core/lan_bridge/terminal_token_issuer.dart';
import 'core/terminal/terminal_heartbeat_service.dart';
import 'core/local_source/local_source.dart';
import 'core/printing/direct_print_job.dart';
import 'core/theme/app_theme_mode.dart';
import 'core/theme/nocturne_colors.dart';
import 'core/update/update_service.dart';
import 'injector_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  // Before the first frame, so the window opens in the till's last mode.
  AppThemeMode.notifier.value = di.sl<LocalSource>().getDarkMode();
  di.sl<UpdateService>().startBackgroundChecks();
  // Before the monitor's first event, so no outage is missed.
  di.sl<OutageTracker>().start(
    offlineNow: di.sl<AppModeCubit>().state.isOffline,
  );
  di.sl<ConnectivityMonitor>().start();
  di.sl<TerminalHeartbeatService>().start();
  di.sl<TerminalTokenIssuer>().start();
  di.sl<LanBridgeControlClient>().start();

  await windowManager.ensureInitialized();
  final windowOptions = WindowOptions(
    size: Size(1440, 900),
    minimumSize: const Size(
      AppConstants.minWindowWidth,
      AppConstants.minWindowHeight,
    ),
    center: true,
    backgroundColor: NocturneColors.bg,
    titleBarStyle: TitleBarStyle.hidden,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const App());
}

// The headless Windows runner starts here, without opening the till database
// or starting any of the cashier's background services.
@pragma('vm:entry-point')
Future<void> printJobMain() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    exit(await DirectPrintJob.runWorker() ? 0 : 2);
  } catch (_) {
    exit(1);
  }
}
