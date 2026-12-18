<?php

namespace App\Http\Requests\Api\V1\Condition;

use Illuminate\Foundation\Http\FormRequest;

class UpdateConditionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'recorded_date' => ['sometimes', 'required', 'date'],
            'breakfast' => ['nullable', 'string', 'max:120'],
            'bowel_movement' => ['nullable', 'string', 'max:120'],
            'milk_intake' => ['nullable', 'string', 'max:120'],
            'health_status' => ['sometimes', 'required', 'string', 'max:100'],
            'private_notes' => ['nullable', 'string', 'max:2000'],
        ];
    }
}
