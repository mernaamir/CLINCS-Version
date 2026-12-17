import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';

/// One patient of «المرضى» (canvas Patients): the initial, the name, who
/// they depend on, gender, birth date and phone, and how often they came
/// (R58). A dependant is purple, as in Today.
class PatientCard extends StatelessWidget {
  const PatientCard({required this.patient, super.key});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final dependant = patient.isDependant;
    final fill = dependant ? colors.phoneSoft : colors.primarySoft;
    final ink = dependant ? colors.phone : context.scheme.primary;
    final holder = {
      'holder': BidiIsolate.auto(patient.holderName ?? ''),
      'relation': patient.holderRelation ?? '',
    };
    final facts = [
      if (patient.gender != null)
        switch (patient.gender!) {
          Gender.male => 'gender_male'.tr(),
          Gender.female => 'gender_female'.tr(),
        },
      if (patient.birthDate != null)
        format.date(patient.birthDate!, withYear: true),
      if (patient.phone.isNotEmpty) format.phone(patient.phone),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Center(
                        child: Text(
                          patient.name.characters.first,
                          style: texts.bodyLarge.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s2,
                    children: [
                      Text(
                        patient.name,
                        style: texts.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (dependant)
                        Text(
                          patient.gender == Gender.female
                              ? 'patients_dependant_female'.tr(
                                  namedArgs: holder,
                                )
                              : 'patients_dependant_male'.tr(namedArgs: holder),
                          style: texts.caption.copyWith(color: colors.phone),
                        ),
                      if (facts.isNotEmpty)
                        Text(
                          facts.join(' · '),
                          style: texts.caption.copyWith(color: colors.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 1, color: colors.neutralSoft),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.s12,
              runSpacing: AppSpacing.s2,
              children: [
                Text(
                  'patients_bookings'.tr(
                    namedArgs: {'count': format.number(patient.bookings)},
                  ),
                  style: texts.caption,
                ),
                Text(
                  'patients_last'.tr(
                    namedArgs: {
                      'date': format.date(patient.lastAt),
                      'time': format.time(patient.lastAt),
                    },
                  ),
                  style: texts.caption.copyWith(color: colors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
