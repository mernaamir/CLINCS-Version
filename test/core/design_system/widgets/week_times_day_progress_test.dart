import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/day_progress.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/week_times.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

import '../../../helpers/pump_app.dart';

const _base = [
  '٤:٠٠ مساءً',
  '٤:٣٠ مساءً',
  '٥:٠٠ مساءً',
  '٥:٣٠ مساءً',
  '٦:٠٠ مساءً',
  '٦:٣٠ مساءً',
  '٧:٠٠ مساءً',
  '٧:٣٠ مساءً',
];

void main() {
  setUpAll(initLocalizationForTests);

  group('WeekTimes', () {
    Widget week({
      List<WeekTimesDay>? days,
      void Function(int, bool)? onWorking,
      void Function(int, int)? onDelete,
      ValueChanged<int>? onAdd,
    }) => Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WeekTimes(
            days:
                days ??
                const [
                  WeekTimesDay(name: 'الأحد', times: _base, working: true),
                  WeekTimesDay(name: 'الاثنين', times: [], working: true),
                  WeekTimesDay(name: 'الجمعة', times: [], working: false),
                  WeekTimesDay(
                    name: 'السبت',
                    times: ['٤:٠٠ مساءً'],
                    working: true,
                  ),
                ],
            onWorkingChanged: onWorking ?? (_, _) {},
            onTimeTap: (_, _) {},
            onTimeDelete: onDelete ?? (_, _) {},
            onAdd: onAdd ?? (_) {},
          ),
        ],
      ),
    );

    testLayouts('a full week fits', (tester, l) async {
      await tester.pumpLocalized(
        week(),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('summaries follow the canvas counts', (tester) async {
      await tester.pumpLocalized(
        week(
          days: [
            for (final n in [0, 1, 2, 3, 10, 11])
              WeekTimesDay(
                name: 'يوم $n',
                times: List.filled(n, '٤:٠٠ مساءً'),
                working: true,
              ),
            const WeekTimesDay(name: 'الجمعة', times: [], working: false),
          ],
        ),
      );
      for (final text in [
        'ما في أوقات بهاليوم',
        'وقت واحد',
        'وقتين',
        '٣ أوقات',
        '١٠ أوقات',
        '١١ وقت',
        'ما يداوم',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('the switch, delete and add report their day', (tester) async {
      final calls = <String>[];
      await tester.pumpLocalized(
        week(
          onWorking: (d, v) => calls.add('working $d $v'),
          onDelete: (d, t) => calls.add('delete $d $t'),
          onAdd: (d) => calls.add('add $d'),
        ),
      );

      await tester.tap(find.bySemanticsLabel('يداوم الجمعة'));
      await tester.tap(find.bySemanticsLabel('حذف الوقت').last);
      await tester.tap(find.text('+ إضافة وقت').first);
      expect(calls, ['working 2 true', 'delete 3 0', 'add 0']);
    });

    testWidgets('a day off hides its times', (tester) async {
      await tester.pumpLocalized(
        week(
          days: const [
            WeekTimesDay(name: 'الجمعة', times: _base, working: false),
          ],
        ),
      );
      expect(find.text('٤:٠٠ مساءً'), findsNothing);
      expect(find.text('+ إضافة وقت'), findsNothing);
    });
  });

  group('DayProgress', () {
    Widget progress({
      int aD = 0,
      int aT = 2,
      int eD = 1,
      int eT = 3,
      VoidCallback? onContinue,
    }) => Padding(
      padding: const EdgeInsets.all(16),
      child: DayProgress(
        attendanceDone: aD,
        attendanceTotal: aT,
        emergencyDone: eD,
        emergencyTotal: eT,
        nextLine: 'الجاي ٧:٠٠ مساءً · مريض تجريبي ٤ · بعد ساعة و٤٥ دقيقة',
        onContinue: onContinue ?? () {},
      ),
    );

    Widget card({int aD = 0, int eD = 1, VoidCallback? onContinue}) => Scaffold(
      body: progress(aD: aD, eD: eD, onContinue: onContinue),
    );

    testLayouts('pending and complete fit', (tester, l) async {
      await tester.pumpLocalized(
        Scaffold(
          body: ListView(children: [progress(), progress(aD: 2, eD: 3)]),
        ),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('pending shows what is left, as drawn', (tester) async {
      var opened = 0;
      await tester.pumpLocalized(card(onContinue: () => opened++));
      await tester.pumpAndSettle();

      expect(find.text('باقي ٤ مهام'), findsOneWidget);
      expect(find.text('حضور موعدين وطلبين طوارئ تنتظرك.'), findsOneWidget);
      expect(find.bySemanticsLabel('خلصت ١ من ٥'), findsOneWidget);
      await tester.tap(find.text('كمّل'));
      expect(opened, 1);
    });

    testWidgets('one group left names only that group', (tester) async {
      await tester.pumpLocalized(card(aD: 2, eD: 2));
      await tester.pumpAndSettle();
      expect(find.text('باقي مهمة وحدة'), findsOneWidget);
      expect(find.text('طلب طوارئ تنتظرك.'), findsOneWidget);
    });

    testWidgets('completing floats +1, then the tick and the next line', (
      tester,
    ) async {
      await tester.pumpLocalized(card(aD: 2, eD: 2));
      await tester.pumpAndSettle();

      await tester.pumpLocalized(card(aD: 2, eD: 3));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('+١'), findsOneWidget);
      expect(find.text('خلّصت كل اللي فات وقته'), findsOneWidget);

      await tester.pump(AppMotion.completePulse);
      await tester.pumpAndSettle();
      expect(find.text('+١'), findsNothing);
      expect(find.text('كمّل'), findsNothing);
      expect(
        find.text('الجاي ٧:٠٠ مساءً · مريض تجريبي ٤ · بعد ساعة و٤٥ دقيقة'),
        findsOneWidget,
      );
    });

    testWidgets('reduced motion shows the change at once', (tester) async {
      Widget reduced(Widget child) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: child,
      );
      await tester.pumpLocalized(reduced(card(aD: 2, eD: 2)));
      await tester.pumpLocalized(reduced(card(aD: 2, eD: 3)));
      await tester.pump();
      expect(find.text('+١'), findsNothing);
      expect(find.text('خلّصت كل اللي فات وقته'), findsOneWidget);
    });

    testWidgets('English reads naturally', (tester) async {
      await tester.pumpLocalized(card(), locale: AppLocales.english);
      await tester.pumpAndSettle();
      expect(find.text('4 tasks left'), findsOneWidget);
      expect(
        find.text(
          '2 attendance checks and 2 emergency requests waiting for you.',
        ),
        findsOneWidget,
      );
    });
  });
}
