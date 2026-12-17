import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_router.dart';
import 'package:urclinic_clinic_app/app/router/stream_listenable.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_state.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_state.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_state.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_state.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/repositories/workspace_repository.dart';

class App extends StatefulWidget {
  const App({this.router, this.session, super.key});

  /// Tests may pass their own router; the app builds the real one.
  final GoRouter? router;

  /// Tests may pass their own session; the app uses the registered one.
  final SessionCubit? session;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final SessionCubit _session = widget.session ?? sl<SessionCubit>();
  late final StreamListenable _routerRefresh = StreamListenable(
    _session.stream,
  );
  late final GoRouter _router =
      widget.router ??
      buildAppRouter(session: _session, refresh: _routerRefresh);

  late final BranchCubit _branches = sl<BranchCubit>();
  late final NotificationsCubit _notifications = sl<NotificationsCubit>();
  late final TodayCubit _today = sl<TodayCubit>();
  late final ScheduleCubit _schedule = sl<ScheduleCubit>();
  late final PatientsCubit _patients = sl<PatientsCubit>();
  late final AllAppointmentsCubit _all = sl<AllAppointmentsCubit>();
  late final DoctorsCubit _doctors = sl<DoctorsCubit>();
  late final TimesCubit _times = sl<TimesCubit>();
  late final ProfileCubit _profile = sl<ProfileCubit>();
  late final OffersCubit _offers = sl<OffersCubit>();

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    _today.startClock();
    if (_session.state.isSignedIn) _loadClinic();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _today.stopClock();
    if (widget.router == null) {
      _router.dispose();
      _routerRefresh.dispose();
    }
    super.dispose();
  }

  /// Back from the background, Today asks the server again.
  // ASSUMPTION(api): Q-11, no push or polling interval is defined.
  void _onResume() {
    if (_session.state.isSignedIn) {
      _today.syncClock();
      _today.refresh(fromServer: true);
    }
  }

  /// The branch load fetches the shared snapshot for the signed-in clinic.
  void _loadClinic() => _branches.load();

  void _onSession(BuildContext context, SessionState state) {
    if (state.isSignedIn) {
      _loadClinic();
    } else {
      if (sl.isRegistered<WorkspaceRepository>()) {
        sl<WorkspaceRepository>().clear();
      }
      _branches.reset();
      _notifications.reset();
      _today.reset();
      _schedule.reset();
      _patients.reset();
      _all.reset();
      _doctors.reset();
      _times.reset();
      _profile.reset();
      _offers.reset();
    }
  }

  /// The catalogue changed: Schedule and «كل المواعيد» reload their
  /// doctors; Today and Patients their bookings.
  void _catalogueChanged() {
    _doctors.refresh();
    _times.refresh();
    _profile.refresh();
    _offers.refresh();
    if (_schedule.state.branchId case final id?) _schedule.load(id);
    if (_all.state.branchId case final id?) _all.load(id);
    _today.refresh();
    _patients.refresh();
  }

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: AppTheme.designSize,
    minTextAdapt: true,
    builder: (context, _) => BlocProvider.value(
      value: _session,
      child: _fullWorkspace(_materialApp(context)),
    ),
  );

  Widget _materialApp(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (_) => 'app_name'.tr(),
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    themeMode: ThemeMode.light,
    locale: context.locale,
    supportedLocales: context.supportedLocales,
    localizationsDelegates: context.localizationDelegates,
    routerConfig: _router,
  );

  Widget _fullWorkspace(Widget child) =>
      BlocListener<SessionCubit, SessionState>(
        listenWhen: (before, now) => before.isSignedIn != now.isSignedIn,
        listener: _onSession,
        // Shared with every route, sheets included.
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: _branches),
            BlocProvider.value(value: _notifications),
            BlocProvider.value(value: _today),
            BlocProvider.value(value: _schedule),
            BlocProvider.value(value: _patients),
            BlocProvider.value(value: _all),
            BlocProvider.value(value: _doctors),
            BlocProvider.value(value: _times),
            BlocProvider.value(value: _profile),
            BlocProvider.value(value: _offers),
          ],
          child: MultiBlocListener(
            listeners: [
              // Today and Schedule follow the chosen branch (R29).
              BlocListener<BranchCubit, BranchState>(
                listenWhen: (before, now) =>
                    before.selectedId != now.selectedId,
                listener: (_, state) {
                  _today.load(state.selectedId);
                  _schedule.load(state.selectedId);
                  _patients.load(state.selectedId);
                  _all.load(state.selectedId);
                  _doctors.load(state.selectedId);
                  _times.load(state.selectedId);
                  _profile.load(state.selectedId);
                  _offers.load(state.selectedId);
                },
              ),
              BlocListener<BranchCubit, BranchState>(
                listenWhen: (before, now) =>
                    now.selectedId == null &&
                    (before.selectedId != now.selectedId ||
                        before.status != now.status ||
                        before.failure != now.failure),
                listener: (_, state) {
                  _today.showBranchLoading(state.status, state.failure);
                  _patients.showBranchState(state.status, state.failure);
                  _all.showBranchState(state.status, state.failure);
                  _offers.showBranchState(state.status, state.failure);
                },
              ),
              BlocListener<BranchCubit, BranchState>(
                listenWhen: (before, now) =>
                    before.status != LoadStatus.ready &&
                    now.status == LoadStatus.ready,
                listener: (_, _) => _notifications.load(),
              ),
              BlocListener<BranchCubit, BranchState>(
                listenWhen: (before, now) =>
                    now.selectedId != null &&
                    before.selectedId == now.selectedId &&
                    (before.selected?.lifecycle != now.selected?.lifecycle ||
                        before.selected?.hasChanges !=
                            now.selected?.hasChanges),
                listener: (_, _) => _all.refresh(),
              ),
              // One store behind both: a change in one reloads the other.
              BlocListener<ScheduleCubit, ScheduleState>(
                listenWhen: (before, now) => before.revision != now.revision,
                listener: (_, _) {
                  _today.refresh();
                  _patients.refresh();
                  _all.refresh();
                  _times.refresh();
                },
              ),
              // Doctors, their specialities and times changed, or a doctor's
              // bookings were cancelled: every view reloads its doctors.
              BlocListener<DoctorsCubit, DoctorsState>(
                listenWhen: (before, now) => before.revision != now.revision,
                listener: (_, _) => _catalogueChanged(),
              ),
              // An addition or an edit waits for «حدّث وانشر» (R71).
              BlocListener<DoctorsCubit, DoctorsState>(
                listenWhen: (before, now) => before.drafts != now.drafts,
                listener: (_, _) => _branches.markChanged(),
              ),
              // The week and the leave: the same as the catalogue.
              BlocListener<TimesCubit, TimesState>(
                listenWhen: (before, now) => before.revision != now.revision,
                listener: (_, _) => _catalogueChanged(),
              ),
              BlocListener<TimesCubit, TimesState>(
                listenWhen: (before, now) => before.drafts != now.drafts,
                listener: (_, _) => _branches.markChanged(),
              ),
              // Every change to an offer waits for «حدّث وانشر» (R31).
              BlocListener<OffersCubit, OffersState>(
                listenWhen: (before, now) => before.drafts != now.drafts,
                listener: (_, _) => _branches.markChanged(),
              ),
              // A saved profile waits for «حدّث وانشر» too, and names the
              // branch in the header and the branch picker.
              BlocListener<ProfileCubit, ProfileState>(
                listenWhen: (before, now) => before.drafts != now.drafts,
                listener: (_, state) =>
                    _branches.markChanged(name: state.saved.name),
              ),
              // Opening a closed time from «كل المواعيد».
              BlocListener<AllAppointmentsCubit, AllAppointmentsState>(
                listenWhen: (before, now) => before.revision != now.revision,
                listener: (_, _) {
                  _today.refresh();
                  _schedule.refresh();
                },
              ),
              BlocListener<TodayCubit, TodayState>(
                listenWhen: (before, now) =>
                    before.branchId == now.branchId &&
                    before.status == LoadStatus.ready &&
                    before.appointments != now.appointments,
                listener: (_, _) {
                  _schedule.refresh();
                  _patients.refresh();
                  _all.refresh();
                  _times.refresh();
                },
              ),
            ],
            child: child,
          ),
        ),
      );
}
