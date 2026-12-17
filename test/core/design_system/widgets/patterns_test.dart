import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/acknowledgement_check.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/appointment_row.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/confirm_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(initLocalizationForTests);

  Widget scroll(List<Widget> children) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final child in children)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
      ],
    ),
  );

  group('AppButton', () {
    testLayouts('every variant fits a long label', (tester, l) async {
      await tester.pumpLocalized(
        scroll([
          for (final variant in AppButtonVariant.values)
            for (final size in AppButtonSize.values)
              AppButton(
                label: 'إلغاء كل المواعيد القادمة لهذا الطبيب',
                variant: variant,
                size: size,
                icon: size == AppButtonSize.small ? AppIcons.add : null,
                onPressed: () {},
              ),
          AppButton(
            label: 'أرسل طلب الحذف',
            disabledReason: 'زر الإرسال يشتغل بعد ما تأشّر على الإقرار.',
            onPressed: () {},
          ),
        ]),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a disabled button stays tappable and explains why', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpLocalized(
        scroll([
          AppButton(
            label: 'أرسل طلب الحذف',
            disabledReason: 'زر الإرسال يشتغل بعد ما تأشّر على الإقرار.',
            onPressed: () => pressed++,
          ),
        ]),
      );

      expect(
        find.text('زر الإرسال يشتغل بعد ما تأشّر على الإقرار.'),
        findsOneWidget,
      );
      final button = tester.widget<TextButton>(find.byType(TextButton));
      expect(button.onPressed, isNotNull);
      await tester.tap(find.text('أرسل طلب الحذف'));
      expect(pressed, 0);
    });

    testWidgets('small buttons still have a 44 tap area (plan §11)', (
      tester,
    ) async {
      await tester.pumpLocalized(
        scroll([
          AppButton(
            label: 'تعديل',
            size: AppButtonSize.small,
            expand: false,
            onPressed: () {},
          ),
        ]),
      );
      final size = tester.getSize(find.byType(TextButton));
      expect(size.height, greaterThanOrEqualTo(44));
    });
  });

  group('AppTextField', () {
    testLayouts('labels, hint and error fit', (tester, l) async {
      await tester.pumpLocalized(
        scroll(const [
          AppTextField(label: 'الاسم بالعربي', required: true),
          AppTextField(label: 'رقم الترخيص', optional: true, hint: 'مثال'),
          AppTextField(
            label: 'الاسم بالإنجليزي',
            errorText: 'اكتب الاسم بالإنجليزي، أو احذف هالشهادة.',
          ),
          AppTextField(label: 'كلمة المرور', password: true),
          AppTextField(label: 'ملاحظات', maxLines: 4),
        ]),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('every password field can show its text (N-06)', (
      tester,
    ) async {
      await tester.pumpLocalized(
        scroll(const [AppTextField(label: 'كلمة المرور', password: true)]),
      );

      bool obscured() =>
          tester.widget<EditableText>(find.byType(EditableText)).obscureText;
      expect(obscured(), isTrue);
      await tester.tap(find.bySemanticsLabel('إظهار كلمة المرور'));
      await tester.pump();
      expect(obscured(), isFalse);
    });

    testWidgets('an error names the problem under the field', (tester) async {
      await tester.pumpLocalized(
        scroll(const [
          AppTextField(
            label: 'الإيميل',
            errorText: 'اكتب الإيميل',
            hint: 'hint',
          ),
        ]),
      );
      expect(find.text('اكتب الإيميل'), findsOneWidget);
      expect(find.text('hint'), findsNothing);
      expect(find.byIcon(AppIcons.alert), findsOneWidget);
    });
  });

  testWidgets('SegmentedControl reports the tapped option', (tester) async {
    String? picked;
    await tester.pumpLocalized(
      scroll([
        SegmentedControl<String>(
          semanticLabel: 'المدة',
          options: const [('one', 'يوم واحد'), ('range', 'من – إلى')],
          selected: 'one',
          onChanged: (v) => picked = v,
        ),
      ]),
    );
    await tester.tap(find.text('من – إلى'));
    expect(picked, 'range');
  });

  testLayouts('appointment rows, badges, empty and loading fit', (
    tester,
    l,
  ) async {
    await tester.pumpLocalized(
      scroll([
        GroupedCard(
          children: [
            AppointmentRow(
              time: '١٢:٣٠',
              period: 'مساءً',
              name: 'مريض تجريبي باسم طويل جدًا للتجربة',
              detail: 'د. طبيب تجريبي ١، تقويم الأسنان وزراعة الأسنان',
              note: 'حجز بالتلفون',
              noteIsPhone: true,
              statusLabel: 'بانتظار موافقة الإدارة',
              statusTone: StatusTone.warning,
              semanticLabel: '١٢:٣٠ مساءً، مريض تجريبي',
              actions: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'تم الحضور',
                      size: AppButtonSize.small,
                      onPressed: () {},
                    ),
                  ),
                  Expanded(
                    child: AppButton(
                      label: 'لم يتم الحضور',
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.neutral,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            for (final tone in StatusTone.values)
              AppointmentRow(
                time: '٥:٣٠',
                period: 'مساءً',
                name: 'مريض',
                detail: 'د. طبيب',
                statusLabel: tone.name,
                statusTone: tone,
                semanticLabel: tone.name,
              ),
          ],
        ),
        EmptyState(
          icon: AppIcons.date,
          title: 'ما في مواعيد اليوم',
          message: 'أي حجز جديد من برنامج المرضى أو بالتلفون يطلع هني على طول.',
          actionLabel: 'افتح الجدول',
          onAction: () {},
        ),
        const SkeletonList(rows: 2),
      ]),
      locale: l.locale,
      size: l.size,
      textScale: l.textScale,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading is announced once', (tester) async {
    await tester.pumpLocalized(scroll(const [SkeletonList()]));
    expect(find.bySemanticsLabel('جاري التحميل'), findsOneWidget);
  });

  group('confirm sheet', () {
    Future<Future<bool>> open(
      WidgetTester tester, {
      String? acknowledgement,
    }) async {
      late Future<bool> result;
      await tester.pumpLocalized(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => result = showConfirmSheet(
                  context: context,
                  title: 'حذف «فرع حولي»؟',
                  consequences: const ['ما في حجز جديد.', 'المواعيد تكمل.'],
                  confirmLabel: 'أرسل طلب الحذف',
                  acknowledgement: acknowledgement,
                  acknowledgementHint: acknowledgement == null
                      ? null
                      : 'زر الإرسال يشتغل بعد ما تأشّر على الإقرار.',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('only its buttons close it', (tester) async {
      final result = await open(tester);

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('حذف «فرع حولي»؟'), findsOneWidget);

      await tester.tap(find.text('تراجع'));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });

    testWidgets('the action waits for the acknowledgement', (tester) async {
      final result = await open(
        tester,
        acknowledgement: 'فاهم إن حساب العيادة كله بينحذف',
      );

      await tester.tap(find.text('أرسل طلب الحذف'));
      await tester.pumpAndSettle();
      expect(find.text('حذف «فرع حولي»؟'), findsOneWidget);

      await tester.tap(find.text('فاهم إن حساب العيادة كله بينحذف'));
      await tester.pump();
      await tester.tap(find.text('أرسل طلب الحذف'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });
  });

  testWidgets('AcknowledgementCheck toggles on the whole row', (tester) async {
    var checked = false;
    await tester.pumpLocalized(
      StatefulBuilder(
        builder: (context, setState) => scroll([
          AcknowledgementCheck(
            label: 'فاهم إن حساب العيادة كله بينحذف',
            checked: checked,
            onChanged: (v) => setState(() => checked = v),
          ),
        ]),
      ),
    );
    await tester.tap(find.text('فاهم إن حساب العيادة كله بينحذف'));
    await tester.pump();
    expect(checked, isTrue);
  });

  testWidgets('a toast offers Undo and leaves after 4 seconds', (tester) async {
    var undone = 0;
    await tester.pumpLocalized(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => AppToast.show(
                context,
                message: 'Attendance marked',
                onUndo: () => undone++,
              ),
              child: const Text('act'),
            ),
          ),
        ),
      ),
      locale: AppLocales.english,
    );

    await tester.tap(find.text('act'));
    await tester.pumpAndSettle();
    expect(find.text('Attendance marked'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    expect(undone, 1);

    await tester.tap(find.text('act'));
    await tester.pumpAndSettle();
    await tester.pump(AppToast.visibleFor);
    await tester.pumpAndSettle();
    expect(find.text('Attendance marked'), findsNothing);
  });
}
