import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/profile_form.dart';

/// «ملف العيادة» (canvas Profile, ProfileMedia, ProfileMissing): the
/// branch's details, opening hours, insurers and pictures, saved by
/// «حفظ» as a draft. After a refused «حدّث وانشر» the missing items are
/// listed on top and marked in red, and the list follows the form (R48).
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.subtitle,
    required this.top,
    required this.onOpenDoctors,
    super.key,
  });

  /// "[clinic] – [branch]".
  final String subtitle;

  /// The branch's status bar (canvas: «حدّث وانشر»).
  final Widget top;

  /// A missing speciality or doctor is fixed on «التخصصات والأطباء».
  final VoidCallback onOpenDoctors;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ProfileCubit>();
  }

  @override
  void dispose() {
    // What was not saved is dropped (the canvas has no unsaved state).
    if (!_cubit.isClosed) _cubit.discard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: 'shell_clinic_profile'.tr(),
      subtitle: widget.subtitle,
    ),
    body: BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (a, b) => a.status != b.status || a.generation != b.generation,
      builder: (context, state) => switch (state.status) {
        LoadStatus.loading => const Padding(
          padding: EdgeInsets.all(AppSpacing.screenGutter),
          child: SkeletonList(),
        ),
        LoadStatus.failure => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenGutter),
          children: [
            EmptyState(
              icon: AppIcons.alert,
              title: state.failure.messageOrUnknown,
              actionLabel: 'common_retry'.tr(),
              onAction: _cubit.retry,
            ),
          ],
        ),
        LoadStatus.ready => ProfileForm(
          key: ValueKey(state.generation),
          initial: state.form,
          top: widget.top,
          onOpenDoctors: widget.onOpenDoctors,
        ),
      },
    ),
  );
}
