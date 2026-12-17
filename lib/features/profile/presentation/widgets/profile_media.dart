import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';

/// «التأمين» (canvas ProfileMedia, R77): the admin's insurers, ticked for
/// this branch.
class InsuranceSection extends StatelessWidget {
  const InsuranceSection({
    required this.insurers,
    required this.selected,
    required this.cubit,
    super.key,
  });

  final List<Insurer> insurers;
  final Set<String> selected;
  final ProfileCubit cubit;

  @override
  Widget build(BuildContext context) => FormSection(
    title: 'profile_insurance'.tr(),
    subtitle: 'profile_insurance_sub'.tr(),
    spacing: AppSpacing.s8,
    children: [
      if (insurers.isEmpty)
        Text('profile_insurance_none'.tr(), style: context.texts.body)
      else
        Semantics(
          container: true,
          label: 'profile_insurance_group'.tr(),
          child: Column(
            children: [
              for (final insurer in insurers)
                _InsurerRow(
                  name: localName(context, insurer.name),
                  checked: selected.contains(insurer.id),
                  onTap: () => cubit.toggleInsurer(insurer.id),
                ),
            ],
          ),
        ),
      Text(
        'profile_insurance_missing'.tr(),
        style: context.texts.caption.copyWith(color: context.colors.inkSoft),
      ),
    ],
  );
}

class _InsurerRow extends StatelessWidget {
  const _InsurerRow({
    required this.name,
    required this.checked,
    required this.onTap,
  });

  final String name;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      checked: checked,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: checked ? colors.navy : context.scheme.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: checked
                      ? null
                      : Border.all(color: colors.controlLine, width: 1.5),
                ),
                child: checked
                    ? Icon(
                        AppIcons.done,
                        size: 16,
                        color: context.scheme.onPrimary,
                      )
                    : null,
              ),
              // ASSUMPTION(design): the insurers' logos are not in the mock;
              // a tile stands in (STATUS D-051).
              const ImageTile(size: 46, icon: AppIcons.insurance),
              Expanded(child: Text(name, style: context.texts.body)),
            ],
          ),
        ),
      ),
    );
  }
}

/// «الصور» (canvas ProfileMedia, R27): the account's logo, the branch's
/// picture and the pictures from inside, in order.
class PhotosSection extends StatelessWidget {
  const PhotosSection({
    required this.logo,
    required this.branchImage,
    required this.gallery,
    required this.cubit,
    required this.onPickPhoto,
    required this.onRefreshPhotos,
    required this.mediaDisabled,
    required this.uploadingPhoto,
    required this.previewPending,
    this.logoMissing = false,
    super.key,
  });

  final MediaImage? logo;
  final MediaImage? branchImage;
  final List<MediaImage> gallery;
  final ProfileCubit cubit;
  final ValueChanged<ProfilePhotoKind> onPickPhoto;
  final VoidCallback onRefreshPhotos;
  final bool mediaDisabled;
  final ProfilePhotoKind? uploadingPhoto;
  final bool previewPending;

