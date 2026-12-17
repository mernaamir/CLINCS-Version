import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/publish_bar.dart';

import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(initLocalizationForTests);

  testLayouts('all 13 states fit', (tester, l) async {
    await tester.pumpLocalized(
      Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final kind in BranchStatusKind.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PublishBar(kind: kind, daysLeft: '٤٤٢', onAction: () {}),
              ),
          ],
        ),
      ),
      locale: l.locale,
      size: l.size,
      textScale: l.textScale,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the canvas copy and runs its action', (tester) async {
    var taps = 0;
    await tester.pumpLocalized(
      Scaffold(
        body: PublishBar(
          kind: BranchStatusKind.deleted,
          daysLeft: '٤٤٢',
          onAction: () => taps++,
        ),
      ),
    );

    expect(find.text('الفرع محذوف'), findsOneWidget);
    expect(
      find.text('باقي ٤٤٢ يوم تقدرون تطلبون فيها استرجاعه.'),
      findsOneWidget,
    );
    await tester.tap(find.text('طلب استرجاع'));
    expect(taps, 1);
  });

  group('one bar shows, by the plan §8 order', () {
    test('deleted beats everything, its restore request first', () {
      expect(
        PublishBar.pick(BranchStatusKind.values),
        BranchStatusKind.restorePending,
      );
      expect(
        PublishBar.pick(
          BranchStatusKind.values.where(
            (k) =>
                k != BranchStatusKind.restorePending &&
                k != BranchStatusKind.restoreRejected,
          ),
        ),
        BranchStatusKind.deleted,
      );
    });

    test('an unfreeze request shows over plain frozen', () {
      expect(
        PublishBar.pick([
          BranchStatusKind.frozen,
          BranchStatusKind.unfreezePending,
        ]),
        BranchStatusKind.unfreezePending,
      );
    });

    test('frozen beats a pending deletion, which beats rejected', () {
      expect(
        PublishBar.pick([
          BranchStatusKind.rejected,
          BranchStatusKind.deletePending,
          BranchStatusKind.frozen,
        ]),
        BranchStatusKind.frozen,
      );
      expect(
        PublishBar.pick([
          BranchStatusKind.rejected,
          BranchStatusKind.deletePending,
        ]),
        BranchStatusKind.deletePending,
      );
    });

    test('unpublished changes never take the status slot', () {
      expect(PublishBar.pick([BranchStatusKind.changes]), isNull);
    });
  });
}
