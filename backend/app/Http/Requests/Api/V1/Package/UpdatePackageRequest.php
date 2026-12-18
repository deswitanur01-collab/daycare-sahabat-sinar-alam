<?php

namespace App\Http\Requests\Api\V1\Package;

use Illuminate\Foundation\Http\FormRequest;

class UpdatePackageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'max:120'],
            'age_group' => ['sometimes', 'required', 'string', 'max:80'],
            'min_age_months' => ['nullable', 'integer', 'min:0'],
            'max_age_months' => ['nullable', 'integer'],
            'description' => ['nullable', 'string', 'max:1000'],
            'duration_type' => ['sometimes', 'required', 'in:daily,weekly,monthly'],
            'price' => ['sometimes', 'required', 'numeric', 'min:0'],
            'is_active' => ['sometimes', 'boolean'],
        ];
    }
}
