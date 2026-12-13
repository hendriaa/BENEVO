<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Symfony\Component\HttpFoundation\Response;

class EnsureOperatorRole
{
    /**
     * Ensure the authenticated user is active and has the 'operator' role.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (!$user) {
            return response()->json([
                'message' => 'Unauthenticated.',
            ], 401);
        }

        if (!$user->is_active) {
            $user->currentAccessToken()?->delete();

            return response()->json([
                'message' => 'Akun Anda tidak aktif. Sesi dihentikan.',
            ], 401);
        }

        if ($user->role !== 'operator') {
            if (Schema::hasTable('audit_logs') && Schema::hasColumn('audit_logs', 'user_id')) {
                DB::table('audit_logs')->insert([
                    'user_id' => $user->user_id,
                    'action' => 'UNAUTHORIZED_ACTION',
                    'entity_type' => 'operator_feature',
                    'entity_id' => null,
                    'details' => json_encode([
                        'action' => 'ACCESS_OPERATOR_ONLY',
                        'result' => 'DENIED',
                        'status_code' => 403,
                        'route' => $request->path(),
                        'method' => $request->method(),
                        'description' => 'Pengguna bukan operator mencoba mengakses fitur operator',
                    ]),
                    'ip_address' => $request->ip(),
                    'created_at' => now(),
                ]);
            }

            return response()->json([
                'message' => 'Akses ditolak. Hanya operator yang diperbolehkan.',
            ], 403);
        }

        return $next($request);
    }
}
