import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/activities/presentation/daily_monitoring_hub_screen.dart';
import '../features/attendance/presentation/attendance_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/providers/auth_state_provider.dart';
import '../features/billing/presentation/billing_list_screen.dart';
import '../features/billing/presentation/invoice_detail_screen.dart';
import '../features/children/presentation/child_detail_screen.dart';
import '../features/children/presentation/child_list_screen.dart';
import '../features/children/presentation/parent_list_screen.dart';
import '../features/dashboard/presentation/caregiver_shell_screen.dart';
import '../features/dashboard/presentation/parent_shell_screen.dart';
import '../features/history/presentation/child_history_screen.dart';
import '../features/notifications/presentation/notification_screen.dart';
import '../features/packages/presentation/package_management_screen.dart';
import '../features/registration/data/models/child_registration_model.dart';
import '../features/registration/presentation/registration_detail_screen.dart';
import '../features/registration/presentation/registration_form_screen.dart';
import '../features/registration/presentation/registration_list_screen.dart';
import '../features/reports/data/models/development_report_model.dart';
import '../features/reports/presentation/report_detail_screen.dart';
import '../features/reports/presentation/report_form_screen.dart';
import '../features/reports/presentation/report_list_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String parentDashboard = '/parent';
  static const String caregiverDashboard = '/caregiver';
  static const String registrations = '/registrations';
  static const String registrationNew = '/registrations/new';
  static const String children = '/children';
  static const String parents = '/parents';
  static const String attendances = '/attendances';
  static const String monitoring = '/monitoring';
  static const String packages = '/packages';
  static const String billing = '/billing';
  static const String reports = '/reports';
  static const String reportNew = '/reports/new';
  static const String notifications = '/notifications';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authSessionProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isPublicRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isPublicRoute) {
        return AppRoutes.login;
      }

      if (isLoggedIn && isPublicRoute) {
        return authState.isHeadCaregiver
            ? AppRoutes.caregiverDashboard
            : AppRoutes.parentDashboard;
      }

      if (isLoggedIn &&
          state.matchedLocation.startsWith(AppRoutes.caregiverDashboard) &&
          !authState.isHeadCaregiver) {
        return AppRoutes.parentDashboard;
      }

      if (isLoggedIn &&
          state.matchedLocation.startsWith(AppRoutes.parentDashboard) &&
          !authState.isParent) {
        return AppRoutes.caregiverDashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.parentDashboard,
        builder: (context, state) => const ParentShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.caregiverDashboard,
        builder: (context, state) => const CaregiverShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.registrations,
        builder: (context, state) => const RegistrationListScreen(),
      ),
      GoRoute(
        path: AppRoutes.registrationNew,
        builder: (context, state) => const RegistrationFormScreen(),
      ),
      GoRoute(
        path: '/registrations/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return RegistrationDetailScreen(registrationId: id);
        },
      ),
      GoRoute(
        path: '/registrations/:id/edit',
        builder: (context, state) {
          final reg = state.extra as ChildRegistrationModel?;
          return RegistrationFormScreen(existingRegistration: reg);
        },
      ),
      GoRoute(
        path: AppRoutes.children,
        builder: (context, state) => const ChildListScreen(),
      ),
      GoRoute(
        path: '/children/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ChildDetailScreen(childId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.parents,
        builder: (context, state) => const ParentListScreen(),
      ),
      GoRoute(
        path: AppRoutes.attendances,
        builder: (context, state) => const AttendanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.monitoring,
        builder: (context, state) => const DailyMonitoringHubScreen(),
      ),
      GoRoute(
        path: '/children/:id/history',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ChildHistoryScreen(childId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.packages,
        builder: (context, state) => const PackageManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.billing,
        builder: (context, state) => const BillingListScreen(),
      ),
      GoRoute(
        path: '/invoices/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return InvoiceDetailScreen(invoiceId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) => const ReportListScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportNew,
        builder: (context, state) => const ReportFormScreen(),
      ),
      GoRoute(
        path: '/reports/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ReportDetailScreen(reportId: id);
        },
      ),
      GoRoute(
        path: '/reports/:id/edit',
        builder: (context, state) {
          final report = state.extra as DevelopmentReportModel?;
          return ReportFormScreen(existingReport: report);
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationScreen(),
      ),
    ],
  );
});
