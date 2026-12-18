<?php

namespace App\Http\Requests\Api\V1\Billing;

use Illuminate\Foundation\Http\FormRequest;

class StoreInvoiceRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id' => ['required', 'integer', 'exists:children,id'],
            // registration = biaya pendaftaran, activity = biaya kegiatan (tarif mengikuti paket & usia)
            'type' => ['required', 'in:registration,activity'],
            'billing_period' => ['required', 'string', 'max:30'],
            'title' => ['required', 'string', 'max:150'],
            // Wajib untuk biaya pendaftaran; untuk biaya kegiatan nominal diambil dari paket sesuai usia anak.
            'amount' => ['required_if:type,registration', 'nullable', 'numeric', 'min:1000'],
            // Jika kosong, jatuh tempo = hari tagihan diterbitkan (hari anak masuk / hari pertama masuk).
            'due_date' => ['nullable', 'date'],
            'notes' => ['nullable', 'string', 'max:1000'],
        ];
    }
}
