<?php

namespace App\Http\Requests\Api\V1\Condition;

use Illuminate\Foundation\Http\FormRequest;

class StoreConditionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id' => ['required', 'integer', 'exists:children,id'],
            'recorded_date' => ['required', 'date'],
            'breakfast' => ['nullable', 'string', 'max:120'],
            'bowel_movement' => ['nullable', 'string', 'max:120'],
            'milk_intake' => ['nullable', 'string', 'max:120'],
            'health_status' => ['required', 'string', 'max:100'],
            'private_notes' => ['nullable', 'string', 'max:2000'],
        ];
    }
}
