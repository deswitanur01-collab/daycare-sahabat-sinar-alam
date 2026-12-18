import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routing/app_router.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/floating_pill_nav.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../activities/presentation/daily_monitoring_hub_screen.dart';
import '../../auth/presentation/profile_screen.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../billing/presentation/billing_list_screen.dart';
import '../data/models/dashboard_model.dart';
import '../providers/dashboard_provider.dart';

class ParentShellScreen extends ConsumerStatefulWidget {
  const ParentShellScreen({super.key});

  @override
  ConsumerState<ParentShellScreen> createState() => _ParentShellScreenState();
}

class _ParentShellScreenState extends ConsumerState<ParentShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;

    final pages = [
      _ParentHomeTab(
        userName: user?.name ?? 'Orang Tua',
        onOpenBillingTab: () => setState(() => _currentIndex = 2),
        onOpenActivityTab: () => setState(() => _currentIndex = 1),
      ),
      const DailyMonitoringHubScreen(embedded: true),
      const BillingListScreen(embedded: true),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: pages[_currentIndex],
      bottomNavigationBar: FloatingPillNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          FloatingPillNavItem(
            label: 'Beranda',
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
          ),
          FloatingPillNavItem(
            label: 'Aktivitas',
            icon: Icons.auto_stories_outlined,
            activeIcon: Icons.auto_stories_rounded,
          ),
          FloatingPillNavItem(
            label: 'Tagihan',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
          ),
          FloatingPillNavItem(
            label: 'Profil',
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
          ),
        ],
      ),
    );
  }
}

class _ParentHomeTab extends ConsumerWidget {
  const _ParentHomeTab({
    required this.userName,
    required this.onOpenBillingTab,
    required this.onOpenActivityTab,
  });

  final String userName;
  final VoidCallback onOpenBillingTab;
  final VoidCallback onOpenActivityTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(parentDashboardProvider);
    final unreadCount = dashboardAsync.maybeWhen(
      data: (d) => d.unreadNotificationsCount,
      orElse: () => 0,
    );

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(parentDashboardProvider),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 110),
        child: Column(
          children: [
            CurvedGreenHeader(
              title: 'Dashboard Orang Tua',
              subtitle: 'Halo, $userName',
              trailing: _NotificationBellButton(
                unreadCount: unreadCount,
                onTap: () => context.push(AppRoutes.notifications),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Dashboard Summary Section
                  dashboardAsync.when(
                    loading: () => const BentoCard(
                      backgroundColor: AppColors.mint,
                      borderColor: AppColors.lightMint,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Text('Memuat ringkasan anak hari ini...'),
                        ],
                      ),
                    ),
                    error: (_, _) => BentoCard(
                      backgroundColor: AppColors.mint,
                      borderColor: AppColors.lightMint,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.child_care_rounded,
                            color: AppColors.emerald,
                            size: 30,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Ringkasan live siap ditampilkan saat terhubung ke server.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    data: (data) => _ParentLiveSummary(
                      data: data,
                      onOpenBillingTab: onOpenBillingTab,
                      onOpenActivityTab: onOpenActivityTab,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Menu Layanan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  _QuickMenuCard(
                    icon: Icons.assignment_ind_rounded,
                    iconBg: AppColors.mint,
                    iconColor: AppColors.emerald,
                    title: 'Pendaftaran Anak',
                    subtitle: 'Daftarkan anak & pantau status verifikasi',
                    onTap: () => context.push(AppRoutes.registrations),
                  ),
                  const SizedBox(height: 12),
                  _QuickMenuCard(
                    icon: Icons.face_rounded,
                    iconBg: AppColors.mint,
                    iconColor: AppColors.emerald,
                    title: 'Data Anak Saya',
                    subtitle: 'Lihat profil anak yang aktif terdaftar',
                    onTap: () => context.push(AppRoutes.children),
                  ),
                  const SizedBox(height: 12),
                  _QuickMenuCard(
                    icon: Icons.access_time_filled_rounded,
                    iconBg: AppColors.creamOrange,
                    iconColor: AppColors.warmOrange,
                    title: 'Kehadiran Anak',
                    subtitle: 'Pantau jam masuk & jam jemput harian',
                    onTap: () => context.push(AppRoutes.attendances),
                  ),
                  const SizedBox(height: 12),
                  _QuickMenuCard(
                    icon: Icons.inventory_2_rounded,
                    iconBg: AppColors.mint,
                    iconColor: AppColors.emerald,
                    title: 'Paket & Tarif Layanan',
                    subtitle: 'Lihat daftar tarif harian, mingguan, & bulanan',
                    onTap: () => context.push(AppRoutes.packages),
                  ),
                  const SizedBox(height: 12),
                  _QuickMenuCard(
                    icon: Icons.menu_book_rounded,
                    iconBg: AppColors.mint,
                    iconColor: AppColors.emerald,
                    title: 'Laporan Perkembangan Semester',
                    subtitle: 'Lihat evaluasi KPSP anak setiap 6 bulan',
                    onTap: () => context.push(AppRoutes.reports),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParentLiveSummary extends StatelessWidget {
  const _ParentLiveSummary({
    required this.data,
    required this.onOpenBillingTab,
    required this.onOpenActivityTab,
  });

  final ParentDashboardModel data;
  final VoidCallback onOpenBillingTab;
  final VoidCallback onOpenActivityTab;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.children.isEmpty)
          BentoCard(
            backgroundColor: AppColors.mint,
            borderColor: AppColors.lightMint,
            onTap: () => context.push(AppRoutes.registrations),
            child: Row(
              children: [
                const Icon(
                  Icons.child_care_rounded,
                  color: AppColors.emerald,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belum Ada Anak Aktif',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Ketuk untuk mendaftarkan anak di Sahabat Sinar Alam.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ...data.children.map(
            (child) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BentoCard(
                backgroundColor: AppColors.mint,
                borderColor: AppColors.lightMint,
                onTap: () => context.push('/children/${child.id}'),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.emerald,
                      child: Text(
                        (child.fullName.isNotEmpty ? child.fullName[0] : 'A')
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            child.fullName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (child.packageName != null)
                            Text(
                              child.packageName!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: child.attendanceLabel,
                      tone: child.todayAttendanceStatus == 'checked_in'
                          ? StatusBadgeTone.success
                          : child.isLatePickup
                              ? StatusBadgeTone.danger
                              : StatusBadgeTone.neutral,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (data.unpaidInvoicesCount > 0) ...[
          const SizedBox(height: 4),
          BentoCard(
            backgroundColor: AppColors.creamOrange,
            borderColor: AppColors.warmOrange.withValues(alpha: 0.45),
            onTap: onOpenBillingTab,
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.warmOrange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data.unpaidInvoicesCount} Tagihan Belum Lunas',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        'Total: ${data.formattedUnpaidTotal} · Ketuk untuk bayar',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
        if (data.recentActivities.isNotEmpty) ...[
          const SizedBox(height: 12),
          BentoCard(
            onTap: onOpenActivityTab,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aktivitas Terbaru',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      'Lihat semua',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.emerald,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...data.recentActivities.take(3).map(
                      (act) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• ${act.title} (${act.category})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  const _QuickMenuCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.secondaryText,
          ),
        ],
      ),
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.onTap,
  });

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warmOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
