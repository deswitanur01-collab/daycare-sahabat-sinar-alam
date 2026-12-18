import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routing/app_router.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/floating_pill_nav.dart';
import '../../attendance/presentation/attendance_screen.dart';
import '../../auth/presentation/profile_screen.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/dashboard_model.dart';
import '../providers/dashboard_provider.dart';

class CaregiverShellScreen extends ConsumerStatefulWidget {
  const CaregiverShellScreen({super.key});

  @override
  ConsumerState<CaregiverShellScreen> createState() =>
      _CaregiverShellScreenState();
}

class _CaregiverShellScreenState extends ConsumerState<CaregiverShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;

    final pages = [
      _CaregiverHomeTab(userName: user?.name ?? 'Kepala Pengasuh'),
      const AttendanceScreen(embedded: true),
      const _CaregiverDataMenuTab(),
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
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
          ),
          FloatingPillNavItem(
            label: 'Kehadiran',
            icon: Icons.access_time_outlined,
            activeIcon: Icons.access_time_filled_rounded,
          ),
          FloatingPillNavItem(
            label: 'Anak & Data',
            icon: Icons.groups_outlined,
            activeIcon: Icons.groups_rounded,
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

class _CaregiverHomeTab extends ConsumerWidget {
  const _CaregiverHomeTab({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(caregiverDashboardProvider);
    final unreadCount = dashboardAsync.maybeWhen(
      data: (d) => d.unreadNotificationsCount,
      orElse: () => 0,
    );

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(caregiverDashboardProvider),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 110),
        child: Column(
          children: [
            CurvedGreenHeader(
              title: 'Dashboard Kepala Pengasuh',
              subtitle: 'Selamat bertugas, $userName',
              trailing: InkWell(
                onTap: () => context.push(AppRoutes.notifications),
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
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
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                          Text('Memuat ringkasan operasional...'),
                        ],
                      ),
                    ),
                    error: (_, _) => BentoCard(
                      backgroundColor: AppColors.creamOrange,
                      borderColor: AppColors.warmOrange.withValues(alpha: 0.4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: AppColors.warmOrange,
                            size: 30,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Ringkasan operasional siap dimuat saat terhubung ke server.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    data: (stats) => _CaregiverLiveStats(stats: stats),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Menu Operasional',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  _CaregiverShortcutCard(
                    icon: Icons.fact_check_rounded,
                    iconBg: AppColors.creamOrange,
                    iconColor: AppColors.warmOrange,
                    title: 'Verifikasi Pendaftaran',
                    subtitle: 'Periksa berkas KK & Akta pendaftar baru',
                    onTap: () => context.push(AppRoutes.registrations),
                  ),
                  const SizedBox(height: 12),
                  _CaregiverShortcutCard(
                    icon: Icons.auto_stories_rounded,
                    iconBg: AppColors.mint,
                    iconColor: AppColors.emerald,
                    title: 'Aktivitas, Kondisi & Media',
                    subtitle: 'Catat kegiatan, sarapan/BAB/susu, & foto/video',
                    onTap: () => context.push(AppRoutes.monitoring),
                  ),
                  const SizedBox(height: 12),
                  _CaregiverShortcutCard(
                    icon: Icons.receipt_long_rounded,
                    iconBg: AppColors.creamOrange,
                    iconColor: AppColors.warmOrange,
                    title: 'Tagihan & Transaksi Midtrans',
                    subtitle:
                        'Terbitkan tagihan, kirim pengingat, & pantau pembayaran',
                    onTap: () => context.push(AppRoutes.billing),
                  ),
                  const SizedBox(height: 12),
                  _CaregiverShortcutCard(
                    icon: Icons.menu_book_rounded,
                    iconBg: AppColors.mint,
                    iconColor: AppColors.emerald,
                    title: 'Laporan Perkembangan (KPSP)',
                    subtitle: 'Susun & terbitkan laporan semester anak',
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

class _CaregiverLiveStats extends StatelessWidget {
  const _CaregiverLiveStats({required this.stats});

  final CaregiverDashboardModel stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Anak Hadir',
                value:
                    '${stats.todayPresentCount} / ${stats.activeChildrenCount}',
                bg: AppColors.mint,
                valueColor: AppColors.forestGreen,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: 'Verifikasi',
                value: '${stats.pendingRegistrationsCount}',
                bg: AppColors.creamOrange,
                valueColor: AppColors.warmOrange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: 'Belum Lunas',
                value: '${stats.unpaidInvoicesCount}',
                bg: AppColors.creamOrange,
                valueColor: AppColors.warmOrange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        BentoCard(
          backgroundColor: AppColors.mint,
          borderColor: AppColors.lightMint,
          child: Row(
            children: [
              const Icon(Icons.insights_rounded, color: AppColors.emerald),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Masih di daycare: ${stats.todayNotPickedUpCount} · Terlambat jemput (>17:00): ${stats.todayLatePickupCount} · Total piutang: ${stats.formattedUnpaidTotal}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.bg,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color bg;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      backgroundColor: bg,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CaregiverShortcutCard extends StatelessWidget {
  const _CaregiverShortcutCard({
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

class _CaregiverDataMenuTab extends StatelessWidget {
  const _CaregiverDataMenuTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        children: [
          const CurvedGreenHeader(
            title: 'Anak, Orang Tua & Master Data',
            subtitle: 'Kelola data master, paket, tagihan, & laporan',
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _DataMenuRow(
                  icon: Icons.child_care_rounded,
                  color: AppColors.emerald,
                  title: 'Data Anak',
                  onTap: () => context.push(AppRoutes.children),
                ),
                const SizedBox(height: 12),
                _DataMenuRow(
                  icon: Icons.family_restroom_rounded,
                  color: AppColors.emerald,
                  title: 'Data Orang Tua / Wali',
                  onTap: () => context.push(AppRoutes.parents),
                ),
                const SizedBox(height: 12),
                _DataMenuRow(
                  icon: Icons.fact_check_rounded,
                  color: AppColors.warmOrange,
                  title: 'Verifikasi Pendaftaran',
                  onTap: () => context.push(AppRoutes.registrations),
                ),
                const SizedBox(height: 12),
                _DataMenuRow(
                  icon: Icons.inventory_2_rounded,
                  color: AppColors.emerald,
                  title: 'Paket & Tarif Layanan',
                  onTap: () => context.push(AppRoutes.packages),
                ),
                const SizedBox(height: 12),
                _DataMenuRow(
                  icon: Icons.receipt_long_rounded,
                  color: AppColors.warmOrange,
                  title: 'Tagihan & Transaksi',
                  onTap: () => context.push(AppRoutes.billing),
                ),
                const SizedBox(height: 12),
                _DataMenuRow(
                  icon: Icons.menu_book_rounded,
                  color: AppColors.emerald,
                  title: 'Laporan Perkembangan (KPSP)',
                  onTap: () => context.push(AppRoutes.reports),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DataMenuRow extends StatelessWidget {
  const _DataMenuRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
