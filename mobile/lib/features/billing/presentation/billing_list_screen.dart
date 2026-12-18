import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../children/data/models/child_model.dart';
import '../../children/providers/child_provider.dart';
import '../data/models/invoice_model.dart';
import '../data/models/payment_model.dart';
import '../data/repositories/billing_repository.dart';
import '../providers/billing_provider.dart';

class BillingListScreen extends ConsumerStatefulWidget {
  const BillingListScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<BillingListScreen> createState() => _BillingListScreenState();
}

class _BillingListScreenState extends ConsumerState<BillingListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _sendingReminders = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _sendBatchReminders() async {
    setState(() => _sendingReminders = true);
    try {
      final count =
          await ref.read(billingRepositoryProvider).sendDueReminders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count > 0
                  ? 'Berhasil mengirim $count pengingat tagihan jatuh tempo.'
                  : 'Tidak ada tagihan jatuh tempo baru yang perlu diingatkan hari ini.',
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingReminders = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;

    final content = Column(
      children: [
        CurvedGreenHeader(
          title: isCaregiver ? 'Tagihan & Transaksi' : 'Tagihan & Pembayaran',
          subtitle: isCaregiver
              ? 'Kelola tagihan pendaftaran/kegiatan & pantau Midtrans'
              : 'Lihat tagihan aktif dan bayar via Midtrans (Sandbox)',
          leading: widget.embedded
              ? null
              : IconButton(
                  icon:
                      const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
          trailing: isCaregiver
              ? IconButton(
                  tooltip: 'Kirim Pengingat Jatuh Tempo',
                  onPressed: _sendingReminders ? null : _sendBatchReminders,
                  icon: _sendingReminders
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.white,
                        ),
                )
              : null,
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            indicator: BoxDecoration(
              color: AppColors.emerald,
              borderRadius: BorderRadius.circular(12),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.secondaryText,
            tabs: const [
              Tab(text: 'Daftar Tagihan'),
              Tab(text: 'Riwayat Transaksi'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _InvoicesTab(
                isCaregiver: isCaregiver,
                embedded: widget.embedded,
              ),
              _PaymentsTab(embedded: widget.embedded),
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return Container(color: AppColors.background, child: content);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: isCaregiver
          ? FloatingActionButton.extended(
              onPressed: () => _openCreateInvoiceDialog(context, ref),
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Tagihan'),
            )
          : null,
      body: content,
    );
  }

  Future<void> _openCreateInvoiceDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    List<ChildModel> children;
    try {
      children = await ref.read(childrenListProvider(null).future);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat daftar anak: $e')),
        );
      }
      return;
    }

    if (!context.mounted) return;
    if (children.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada data anak aktif untuk dibuatkan tagihan.'),
        ),
      );
      return;
    }

    int selectedChildId = children.first.id;
    String selectedType = 'activity';
    final periodCtrl = TextEditingController(
      text: DateFormat('yyyy-MM').format(DateTime.now()),
    );
    final titleCtrl = TextEditingController(
      text: 'Biaya Kegiatan ${DateFormat('MMMM yyyy').format(DateTime.now())}',
    );
    final amountCtrl = TextEditingController();
    final dueDateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final notesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Buat Tagihan Baru'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: selectedChildId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Pilih Anak'),
                        items: children
                            .map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.fullName),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() => selectedChildId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration:
                            const InputDecoration(labelText: 'Jenis Tagihan'),
                        items: const [
                          DropdownMenuItem(
                            value: 'activity',
                            child: Text('Biaya Kegiatan (Tarif Otomatis)'),
                          ),
                          DropdownMenuItem(
                            value: 'registration',
                            child: Text('Biaya Pendaftaran (Manual)'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() {
                              selectedType = v;
                              if (v == 'registration') {
                                titleCtrl.text = 'Biaya Pendaftaran Anak';
                              } else {
                                titleCtrl.text =
                                    'Biaya Kegiatan ${DateFormat('MMMM yyyy').format(DateTime.now())}';
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      if (selectedType == 'activity')
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Nominal biaya kegiatan dihitung otomatis oleh server berdasarkan paket & usia anak (< 1 thn / ≥ 1 thn).',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.forestGreen,
                            ),
                          ),
                        )
                      else
                        TextFormField(
                          controller: amountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Nominal Biaya Pendaftaran (Rp)',
                            hintText: 'Contoh: 250000',
                          ),
                          validator: (v) {
                            if (selectedType != 'registration') return null;
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed < 1000) {
                              return 'Minimal Rp 1.000';
                            }
                            return null;
                          },
                        ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: titleCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Judul Tagihan'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Judul wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: periodCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Periode (YYYY-MM)',
                          hintText: '2026-12',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Periode wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: dueDateCtrl,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Jatuh Tempo',
                          suffixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            dueDateCtrl.text =
                                DateFormat('yyyy-MM-dd').format(picked);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan (Opsional)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    try {
                      await ref.read(billingRepositoryProvider).createInvoice(
                            childId: selectedChildId,
                            type: selectedType,
                            billingPeriod: periodCtrl.text.trim(),
                            title: titleCtrl.text.trim(),
                            amount: selectedType == 'registration'
                                ? double.tryParse(amountCtrl.text.trim())
                                : null,
                            dueDate: dueDateCtrl.text.trim(),
                            notes: notesCtrl.text.trim(),
                          );
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(true);
                      }
                    } on ApiException catch (e) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    }
                  },
                  child: const Text('Terbitkan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created == true) {
      ref.invalidate(invoicesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tagihan berhasil diterbitkan & notifikasi dikirim ke orang tua.',
            ),
          ),
        );
      }
    }
  }
}

