import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../providers/child_provider.dart';

class ChildListScreen extends ConsumerStatefulWidget {
  const ChildListScreen({super.key});

  @override
  ConsumerState<ChildListScreen> createState() => _ChildListScreenState();
}

class _ChildListScreenState extends ConsumerState<ChildListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isParent = ref.watch(authSessionProvider).isParent;
    final childrenAsync =
        ref.watch(childrenListProvider(_query.isEmpty ? null : _query));

    return Scaffold(
      body: Column(
        children: [
          CurvedGreenHeader(
            title: isParent ? 'Anak Saya' : 'Data Anak',
            subtitle: isParent
                ? 'Daftar anak Anda yang terdaftar aktif'
                : 'Kelola seluruh data anak daycare',
            trailing: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama anak...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
              onSubmitted: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: childrenAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (children) {
                if (children.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: BentoCard(
                        child: Text('Belum ada data anak.'),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(
                      childrenListProvider(_query.isEmpty ? null : _query)),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: children.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final child = children[index];
                      final (label, tone) = switch (child.status) {
                        'active' => ('Aktif', StatusBadgeTone.success),
                        'graduated' => ('Lulus', StatusBadgeTone.neutral),
                        _ => ('Nonaktif', StatusBadgeTone.warning),
                      };

                      return BentoCard(
                        onTap: () => context.push('/children/${child.id}'),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.mint,
                              child: Text(
                                child.fullName.isNotEmpty
                                    ? child.fullName[0].toUpperCase()
                                    : 'A',
                                style: const TextStyle(
                                  color: AppColors.emerald,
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
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    child.package?.name ?? 'Paket Layanan',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  if (child.parent != null && !isParent)
                                    Text(
                                      'Wali: ${child.parent!.name}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            StatusBadge(label: label, tone: tone),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
