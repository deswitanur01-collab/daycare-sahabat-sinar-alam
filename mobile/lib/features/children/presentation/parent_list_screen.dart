import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/child_provider.dart';

class ParentListScreen extends ConsumerStatefulWidget {
  const ParentListScreen({super.key});

  @override
  ConsumerState<ParentListScreen> createState() => _ParentListScreenState();
}

class _ParentListScreenState extends ConsumerState<ParentListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parentsAsync =
        ref.watch(parentsListProvider(_query.isEmpty ? null : _query));

    return Scaffold(
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Data Orang Tua / Wali',
            subtitle: 'Daftar akun orang tua terdaftar',
            trailing: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Cari nama, email, atau nomor HP...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onSubmitted: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: parentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (parents) {
                if (parents.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: BentoCard(child: Text('Belum ada data orang tua.')),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: parents.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = parents[index];
                    return BentoCard(
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.mint,
                            child: Text(
                              item.user.name.isNotEmpty
                                  ? item.user.name[0].toUpperCase()
                                  : 'O',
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
                                Text(item.user.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                Text(
                                  '${item.user.phone} • ${item.user.email}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (item.user.parentProfile?.address != null)
                                  Text(
                                    item.user.parentProfile!.address!,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: '${item.childrenCount} Anak',
                            tone: StatusBadgeTone.success,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
