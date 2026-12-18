<?php

namespace App\Services;

use App\Http\Resources\Api\V1\DailyActivityResource;
use App\Models\Attendance;
use App\Models\Child;
use App\Models\ChildRegistration;
use App\Models\DailyActivity;
use App\Models\Invoice;
use App\Models\Notification;
use App\Models\User;

class DashboardService
{
    public function forParent(User $parent): array
    {
        $today = now()->toDateString();

        $children = Child::with(['package'])
            ->where('parent_id', $parent->id)
            ->orderBy('full_name')
            ->get();

        $todayAttendances = Attendance::whereIn('child_id', $children->pluck('id'))
            ->whereDate('attendance_date', $today)
            ->get()
            ->keyBy('child_id');

        $childrenSummary = $children->map(function (Child $child) use ($todayAttendances) {
            $att = $todayAttendances->get($child->id);
            $todayStatus = 'not_arrived';
            if ($att) {
                $todayStatus = $att->check_out_at ? 'checked_out' : 'checked_in';
            }

            return [
                'id' => $child->id,
                'full_name' => $child->full_name,
                'nickname' => $child->nickname,
                'status' => $child->status,
                'package_name' => $child->package?->name,
                'today_attendance_status' => $todayStatus,
                'check_in_at' => $att?->check_in_at?->toIso8601String(),
                'check_out_at' => $att?->check_out_at?->toIso8601String(),
                'is_late_pickup' => $att?->is_late_pickup ?? false,
            ];
        });

        $recentActivities = DailyActivity::with(['child'])
            ->where(function ($q) use ($parent) {
                $q->where('is_shared', true)
                    ->orWhereHas('child', fn ($cq) => $cq->where('parent_id', $parent->id));
            })
            ->orderByDesc('activity_date')
            ->orderByDesc('activity_time')
            ->limit(5)
            ->get();

        $unpaidInvoices = Invoice::where('parent_id', $parent->id)
            ->whereIn('status', ['unpaid', 'pending', 'expired']);

        return [
            'role' => 'parent',
            'children_count' => $children->count(),
            'children' => $childrenSummary,
            'recent_activities' => DailyActivityResource::collection($recentActivities),
            'unpaid_invoices_count' => (clone $unpaidInvoices)->count(),
            'unpaid_invoices_total' => (float) (clone $unpaidInvoices)->sum('amount'),
            'unread_notifications_count' => Notification::where('user_id', $parent->id)
                ->whereNull('read_at')
                ->count(),
        ];
    }

    public function forHeadCaregiver(User $caregiver): array
    {
        $today = now()->toDateString();

        $todayAttendances = Attendance::whereDate('attendance_date', $today);

        $unpaidInvoices = Invoice::whereIn('status', ['unpaid', 'pending', 'expired']);

        return [
            'role' => 'head_caregiver',
            'active_children_count' => Child::where('status', 'active')->count(),
            'today_present_count' => (clone $todayAttendances)->count(),
            'today_not_picked_up_count' => (clone $todayAttendances)->whereNull('check_out_at')->count(),
            'today_late_pickup_count' => (clone $todayAttendances)->where('is_late_pickup', true)->count(),
            'pending_registrations_count' => ChildRegistration::where('status', 'pending')->count(),
            'unpaid_invoices_count' => (clone $unpaidInvoices)->count(),
            'unpaid_invoices_total' => (float) (clone $unpaidInvoices)->sum('amount'),
            'unread_notifications_count' => Notification::where('user_id', $caregiver->id)
                ->whereNull('read_at')
                ->count(),
        ];
    }
}
