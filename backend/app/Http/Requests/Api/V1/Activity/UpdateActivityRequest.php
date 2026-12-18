<?php

namespace App\Http\Requests\Api\V1\Activity;

use Illuminate\Foundation\Http\FormRequest;

class UpdateActivityRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id' => ['nullable', 'integer', 'exists:children,id'],
            'activity_date' => ['sometimes', 'required', 'date'],
            'activity_time' => ['sometimes', 'required', 'date_format:H:i'],
            'category' => ['sometimes', 'required', 'string', 'max:60'],
            'title' => ['sometimes', 'required', 'string', 'max:150'],
            'description' => ['nullable', 'string', 'max:2000'],
            'is_shared' => ['sometimes', 'boolean'],
        ];
    }
}
