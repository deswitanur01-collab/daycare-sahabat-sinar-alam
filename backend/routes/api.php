<?php

use App\Http\Controllers\Api\V1\AttendanceController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\ChildConditionController;
use App\Http\Controllers\Api\V1\ChildController;
use App\Http\Controllers\Api\V1\ChildRegistrationController;
use App\Http\Controllers\Api\V1\DailyActivityController;
use App\Http\Controllers\Api\V1\DashboardController;
use App\Http\Controllers\Api\V1\DevelopmentReportController;
use App\Http\Controllers\Api\V1\HistoryController;
use App\Http\Controllers\Api\V1\InvoiceController;
use App\Http\Controllers\Api\V1\MediaController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\PackageController;
use App\Http\Controllers\Api\V1\ParentController;
use App\Http\Controllers\Api\V1\PaymentController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('/health', function () {
        return response()->json([
            'success' => true,
            'message' => 'Daycare Sahabat Sinar Alam API v1 is running.',
            'data' => [
                'service' => config('app.name'),
                'version' => 'v1',
                'timestamp' => now()->toIso8601String(),
            ],
        ]);
    });

    Route::prefix('auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
    });

    // Midtrans Webhook (authenticated via SHA-512 signature_key)
    Route::post('/payments/midtrans/webhook', [PaymentController::class, 'webhook']);

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::put('/profile', [AuthController::class, 'updateProfile']);

        // Packages
        Route::get('/packages', [PackageController::class, 'index']);
        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/packages', [PackageController::class, 'store']);
            Route::put('/packages/{package}', [PackageController::class, 'update']);
            Route::delete('/packages/{package}', [PackageController::class, 'destroy']);
        });

        // Child Registrations
        Route::get('/registrations', [ChildRegistrationController::class, 'index']);
        Route::get('/registrations/{registration}', [ChildRegistrationController::class, 'show']);
        Route::get('/registrations/{registration}/documents/{type}', [ChildRegistrationController::class, 'downloadDocument']);

        Route::middleware('role:parent')->group(function () {
            Route::post('/registrations', [ChildRegistrationController::class, 'store']);
            Route::put('/registrations/{registration}', [ChildRegistrationController::class, 'update']);
        });

        Route::middleware('role:head_caregiver')->group(function () {
            Route::patch('/registrations/{registration}/verify', [ChildRegistrationController::class, 'verify']);
        });

        // Children, Parents & History
        Route::get('/children', [ChildController::class, 'index']);
        Route::get('/children/{child}', [ChildController::class, 'show']);
        Route::put('/children/{child}', [ChildController::class, 'update']);
        Route::get('/children/{child}/history', [HistoryController::class, 'show']);

        Route::middleware('role:head_caregiver')->group(function () {
            Route::get('/parents', [ParentController::class, 'index']);
            Route::get('/parents/{parent}', [ParentController::class, 'show']);
        });

        // Attendances
        Route::get('/attendances', [AttendanceController::class, 'index']);
        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/attendances/check-in', [AttendanceController::class, 'checkIn']);
            Route::post('/attendances/{attendance}/check-out', [AttendanceController::class, 'checkOut']);
        });

        // Daily Activities
        Route::get('/activities', [DailyActivityController::class, 'index']);
        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/activities', [DailyActivityController::class, 'store']);
            Route::put('/activities/{activity}', [DailyActivityController::class, 'update']);
            Route::delete('/activities/{activity}', [DailyActivityController::class, 'destroy']);
        });

        // Child Conditions
        Route::get('/conditions', [ChildConditionController::class, 'index']);
        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/conditions', [ChildConditionController::class, 'store']);
            Route::put('/conditions/{condition}', [ChildConditionController::class, 'update']);
            Route::delete('/conditions/{condition}', [ChildConditionController::class, 'destroy']);
        });

        // Media Files
        Route::get('/media', [MediaController::class, 'index']);
        Route::get('/media/{media}/stream', [MediaController::class, 'stream']);
        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/media', [MediaController::class, 'store']);
            Route::delete('/media/{media}', [MediaController::class, 'destroy']);
        });

        // Invoices & Midtrans Payments
        Route::get('/invoices', [InvoiceController::class, 'index']);
        Route::get('/invoices/{invoice}', [InvoiceController::class, 'show']);
        Route::get('/payments', [PaymentController::class, 'index']);

        Route::middleware('role:parent')->group(function () {
            Route::post('/invoices/{invoice}/pay', [PaymentController::class, 'pay']);
        });

        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/invoices', [InvoiceController::class, 'store']);
            Route::post('/invoices/send-reminders', [InvoiceController::class, 'sendDueReminders']);
            Route::post('/invoices/{invoice}/remind', [InvoiceController::class, 'remind']);
            Route::patch('/invoices/{invoice}/cancel', [InvoiceController::class, 'cancel']);
        });

        // Semester Development Reports (KPSP)
        Route::get('/reports', [DevelopmentReportController::class, 'index']);
        Route::get('/reports/{report}', [DevelopmentReportController::class, 'show']);

        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/reports', [DevelopmentReportController::class, 'store']);
            Route::put('/reports/{report}', [DevelopmentReportController::class, 'update']);
            Route::patch('/reports/{report}/publish', [DevelopmentReportController::class, 'publish']);
        });

        // Notifications
        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
        Route::patch('/notifications/{notification}/read', [NotificationController::class, 'markAsRead']);

        Route::middleware('role:head_caregiver')->group(function () {
            Route::post('/notifications/broadcast', [NotificationController::class, 'broadcast']);
        });

        // Role-Based Dashboard
        Route::get('/dashboard', [DashboardController::class, 'index']);
    });
});
