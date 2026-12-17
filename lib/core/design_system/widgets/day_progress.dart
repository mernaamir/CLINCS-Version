import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';

/// The day's progress card on Today (canvas DayProgress): a ring with
/// done/total, what is left, and "Continue" to the first remaining task.
///
/// Each completion floats a "+1" over the ring; finishing the last task
/// turns the ring green, draws a tick and pulses once. Nothing moves on
/// its own: the ring only animates when a count changes, and reduced
/// motion shows every change at once.
class DayProgress extends StatefulWidget {
  const DayProgress({
    required this.attendanceDone,
    required this.attendanceTotal,
    required this.emergencyDone,
    required this.emergencyTotal,
    required this.onContinue,
    this.nextLine,
    super.key,
  }) : assert(
         attendanceTotal + emergencyTotal > 0,
         'Today hides the card when there is nothing to do',
       );

  final int attendanceDone;
  final int attendanceTotal;
  final int emergencyDone;
  final int emergencyTotal;

  /// Opens the first remaining task.
  final VoidCallback onContinue;

  /// The next appointment line, shown once everything due is done
  /// ("الجاي ٧:٠٠ مساءً · ريم الشمري · بعد ساعة و٤٥ دقيقة"). Today
  /// composes it.
  final String? nextLine;

  int get done => attendanceDone + emergencyDone;
  int get total => attendanceTotal + emergencyTotal;
  bool get complete => done >= total;

  @override
  State<DayProgress> createState() => _DayProgressState();
}

