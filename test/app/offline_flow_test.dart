import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_monitor.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/offline_bar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// The offline bar above the tab bar (plan §8, STATUS D-021).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  Future<void> start(WidgetTester tester, {LayoutCase? layout}) async {
    final l =
        layout ??
        (locale: AppLocales.arabic, size: defaultViewport, textScale: 1.0);
    tester.setLayout(size: l.size, textScale: l.textScale);
    await tester.pumpWidget(
      localizedTestRoot(
        locale: l.locale,
        child: App(
          session: SessionCubit(MockAuthRepository())
            ..signedIn(approvedAccount),
        ),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, {required bool online}) async {
    (sl<ConnectivityMonitor>() as MockConnectivityMonitor).setOnline(
      online: online,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('online: no bar', (tester) async {
    await start(tester);
    expect(find.byType(OfflineBar), findsNothing);
  });

  testWidgets('the bar shows while offline and goes when back', (tester) async {
    await start(tester);
    await go(tester, online: false);
    expect(find.byType(OfflineBar), findsOneWidget);
    expect(find.text('ما في اتصال بالإنترنت'), findsOneWidget);
    // The screens keep what they have, and the tabs still answer.
    await tester.tap(find.text('الجدول').last);
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBar), findsOneWidget);
    await go(tester, online: true);
    expect(find.byType(OfflineBar), findsNothing);
  });

  testLayouts('the offline bar fits', (tester, layout) async {
    await start(tester, layout: layout);
    await go(tester, online: false);
    expect(find.byType(OfflineBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
