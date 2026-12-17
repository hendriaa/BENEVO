<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OperatorRegistrationController extends Controller
{
    /**
     * POST /api/operator-registration
     * Mengirim pendaftaran calon Operator dari aplikasi mobile.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'name'  => ['required', 'string', 'max:100'],
            'nik'   => ['required', 'string', 'max:20'],
            'phone' => ['required', 'string', 'max:20'],
        ]);

        $user->update([
            'name'  => trim($validated['name']),
            'nik'   => trim($validated['nik']),
            'phone' => trim($validated['phone']),
        ]);

        return response()->json([
            'message' => 'Pendaftaran operator berhasil dikirim dan menunggu tinjauan admin.',
            'data'    => [
                'status' => $user->role === 'operator' ? 'approved' : 'pending',
                'user'   => $user->fresh(),
            ],
        ]);
    }

    /**
     * GET /api/operator-registration/status
     * Mengambil status pendaftaran Operator milik user yang sedang login.
     */
    public function status(Request $request): JsonResponse
    {
        $user = $request->user();
        $status = 'none';
        if ($user->role === 'operator') {
            $status = 'approved';
        } elseif (!empty($user->nik)) {
            $status = 'pending';
        }

        return response()->json([
            'data' => [
                'status' => $status,
                'user'   => $user,
            ],
        ]);
    }
}
