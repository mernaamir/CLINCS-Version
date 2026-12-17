import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_select.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/all_appointments_parts.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/offer_check.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/cubit/offer_form_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/cubit/offer_form_state.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/widgets/offer_form_parts.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/widgets/offer_text.dart';

/// «عرض جديد» or «تعديل العرض» (canvas OfferForm, R31, R32): the
/// discount, a speciality and its services or the clinic's own text, the
/// dates and a preview. Pops with the saved offer.
class OfferFormPage extends StatefulWidget {
  const OfferFormPage({
    required this.catalogue,
    required this.branchLabel,
    required this.today,
    super.key,
  });

  final Catalogue catalogue;

  /// "[clinic] – [branch]", as patients see it on the offer.
  final String branchLabel;
  final DateTime today;

  @override
  State<OfferFormPage> createState() => _OfferFormPageState();
}

class _OfferFormPageState extends State<OfferFormPage> {
  /// The speciality list's last option (KB R31).
  static const _other = '';

  late final OfferFormCubit _cubit = context.read<OfferFormCubit>();
  late final _percent = TextEditingController(text: _cubit.state.percent);
  late final _text = TextEditingController(text: _cubit.state.text);

  @override
  void dispose() {
    _percent.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await _cubit.save();
    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop(saved);
      return;
    }
    final failure = _cubit.state.failure;
    if (failure != null &&
        (failure is! ValidationFailure || !_cubit.state.hasFieldErrors)) {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }

  /// No limit is written anywhere: a year ahead (STATUS D-055).
  Future<DateTime?> _pick(DateTime? selected, DateTime? first) => showDayPicker(
    context,
    first: first ?? widget.today,
    last: widget.today.add(const Duration(days: 365)),
    today: widget.today,
    selected: selected,
  );

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: _cubit.state.isNew
          ? 'offers_form_new'.tr()
          : 'offers_form_edit'.tr(),
      subtitle: 'more_offers_title'.tr(),
    ),
    body: BlocBuilder<OfferFormCubit, OfferFormState>(
      builder: (context, state) {
        final colors = context.colors;
        String? error(String field) => switch ((field, state.gapFor(field))) {
          (_, null) => null,
          (OfferField.percent, _) => 'offers_error_percent'.tr(),
          (OfferField.speciality, _) => 'offers_error_speciality'.tr(),
          (OfferField.services, _) => 'offers_error_services'.tr(),
          (OfferField.text, OfferGap.length) => 'offers_error_text_length'.tr(),
          (OfferField.text, _) => 'offers_error_text'.tr(),
          (OfferField.to, OfferGap.order) => 'offers_error_order'.tr(),
          _ => 'offers_error_date'.tr(),
        };
        final speciality = widget.catalogue.speciality(
          state.specialityId ?? '',
        );
        final dateError = error(OfferField.from) ?? error(OfferField.to);
        // An offer that started already keeps its start (editing).
        final from = state.from;
        final firstFrom = from != null && from.isBefore(widget.today)
            ? from
            : widget.today;
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
                children: [
                  OfferFormCard(
                    children: [
                      AppTextField(
                        label: 'offers_percent_label'.tr(),
                        controller: _percent,
                        required: true,
                        keyboardType: TextInputType.number,
                        suffixText: 'offers_percent_sign'.tr(),
                        hint: 'offers_percent_hint'.tr(),
                        errorText: error(OfferField.percent),
                        onChanged: _cubit.setPercent,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.s6,
                        children: [
                          FieldLabel(
                            label: 'offers_speciality'.tr(),
                            required: true,
                          ),
                          AppSelect<String>(
                            placeholder: 'offers_speciality'.tr(),
                            options: [
                              for (final s in widget.catalogue.specialities)
                                (s.id, localName(context, s.name)),
                              (_other, 'offers_other'.tr()),
                            ],
                            value: state.other ? _other : state.specialityId,
                            hasError: error(OfferField.speciality) != null,
                            onChanged: (id) => id == _other
                                ? _cubit.setOther()
                                : _cubit.setSpeciality(id),
                          ),
                          if (error(OfferField.speciality) case final e?)
                            FieldError(e),
                        ],
                      ),
                      if (state.other)
                        AppTextField(
                          label: 'offers_text'.tr(),
                          controller: _text,
                          required: true,
                          maxLines: 3,
                          hint: 'offers_text_hint'.tr(),
                          errorText: error(OfferField.text),
                          onChanged: _cubit.setText,
                        )
                      else if (speciality != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.s6,
                          children: [
                            FieldLabel(
                              label: 'offers_services'.tr(),
                              required: true,
                            ),
                            Semantics(
                              container: true,
                              label: 'offers_services'.tr(),
                              child: Wrap(
                                spacing: AppSpacing.s8,
                                runSpacing: AppSpacing.s8,
                                children: [
                                  for (final s in speciality.services)
                                    ServiceChip(
                                      label: localName(context, s.name),
                                      selected: state.serviceIds.contains(s.id),
                                      onTap: () => _cubit.toggleService(s.id),
                                    ),
                                ],
                              ),
                            ),
                            if (error(OfferField.services) case final e?)
                              FieldError(e)
                            else
                              Text(
                                'offers_services_hint'.tr(),
                                style: context.texts.label.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                          ],
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.s6,
                        children: [
                          Row(
                            spacing: AppSpacing.s8,
                            children: [
                              Expanded(
                                child: DateField(
                                  caption: 'offers_from'.tr(),
                                  date: state.from,
                                  hasError: error(OfferField.from) != null,
                                  onTap: () async {
                                    final d = await _pick(
                                      state.from,
                                      firstFrom,
                                    );
                                    if (d != null) _cubit.setFrom(d);
                                  },
                                ),
                              ),
                              Expanded(
                                child: DateField(
                                  caption: 'offers_to'.tr(),
                                  date: state.to,
                                  hasError: error(OfferField.to) != null,
                                  onTap: () async {
                                    final d = await _pick(
                                      state.to,
                                      state.from ?? firstFrom,
                                    );
                                    if (d != null) _cubit.setTo(d);
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (dateError != null) FieldError(dateError),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  FormSection(
                    title: 'offers_preview'.tr(),
                    children: [
                      OfferFormPreview(
                        branchLabel: widget.branchLabel,
                        title: state.other
                            ? state.text.trim()
                            : serviceNames(
                                context,
                                speciality,
                                state.serviceIds,
                              ),
                        percent: state.percentValue,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            OfferFormFooter(state: state, onSave: _save),
          ],
        );
      },
    ),
  );
}
