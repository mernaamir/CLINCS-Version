import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// «د. فهد الرشيدي»: the prefix comes from the app (CM-DOC-04).
String doctorLabel(BuildContext context, LocalizedName name) =>
    'sched_doctor_name'.tr(
      namedArgs: {'name': name.of(context.locale.languageCode)},
    );

/// A name in the interface language.
String localName(BuildContext context, LocalizedName name) =>
    name.of(context.locale.languageCode);

/// A Sunday, to name the [Week] days in order.
final _sunday = DateTime(2026, 1, 4);

/// «الأحد» … «السبت» for Week index 0 … 6.
String weekDayName(BuildContext context, int day) =>
    AppFormat.of(context).weekday(_sunday.add(Duration(days: day)));

DateTime _at(int minute) =>
    DateTime(_sunday.year, _sunday.month, _sunday.day, 0, minute);

/// «٤:٣٠ مساءً» for minutes from midnight.
String startLabel(BuildContext context, int minute) =>
    AppFormat.of(context).time(_at(minute));

/// «٤:٣٠» without the period (the AddTime grid).
String startClock(BuildContext context, int minute) =>
    AppFormat.of(context).clock(_at(minute));
