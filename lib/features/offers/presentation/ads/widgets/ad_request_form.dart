import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_select.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/all_appointments_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/ad_check.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_state.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/widgets/offer_text.dart';

class AdRequestForm extends StatefulWidget {
  const AdRequestForm({required this.state, super.key});

  final AdsState state;

  @override
  State<AdRequestForm> createState() => _AdRequestFormState();
}

class _AdRequestFormState extends State<AdRequestForm> {
  late final _email = TextEditingController(text: widget.state.email);
  late final _phone = TextEditingController(text: widget.state.phone);
  bool _picking = false;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final cubit = context.read<AdsCubit>();
    if (_picking || cubit.state.sending) return;
    final failure = await cubit.send();
    if (!mounted ||
        failure == null ||
        failure is ValidationFailure && cubit.state.gaps.isNotEmpty) {
      return;
    }
    AppToast.show(context, message: failure.localizedMessage);
  }

  Future<void> _pickImage() async {
    final cubit = context.read<AdsCubit>();
    if (_picking || cubit.state.sending) return;
    setState(() => _picking = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      cubit.setImage((name: file.name, bytes: bytes, mimeType: file.mimeType));
    } on Exception {
      if (mounted) {
        AppToast.show(context, message: 'profile_logo_pick_error'.tr());
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdsCubit>();
    final state = widget.state;
    final format = AppFormat.of(context);
    final colors = context.colors;
    final texts = context.texts;
    final caption = texts.label.copyWith(color: colors.muted);
    final busy = state.sending || _picking;
    final disabled = busy ? 'common_loading'.tr() : null;
    final typeError = state.gaps.containsKey(AdField.type)
        ? 'ads_error_type'.tr()
        : null;
    final startError = switch (state.gaps[AdField.start]) {
      AdGap.required => 'ads_error_start'.tr(),
      AdGap.invalid => 'ads_start_hint'.tr(),
      _ => null,
    };
    final weeksError = state.gaps.containsKey(AdField.duration)
        ? 'ads_error_weeks'.tr()
        : null;
    final imageError = switch (state.gaps[AdField.image]) {
      AdGap.required => 'ads_error_image_required'.tr(),
      AdGap.imageDimensions => 'ads_error_image_dimensions'.tr(),
      AdGap.imageSize => 'ads_error_image_size'.tr(),
      AdGap.imageFormat => 'ads_error_image_format'.tr(),
      _ => null,
    };
    final start = state.start;
    final end = state.end;
    final weeks = state.weeks;
    return FormSection(
      title: 'ads_new'.tr(),
      spacing: AppSpacing.s16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            FieldLabel(label: 'ads_type'.tr(), required: true),
            Semantics(
              container: true,
              label: 'ads_type'.tr(),
              child: Column(
                spacing: AppSpacing.s8,
                children: [
                  for (final (type, label) in [
                    (AdType.banner, 'ads_banner'.tr()),
                    (AdType.mostSearched, 'ads_most_searched'.tr()),
                  ])
                    IgnorePointer(
                      ignoring: busy,
                      child: ChoiceTile(
                        label: label,
                        selected: state.type == type,
                        onTap: () => cubit.setType(type),
                      ),
                    ),
                ],
              ),
            ),
            if (typeError != null) FieldError(typeError),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            FieldLabel(label: 'ads_start'.tr(), required: true),
            DateField(
              caption: 'ads_start'.tr(),
              date: start,
              hasError: startError != null,
              onTap: () async {
                if (busy) return;
                // No limit is written anywhere: a year ahead (D-055).
                final picked = await showDayPicker(
                  context,
                  first: cubit.tomorrow,
                  last: cubit.tomorrow.add(const Duration(days: 365)),
                  today: cubit.tomorrow.subtract(const Duration(days: 1)),
                  selected: start,
                );
                if (picked != null && mounted) cubit.setStart(picked);
              },
            ),
            if (startError != null)
              FieldError(startError)
            else
              Text('ads_start_hint'.tr(), style: caption),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            FieldLabel(label: 'ads_weeks'.tr(), required: true),
            IgnorePointer(
              ignoring: busy,
              child: AppSelect<int>(
                placeholder: 'ads_weeks'.tr(),
                options: [
                  for (var w = 1; w <= AdRequest.maxWeeks; w++)
                    (w, 'ads_weeks_count'.plural(w, args: [format.number(w)])),
                ],
                value: weeks,
                hasError: weeksError != null,
                onChanged: cubit.setWeeks,
              ),
            ),
            if (weeksError != null)
              FieldError(weeksError)
            else
              Text('ads_weeks_hint'.tr(), style: caption),
          ],
        ),
        if (start != null && end != null && weeks != null)
          Text(
            'ads_period'.tr(
              namedArgs: {
                'period': dateRange(
                  context,
                  start,
                  end,
                  withWeekday: true,
                  withYear: false,
                ),
                'days': 'ads_days'.plural(
                  weeks * DateTime.daysPerWeek,
                  args: [format.number(weeks * DateTime.daysPerWeek)],
                ),
              },
            ),
            style: texts.body.copyWith(
              color: colors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        Text('ads_contact_hint'.tr(), style: caption),
        AppTextField(
          label: 'ads_contact_email'.tr(),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          readOnly: busy,
          onChanged: cubit.setEmail,
          errorText: switch (state.gaps[AdField.email]) {
            AdGap.contactRequired => 'ads_error_contact'.tr(),
            AdGap.invalid => 'auth_error_email_invalid'.tr(),
            _ => null,
          },
        ),
        AppTextField(
          label: 'ads_contact_phone'.tr(),
          controller: _phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          readOnly: busy,
          onChanged: cubit.setPhone,
          errorText: state.gaps.containsKey(AdField.phone)
              ? 'ads_error_contact_phone'.tr()
              : null,
        ),
        if (state.type == AdType.banner)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s6,
            children: [
              FieldLabel(label: 'ads_image'.tr(), required: true),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  label: _picking ? 'common_loading'.tr() : 'ads_upload'.tr(),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.medium,
                  expand: false,
                  disabledReason: disabled,
                  showDisabledReason: false,
                  onPressed: _pickImage,
                ),
              ),
              if (state.image case final image?)
                Text(image.name, style: caption),
              if (imageError != null)
                FieldError(imageError)
              else
                Text('ads_image_hint'.tr(), style: caption),
            ],
          ),
        AppButton(
          label: state.sending ? 'common_loading'.tr() : 'ads_send'.tr(),
          disabledReason: disabled,
          showDisabledReason: false,
          onPressed: _send,
        ),
        // ASSUMPTION(design): opening WhatsApp or email needs a package
        // and the admin's contacts (STATUS D-056).
        AppButton(
          label: 'ads_contact'.tr(),
          variant: AppButtonVariant.tertiary,
          size: AppButtonSize.medium,
          disabledReason: 'ads_contact_unavailable'.tr(),
          showDisabledReason: false,
          onPressed: () {},
        ),
      ],
    );
  }
}
