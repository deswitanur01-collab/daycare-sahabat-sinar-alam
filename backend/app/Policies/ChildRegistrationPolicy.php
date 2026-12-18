<?php

namespace App\Policies;

use App\Models\ChildRegistration;
use App\Models\User;

class ChildRegistrationPolicy
{
    public function view(User $user, ChildRegistration $registration): bool
    {
        return $user->isHeadCaregiver() || $registration->parent_id === $user->id;
    }

    public function update(User $user, ChildRegistration $registration): bool
    {
        return $user->isParent() && $registration->parent_id === $user->id;
    }

    public function verify(User $user, ChildRegistration $registration): bool
    {
        return $user->isHeadCaregiver();
    }
}
