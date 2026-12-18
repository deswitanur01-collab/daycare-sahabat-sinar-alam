<?php

namespace App\Http\Requests\Api\V1\Activity;

use Illuminate\Foundation\Http\FormRequest;

class StoreActivityRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id' => ['nullable', 'required_if:is_shared,false', 'integer', 'exists:children,id'],
            'activity_date' => ['required', 'date'],
            'activity_time' => ['required', 'date_format:H:i'],
            'category' => ['required', 'string', 'max:60'],
            'title' => ['required', 'string', 'max:150'],
            'description' => ['nullable', 'string', 'max:2000'],
            'is_shared' => ['sometimes', 'boolean'],
        ];
    }
}
