import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/all_appointments_parts.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

/// One day for every doctor (canvas AllAppointments, R12): the time column
/// stays in view while the doctors scroll sideways.
///
/// Both halves draw the same row heights, worked out from the text scale,
/// so a row lines up across them.
class TimetableView extends StatelessWidget {
  const TimetableView({
    required this.doctors,
    required this.rows,
    required this.bookingsOf,
    super.key,
  });

  final List<Doctor> doctors;
  final List<TimetableRow> rows;

  /// Appointments the shown doctors hold at a row.
  final int Function(TimetableRow row) bookingsOf;

  static const _timeWidth = 66.0;
  static const _cellWidth = 148.0;
  static const _rowBase = 72.0;
  static const _extraSlot = 64.0;
  static const _headerBase = 56.0;
  static const _cancelledLine = 18.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final header = _headerBase * scale;
    double heightOf(TimetableRow row) {
      final extra = doctors.fold(0.0, (height, doctor) {
        final cell = row.cells[doctor.id];
        if (cell == null) return height;
        final slots = cell.slots.length;
        final content =
            (slots > 1 ? (slots - 1) * _extraSlot : 0.0) +
            cell.cancelled.length * _cancelledLine;
        return content > height ? content : height;
      });
      return (_rowBase + extra) * scale;
    }

    final format = AppFormat.of(context);
    return Semantics(
      container: true,
      label: 'all_table_label'.tr(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _timeWidth,
                child: Column(
                  children: [
                    SizedBox(height: header),
                    for (final row in rows)
                      _TimeCell(
                        row: row,
                        bookings: bookingsOf(row),
                        height: heightOf(row),
                        format: format,
                      ),
                  ],
                ),
              ),
              VerticalDivider(width: 1, color: colors.neutralSoft),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final doctor in doctors)
                        SizedBox(
                          width: _cellWidth,
                          child: Column(
                            children: [
                              _DoctorHead(doctor: doctor, height: header),
                              for (final row in rows)
                                _Cell(
                                  cell: row.cells[doctor.id],
                                  height: heightOf(row),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeCell extends StatelessWidget {
  const _TimeCell({
    required this.row,
    required this.bookings,
    required this.height,
    required this.format,
  });

  final TimetableRow row;
  final int bookings;
  final double height;
  final AppFormat format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.neutralSoft)),
      ),
      child: Semantics(
        label: format.time(row.at),
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                format.clock(row.at),
                style: texts.body.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                format.period(row.at),
                style: texts.micro.copyWith(color: colors.muted),
              ),
              if (bookings > 0)
                // One line, shrunk to the column when a language needs more.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'all_row_bookings'.plural(
                      bookings,
                      args: [format.number(bookings)],
                    ),
                    maxLines: 1,
                    softWrap: false,
                    style: texts.micro.copyWith(color: colors.muted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoctorHead extends StatelessWidget {
  const _DoctorHead({required this.doctor, required this.height});

  final Doctor doctor;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            doctorTitle(context, doctor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.body.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            doctorSpecialities(context, doctor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.micro.copyWith(color: context.colors.muted),
          ),
        ],
      ),
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({required this.cell, required this.height});

  final TimetableCell? cell;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final slots = cell?.slots ?? const <Slot>[];
    final cancelled = cell?.cancelled ?? const [];
    return Container(
      height: height,
      padding: const EdgeInsets.all(AppSpacing.s6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.neutralSoft)),
      ),
      child: Column(
        children: [
          if (slots.isEmpty)
            Expanded(
              child: Center(
                child: Semantics(
                  label: 'all_legend_no_time'.tr(),
                  child: ExcludeSemantics(
                    child: Text(
                      '—',
                      style: texts.body.copyWith(color: colors.muted),
                    ),
                  ),
                ),
              ),
            )
          else
            for (final (index, slot) in slots.indexed)
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: index == 0 ? 0 : AppSpacing.s6,
                  ),
                  child: _StartCell(slot: slot),
                ),
              ),
          for (final a in cancelled)
            Semantics(
              label: 'all_cancelled_cell'.tr(
                namedArgs: {'name': a.patientName},
              ),
              excludeSemantics: true,
              child: Text(
                'all_cancelled_cell'.tr(namedArgs: {'name': a.patientName}),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: texts.micro.copyWith(
                  color: colors.danger,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: colors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StartCell extends StatelessWidget {
  const _StartCell({required this.slot});

  final Slot slot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final appointment = slot.appointment;
    return switch (slot.kind) {
      SlotKind.free => CustomPaint(
        foregroundPainter: DashedBox(context.scheme.primary),
        child: Center(
          child: Text(
            availableSlotLabel(context, slot),
            style: texts.caption.copyWith(color: context.scheme.primary),
          ),
        ),
      ),
      SlotKind.closed => CustomPaint(
        painter: Stripes(colors.track, colors.neutralSoft),
        child: Center(
          child: Text(
            'sched_slot_closed'.tr(),
            style: texts.caption.copyWith(color: colors.muted),
          ),
        ),
      ),
      SlotKind.past || SlotKind.unverified => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.neutralSoft,
          borderRadius: BorderRadius.circular(AppRadius.badge),
        ),
        child: Center(
          child: Text(
            (slot.kind == SlotKind.past
                    ? 'sched_slot_past'
                    : 'sched_slot_unverified')
                .tr(),
            style: texts.caption.copyWith(color: colors.muted),
          ),
        ),
      ),
      SlotKind.app ||
      SlotKind.phone ||
      SlotKind.booked when appointment != null => () {
        final look = appointmentLook(appointment);
        final (fill, ink) = look.tone.colors(colors);
        return Semantics(
          label: '${appointment.patientName}, ${look.label}',
          excludeSemantics: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(AppRadius.badge),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s8,
                vertical: AppSpacing.s6,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment.patientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: texts.caption.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    look.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: texts.micro.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        );
      }(),
      _ => const SizedBox.shrink(),
    };
  }
}
