<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'invoice_id' => $this->invoice_id,
            'order_id' => $this->order_id,
            'snap_token' => $this->snap_token,
            'payment_url' => $this->payment_url,
            'payment_type' => $this->payment_type,
            'gross_amount' => (float) $this->gross_amount,
            'transaction_status' => $this->transaction_status,
            'transaction_id' => $this->transaction_id,
            'paid_at' => $this->paid_at?->toIso8601String(),
            'invoice' => new InvoiceResource($this->whenLoaded('invoice')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
