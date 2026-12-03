<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use App\Http\Controllers\AuthController;

// Login
Route::post('/login', [AuthController::class, 'login']);

// Praktikum 5: Pengujian akses khusus admin
Route::middleware('auth:sanctum')->get('/admin-only', function (Request $request) {

    // Periksa apakah pengguna memiliki role admin
    if ($request->user()->role !== 'admin') {

        // Catat aktivitas penolakan akses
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

        return response()->json([
            'message' => 'Akses ditolak. Hanya admin yang diperbolehkan.'
        ], 403);
    }

    return response()->json([
        'message' => 'Akses admin berhasil.'
    ], 200);
});