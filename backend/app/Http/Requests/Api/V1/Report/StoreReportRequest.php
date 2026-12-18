<?php

namespace App\Http\Requests\Api\V1\Report;

use Illuminate\Foundation\Http\FormRequest;

class StoreReportRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id' => ['required', 'integer', 'exists:children,id'],
            'semester' => ['required', 'in:ganjil,genap'],
            'academic_year' => ['required', 'string', 'max:20'],
            'age_in_months' => ['nullable', 'integer', 'min:0', 'max:120'],
            'fine_motor_notes' => ['nullable', 'string', 'max:3000'],
            'gross_motor_notes' => ['nullable', 'string', 'max:3000'],
            'language_speech_notes' => ['nullable', 'string', 'max:3000'],
            'social_independence_notes' => ['nullable', 'string', 'max:3000'],
            'conclusion' => ['nullable', 'string', 'max:3000'],
            'recommendation' => ['nullable', 'string', 'max:3000'],
        ];
    }
}
