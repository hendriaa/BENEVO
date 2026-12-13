<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\CampaignController;
use App\Http\Controllers\CampaignUpdateController;
use App\Http\Controllers\DonationController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\Operator\OperatorCampaignController;
use App\Http\Controllers\Operator\OperatorDashboardController;
use App\Http\Controllers\Operator\OperatorExpenseController;
use App\Http\Controllers\Operator\OperatorIncomeController;
use App\Http\Controllers\Operator\OperatorNotificationController;
use App\Http\Controllers\Operator\OperatorPayoutController;

// Login
Route::post('/login', [AuthController::class, 'login']);

// Praktikum 5: Pengujian akses khusus admin
Route::middleware('auth:sanctum')->get('/admin-only', function (Request $request) {

    // Periksa apakah pengguna memiliki role admin
    if ($request->user()->role !== 'admin') {

        // Catat aktivitas penolakan akses sesuai struktur audit_logs aktif
        if (Schema::hasTable('audit_logs')) {
            if (Schema::hasColumn('audit_logs', 'user_id')) {
                DB::table('audit_logs')->insert([
                    'user_id' => $request->user()->user_id,
                    'action' => 'UNAUTHORIZED_ACTION',
                    'entity_type' => 'admin_feature',
                    'entity_id' => null,
                    'details' => json_encode([
                        'action' => 'ACCESS_ADMIN_ONLY',
                        'result' => 'DENIED',
                        'status_code' => 403,
                        'route' => $request->path(),
                        'method' => $request->method(),
                        'description' => 'Pengguna bukan admin mencoba mengakses fitur admin',
                    ]),
                    'ip_address' => $request->ip(),
                    'created_at' => now(),
                ]);
            } elseif (Schema::hasColumn('audit_logs', 'actor_id')) {
                DB::table('audit_logs')->insert([
                    'actor_id' => (string) $request->user()->user_id,
                    'actor_type' => 'user',
                    'event_type' => 'UNAUTHORIZED_ACTION',
                    'action' => 'ACCESS_ADMIN_ONLY',
                    'object_type' => 'admin_feature',
                    'object_id' => null,
                    'route' => $request->path(),
                    'method' => $request->method(),
                    'result' => 'DENIED',
                    'status_code' => 403,
                    'request_id' => $request->header('X-Request-ID'),
                    'ip_address' => $request->ip(),
                    'details' => json_encode([
                        'description' => 'Pengguna bukan admin mencoba mengakses fitur admin',
                    ]),
                    'created_at' => now(),
                ]);
            }
        }

        return response()->json([
            'message' => 'Akses ditolak. Hanya admin yang diperbolehkan.'
        ], 403);
    }

    return response()->json([
        'message' => 'Akses admin berhasil.'
    ], 200);
});

// Kampanye & Kabar Kampanye
Route::get('/categories', [OperatorCampaignController::class, 'categories']);
Route::get('/campaigns', [CampaignController::class, 'index']);
Route::get('/campaigns/{campaign}', [CampaignController::class, 'show'])->whereNumber('campaign');
Route::get('/campaigns/{campaign}/updates', [CampaignUpdateController::class, 'index'])->whereNumber('campaign');

// Endpoint terautentikasi (Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Riwayat Notifikasi (Semua, Riwayat, Kabar, Status)
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
    Route::get('/notifications/{notification}', [NotificationController::class, 'show'])->whereNumber('notification');
    Route::patch('/notifications/{notification}/read', [NotificationController::class, 'markAsRead'])->whereNumber('notification');
    Route::patch('/notifications/{notification}/unread', [NotificationController::class, 'markAsUnread'])->whereNumber('notification');

    // Donasi & Transaksi (terintegrasi dengan notifikasi)
    Route::get('/donations', [DonationController::class, 'index']);
    Route::post('/donations', [DonationController::class, 'store']);
    Route::patch('/donations/{donation}/status', [DonationController::class, 'updateStatus'])->whereNumber('donation');

    // Terbitkan Kabar Kampanye (Admin / Operator Kampanye)
    Route::post('/campaigns/{campaign}/updates', [CampaignUpdateController::class, 'store'])->whereNumber('campaign');
});

// Endpoint khusus Operator (role = operator)
Route::middleware(['auth:sanctum', 'operator'])->prefix('operator')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::get('/dashboard', [OperatorDashboardController::class, 'index']);

    Route::get('/campaigns', [OperatorCampaignController::class, 'index']);
    Route::post('/campaigns', [OperatorCampaignController::class, 'store']);
    Route::get('/campaigns/{campaign}', [OperatorCampaignController::class, 'show'])->whereNumber('campaign');
    Route::patch('/campaigns/{campaign}', [OperatorCampaignController::class, 'update'])->whereNumber('campaign');

    Route::get('/incomes', [OperatorIncomeController::class, 'index']);

    Route::get('/payouts', [OperatorPayoutController::class, 'index']);
    Route::post('/payouts', [OperatorPayoutController::class, 'store']);
    Route::get('/payouts/{payout}', [OperatorPayoutController::class, 'show'])->whereNumber('payout');

    Route::get('/expenses', [OperatorExpenseController::class, 'index']);

    Route::get('/notifications', [OperatorNotificationController::class, 'index']);
    Route::patch('/notifications/read-all', [OperatorNotificationController::class, 'markAllAsRead']);
    Route::patch('/notifications/{notification}/read', [OperatorNotificationController::class, 'markAsRead'])->whereNumber('notification');
});