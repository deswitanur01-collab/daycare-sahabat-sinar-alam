<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Billing\StoreInvoiceRequest;
use App\Http\Resources\Api\V1\InvoiceResource;
use App\Models\Invoice;
use App\Services\BillingService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class InvoiceController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly BillingService $billingService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Invoice::with(['child', 'package'])
            ->orderByDesc('due_date')
            ->orderByDesc('id');

        if ($user->isParent()) {
            $query->where('parent_id', $user->id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->input('status'));
        }

        if ($request->filled('child_id')) {
            $query->where('child_id', $request->integer('child_id'));
        }

        if ($request->filled('billing_period')) {
            $query->where('billing_period', $request->input('billing_period'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            InvoiceResource::collection($paginator->items()),
            'Daftar tagihan berhasil diambil.'
        );
    }

    public function store(StoreInvoiceRequest $request): JsonResponse
    {
        $invoice = $this->billingService->createInvoice($request->user(), $request->validated());

        return $this->successResponse(
            new InvoiceResource($invoice),
            'Tagihan berhasil diterbitkan.',
            201
        );
    }

    public function show(Invoice $invoice): JsonResponse
    {
        Gate::authorize('view', $invoice);

        $invoice->load(['child', 'parent', 'package', 'payments']);

        return $this->successResponse(
            new InvoiceResource($invoice),
            'Detail tagihan berhasil diambil.'
        );
    }

    public function cancel(Invoice $invoice): JsonResponse
    {
        $cancelled = $this->billingService->cancelInvoice($invoice);

        return $this->successResponse(
            new InvoiceResource($cancelled),
            'Tagihan berhasil dibatalkan.'
        );
    }

    public function remind(Invoice $invoice): JsonResponse
    {
        $notification = $this->billingService->sendDueReminder($invoice);

        return $this->successResponse(
            [
                'notification_id' => $notification->id,
                'invoice_id' => $invoice->id,
            ],
            'Pengingat pembayaran berhasil dikirim ke orang tua.'
        );
    }

    public function sendDueReminders(): JsonResponse
    {
        $sentCount = $this->billingService->sendDueReminders();

        return $this->successResponse(
            ['sent_count' => $sentCount],
            $sentCount > 0
                ? "Berhasil mengirim {$sentCount} pengingat tagihan jatuh tempo."
                : 'Tidak ada tagihan jatuh tempo baru yang perlu diingatkan hari ini.'
        );
    }
}
