<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $validated['email'])->first();

        $loginValid = $user
            && $user->is_active
            && Hash::check(
                $validated['password'],
                $user->password_hash
            );

        if (!$loginValid) {
            DB::table('audit_logs')->insert([
                'actor_id' => null,
                'actor_type' => 'unknown_or_unverified',
                'event_type' => 'LOGIN_FAILED',
                'action' => 'LOGIN',
                'route' => $request->path(),
                'method' => $request->method(),
                'result' => 'FAILURE',
                'status_code' => 401,
                'request_id' => $request->header('X-Request-ID'),
                'ip_address' => $request->ip(),
                'details' => json_encode([
                    'description' => 'Login gagal',
                ]),
                'created_at' => now(),
            ]);

            return response()->json([
                'message' => 'Email atau password salah',
            ], 401);
        }

        $token = $user->createToken('benevo-token')->plainTextToken;

        DB::table('audit_logs')->insert([
            'actor_id' => (string) $user->user_id,
            'actor_type' => 'user',
            'event_type' => 'LOGIN_SUCCESS',
            'action' => 'LOGIN',
            'route' => $request->path(),
            'method' => $request->method(),
            'result' => 'SUCCESS',
            'status_code' => 200,
            'request_id' => $request->header('X-Request-ID'),
            'ip_address' => $request->ip(),
            'details' => json_encode([
                'description' => 'Pengguna berhasil login',
            ]),
            'created_at' => now(),
        ]);

        return response()->json([
            'message' => 'Login berhasil',
            'token' => $token,
            'user' => [
                'user_id' => $user->user_id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
        ], 200);
    }
}