<?php

namespace App\Console\Commands;

use App\Services\BillingService;
use Illuminate\Console\Command;

class SendDueInvoiceReminders extends Command
{
    protected $signature = 'billing:send-due-reminders';

    protected $description = 'Kirim notifikasi pengingat pembayaran dalam aplikasi untuk tagihan jatuh tempo.';

    public function handle(BillingService $billingService): int
    {
        $count = $billingService->sendDueReminders();
        $this->info("Pengingat jatuh tempo terkirim: {$count}");

        return self::SUCCESS;
    }
}
