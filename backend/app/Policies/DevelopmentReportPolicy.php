<?php

namespace App\Policies;

use App\Models\DevelopmentReport;
use App\Models\User;

class DevelopmentReportPolicy
{
    public function view(User $user, DevelopmentReport $report): bool
    {
        if ($user->isHeadCaregiver()) {
            return true;
        }

        return $report->status === 'published'
            && $report->child?->parent_id === $user->id;
    }
}
