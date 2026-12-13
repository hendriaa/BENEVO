<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;

class AuthController extends Controller
{
public function login(Request $request)
{
    $validated = $request->validate([
        'email' => 'required|email',
        'password' => 'required|string',
        'role' => 'sometimes|required|in:donatur,operator',
    ]);

    $user = User::where('email', $validated['email'])->first();

    $loginValid = $user
        && $user->is_active
        && Hash::check(
            $validated['password'],
            $user->password_hash
        );

    // Jika aplikasi mengirim role, pastikan sesuai dengan role akun.
    if (
        $loginValid
        && isset($validated['role'])
        && $user->role !== $validated['role']
    ) {
        $loginValid = false;
    }

    if (!$loginValid) {
        $this->logAudit(
            $request,
            null,
            'LOGIN_FAILED',
            'LOGIN',
            'FAILURE',
            401,
            'Login gagal'
        );

        return response()->json([
            'message' => 'Email, password, atau jenis akun tidak sesuai',
        ], 401);
    }

    $token = $user->createToken('benevo-token')->plainTextToken;

    $this->logAudit(
        $request,
        $user->user_id,
        'LOGIN_SUCCESS',
        'LOGIN',
        'SUCCESS',
        200,
        'Pengguna berhasil login'
    );

    return response()->json([
        'message' => 'Login berhasil',
        'token' => $token,
        'user' => [
            'user_id' => $user->user_id,
            'name' => $user->name,
            'email' => $user->email,
            'phone' => $user->phone,
            'role' => $user->role,
        ],
    ], 200);
}

    public function me(Request $request)
    {
        $user = $request->user();

        if (!$user || !$user->is_active) {
            $user?->currentAccessToken()?->delete();

            return response()->json([
                'message' => 'Akun tidak aktif atau sesi tidak valid.',
            ], 401);
        }

        return response()->json([
            'user' => [
                'user_id' => $user->user_id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'role' => $user->role,
            ],
        ], 200);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ], 200);
    }

    private function logAudit(
        Request $request,
        ?int $userId,
        string $eventType,
        string $action,
        string $result,
        int $statusCode,
        string $description
    ): void {
        if (!Schema::hasTable('audit_logs')) {
            return;
        }

        if (Schema::hasColumn('audit_logs', 'user_id')) {
            DB::table('audit_logs')->insert([
                'user_id' => $userId,
                'action' => $eventType,
                'entity_type' => 'auth',
                'entity_id' => $userId,
                'details' => json_encode([
                    'action' => $action,
                    'result' => $result,
                    'status_code' => $statusCode,
                    'route' => $request->path(),
                    'method' => $request->method(),
                    'description' => $description,
                ]),
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);

            return;
        }

        if (Schema::hasColumn('audit_logs', 'actor_id')) {
            DB::table('audit_logs')->insert([
                'actor_id' => $userId !== null ? (string) $userId : null,
                'actor_type' => $userId !== null ? 'user' : 'unknown_or_unverified',
                'event_type' => $eventType,
                'action' => $action,
                'route' => $request->path(),
                'method' => $request->method(),
                'result' => $result,
                'status_code' => $statusCode,
                'request_id' => $request->header('X-Request-ID'),
                'ip_address' => $request->ip(),
                'details' => json_encode([
                    'description' => $description,
                ]),
                'created_at' => now(),
            ]);
        }
    }
}