<?php

namespace App\Http\Requests\Api\V1\Registration;

use Illuminate\Foundation\Http\FormRequest;

class UpdateRegistrationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'package_id' => ['sometimes', 'required', 'integer', 'exists:packages,id'],
            'child_name' => ['sometimes', 'required', 'string', 'max:150'],
            'nickname' => ['nullable', 'string', 'max:80'],
            'gender' => ['sometimes', 'required', 'in:L,P'],
            'birth_place' => ['nullable', 'string', 'max:100'],
            'birth_date' => ['sometimes', 'required', 'date', 'before_or_equal:today'],
            'allergies' => ['nullable', 'string', 'max:1000'],
            'special_notes' => ['nullable', 'string', 'max:1000'],
            'kk_document' => ['nullable', 'file', 'mimes:jpg,jpeg,png,pdf', 'max:5120'],
            'birth_certificate' => ['nullable', 'file', 'mimes:jpg,jpeg,png,pdf', 'max:5120'],
        ];
    }
}