class _DayProgressState extends State<DayProgress>
    with TickerProviderStateMixin {
  late final _entry = AnimationController(
    vsync: this,
    duration: AppMotion.cardIn,
  );
  late final _bump = AnimationController(
    vsync: this,
    duration: AppMotion.plusOne,
  );
  late final _tick = AnimationController(
    vsync: this,
    duration: AppMotion.completeCheckDelay + AppMotion.completeCheck,
    value: widget.complete ? 1 : 0,
  );
  late final _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.completePulse,
  );
  var _entered = false;

  bool get _reduced => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entered) return;
    _entered = true;
    if (_reduced) {
      _entry.value = 1;
    } else {
      _entry.forward();
    }
  }

  @override
  void didUpdateWidget(DayProgress old) {
    super.didUpdateWidget(old);
    final w = widget;
    if (!w.complete) {
      _tick.value = 0;
    } else if (!old.complete) {
      if (_reduced) {
        _tick.value = 1;
      } else {
        _tick.forward(from: 0);
        _pulse.forward(from: 0);
      }
    }
    if (w.done > old.done && !_reduced) _bump.forward(from: 0);
  }

  @override
  void dispose() {
    _entry.dispose();
    _bump.dispose();
    _tick.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return AnimatedBuilder(
      animation: _entry,
      builder: (context, child) {
        final t = AppMotion.emphasizedDecelerate.transform(_entry.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, AppMotion.cardInOffset * (1 - t)),
            child: child,
          ),
        );
      },
      child: Semantics(
        container: true,
        label: 'day_progress_label'.tr(),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s14,
          ),
          decoration: BoxDecoration(
            color: context.scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            spacing: AppSpacing.s14,
            children: [
              _Ring(
                done: w.done,
                total: w.total,
                tick: _tick,
                pulse: _pulse,
                bump: _bump,
              ),
              Expanded(child: _Texts(progress: w)),
              if (!w.complete)
                AppButton(
                  label: 'day_progress_continue'.tr(),
                  onPressed: w.onContinue,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.medium,
                  expand: false,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts({required this.progress});

  final DayProgress progress;

  String _waiting(AppFormat format) {
    final p = progress;
    final attendanceLeft = p.attendanceTotal - p.attendanceDone;
    final emergencyLeft = p.emergencyTotal - p.emergencyDone;
    final parts = [
      if (attendanceLeft > 0)
        'day_progress_attendance_part'.plural(
          attendanceLeft,
          args: [format.number(attendanceLeft)],
        ),
      if (emergencyLeft > 0)
        'day_progress_emergency_part'.plural(
          emergencyLeft,
          args: [format.number(emergencyLeft)],
        ),
    ];
    final tasks = parts.length == 2
        ? 'day_progress_and'.tr(
            namedArgs: {'first': parts[0], 'second': parts[1]},
          )
        : parts.single;
    return 'day_progress_waiting'.tr(namedArgs: {'tasks': tasks});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final p = progress;
    final left = p.total - p.done;
    final subtitle = p.complete ? p.nextLine : _waiting(format);

    TextSpan count(String label, int done, int total) => TextSpan(
      children: [
        TextSpan(text: '$label '),
        TextSpan(
          text: '${format.number(done)}/${format.number(total)}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: done >= total ? colors.success : colors.ink,
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s2,
      children: [
        // ASSUMPTION(design): canvas 15.5 snaps to bodyLarge (15).
        AnimatedDefaultTextStyle(
          duration: AppMotion.of(context, AppMotion.completeColor),
          curve: AppMotion.emphasizedDecelerate,
          style: texts.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: p.complete ? colors.success : colors.navy,
          ),
          child: Text(
            p.complete
                ? 'day_progress_all_done'.tr()
                : 'day_progress_left'.plural(left, args: [format.number(left)]),
          ),
        ),
        if (subtitle != null)
          Text(subtitle, style: texts.caption.copyWith(color: colors.inkSoft)),
        if (!p.complete)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.s2),
            child: Wrap(
              spacing: AppSpacing.s10,
              children: [
                for (final span in [
                  count(
                    'day_progress_attendance'.tr(),
                    p.attendanceDone,
                    p.attendanceTotal,
                  ),
                  count(
                    'day_progress_emergency'.tr(),
                    p.emergencyDone,
                    p.emergencyTotal,
                  ),
                ])
                  Text.rich(
                    span,
                    style: texts.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

const _ringSize = 64.0;

/// The tick waits [AppMotion.completeCheckDelay], then draws.
final _tickCurve = Interval(
  AppMotion.completeCheckDelay.inMilliseconds /
      (AppMotion.completeCheckDelay + AppMotion.completeCheck).inMilliseconds,
  1,
  curve: AppMotion.emphasizedDecelerate,
);

class _Ring extends StatelessWidget {
  const _Ring({
    required this.done,
    required this.total,
    required this.tick,
    required this.pulse,
    required this.bump,
  });

  final int done;
  final int total;
  final AnimationController tick;
  final AnimationController pulse;
  final AnimationController bump;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = AppFormat.of(context);
    final complete = done >= total;
    final ringLabel = 'day_progress_ring'.tr(
      namedArgs: {'done': format.number(done), 'total': format.number(total)},
    );

    return Semantics(
      container: true,
      label: ringLabel,
      image: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _ringSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _Pulse(animation: pulse, color: colors.successPulse),
            TweenAnimationBuilder<double>(
              tween: Tween(end: math.min(1, done / total)),
              duration: AppMotion.of(context, AppMotion.dayProgress),
              curve: AppMotion.emphasizedDecelerate,
              builder: (context, progress, _) => TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: complete ? colors.success : context.scheme.primary,
                ),
                duration: AppMotion.of(context, AppMotion.completeColor),
                curve: AppMotion.emphasizedDecelerate,
                builder: (context, color, _) => CustomPaint(
                  size: const Size.square(_ringSize),
                  painter: _RingPainter(
                    progress: progress,
                    track: colors.track,
                    color: color!,
                  ),
                ),
              ),
            ),
            if (!complete)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${format.number(done)}/${format.number(total)}',
                      style: context.texts.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.navy,
                      ),
                    ),
                  ),
                ),
              )
            else
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: tick,
                  builder: (context, _) => CustomPaint(
                    painter: _TickPainter(
                      // The tick starts after a short pause (plan §9).
                      progress: _tickCurve.transform(tick.value),
                      color: colors.success,
                    ),
                  ),
                ),
              ),
            _PlusOne(
              animation: bump,
              label: '+${format.number(1)}',
              color: colors.success,
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
  });

  final double progress;
  final Color track;
  final Color color;

  static const _radius = 26.0;
  static const _stroke = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    canvas.drawCircle(center, _radius, paint..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: _radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// The canvas tick path (M22 33 l7 7 l14 -15), drawn up to [progress].
class _TickPainter extends CustomPainter {
  const _TickPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(22, 33)
      ..lineTo(29, 40)
      ..lineTo(43, 25);
    final metric = path.computeMetrics().single;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.progress != progress || old.color != color;
}

/// One ring growing out and fading when the day completes.
class _Pulse extends StatelessWidget {
  const _Pulse({required this.animation, required this.color});

  final Animation<double> animation;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final v = animation.value;
        if (v == 0 || v == 1) return const SizedBox.shrink();
        final t = AppMotion.emphasizedDecelerate.transform(v);
        return Opacity(
          opacity: 0.55 * (1 - t),
          child: Transform.scale(scale: 0.82 + 0.56 * t, child: child),
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color,
            width: 3,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
    ),
  );
}

/// "+1" rising over the ring after each completion.
class _PlusOne extends StatelessWidget {
  const _PlusOne({
    required this.animation,
    required this.label,
    required this.color,
  });

  final Animation<double> animation;
  final String label;
  final Color color;

  static final _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 75),
  ]);

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: -6,
    start: 0,
    end: 0,
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final v = animation.value;
          if (v == 0 || v == 1) return const SizedBox.shrink();
          final t = AppMotion.emphasizedDecelerate.transform(v);
          return Opacity(
            opacity: _opacity.transform(t),
            child: Transform.translate(
              offset: Offset(0, 6 - 24 * t),
              child: child,
            ),
          );
        },
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.texts.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    ),
  );
}
