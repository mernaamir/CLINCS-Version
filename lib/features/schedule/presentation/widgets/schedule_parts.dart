import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';

/// «د. فهد الرشيدي» in the app language.
String doctorTitle(BuildContext context, Doctor doctor) => 'sched_doctor_name'
    .tr(namedArgs: {'name': doctor.name.of(context.locale.languageCode)});

String availableSlotLabel(BuildContext context, Slot slot) {
  final remaining = slot.remainingCapacity ?? 1;
  return remaining > 1
      ? 'sched_slot_remaining'.tr(
          namedArgs: {'count': AppFormat.of(context).number(remaining)},
        )
      : 'sched_slot_free'.tr();
}

/// «تقويم الأسنان، طب الأسنان التجميلي».
String doctorSpecialities(BuildContext context, Doctor doctor) => AppFormat.of(
  context,
).list(doctor.specialities.map((s) => s.name.of(context.locale.languageCode)));

/// Two letters for the doctor's circle: the first letter of the first two
/// words, «ال» skipped (canvas «ط١»).
String doctorInitials(Doctor doctor, String languageCode) {
  final words = doctor.name
      .of(languageCode)
      .split(' ')
      .where((w) => w.isNotEmpty);
  String first(String w) {
    final bare = w.startsWith(_article) && w.length > 2 ? w.substring(2) : w;
    return bare.characters.first.toUpperCase();
  }

  return words.take(2).map(first).join();
}

/// The Arabic article, from code points so no Arabic sits in source.
final _article = String.fromCharCodes(const [0x0627, 0x0644]);

/// Fourteen days from today, then «تاريخ ثاني» (canvas Schedule, R66).
/// Each day shows its free starts, «مليان» when none is left.
class DayStrip extends StatelessWidget {
  const DayStrip({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
    required this.onOtherDate,
    super.key,
  });

