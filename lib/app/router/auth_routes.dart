import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/pages/forgot_password_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/pending/pages/pending_approval_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/pages/register_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/pages/sign_in_page.dart';

/// Back to sign-in: pop when it is underneath, otherwise replace.
void _toSignIn(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.signIn);

List<RouteBase> buildAuthRoutes() => [
  GoRoute(
    path: AppRoutes.signIn,
    builder: (context, state) => BlocProvider(
      create: (_) => sl<SignInCubit>(),
      child: SignInPage(
        onForgotPassword: (email) =>
            context.push(AppRoutes.forgotPassword, extra: email),
        onRegister: () => context.push(AppRoutes.register),
        onPending: (account) => context.go(AppRoutes.pending, extra: account),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.register,
    builder: (context, state) => BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: RegisterPage(
        onBack: () => _toSignIn(context),
        onSignIn: () => _toSignIn(context),
        onSent: (account) => context.go(AppRoutes.pending, extra: account),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.forgotPassword,
    builder: (context, state) => BlocProvider(
      create: (_) => sl<ForgotPasswordCubit>(),
      child: ForgotPasswordPage(
        initialEmail: state.extra is String ? state.extra! as String : '',
        onBack: () => _toSignIn(context),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.pending,
    // Only reachable with the account just sent or signed in.
    redirect: (context, state) =>
        state.extra is ClinicAccount ? null : AppRoutes.signIn,
    // Register → pending fades (canvas prototype).
    pageBuilder: (context, state) => CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: AppMotion.of(context, AppMotion.page),
      transitionsBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      child: PendingApprovalPage(
        account: state.extra! as ClinicAccount,
        onBack: () => context.go(AppRoutes.signIn),
      ),
    ),
  ),
];
