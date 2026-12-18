<?php

namespace App\Http\Requests\Api\V1\Child;

use Illuminate\Foundation\Http\FormRequest;

class UpdateChildRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'full_name' => ['sometimes', 'required', 'string', 'max:150'],
            'nickname' => ['nullable', 'string', 'max:80'],
            'gender' => ['sometimes', 'required', 'in:L,P'],
            'birth_place' => ['nullable', 'string', 'max:100'],
            'birth_date' => ['sometimes', 'required', 'date', 'before_or_equal:today'],
            'allergies' => ['nullable', 'string', 'max:1000'],
            'special_notes' => ['nullable', 'string', 'max:1000'],
            'package_id' => ['sometimes', 'integer', 'exists:packages,id'],
            'status' => ['sometimes', 'in:active,inactive,graduated'],
        ];
    }
}
