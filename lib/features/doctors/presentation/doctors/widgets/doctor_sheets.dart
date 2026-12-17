import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';

/// A speciality's or a service's two names (R25, CM-DOC-09): written by
/// the clinic, nothing suggested, and a repeated name shows twice.
Future<LocalizedName?> showNameSheet(
  BuildContext context, {
  required String title,
}) => showAppSheet<LocalizedName>(
  context: context,
  title: title,
  builder: (_) => const NameSheetBody(),
);

/// The inside of [showNameSheet]. Public for the goldens.
class NameSheetBody extends StatefulWidget {
  const NameSheetBody({super.key});

  @override
  State<NameSheetBody> createState() => _NameSheetBodyState();
}

class _NameSheetBodyState extends State<NameSheetBody> {
  final _ar = TextEditingController();
  final _en = TextEditingController();
  bool _checked = false;

  @override
  void dispose() {
    _ar.dispose();
    _en.dispose();
    super.dispose();
  }

  String? _error(TextEditingController c) =>
      _checked && c.text.trim().isEmpty ? 'doctor_form_required'.tr() : null;

  void _submit() {
    final ar = _ar.text.trim();
    final en = _en.text.trim();
    if (ar.isEmpty || en.isEmpty) {
      setState(() => _checked = true);
      return;
    }
    Navigator.of(context).pop(LocalizedName(ar: ar, en: en));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: [
      AppTextField(
        label: 'doctors_name_ar'.tr(),
        controller: _ar,
        required: true,
        errorText: _error(_ar),
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.next,
      ),
      AppTextField(
        label: 'doctors_name_en'.tr(),
        controller: _en,
        required: true,
        errorText: _error(_en),
        onChanged: (_) => setState(() {}),
        textDirection: TextDirection.ltr,
        textInputAction: TextInputAction.done,
      ),
      Text('doctors_name_repeat'.tr(), style: context.texts.caption),
      AppButton(label: 'doctors_add'.tr(), onPressed: _submit),
    ],
  );
}

/// «إضافة طبيب» from the top of the page (canvas AddDoctor, R23): the
/// speciality comes first. Resolves to its id.
Future<String?> showPickSpecialitySheet(
  BuildContext context, {
  required List<Speciality> specialities,
}) => showAppSheet<String>(
  context: context,
  title: 'doctors_add_title'.tr(),
  subtitle: 'doctors_add_sub'.tr(),
  builder: (_) => PickSpecialityBody(specialities: specialities),
);

/// The inside of [showPickSpecialitySheet]. Public for the goldens.
class PickSpecialityBody extends StatefulWidget {
  const PickSpecialityBody({required this.specialities, super.key});

  final List<Speciality> specialities;

  @override
  State<PickSpecialityBody> createState() => _PickSpecialityBodyState();
}

class _PickSpecialityBodyState extends State<PickSpecialityBody> {
  String? _picked;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s14,
    children: [
      Semantics(
        container: true,
        label: 'doctors_speciality'.tr(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            for (final s in widget.specialities)
              ChoiceTile(
                label: localName(context, s.name),
                selected: s.id == _picked,
                onTap: () => setState(() => _picked = s.id),
              ),
          ],
        ),
      ),
      AppButton(
        label: 'doctors_continue'.tr(),
        disabledReason: _picked == null ? 'doctors_pick_speciality'.tr() : null,
        onPressed: () => Navigator.of(context).pop(_picked),
      ),
    ],
  );
}

/// What [showLinkSheet] decided.
sealed class LinkChoice {
  const LinkChoice();
}

/// «طبيب جديد»: open the doctor form.
final class NewDoctorChoice extends LinkChoice {
  const NewDoctorChoice();
}

/// «طبيب موجود»: add this doctor with these services.
final class ExistingDoctorChoice extends LinkChoice {
  const ExistingDoctorChoice(this.doctorId, this.membership);

