<?php

namespace App\Http\Requests\Api\V1\Package;

use Illuminate\Foundation\Http\FormRequest;

class StorePackageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:120'],
            'age_group' => ['required', 'string', 'max:80'],
            'min_age_months' => ['nullable', 'integer', 'min:0'],
            'max_age_months' => ['nullable', 'integer', 'gte:min_age_months'],
            'description' => ['nullable', 'string', 'max:1000'],
            'duration_type' => ['required', 'in:daily,weekly,monthly'],
            'price' => ['required', 'numeric', 'min:0'],
            'is_active' => ['sometimes', 'boolean'],
        ];
    }
}
