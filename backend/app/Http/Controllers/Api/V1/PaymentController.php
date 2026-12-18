<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\PaymentResource;
use App\Models\Invoice;
use App\Models\Payment;
use App\Services\MidtransService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class PaymentController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly MidtransService $midtransService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Payment::with(['invoice.child'])
            ->latest();

        if ($user->isParent()) {
            $query->whereHas('invoice', fn ($q) => $q->where('parent_id', $user->id));
        }

        if ($request->filled('transaction_status')) {
            $query->where('transaction_status', $request->input('transaction_status'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            PaymentResource::collection($paginator->items()),
            'Riwayat pembayaran berhasil diambil.'
        );
    }

    public function pay(Request $request, Invoice $invoice): JsonResponse
    {
        Gate::authorize('pay', $invoice);

        $payment = $this->midtransService->createSnapTransaction($invoice, $request->user());

        return $this->successResponse(
            new PaymentResource($payment),
            'Transaksi pembayaran berhasil dibuat.',
            201
        );
    }

    public function webhook(Request $request): JsonResponse
    {
        $payment = $this->midtransService->handleWebhook($request->all());

        return $this->successResponse(
            new PaymentResource($payment),
            'Webhook Midtrans berhasil diproses.'
        );
    }
}
