import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:google_fonts/google_fonts.dart';

/// Golden strategy (ADR 0009): CI goldens draw text as blocks and run on
/// every machine, GitHub included. Platform goldens draw real Cairo text
/// for review and run only on the team's Windows machines, never in CI.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final inCi = Platform.environment.containsKey('CI');
  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(
        enabled: !inCi,
        platforms: {HostPlatform.windows},
      ),
    ),
    run: () async => testMain(),
  );
}
