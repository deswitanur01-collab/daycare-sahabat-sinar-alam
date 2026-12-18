<?php

namespace App\Services;

use App\Models\Child;
use App\Models\Invoice;
use App\Models\Notification;
use App\Models\Package;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class BillingService
{
    public function __construct(private readonly NotificationService $notificationService) {}

    public function createInvoice(User $creator, array $data): Invoice
    {
        $child = Child::findOrFail($data['child_id']);
        $type = $data['type'];
        $dueDate = $data['due_date'] ?? now()->toDateString();

        if ($type === 'registration') {
            $packageId = $child->package_id;
            $amount = $data['amount'];
        } else {
            // Biaya kegiatan: tarif mengikuti paket (harian/mingguan/bulanan) dan usia anak.
            $package = $this->resolvePackageForChild($child);
            $packageId = $package->id;
            $amount = $package->price;
        }

        if ($amount === null || $amount <= 0) {
            throw ValidationException::withMessages([
                'amount' => ['Nominal tagihan wajib diisi dan lebih dari 0.'],
            ]);
        }

        return DB::transaction(function () use ($creator, $child, $packageId, $amount, $data, $type, $dueDate) {
            $invoice = Invoice::create([
                'invoice_number' => 'INV-'.now()->format('Ymd').'-'.strtoupper(Str::random(6)),
                'type' => $type,
                'child_id' => $child->id,
                'parent_id' => $child->parent_id,
                'package_id' => $packageId,
                'billing_period' => $data['billing_period'],
                'title' => $data['title'],
                'amount' => $amount,
                'due_date' => $dueDate,
                'status' => 'unpaid',
                'notes' => $data['notes'] ?? null,
                'created_by' => $creator->id,
            ]);

            $formattedAmount = number_format((float) $invoice->amount, 0, ',', '.');
            $this->notificationService->send(
                $child->parent_id,
                'invoice_created',
                'Tagihan Baru Diterbitkan',
                "Tagihan {$invoice->title} untuk {$child->full_name} sebesar Rp {$formattedAmount} jatuh tempo {$invoice->due_date->format('d-m-Y')}.",
                Invoice::class,
                $invoice->id
            );

            return $invoice->load(['child', 'parent', 'package']);
        });
    }

    /**
     * Pilih paket dengan jenis durasi yang sama seperti paket anak (harian/mingguan/bulanan)
     * dan rentang usia yang sesuai dengan usia anak saat ini.
     */
    private function resolvePackageForChild(Child $child): Package
    {
        $current = Package::findOrFail($child->package_id);
        $ageInMonths = (int) $child->birth_date->diffInMonths(now());

        $tier = Package::query()
            ->where('is_active', true)
            ->where('duration_type', $current->duration_type)
            ->whereNotNull('min_age_months')
            ->where('min_age_months', '<=', $ageInMonths)
            ->where(function ($q) use ($ageInMonths) {
                $q->whereNull('max_age_months')->orWhere('max_age_months', '>=', $ageInMonths);
            })
            ->orderByDesc('min_age_months')
            ->first();

        return $tier ?? $current;
    }

    public function cancelInvoice(Invoice $invoice): Invoice
    {
        if ($invoice->status === 'paid') {
            throw ValidationException::withMessages([
                'status' => ['Tagihan yang sudah lunas tidak dapat dibatalkan.'],
            ]);
        }

        $invoice->update(['status' => 'cancelled']);

        return $invoice->fresh(['child', 'parent', 'package']);
    }

    public function sendDueReminder(Invoice $invoice): Notification
    {
        if (! in_array($invoice->status, ['unpaid', 'pending'], true)) {
            throw ValidationException::withMessages([
                'status' => ['Pengingat hanya dapat dikirim untuk tagihan yang belum lunas.'],
            ]);
        }

        $invoice->loadMissing('child');
        $formattedAmount = number_format((float) $invoice->amount, 0, ',', '.');
        $isOverdue = $invoice->due_date && $invoice->due_date->isPast() && ! $invoice->due_date->isToday();
        $dueText = $invoice->due_date ? $invoice->due_date->format('d-m-Y') : '-';
        $childName = $invoice->child?->full_name ?? 'anak Anda';

        $body = $isOverdue
            ? "Pengingat: Tagihan {$invoice->title} untuk {$childName} sebesar Rp {$formattedAmount} telah melewati jatuh tempo ({$dueText}). Mohon segera lakukan pembayaran."
            : "Pengingat: Tagihan {$invoice->title} untuk {$childName} sebesar Rp {$formattedAmount} jatuh tempo pada {$dueText}.";

        return $this->notificationService->send(
            $invoice->parent_id,
            'invoice_due_reminder',
            'Pengingat Pembayaran Tagihan',
            $body,
            Invoice::class,
            $invoice->id
        );
    }

    /**
     * Kirim pengingat jatuh tempo untuk semua tagihan belum lunas yang jatuh tempo <= hari ini
     * (maksimal 1 kali per tagihan per hari agar tidak spam).
     */
    public function sendDueReminders(): int
    {
        $today = now()->toDateString();
        $invoices = Invoice::with('child')
            ->whereIn('status', ['unpaid', 'pending'])
            ->whereDate('due_date', '<=', $today)
            ->get();

        $sentCount = 0;
        foreach ($invoices as $invoice) {
            $alreadySentToday = Notification::query()
                ->where('user_id', $invoice->parent_id)
                ->where('type', 'invoice_due_reminder')
                ->where('reference_type', Invoice::class)
                ->where('reference_id', $invoice->id)
                ->whereDate('created_at', $today)
                ->exists();

            if (! $alreadySentToday) {
                $this->sendDueReminder($invoice);
                $sentCount++;
            }
        }

        return $sentCount;
    }
}