  final List<DoctorDay> days;
  final DateTime? selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onOtherDate;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final inStrip = days.any(
      (d) => selected != null && isSameDay(d.date, selected!),
    );
    return Semantics(
      container: true,
      label: 'sched_days_label'.tr(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.screenGutter,
                  end: AppSpacing.s8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s8,
                  children: [
                    for (final day in days)
                      _DayChip(
                        label: isSameDay(day.date, today)
                            ? 'sched_today'.tr()
                            : format.weekday(day.date),
                        number: format.number(day.date.day),
                        note: switch (day.kind) {
                          DayKind.working when !day.availabilityKnown => null,
                          DayKind.working when day.freeCount > 0 =>
                            'sched_free_count'.tr(
                              namedArgs: {
                                'count': format.number(day.freeCount),
                              },
                            ),
                          DayKind.working => 'sched_full'.tr(),
                          // ASSUMPTION(design): no word under a day the
                          // doctor does not work (STATUS D-029).
                          _ => null,
                        },
                        hasFree: day.freeCount > 0,
                        selected:
                            selected != null && isSameDay(day.date, selected!),
                        semantics: format.date(day.date, withWeekday: true),
                        onTap: () => onSelect(day.date),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenGutter,
              ),
              child: _OtherDate(
                picked: inStrip || selected == null
                    ? null
                    : format.date(selected!),
                onTap: onOtherDate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.number,
    required this.note,
    required this.hasFree,
    required this.selected,
    required this.semantics,
    required this.onTap,
  });

  final String label;
  final String number;
  final String? note;
  final bool hasFree;
  final bool selected;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final soft = selected ? colors.logoAccent : colors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: AppFormat.of(context).list([semantics, ?note]),
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.navy : context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s6,
                vertical: AppSpacing.s6,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: texts.micro.copyWith(
                      color: soft,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    number,
                    style: texts.title.copyWith(
                      color: selected ? context.scheme.onPrimary : colors.ink,
                      height: 1.2,
                    ),
                  ),
                  if (note != null)
                    Text(
                      note!,
                      style: texts.micro.copyWith(
                        color: selected
                            ? colors.logoAccent
                            : hasFree
                            ? colors.success
                            : colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «تاريخ ثاني», or the chosen date when it is past the strip.
class _OtherDate extends StatelessWidget {
  const _OtherDate({required this.picked, required this.onTap});

  final String? picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final on = picked != null;
    final ink = on ? context.scheme.onPrimary : context.scheme.primary;
    return Semantics(
      button: true,
      selected: on,
      label: on ? picked : 'sched_other_date_label'.tr(),
      excludeSemantics: true,
      child: CustomPaint(
        foregroundPainter: on ? null : _DashedBorder(colors.iconSoft),
        child: Material(
          color: on ? colors.navy : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 56, minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.s2,
                  children: [
                    Icon(AppIcons.date, size: 20, color: ink),
                    Text(
                      picked ?? 'sched_other_date'.tr(),
                      style: context.texts.micro.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(AppRadius.control),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// The chosen doctor with «تغيير» (canvas Schedule, R67).
class DoctorCard extends StatelessWidget {
  const DoctorCard({required this.doctor, required this.onChange, super.key});

  final Doctor doctor;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Semantics(
      button: true,
      label: AppFormat.of(context).list([
        '${'sched_doctor'.tr()}: ${doctorTitle(context, doctor)}',
        doctorSpecialities(context, doctor),
      ]),
      hint: 'sched_change'.tr(),
      excludeSemantics: true,
      child: Material(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: onChange,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                DoctorAvatar(doctor: doctor),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'sched_doctor'.tr(),
                        style: texts.label.copyWith(
                          color: colors.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        doctorTitle(context, doctor),
                        style: texts.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        doctorSpecialities(context, doctor),
                        style: texts.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  'sched_change'.tr(),
                  style: texts.caption.copyWith(
                    color: context.scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The doctor's initials in a soft blue circle.
class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar({required this.doctor, super.key});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        doctorInitials(doctor, context.locale.languageCode),
        style: context.texts.bodyLarge.copyWith(
          color: context.colors.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

/// The chosen day's starts in three columns, then the colour key
/// (canvas Schedule, R68). Each tile has a word, never colour alone.
class SlotGrid extends StatelessWidget {
  const SlotGrid({required this.slots, required this.onTap, super.key});

  final List<Slot> slots;
  final ValueChanged<Slot> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.s8;
      final width = (constraints.maxWidth - gap * 2) / 3;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final slot in slots)
            SizedBox(
              width: width,
              child: SlotTile(slot: slot, onTap: () => onTap(slot)),
            ),
        ],
      );
    },
  );
}

/// One start with its booking or availability.
class SlotTile extends StatelessWidget {
  const SlotTile({required this.slot, required this.onTap, super.key});

  final Slot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = AppFormat.of(context);
    final (fill, ink, word) = switch (slot.kind) {
      SlotKind.free => (
        context.scheme.surface,
        colors.success,
        availableSlotLabel(context, slot),
      ),
      SlotKind.past => (
        colors.neutralSoft,
        colors.disabled,
        'sched_slot_past'.tr(),
      ),
      SlotKind.app || SlotKind.booked => (
        colors.primarySoft,
        context.scheme.primary,
        slot.appointment!.patientName,
      ),
      SlotKind.phone => (
        colors.phoneSoft,
        colors.phone,
        slot.appointment!.patientName,
      ),
      SlotKind.closed => (
        colors.neutralSoft,
        colors.muted,
        'sched_slot_closed'.tr(),
      ),
      SlotKind.unverified => (
        colors.neutralSoft,
        colors.muted,
        'sched_slot_unverified'.tr(),
      ),
    };
    final kindWord = switch (slot.kind) {
      SlotKind.app => 'sched_slot_app'.tr(),
      SlotKind.phone => 'sched_slot_phone'.tr(),
      SlotKind.booked => 'sched_slot_booked'.tr(),
      _ => word,
    };
    final past = slot.kind == SlotKind.past;
    final interactive = !past;
    final tile = Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s6,
      ),
      decoration: BoxDecoration(
        // A closed tile's fill comes with its stripes.
        color: slot.kind == SlotKind.closed ? null : fill,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: slot.kind == SlotKind.free
            ? Border.all(color: colors.successPulse, width: 1.5)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            format.clock(slot.at),
            style: context.texts.body.copyWith(
              color: past ? colors.disabled : colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            word,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.micro.copyWith(
              color: ink,
              fontWeight: slot.kind == SlotKind.free
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: interactive,
      enabled: interactive,
      label: 'sched_slot_label'.tr(
        namedArgs: {
          'time': format.time(slot.at),
          'state': slot.appointment == null
              ? kindWord
              : format.list([kindWord, word]),
        },
      ),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: interactive ? onTap : null,
          child: slot.kind == SlotKind.closed
              ? CustomPaint(
                  painter: Stripes(colors.track, colors.neutralSoft),
                  child: tile,
                )
              : tile,
        ),
      ),
    );
  }
}

/// Diagonal stripes for a closed start, inside its rounded tile.
class Stripes extends CustomPainter {
  const Stripes(this.color, this.background);

  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.shortestSide < 20 ? 3 : AppRadius.control),
        ),
      );
    canvas.drawColor(background, BlendMode.src);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6;
    for (var x = -size.height; x < size.width + size.height; x += 12) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(Stripes old) =>
      old.color != color || old.background != background;
}

/// The colour key under the starts (R68; SRS names).
class SlotLegend extends StatelessWidget {
  const SlotLegend({this.availabilityKnown = true, super.key});

  final bool availabilityKnown;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget item(
      String label, {
      Color? fill,
      Color? edge,
      bool striped = false,
    }) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        CustomPaint(
          painter: striped ? Stripes(colors.track, colors.neutralSoft) : null,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: striped ? null : fill,
              borderRadius: BorderRadius.circular(3),
              border: edge == null ? null : Border.all(color: edge, width: 1.5),
            ),
          ),
        ),
        Text(
          label,
          style: context.texts.micro.copyWith(
            color: colors.muted,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.only(top: AppSpacing.s10),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.neutralSoft)),
        ),
        child: Wrap(
          spacing: AppSpacing.s14,
          runSpacing: AppSpacing.s6,
          children: [
            if (availabilityKnown) ...[
              item('sched_legend_free'.tr(), edge: colors.successPulse),
              item('sched_slot_app'.tr(), fill: colors.primarySoft),
              item('sched_slot_phone'.tr(), fill: colors.phoneSoft),
              item('sched_slot_closed'.tr(), striped: true),
            ] else
              item('sched_slot_booked'.tr(), fill: colors.primarySoft),
            item('sched_slot_past'.tr(), fill: colors.neutralSoft),
          ],
        ),
      ),
    );
  }
}
