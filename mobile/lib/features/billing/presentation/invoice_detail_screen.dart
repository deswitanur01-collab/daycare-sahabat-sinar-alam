import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/invoice_model.dart';
import '../data/repositories/billing_repository.dart';
import '../providers/billing_provider.dart';

class InvoiceDetailScreen extends ConsumerStatefulWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final int invoiceId;

  @override
  ConsumerState<InvoiceDetailScreen> createState() =>
      _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends ConsumerState<InvoiceDetailScreen> {
  bool _processing = false;

  Future<void> _payWithMidtrans(InvoiceModel invoice) async {
    setState(() => _processing = true);
    try {
      final payment =
          await ref.read(billingRepositoryProvider).payInvoice(invoice.id);
      ref.invalidate(invoiceDetailProvider(widget.invoiceId));
      ref.invalidate(invoicesProvider);
      ref.invalidate(paymentsProvider);

      final url = payment.paymentUrl;
      if (url != null && url.isNotEmpty) {
        final uri = Uri.parse(url);
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched && mounted) {
          _showPaymentLinkFallbackDialog(payment.orderId, url);
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Transaksi Midtrans dibuat, tetapi URL pembayaran belum tersedia.',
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
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showPaymentLinkFallbackDialog(String orderId, String url) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Halaman Midtrans Sandbox'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order ID: $orderId'),
            const SizedBox(height: 8),
            const Text('Salin/buka tautan berikut di browser:'),
            const SizedBox(height: 4),
            SelectableText(
              url,
              style: const TextStyle(fontSize: 12, color: AppColors.emerald),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _sendReminder(InvoiceModel invoice) async {
    setState(() => _processing = true);
    try {
      await ref.read(billingRepositoryProvider).sendReminder(invoice.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengingat pembayaran berhasil dikirim ke orang tua.'),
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
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _cancelInvoice(InvoiceModel invoice) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Tagihan'),
        content: Text(
          'Yakin ingin membatalkan tagihan "${invoice.title}" (${invoice.invoiceNumber})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _processing = true);
    try {
      await ref.read(billingRepositoryProvider).cancelInvoice(invoice.id);
      ref.invalidate(invoiceDetailProvider(widget.invoiceId));
      ref.invalidate(invoicesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tagihan berhasil dibatalkan.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;
    final invoiceAsync = ref.watch(invoiceDetailProvider(widget.invoiceId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Detail Tagihan',
            subtitle: 'Rincian tagihan & pembayaran Midtrans',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            trailing: IconButton(
              tooltip: 'Perbarui Status',
              onPressed: () =>
                  ref.invalidate(invoiceDetailProvider(widget.invoiceId)),
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: invoiceAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: BentoCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          err.toString(),
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(
                            invoiceDetailProvider(widget.invoiceId),
                          ),
                          child: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (invoice) => RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(invoiceDetailProvider(widget.invoiceId)),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  children: [
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  invoice.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              StatusBadge(
                                label: invoice.statusLabel,
                                tone: invoice.isPaid
                                    ? StatusBadgeTone.success
                                    : invoice.isOverdue
                                        ? StatusBadgeTone.danger
                                        : invoice.isCancelled
                                            ? StatusBadgeTone.neutral
                                            : StatusBadgeTone.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            invoice.invoiceNumber,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.secondaryText),
                          ),
                          const Divider(height: 24),
                          _DetailRow(label: 'Jenis Tagihan', value: invoice.typeLabel),
                          _DetailRow(
                            label: 'Nama Anak',
                            value: invoice.childName ?? 'Anak #${invoice.childId}',
                          ),
                          if (invoice.packageName != null)
                            _DetailRow(
                              label: 'Paket Layanan',
                              value: invoice.packageName!,
                            ),
                          _DetailRow(
                            label: 'Periode',
                            value: invoice.billingPeriod,
                          ),
                          _DetailRow(
                            label: 'Jatuh Tempo',
                            value: invoice.dueDate ?? '-',
                          ),
                          if (invoice.notes != null &&
                              invoice.notes!.isNotEmpty)
                            _DetailRow(label: 'Catatan', value: invoice.notes!),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Tagihan',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                invoice.formattedAmount,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: AppColors.forestGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Parent Midtrans Payment Section
                    if (!isCaregiver && invoice.canPay) ...[
                      BentoCard(
                        backgroundColor: AppColors.mint,
                        borderColor: AppColors.lightMint,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  color: AppColors.emerald,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Pembayaran Midtrans (Sandbox)',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Metode pembayaran tersedia: QRIS, Virtual Account Bank, dan E-Wallet. Anda akan diarahkan ke halaman Midtrans (Sandbox). Status tagihan diperbarui otomatis setelah pembayaran.',
                              style: TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _processing
                                    ? null
                                    : () => _payWithMidtrans(invoice),
                                icon: _processing
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.payment_rounded),
                                label: const Text('Bayar Sekarang (Midtrans)'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Caregiver Actions
                    if (isCaregiver && invoice.canPay) ...[
                      BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tindakan Kepala Pengasuh',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _processing
                                    ? null
                                    : () => _sendReminder(invoice),
                                icon: const Icon(
                                  Icons.notifications_active_rounded,
                                ),
                                label: const Text(
                                  'Kirim Pengingat Pembayaran',
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _processing
                                    ? null
                                    : () => _cancelInvoice(invoice),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.redAccent,
                                  side: const BorderSide(
                                    color: Colors.redAccent,
                                  ),
                                ),
                                icon: const Icon(Icons.cancel_outlined),
                                label: const Text('Batalkan Tagihan'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Payment history for this invoice
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Riwayat Transaksi Tagihan',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          if (invoice.payments.isEmpty)
                            Text(
                              'Belum ada transaksi pembayaran untuk tagihan ini.',
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          else
                            ...invoice.payments.map(
                              (pay) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            pay.orderId,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          Text(
                                            '${pay.paymentMethodLabel} · ${pay.formattedAmount}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusBadge(
                                      label: pay.statusLabel,
                                      tone: pay.transactionStatus ==
                                                  'settlement' ||
                                              pay.transactionStatus == 'capture'
                                          ? StatusBadgeTone.success
                                          : pay.transactionStatus == 'pending'
                                              ? StatusBadgeTone.warning
                                              : StatusBadgeTone.danger,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
