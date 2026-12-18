<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PackageResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'age_group' => $this->age_group,
            'min_age_months' => $this->min_age_months,
            'max_age_months' => $this->max_age_months,
            'description' => $this->description,
            'duration_type' => $this->duration_type,
            'price' => (float) $this->price,
            'is_active' => $this->is_active,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
