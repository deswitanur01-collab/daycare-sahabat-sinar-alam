<?php

namespace App\Policies;

use App\Models\Child;
use App\Models\User;

class ChildPolicy
{
    public function view(User $user, Child $child): bool
    {
        return $user->isHeadCaregiver() || $child->parent_id === $user->id;
    }

    public function update(User $user, Child $child): bool
    {
        return $user->isHeadCaregiver() || $child->parent_id === $user->id;
    }
}