  /// Publishing was refused for want of a logo: mark it in red.
  final bool logoMissing;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final colors = context.colors;
    Widget divider() => Divider(height: 1, color: colors.neutralSoft);
    return FormSection(
      title: 'profile_photos'.tr(),
      subtitle: 'profile_photos_sub'.tr(),
      children: [
        _MediaRow(
          title: 'profile_logo'.tr(),
          subtitle: 'profile_logo_sub'.tr(),
          required: true,
          image: logo,
          error: logoMissing,
          thumbnailUrl: _imageUrl(logo),
          onChange: () => onPickPhoto(ProfilePhotoKind.logo),
          changeDisabled: mediaDisabled,
          changeLabel: uploadingPhoto == ProfilePhotoKind.logo
              ? 'profile_logo_uploading'.tr()
              : null,
        ),
        divider(),
        _MediaRow(
          title: 'profile_branch_image'.tr(),
          subtitle: 'profile_branch_image_sub'.tr(),
          image: branchImage,
          thumbnailUrl: _imageUrl(branchImage),
          onChange: () => onPickPhoto(ProfilePhotoKind.branch),
          changeDisabled: mediaDisabled,
          changeLabel: uploadingPhoto == ProfilePhotoKind.branch
              ? 'profile_photo_uploading'.tr()
              : null,
          onDelete: branchImage == null ? null : cubit.removeBranchImage,
        ),
        divider(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FieldLabel(label: 'profile_gallery'.tr(), optional: true),
            Text(
              'profile_gallery_sub'.tr(),
              style: context.texts.caption.copyWith(color: colors.inkSoft),
            ),
            if (gallery.isNotEmpty)
              Semantics(
                container: true,
                label: 'profile_gallery_order'.tr(),
                child: Column(
                  spacing: AppSpacing.s8,
                  children: [
                    for (final (i, image) in gallery.indexed)
                      _GalleryRow(
                        number: format.number(i + 1),
                        thumbnailUrl: _imageUrl(image),
                        onUp: i == 0 || mediaDisabled
                            ? null
                            : () => cubit.moveImage(i, -1),
                        onDown: i == gallery.length - 1 || mediaDisabled
                            ? null
                            : () => cubit.moveImage(i, 1),
                        onDelete: mediaDisabled
                            ? null
                            : () => cubit.removeImage(i),
                      ),
                  ],
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: uploadingPhoto == ProfilePhotoKind.gallery
                    ? 'profile_photo_uploading'.tr()
                    : 'profile_gallery_add'.tr(),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                expand: false,
                disabledReason: mediaDisabled ? 'profile_busy'.tr() : null,
                showDisabledReason: false,
                onPressed: () => onPickPhoto(ProfilePhotoKind.gallery),
              ),
            ),
            if (previewPending)
              AppButton(
                label: 'profile_refresh_photos'.tr(),
                variant: AppButtonVariant.neutral,
                size: AppButtonSize.small,
                expand: false,
                disabledReason: mediaDisabled ? 'profile_busy'.tr() : null,
                showDisabledReason: false,
                onPressed: onRefreshPhotos,
              ),
            Text(
              'profile_gallery_note'.tr(),
              style: context.texts.caption.copyWith(color: colors.inkSoft),
            ),
          ],
        ),
      ],
    );
  }

  String? _imageUrl(MediaImage? image) {
    final uri = Uri.tryParse(image?.url ?? image?.id ?? '');
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
        ? uri.toString()
        : null;
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({
    required this.title,
    required this.subtitle,
    required this.image,
    this.required = false,
    this.error = false,
    this.onDelete,
    this.onChange,
    this.changeDisabled = false,
    this.changeLabel,
    this.thumbnailUrl,
  });

  final String title;
  final String subtitle;
  final MediaImage? image;
  final bool required;
  final bool error;
  final VoidCallback? onDelete;
  final VoidCallback? onChange;
  final bool changeDisabled;
  final String? changeLabel;
  final String? thumbnailUrl;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.s12,
    children: [
      ImageTile(
        size: 64,
        empty: image == null,
        error: error,
        imageUrl: thumbnailUrl,
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s6,
          children: [
            FieldLabel(label: title, required: required, optional: !required),
            Text(
              subtitle,
              style: context.texts.caption.copyWith(
                color: context.colors.inkSoft,
              ),
            ),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s6,
              children: [
                AppButton(
                  label: changeLabel ?? 'profile_change'.tr(),
                  variant: AppButtonVariant.neutral,
                  size: AppButtonSize.small,
                  expand: false,
                  disabledReason: onChange == null
                      ? 'profile_upload_unavailable'.tr()
                      : changeDisabled
                      ? 'profile_busy'.tr()
                      : null,
                  showDisabledReason: false,
                  onPressed: onChange ?? () {},
                ),
                if (onDelete case final delete?)
                  AppButton(
                    label: 'profile_delete'.tr(),
                    variant: AppButtonVariant.destructiveSoft,
                    size: AppButtonSize.small,
                    expand: false,
                    disabledReason: changeDisabled ? 'profile_busy'.tr() : null,
                    showDisabledReason: false,
                    onPressed: delete,
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _GalleryRow extends StatelessWidget {
  const _GalleryRow({
    required this.number,
    required this.onUp,
    required this.onDown,
    required this.onDelete,
    this.thumbnailUrl,
  });

  final String number;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback? onDelete;
  final String? thumbnailUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget action(IconData icon, String label, VoidCallback? onTap, Color c) =>
        SizedBox.square(
          dimension: AppSizes.minTapTarget,
          child: IconButton(
            tooltip: label,
            onPressed: onTap,
            icon: Icon(
              icon,
              size: 18,
              color: onTap == null ? colors.disabled : c,
            ),
          ),
        );
    return Row(
      spacing: AppSpacing.s8,
      children: [
        ImageTile(size: 48, width: 72, imageUrl: thumbnailUrl),
        Expanded(
          child: Text(
            number,
            style: context.texts.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        action(
          AppIcons.moveUp,
          'profile_gallery_up'.tr(namedArgs: {'n': number}),
          onUp,
          colors.ink,
        ),
        action(
          AppIcons.moveDown,
          'profile_gallery_down'.tr(namedArgs: {'n': number}),
          onDown,
          colors.ink,
        ),
        action(
          AppIcons.delete,
          'profile_gallery_delete'.tr(namedArgs: {'n': number}),
          onDelete,
          colors.danger,
        ),
      ],
    );
  }
}

/// Displays a picture when a URL is known, with an icon for empty tiles.
class ImageTile extends StatelessWidget {
  const ImageTile({
    required this.size,
    this.width,
    this.icon = AppIcons.photo,
    this.empty = false,
    this.error = false,
    this.imageUrl,
    super.key,
  });

  final double size;
  final double? width;
  final IconData icon;

  /// No picture yet: a dashed-looking grey tile.
  final bool empty;
  final bool error;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = Icon(
      icon,
      size: size * 0.42,
      color: empty ? colors.muted : colors.navy,
    );
    return ExcludeSemantics(
      child: Container(
        width: width ?? size,
        height: size,
        decoration: BoxDecoration(
          color: empty ? colors.page : colors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: error
              ? Border.all(color: colors.danger, width: 2)
              : empty
              ? Border.all(color: colors.controlLine)
              : null,
        ),
        child: switch (imageUrl) {
          final url? => ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
          ),
          null => placeholder,
        },
      ),
    );
  }
}
