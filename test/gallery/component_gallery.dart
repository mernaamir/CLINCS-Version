import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/acknowledgement_check.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/appointment_row.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/auth_top.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/confirm_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/day_progress.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/publish_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/week_times.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

/// Debug-only catalogue of every design-system component in its states
/// (phase 1b). Run it with `flutter run -t test/gallery/main_gallery.dart`; the
/// golden tests draw the same sections. Sample data is mock data written
/// to read like real data, never «تجريبي» (owner, 2026-12-06).
@immutable
class GallerySection {
  const GallerySection(this.name, this.build);

  /// File-safe name, also the section heading.
  final String name;
  final List<Widget> Function(BuildContext context) build;
}

/// Dummy sample text in the interface language.
String _s(BuildContext context, String ar, String en) =>
    context.locale.languageCode == 'ar' ? ar : en;

void _noop() {}

final gallerySections = <GallerySection>[
  GallerySection(
    'headers',
    (c) => [
      _OnPrimary(
        child: AppHeader(
          branchName: _s(
            c,
            'عيادة النور للأسنان – حولي',
            'Al Noor Dental – Hawalli',
          ),
          dateLabel: _s(c, 'الأحد ١ نوفمبر', 'Sunday 1 November'),
          unreadCount: 3,
          onBranchTap: _noop,
          onNotificationsTap: _noop,
        ),
      ),
      _OnPrimary(
        child: NestedHeader(
          title: _s(c, 'تعديل الطبيب', 'Edit doctor'),
          subtitle: _s(c, 'د. سارة العنزي', 'Dr Sarah Al-Enezi'),
          onBack: _noop,
        ),
      ),
      _OnPrimary(
        child: AuthTop(
          languageCode: c.locale.languageCode,
          onLanguageChanged: (_) {},
          onBack: _noop,
        ),
      ),
      AppTabBar(
        semanticLabel: 'tabs',
        currentIndex: 0,
        onSelect: (_) {},
        items: [
          AppTabItem(label: 'shell_tab_today'.tr(), icon: AppIcons.tabToday),
          AppTabItem(
            label: 'shell_tab_schedule'.tr(),
            icon: AppIcons.tabSchedule,
          ),
          AppTabItem(
            label: 'shell_tab_emergency'.tr(),
            icon: AppIcons.tabEmergency,
            count: 2,
          ),
          AppTabItem(label: 'shell_tab_more'.tr(), icon: AppIcons.tabMore),
        ],
      ),
    ],
  ),
  GallerySection(
    'buttons',
    (c) => [
      for (final variant in AppButtonVariant.values)
        AppButton(
          label: '${variant.name} · ${_s(c, 'حفظ', 'Save')}',
          variant: variant,
          onPressed: _noop,
        ),
      Row(
        spacing: AppSpacing.s8,
        children: [
          for (final size in AppButtonSize.values)
            Expanded(
              child: AppButton(
                label: size.name,
                size: size,
                icon: size == AppButtonSize.small ? AppIcons.add : null,
                onPressed: _noop,
              ),
            ),
        ],
      ),
      AppButton(
        label: _s(c, 'أرسل الطلب', 'Send request'),
        disabledReason: _s(
          c,
          'الزر يشتغل بعد ما تأشّر على الإقرار.',
          'The button works once you tick the box.',
        ),
        onPressed: _noop,
      ),
    ],
  ),
  GallerySection(
    'fields',
    (c) => [
      AppTextField(label: _s(c, 'الاسم', 'Name'), required: true),
      AppTextField(
        label: _s(c, 'ملاحظة', 'Note'),
        optional: true,
        hint: _s(c, 'مثال', 'Example'),
      ),
      AppTextField(
        label: _s(c, 'الإيميل', 'Email'),
        errorText: _s(c, 'اكتب الإيميل', 'Enter the email'),
      ),
      AppTextField(label: _s(c, 'كلمة المرور', 'Password'), password: true),
      SegmentedControl<int>(
        semanticLabel: 'segments',
        options: [
          (0, _s(c, 'يوم واحد', 'One day')),
          (1, _s(c, 'فترة', 'Range')),
        ],
        selected: 0,
        onChanged: (_) {},
      ),
      AcknowledgementCheck(
        label: _s(c, 'فاهم اللي بيصير', 'I understand what happens'),
        checked: true,
        onChanged: (_) {},
      ),
      AcknowledgementCheck(
        label: _s(c, 'فاهم اللي بيصير', 'I understand what happens'),
        checked: false,
        destructive: false,
        onChanged: (_) {},
      ),
    ],
  ),
  GallerySection(
    'lists',
    (c) => [
      Wrap(
        spacing: AppSpacing.s6,
        runSpacing: AppSpacing.s6,
        children: [
          for (final tone in StatusTone.values)
            StatusBadge(label: tone.name, tone: tone),
        ],
      ),
      GroupedCard(
        children: [
          AppointmentRow(
            time: _s(c, '٤:٣٠', '4:30'),
            period: _s(c, 'مساءً', 'pm'),
            name: _s(c, 'محمد الكندري', 'Mohammed Al-Kandari'),
            detail: _s(c, 'د. سارة العنزي', 'Dr Sarah Al-Enezi'),
            statusLabel: _s(c, 'مؤكد', 'Confirmed'),
            statusTone: StatusTone.info,
            semanticLabel: 'row',
            actions: Row(
              spacing: AppSpacing.s8,
              children: [
                Expanded(
                  child: AppButton(
                    label: _s(c, 'حضر', 'Attended'),
                    size: AppButtonSize.small,
                    onPressed: _noop,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: _s(c, 'ما حضر', 'No-show'),
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.neutral,
                    onPressed: _noop,
                  ),
                ),
              ],
            ),
          ),
          AppointmentRow(
            time: _s(c, '٥:٠٠', '5:00'),
            period: _s(c, 'مساءً', 'pm'),
            name: _s(c, 'نورة العجمي', 'Noura Al-Ajmi'),
            detail: _s(c, 'د. فهد الرشيدي', 'Dr Fahad Al-Rashidi'),
            note: _s(c, 'حجز بالتلفون', 'Phone booking'),
            noteIsPhone: true,
            statusLabel: _s(c, 'حضر', 'Attended'),
            statusTone: StatusTone.success,
            semanticLabel: 'row',
          ),
        ],
      ),
      const SkeletonList(rows: 2),
      EmptyState(
        icon: AppIcons.date,
        title: _s(c, 'ما في مواعيد اليوم', 'No appointments today'),
        message: _s(
          c,
          'أي حجز جديد من برنامج المرضى أو بالتلفون يطلع هني على طول.',
          'New bookings from the patient app or by phone show here straight away.',
        ),
        actionLabel: _s(c, 'افتح الجدول', 'Open schedule'),
        onAction: _noop,
      ),
    ],
  ),
  GallerySection(
    'sheets',
    (c) => [
      _SheetFrame(
        child: AppSheetBody(
          title: _s(c, 'إضافة وقت', 'Add time'),
          subtitle: _s(
            c,
            'د. سارة العنزي · الأحد',
            'Dr Sarah Al-Enezi · Sunday',
          ),
          child: AppButton(label: _s(c, 'حفظ', 'Save'), onPressed: _noop),
        ),
      ),
      _SheetFrame(
        child: AppSheetBody(
          title: _s(c, 'حذف «فرع حولي»؟', 'Delete "Hawalli branch"?'),
          showClose: false,
          alert: true,
          child: ConfirmSheetContent(
            consequences: [
              _s(c, 'ما في حجز جديد.', 'No new bookings.'),
              _s(c, 'المواعيد تكمل.', 'Existing appointments go ahead.'),
            ],
            confirmLabel: _s(c, 'أرسل الطلب', 'Send request'),
            warning: _s(c, 'هالخطوة ما ترجع.', 'This step cannot be undone.'),
            acknowledgement: _s(c, 'فاهم اللي بيصير', 'I understand'),
            acknowledgementHint: _s(
              c,
              'الزر يشتغل بعد ما تأشّر.',
              'The button works once you tick.',
            ),
          ),
        ),
      ),
    ],
  ),
  GallerySection(
    'publish_bar',
    (c) => [
      for (final kind in BranchStatusKind.values)
        PublishBar(kind: kind, daysLeft: _s(c, '٤٤٢', '442'), onAction: _noop),
    ],
  ),
  GallerySection(
    'week_times',
    (c) => [
      _Card(
        child: WeekTimes(
          days: [
            WeekTimesDay(
              name: _s(c, 'الأحد', 'Sunday'),
              times: [
                for (final t in ['4:00', '4:30', '5:00', '5:30'])
                  _s(c, '${_arabicDigits(t)} مساءً', '$t pm'),
              ],
              working: true,
            ),
            WeekTimesDay(
              name: _s(c, 'الاثنين', 'Monday'),
              times: const [],
              working: true,
            ),
            WeekTimesDay(
              name: _s(c, 'الجمعة', 'Friday'),
              times: const [],
              working: false,
            ),
          ],
          onWorkingChanged: (_, _) {},
          onTimeTap: (_, _) {},
          onTimeDelete: (_, _) {},
          onAdd: (_) {},
        ),
      ),
    ],
  ),
  GallerySection(
    'day_progress',
    (c) => [
      const DayProgress(
        attendanceDone: 0,
        attendanceTotal: 2,
        emergencyDone: 1,
        emergencyTotal: 3,
        onContinue: _noop,
      ),
      DayProgress(
        attendanceDone: 2,
        attendanceTotal: 2,
        emergencyDone: 3,
        emergencyTotal: 3,
        nextLine: _s(
          c,
          'الجاي ٧:٠٠ مساءً · ريم الشمري',
          'Next 7:00 pm · Reem Al-Shammari',
        ),
        onContinue: _noop,
      ),
    ],
  ),
];

