<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class MidtransService
{
    public function __construct(private readonly NotificationService $notificationService) {}

    public function createSnapTransaction(Invoice $invoice, User $parent): Payment
    {
        if (in_array($invoice->status, ['paid', 'cancelled'], true)) {
            throw ValidationException::withMessages([
                'invoice' => ['Tagihan ini sudah lunas atau dibatalkan.'],
            ]);
        }

        $serverKey = (string) config('midtrans.server_key');
        if ($serverKey === '') {
            throw ValidationException::withMessages([
                'midtrans' => ['Konfigurasi Midtrans Server Key belum diatur di server.'],
            ]);
        }

        $orderId = 'SSA-'.$invoice->id.'-'.now()->format('YmdHis').'-'.strtoupper(Str::random(4));
        $grossAmount = (int) round((float) $invoice->amount);

        $payload = [
            'transaction_details' => [
                'order_id' => $orderId,
                'gross_amount' => $grossAmount,
            ],
            'customer_details' => [
                'first_name' => $parent->name,
                'email' => $parent->email,
                'phone' => $parent->phone,
            ],
            'item_details' => [
                [
                    'id' => (string) $invoice->id,
                    'price' => $grossAmount,
                    'quantity' => 1,
                    'name' => Str::limit($invoice->title, 50, ''),
                ],
            ],
        ];

        $response = Http::withBasicAuth($serverKey, '')
            ->acceptJson()
            ->post(config('midtrans.snap_base_url').'/transactions', $payload);

        if ($response->failed()) {
            throw ValidationException::withMessages([
                'midtrans' => ['Gagal membuat transaksi pembayaran ke Midtrans.'],
            ]);
        }

        $body = $response->json();

        return DB::transaction(function () use ($invoice, $orderId, $grossAmount, $body) {
            $payment = Payment::create([
                'invoice_id' => $invoice->id,
                'order_id' => $orderId,
                'snap_token' => $body['token'] ?? null,
                'payment_url' => $body['redirect_url'] ?? null,
                'gross_amount' => $grossAmount,
                'transaction_status' => 'pending',
            ]);

            $invoice->update(['status' => 'pending']);

            return $payment->load('invoice');
        });
    }

    public function verifySignature(array $payload): bool
    {
        $orderId = (string) ($payload['order_id'] ?? '');
        $statusCode = (string) ($payload['status_code'] ?? '');
        $grossAmount = (string) ($payload['gross_amount'] ?? '');
        $signatureKey = (string) ($payload['signature_key'] ?? '');
        $serverKey = (string) config('midtrans.server_key');

        if ($orderId === '' || $statusCode === '' || $grossAmount === '' || $signatureKey === '' || $serverKey === '') {
            return false;
        }

        $expected = hash('sha512', $orderId.$statusCode.$grossAmount.$serverKey);

        return hash_equals($expected, $signatureKey);
    }

    public function handleWebhook(array $payload): Payment
    {
        if (! $this->verifySignature($payload)) {
            abort(403, 'Invalid Midtrans signature.');
        }

        $payment = Payment::where('order_id', $payload['order_id'])->firstOrFail();
        $txStatus = (string) ($payload['transaction_status'] ?? 'pending');
        $fraudStatus = (string) ($payload['fraud_status'] ?? '');

        return DB::transaction(function () use ($payment, $payload, $txStatus, $fraudStatus) {
            $isPaid = $txStatus === 'settlement'
                || ($txStatus === 'capture' && $fraudStatus !== 'challenge');

            $payment->update([
                'transaction_status' => $txStatus,
                'payment_type' => $payload['payment_type'] ?? $payment->payment_type,
                'transaction_id' => $payload['transaction_id'] ?? $payment->transaction_id,
                'paid_at' => $isPaid ? ($payment->paid_at ?? now()) : $payment->paid_at,
                'raw_payload' => $payload,
            ]);

            $invoice = $payment->invoice;

            if ($isPaid && $invoice->status !== 'paid') {
                $invoice->update(['status' => 'paid']);

                $this->notificationService->send(
                    $invoice->parent_id,
                    'payment_success',
                    'Pembayaran Berhasil',
                    "Pembayaran tagihan {$invoice->title} ({$invoice->invoice_number}) telah lunas.",
                    Invoice::class,
                    $invoice->id
                );

                $this->notificationService->notifyHeadCaregivers(
                    'payment_received',
                    'Pembayaran Tagihan Diterima',
                    "Tagihan {$invoice->invoice_number} ({$invoice->title}) telah dibayar lunas.",
                    Invoice::class,
                    $invoice->id
                );
            } elseif ($txStatus === 'expire' && $invoice->status !== 'paid') {
                $invoice->update(['status' => 'expired']);
            } elseif (in_array($txStatus, ['cancel', 'deny'], true) && $invoice->status !== 'paid') {
                $invoice->update(['status' => 'unpaid']);
            }

            return $payment->fresh('invoice');
        });
    }
}
