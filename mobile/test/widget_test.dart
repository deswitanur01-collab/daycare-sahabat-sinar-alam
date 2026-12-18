import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daycare_sahabat_sinar_alam/app.dart';
import 'package:daycare_sahabat_sinar_alam/core/constants/app_constants.dart';
import 'package:daycare_sahabat_sinar_alam/features/activities/data/models/daily_activity_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/activities/presentation/daily_monitoring_hub_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/activities/providers/activity_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/attendance/data/models/attendance_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/attendance/presentation/attendance_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/attendance/providers/attendance_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/auth/providers/auth_state_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/billing/data/models/invoice_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/billing/presentation/billing_list_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/billing/presentation/invoice_detail_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/billing/providers/billing_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/children/data/models/child_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/children/presentation/child_list_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/children/providers/child_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/conditions/data/models/child_condition_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/conditions/providers/condition_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/dashboard/data/models/dashboard_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/dashboard/presentation/caregiver_shell_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/dashboard/providers/dashboard_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/history/data/repositories/history_repository.dart';
import 'package:daycare_sahabat_sinar_alam/features/history/presentation/child_history_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/history/providers/history_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/media/providers/media_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/notifications/data/models/notification_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/notifications/presentation/notification_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/notifications/providers/notification_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/packages/data/models/package_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/packages/presentation/package_management_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/packages/providers/package_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/registration/data/models/child_registration_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/registration/presentation/registration_form_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/registration/presentation/registration_list_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/registration/providers/registration_provider.dart';
import 'package:daycare_sahabat_sinar_alam/features/reports/data/models/development_report_model.dart';
import 'package:daycare_sahabat_sinar_alam/features/reports/presentation/report_detail_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/reports/presentation/report_list_screen.dart';
import 'package:daycare_sahabat_sinar_alam/features/reports/providers/report_provider.dart';
import 'package:daycare_sahabat_sinar_alam/shared/widgets/floating_pill_nav.dart';