String _arabicDigits(String s) => s.replaceAllMapped(
  RegExp('[0-9]'),
  (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)),
);

/// Headers sit on the primary colour (HeaderLayout, auth screens).
class _OnPrimary extends StatelessWidget {
  const _OnPrimary({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.scheme.primary, child: child);
}

/// A sheet drawn in place, with its top corners, for the catalogue.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.scheme.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    child: child,
  );
}

/// White card the editor sits on in DoctorForm and Times.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: child,
    ),
  );
}

/// One section's components in a column, as the goldens draw them.
class GallerySectionView extends StatelessWidget {
  const GallerySectionView({required this.section, super.key});

  final GallerySection section;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: section.build(context),
  );
}

/// The catalogue page: every section, with a language switch.
class ComponentGalleryPage extends StatelessWidget {
  const ComponentGalleryPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Component gallery'),
      actions: [
        TextButton(
          onPressed: () => context.setLocale(
            context.locale == AppLocales.arabic
                ? AppLocales.english
                : AppLocales.arabic,
          ),
          child: Text(context.locale.languageCode.toUpperCase()),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.screenGutter),
      children: [
        for (final section in gallerySections) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              top: AppSpacing.sectionGap,
              bottom: AppSpacing.s8,
            ),
            child: Text(section.name, style: context.texts.headline),
          ),
          GallerySectionView(section: section),
        ],
      ],
    ),
  );
}
