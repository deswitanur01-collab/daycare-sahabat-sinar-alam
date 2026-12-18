<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class InvoiceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'invoice_number' => $this->invoice_number,
            'type' => $this->type,
            'child_id' => $this->child_id,
            'parent_id' => $this->parent_id,
            'package_id' => $this->package_id,
            'billing_period' => $this->billing_period,
            'title' => $this->title,
            'amount' => (float) $this->amount,
            'due_date' => $this->due_date?->toDateString(),
            'status' => $this->status,
            'notes' => $this->notes,
            'child' => new ChildResource($this->whenLoaded('child')),
            'parent' => new UserResource($this->whenLoaded('parent')),
            'package' => new PackageResource($this->whenLoaded('package')),
            'payments' => PaymentResource::collection($this->whenLoaded('payments')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