void main() {
  testWidgets('LoginScreen validates empty fields and navigates to RegisterScreen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: DaycareApp(restoreOnInit: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

    await tester.tap(find.text('Daftar Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Akun Orang Tua'), findsOneWidget);
  });

  testWidgets('GoRouter redirects based on authenticated role and shows Profile tab', (tester) async {
    final container = ProviderContainer(
      overrides: [
        parentDashboardProvider.overrideWith((ref) async =>
            const ParentDashboardModel(
              childrenCount: 1,
              children: [],
              recentActivities: [],
              unpaidInvoicesCount: 0,
              unpaidInvoicesTotal: 0,
              unreadNotificationsCount: 0,
            )),
        caregiverDashboardProvider.overrideWith((ref) async =>
            const CaregiverDashboardModel(
              activeChildrenCount: 13,
              todayPresentCount: 11,
              todayNotPickedUpCount: 8,
              todayLatePickupCount: 0,
              pendingRegistrationsCount: 2,
              unpaidInvoicesCount: 3,
              unpaidInvoicesTotal: 2100000,
              unreadNotificationsCount: 1,
            )),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DaycareApp(restoreOnInit: false),
      ),
    );
    await tester.pumpAndSettle();

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleParent,
          userName: 'Bunda Ani',
          userEmail: 'ani@example.com',
        );
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Orang Tua'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Pengguna'), findsOneWidget);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Kepala Pengasuh'), findsOneWidget);
  });

  testWidgets('FloatingPillNav renders items and responds to tap', (tester) async {
    int tappedIndex = -1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingPillNav(
            currentIndex: 0,
            onTap: (i) => tappedIndex = i,
            items: const [
              FloatingPillNavItem(
                label: 'Beranda',
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
              ),
              FloatingPillNavItem(
                label: 'Tagihan',
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long_rounded,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);

    await tester.tap(find.text('Tagihan'));
    expect(tappedIndex, 1);
  });

  testWidgets('RegistrationListScreen renders items and status badges', (tester) async {
    final container = ProviderContainer(
      overrides: [
        registrationListProvider(null).overrideWith((ref) async => [
              const ChildRegistrationModel(
                id: 1,
                parentId: 2,
                packageId: 1,
                childName: 'Muhammad Fathulloh',
                gender: 'L',
                birthDate: '2022-11-10',
                status: 'pending',
                kkDocumentUrl: '/api/v1/registrations/1/documents/kk',
                birthCertificateUrl: '/api/v1/registrations/1/documents/birth_certificate',
              ),
            ]),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleParent,
          userName: 'Bunda Fathulloh',
          userEmail: 'ortu@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RegistrationListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Fathulloh'), findsOneWidget);
    expect(find.text('Menunggu'), findsNWidgets(2));
    expect(find.text('Daftar Anak'), findsOneWidget);
  });

  testWidgets('RegistrationFormScreen validates required fields', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activePackagesProvider.overrideWith((ref) async => [
                const PackageModel(
                  id: 1,
                  name: 'Paket Bulanan',
                  ageGroup: '3 - 5 Tahun',
                  durationType: 'monthly',
                  price: 1000000,
                  isActive: true,
                ),
              ]),
        ],
        child: const MaterialApp(home: RegistrationFormScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim Pendaftaran'));
    await tester.pumpAndSettle();

    expect(find.text('Paket layanan wajib dipilih.'), findsOneWidget);
    expect(find.text('Nama lengkap anak wajib diisi.'), findsOneWidget);
    expect(find.text('Tanggal lahir wajib diisi.'), findsOneWidget);
  });

  testWidgets('ChildListScreen renders children list', (tester) async {
    final container = ProviderContainer(
      overrides: [
        childrenListProvider(null).overrideWith((ref) async => [
              const ChildModel(
                id: 1,
                parentId: 2,
                packageId: 1,
                fullName: 'Muhammad Fathulloh',
                gender: 'L',
                birthDate: '2022-11-10',
                status: 'active',
              ),
            ]),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleParent,
          userName: 'Bunda Fathulloh',
          userEmail: 'ortu@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ChildListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Fathulloh'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
  });

  testWidgets('AttendanceScreen renders on-time and late pickup badges', (tester) async {
    final today = DateTime.now();
    final y = today.year.toString().padLeft(4, '0');
    final m = today.month.toString().padLeft(2, '0');
    final d = today.day.toString().padLeft(2, '0');
    final dateStr = '$y-$m-$d';

    final container = ProviderContainer(
      overrides: [
        attendanceListProvider(dateStr).overrideWith((ref) async => [
              AttendanceModel(
                id: 1,
                childId: 1,
                attendanceDate: dateStr,
                checkInAt: '${dateStr}T08:00:00Z',
                checkOutAt: '${dateStr}T16:30:00Z',
                isLatePickup: false,
                lateMinutes: 0,
                child: const ChildModel(
                  id: 1,
                  parentId: 2,
                  packageId: 1,
                  fullName: 'Anak Tepat Waktu',
                  gender: 'L',
                  birthDate: '2023-01-01',
                  status: 'active',
                ),
              ),
              AttendanceModel(
                id: 2,
                childId: 2,
                attendanceDate: dateStr,
                checkInAt: '${dateStr}T08:10:00Z',
                checkOutAt: '${dateStr}T17:25:00Z',
                isLatePickup: true,
                lateMinutes: 25,
                child: const ChildModel(
                  id: 2,
                  parentId: 3,
                  packageId: 1,
                  fullName: 'Anak Terlambat',
                  gender: 'P',
                  birthDate: '2023-02-01',
                  status: 'active',
                ),
              ),
            ]),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: AttendanceScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Anak Tepat Waktu'), findsOneWidget);
    expect(find.text('Tepat Waktu'), findsOneWidget);
    expect(find.text('Anak Terlambat'), findsOneWidget);
    expect(find.text('Terlambat 25m'), findsOneWidget);
  });

  testWidgets('DailyMonitoringHubScreen renders activities and conditions tabs',
      (tester) async {
    final today = DateTime.now();
    final dateStr =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final container = ProviderContainer(
      overrides: [
        activityListProvider(dateStr).overrideWith((ref) async => [
              DailyActivityModel(
                id: 1,
                activityDate: dateStr,
                activityTime: '09:00',
                category: 'Bermain',
                title: 'Senam Pagi Bersama',
                isShared: true,
              ),
            ]),
        conditionListProvider(dateStr).overrideWith((ref) async => [
              ChildConditionModel(
                id: 1,
                childId: 1,
                recordedDate: dateStr,
                healthStatus: 'Sehat',
                breakfast: 'Habis 1 porsi',
                bowelMovement: 'Normal',
                milkIntake: '200ml',
              ),
            ]),
        mediaListProvider(dateStr).overrideWith((ref) async => []),
        mediaAuthTokenProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleParent,
          userName: 'Bunda Ani',
          userEmail: 'ani@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DailyMonitoringHubScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Senam Pagi Bersama'), findsOneWidget);

    await tester.tap(find.text('Kondisi'));
    await tester.pumpAndSettle();
    expect(find.text('Sarapan: Habis 1 porsi'), findsOneWidget);
  });

  testWidgets('ChildHistoryScreen renders summary sections', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childHistoryProvider((childId: 1, period: 'monthly'))
              .overrideWith((ref) async => const ChildHistoryModel(
                    child: ChildModel(
                      id: 1,
                      parentId: 2,
                      packageId: 1,
                      fullName: 'Muhammad Fathulloh',
                      gender: 'L',
                      birthDate: '2022-11-10',
                      status: 'active',
                    ),
                    startDate: '2026-12-01',
                    endDate: '2026-12-31',
                    attendances: [],
                    activities: [],
                    conditions: [],
                    media: [],
                  )),
        ],
        child: const MaterialApp(home: ChildHistoryScreen(childId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Fathulloh'), findsOneWidget);
    expect(find.text('Kehadiran (0)'), findsOneWidget);
    expect(find.text('Aktivitas (0)'), findsOneWidget);
  });

  testWidgets('PackageManagementScreen renders tariffs and caregiver FAB',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        allPackagesProvider.overrideWith((ref) async => [
              const PackageModel(
                id: 1,
                name: 'Paket Bulanan',
                ageGroup: 'Di bawah 1 tahun',
                durationType: 'monthly',
                price: 800000,
                isActive: true,
                minAgeMonths: 0,
                maxAgeMonths: 11,
              ),
              const PackageModel(
                id: 2,
                name: 'Paket Harian',
                ageGroup: '1 tahun ke atas',
                durationType: 'daily',
                price: 70000,
                isActive: true,
                minAgeMonths: 12,
              ),
            ]),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PackageManagementScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paket Bulanan'), findsOneWidget);
    expect(find.text('Di bawah 1 tahun'), findsOneWidget);
    expect(find.text('Tambah Paket'), findsOneWidget);
  });

  testWidgets('BillingListScreen renders due reminder banner and invoice cards',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        invoicesProvider.overrideWith((ref) async => [
              const InvoiceModel(
                id: 10,
                invoiceNumber: 'INV-20261206-ABC123',
                type: 'activity',
                childId: 1,
                parentId: 2,
                billingPeriod: '2026-12',
                title: 'Biaya Kegiatan Desember 2026',
                amount: 700000,
                dueDate: '2026-12-06',
                status: 'unpaid',
                childName: 'Muhammad Fathulloh',
                packageName: 'Paket Bulanan (1 tahun ke atas)',
              ),
            ]),
        paymentsProvider.overrideWith((ref) async => []),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleParent,
          userName: 'Bunda Ani',
          userEmail: 'ani@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: BillingListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Biaya Kegiatan Desember 2026'), findsOneWidget);
    expect(find.text('Bayar'), findsOneWidget);
    expect(find.textContaining('Pengingat: Anda memiliki 1 tagihan'), findsOneWidget);
  });

  testWidgets('InvoiceDetailScreen shows Midtrans Sandbox button for parent',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        invoiceDetailProvider(10).overrideWith((ref) async => const InvoiceModel(
              id: 10,
              invoiceNumber: 'INV-20261206-ABC123',
              type: 'registration',
              childId: 1,
              parentId: 2,
              billingPeriod: '2026-12',
              title: 'Biaya Pendaftaran Anak',
              amount: 250000,
              dueDate: '2026-12-06',
              status: 'unpaid',
              childName: 'Muhammad Fathulloh',
            )),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleParent,
          userName: 'Bunda Ani',
          userEmail: 'ani@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: InvoiceDetailScreen(invoiceId: 10)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Biaya Pendaftaran Anak'), findsOneWidget);
    expect(find.text('Biaya Pendaftaran'), findsOneWidget);
    expect(find.text('Bayar Sekarang (Midtrans)'), findsOneWidget);
  });

  testWidgets('ReportListScreen renders semester reports and caregiver FAB',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        reportsProvider.overrideWith((ref) async => [
              const DevelopmentReportModel(
                id: 1,
                childId: 1,
                semester: 'ganjil',
                academicYear: '2026/2027',
                ageInMonths: 36,
                status: 'draft',
                childName: 'Muhammad Fathulloh',
              ),
            ]),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ReportListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Fathulloh'), findsOneWidget);
    expect(find.text('Semester Ganjil · 2026/2027'), findsOneWidget);
    expect(find.text('Susun Laporan'), findsOneWidget);
  });

  testWidgets('ReportDetailScreen renders 4 KPSP aspects and publish action',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        reportDetailProvider(1).overrideWith((ref) async =>
            const DevelopmentReportModel(
              id: 1,
              childId: 1,
              semester: 'ganjil',
              academicYear: '2026/2027',
              ageInMonths: 36,
              fineMotorNotes: 'Mampu memegang pensil.',
              grossMotorNotes: 'Mampu berlari seimbang.',
              languageSpeechNotes: 'Mampu bercerita sederhana.',
              socialIndependenceNotes: 'Makan sendiri.',
              conclusion: 'Perkembangan sesuai usia.',
              recommendation: 'Lanjutkan stimulasi rutin.',
              status: 'draft',
              childName: 'Muhammad Fathulloh',
            )),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ReportDetailScreen(reportId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Motorik Halus'), findsOneWidget);
    expect(find.text('Motorik Kasar'), findsOneWidget);
    expect(find.text('Bahasa dan Bicara'), findsOneWidget);
    expect(find.text('Sosialisasi dan Kemandirian'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Terbitkan'), findsOneWidget);
  });

  testWidgets('NotificationScreen renders notifications and broadcast FAB',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        notificationsProvider.overrideWith((ref) async =>
            const NotificationListResponse(
              unreadCount: 1,
              items: [
                NotificationModel(
                  id: 1,
                  type: 'invoice_due_reminder',
                  title: 'Pengingat Pembayaran Tagihan',
                  message: 'Tagihan Desember jatuh tempo hari ini.',
                ),
              ],
            )),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: NotificationScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengingat Pembayaran Tagihan'), findsOneWidget);
    expect(find.text('Pengumuman'), findsOneWidget);
  });

  testWidgets('CaregiverShellScreen renders live operational KPI stats',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        caregiverDashboardProvider.overrideWith((ref) async =>
            const CaregiverDashboardModel(
              activeChildrenCount: 13,
              todayPresentCount: 11,
              todayNotPickedUpCount: 8,
              todayLatePickupCount: 1,
              pendingRegistrationsCount: 2,
              unpaidInvoicesCount: 4,
              unpaidInvoicesTotal: 2800000,
              unreadNotificationsCount: 3,
            )),
      ],
    );
    addTearDown(container.dispose);

    container.read(authSessionProvider.notifier).setAuthenticated(
          role: AppConstants.roleHeadCaregiver,
          userName: 'Kepala Pengasuh',
          userEmail: 'kepala@example.com',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CaregiverShellScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('11 / 13'), findsOneWidget);
    expect(find.text('Anak Hadir'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
