<?php

namespace App\Http\Requests\Api\V1\Media;

use Illuminate\Foundation\Http\FormRequest;

class StoreMediaRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id' => ['nullable', 'integer', 'exists:children,id'],
            'activity_id' => ['nullable', 'integer', 'exists:daily_activities,id'],
            'file' => ['required', 'file', 'mimes:jpg,jpeg,png,mp4,mov', 'max:20480'],
            'caption' => ['nullable', 'string', 'max:500'],
            'captured_date' => ['nullable', 'date'],
        ];
    }
}
