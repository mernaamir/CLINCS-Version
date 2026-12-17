import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/shell/tab_switcher.dart';

void main() {
  Widget host(int index, {bool reduceMotion = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TabSwitcher(
        currentIndex: index,
        children: const [Text('A'), Text('B')],
      ),
    ),
  );

  testWidgets('the old tab fades out before the new one shows (plan §9)', (
    tester,
  ) async {
    await tester.pumpWidget(host(0));
    await tester.pumpWidget(host(1));

    // Inside the 90 ms fade-out the old tab is still the one shown.
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsNothing);

    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('B'), findsOneWidget);
    expect(find.byType(Opacity), findsOneWidget);

    await tester.pumpAndSettle();
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, 1);
  });

  testWidgets('reduced motion switches at once', (tester) async {
    await tester.pumpWidget(host(0, reduceMotion: true));
    await tester.pumpWidget(host(1, reduceMotion: true));

    expect(find.text('B'), findsOneWidget);
    expect(find.text('A'), findsNothing);
  });

  testWidgets('every tab stays alive while hidden', (tester) async {
    await tester.pumpWidget(host(0));
    await tester.pumpWidget(host(1));
    await tester.pumpAndSettle();

    expect(find.text('A', skipOffstage: false), findsOneWidget);
  });
}