class _InvoicesTab extends ConsumerWidget {
  const _InvoicesTab({required this.isCaregiver, required this.embedded});

  final bool isCaregiver;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(invoiceFilterProvider);
    final invoicesAsync = ref.watch(invoicesProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
          child: Row(
            children: [
              _FilterChipButton(
                label: 'Semua',
                selected: activeFilter == 'all',
                onTap: () =>
                    ref.read(invoiceFilterProvider.notifier).setFilter('all'),
              ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'Belum Lunas',
                selected: activeFilter == 'unpaid',
                onTap: () => ref
                    .read(invoiceFilterProvider.notifier)
                    .setFilter('unpaid'),
              ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'Lunas',
                selected: activeFilter == 'paid',
                onTap: () =>
                    ref.read(invoiceFilterProvider.notifier).setFilter('paid'),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(invoicesProvider),
            child: invoicesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  BentoCard(
                    child: Column(
                      children: [
                        Text(
                          err.toString(),
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(invoicesProvider),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              data: (invoices) {
                if (invoices.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: const [
                      BentoCard(
                        child: Text(
                          'Belum ada data tagihan pada filter ini.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                }

                final dueOrOverdue = invoices
                    .where((inv) => inv.canPay)
                    .toList();

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    embedded ? 110 : 96,
                  ),
                  itemCount:
                      invoices.length + (!isCaregiver && dueOrOverdue.isNotEmpty ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (!isCaregiver && dueOrOverdue.isNotEmpty) {
                      if (index == 0) {
                        final firstDue = dueOrOverdue.first;
                        return BentoCard(
                          backgroundColor: AppColors.creamOrange,
                          borderColor:
                              AppColors.warmOrange.withValues(alpha: 0.45),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active_rounded,
                                color: AppColors.warmOrange,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Pengingat: Anda memiliki ${dueOrOverdue.length} tagihan belum lunas (${firstDue.title}, jatuh tempo ${firstDue.dueDate ?? '-'}).',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.mainText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      final invoice = invoices[index - 1];
                      return _InvoiceCard(
                        invoice: invoice,
                        isCaregiver: isCaregiver,
                      );
                    }

                    final invoice = invoices[index];
                    return _InvoiceCard(
                      invoice: invoice,
                      isCaregiver: isCaregiver,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.isCaregiver});

  final InvoiceModel invoice;
  final bool isCaregiver;

  StatusBadgeTone _badgeTone() {
    if (invoice.isPaid) return StatusBadgeTone.success;
    if (invoice.isOverdue) return StatusBadgeTone.danger;
    if (invoice.isCancelled) return StatusBadgeTone.neutral;
    return StatusBadgeTone.warning;
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      onTap: () => context.push('/invoices/${invoice.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  invoice.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusBadge(label: invoice.statusLabel, tone: _badgeTone()),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${invoice.typeLabel} · ${invoice.childName ?? 'Anak #${invoice.childId}'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.secondaryText,
                ),
          ),
          if (invoice.packageName != null) ...[
            const SizedBox(height: 2),
            Text(
              invoice.packageName!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                  ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoice.formattedAmount,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    'Jatuh tempo: ${invoice.dueDate ?? '-'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              if (!isCaregiver && invoice.canPay)
                ElevatedButton(
                  onPressed: () => context.push('/invoices/${invoice.id}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('Bayar'),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.secondaryText,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentsTab extends ConsumerWidget {
  const _PaymentsTab({required this.embedded});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(paymentsProvider),
      child: paymentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            BentoCard(
              child: Text(
                err.toString(),
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
        data: (payments) {
          if (payments.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                BentoCard(
                  child: Text(
                    'Belum ada riwayat transaksi pembayaran Midtrans.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(20, 12, 20, embedded ? 110 : 96),
            itemCount: payments.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _PaymentCard(
              payment: payments[index],
            ),
          );
        },
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment});

  final PaymentModel payment;

  StatusBadgeTone _tone() {
    switch (payment.transactionStatus) {
      case 'settlement':
      case 'capture':
        return StatusBadgeTone.success;
      case 'pending':
        return StatusBadgeTone.warning;
      default:
        return StatusBadgeTone.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      onTap: () => context.push('/invoices/${payment.invoiceId}'),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payments_rounded,
              color: AppColors.emerald,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.invoiceTitle ?? payment.orderId,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${payment.paymentMethodLabel} · ${payment.formattedAmount}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                ),
                if (payment.childName != null)
                  Text(
                    payment.childName!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          StatusBadge(label: payment.statusLabel, tone: _tone()),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.mint,
      labelStyle: TextStyle(
        color: selected ? AppColors.forestGreen : AppColors.secondaryText,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: selected ? AppColors.emerald : AppColors.border,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