  final String doctorId;
  final Membership membership;
}

/// «إضافة طبيب في …» (canvas LinkDoctor, R23): a new doctor, or one the
/// branch has already with the same details and times; only this
/// speciality's services are chosen.
Future<LinkChoice?> showLinkSheet(
  BuildContext context, {
  required Catalogue catalogue,
  required Speciality speciality,
}) => showAppSheet<LinkChoice>(
  context: context,
  title: 'doctors_link_title'.tr(
    namedArgs: {'name': localName(context, speciality.name)},
  ),
  subtitle: 'doctors_link_sub'.tr(),
  builder: (_) => LinkSheetBody(catalogue: catalogue, speciality: speciality),
);

/// The inside of [showLinkSheet]. Public for the goldens.
class LinkSheetBody extends StatefulWidget {
  const LinkSheetBody({
    required this.catalogue,
    required this.speciality,
    super.key,
  });

  final Catalogue catalogue;
  final Speciality speciality;

  @override
  State<LinkSheetBody> createState() => _LinkSheetBodyState();
}

class _LinkSheetBodyState extends State<LinkSheetBody> {
  String? _doctorId;
  final Set<String> _services = {};

  @override
  Widget build(BuildContext context) {
    final speciality = widget.speciality;
    final doctors = widget.catalogue.doctors;
    final candidates = [
      for (final d in doctors)
        if (!d.isIn(speciality.id)) d,
    ];
    final already = [
      for (final d in doctors)
        if (d.isIn(speciality.id)) d,
    ];
    String others(DoctorProfile d) => AppFormat.of(context).list([
      for (final m in d.memberships)
        ?widget.catalogue
            .speciality(m.specialityId)
            ?.name
            .of(context.locale.languageCode),
    ]);
    final caption = context.texts.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        SegmentedControl<bool>(
          semanticLabel: 'doctors_link_kind'.tr(),
          options: [
            (true, 'doctors_link_new'.tr()),
            (false, 'doctors_link_existing'.tr()),
          ],
          selected: false,
          onChanged: (isNew) {
            if (isNew) Navigator.of(context).pop(const NewDoctorChoice());
          },
        ),
        Semantics(
          container: true,
          label: 'doctors_doctors'.tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              if (candidates.isEmpty)
                Text('doctors_link_none'.tr(), style: caption),
              for (final d in candidates)
                ChoiceTile(
                  label: doctorLabel(context, d.name),
                  caption: others(d),
                  selected: d.id == _doctorId,
                  onTap: () => setState(() => _doctorId = d.id),
                ),
              for (final d in already)
                Text(
                  'doctors_link_already'.tr(
                    namedArgs: {'name': localName(context, d.name)},
                  ),
                  style: caption,
                ),
            ],
          ),
        ),
        if (candidates.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              Text(
                'doctors_link_services'.tr(
                  namedArgs: {'name': localName(context, speciality.name)},
                ),
                style: context.texts.caption.copyWith(
                  color: context.colors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (speciality.services.isEmpty)
                Text('doctors_no_services'.tr(), style: caption)
              else
                Wrap(
                  spacing: AppSpacing.s6,
                  runSpacing: AppSpacing.s6,
                  children: [
                    for (final v in speciality.services)
                      ServiceChip(
                        label: localName(context, v.name),
                        selected: _services.contains(v.id),
                        onTap: () => setState(
                          () => _services.contains(v.id)
                              ? _services.remove(v.id)
                              : _services.add(v.id),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        AppButton(
          label: 'doctors_link_submit'.tr(),
          disabledReason: _doctorId == null ? 'doctors_link_pick'.tr() : null,
          onPressed: () => Navigator.of(context).pop(
            ExistingDoctorChoice(
              _doctorId!,
              Membership(
                specialityId: speciality.id,
                serviceIds: [
                  for (final v in speciality.services)
                    if (_services.contains(v.id)) v.id,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
