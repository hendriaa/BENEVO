<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\Response;

class RoleMiddleware
{
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = $request->user();

        if (!$user) {
            return redirect()->route('login');
        }

        if (!in_array($user->role, $roles)) {
            DB::table('audit_logs')->insert([
                'user_id'     => $user->id,
                'action'      => 'UNAUTHORIZED_ACTION',
                'entity_type' => 'users',
                'entity_id'   => null,
                'details'     => json_encode([
                    'event_type'     => 'UNAUTHORIZED_ACTION',
                    'sub_action'     => 'ACCESS_RESTRICTED_ROUTE',
                    'result'         => 'DENIED',
                    'status_code'    => 403,
                    'actor_role'     => $user->role,
                    'required_roles' => $roles,
                    'route'          => $request->path(),
                    'method'         => $request->method(),
                    'request_id'     => $request->header('X-Request-ID'),
                ]),
                'ip_address'  => $request->ip(),
                'created_at'  => now(),
            ]);

            if ($request->expectsJson()) {
                return response()->json([
                    'message' => 'Anda tidak punya akses ke halaman ini.',
                ], 403);
            }

            abort(403, 'Anda tidak punya akses ke halaman ini.');
        }

        return $next($request);
    }
}