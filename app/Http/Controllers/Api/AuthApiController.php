<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Donation;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schema;
use Laravel\Sanctum\PersonalAccessToken;
use Throwable;

class AuthApiController extends Controller
{
    /**
     * POST /api/register
     * Registrasi akun donatur baru pada tabel users.
     */
    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name'        => ['required', 'string', 'max:100'],
            'email'       => ['required', 'email', 'max:150', 'unique:users,email'],
            'phone'       => ['nullable', 'string', 'max:20'],
            'password'    => ['required', 'string', 'min:6', 'confirmed'],
            'device_name' => ['nullable', 'string', 'max:100'],
        ]);

        try {
            $result = DB::transaction(function () use ($validated, $request) {
                $user = User::create([
                    'name'          => trim($validated['name']),
                    'email'         => strtolower(trim($validated['email'])),
                    'phone'         => isset($validated['phone']) && trim($validated['phone']) !== ''
                        ? trim($validated['phone'])
                        : null,
                    'password_hash' => Hash::make($validated['password']),
                    'role'          => 'donatur',
                    'is_active'     => true,
                ]);

                $deviceName = $validated['device_name'] ?? ($request->userAgent() ?: 'benevo-api');
                $token = $user->createToken($deviceName)->plainTextToken;
                $userPayload = $this->formatUser($user);

                return [
                    'token' => $token,
                    'user'  => $userPayload,
                ];
            });

            return response()->json([
                'message' => 'Registrasi berhasil.',
                'token'   => $result['token'],
                'user'    => $result['user'],
                'data'    => [
                    'token'      => $result['token'],
                    'token_type' => 'Bearer',
                    'user'       => $result['user'],
                ],
            ], 201);
        } catch (QueryException $e) {
            Log::error('API register database error', ['error' => $e->getMessage()]);

            return response()->json([
                'message' => 'Gagal menyimpan data registrasi ke database.',
            ], 500);
        } catch (Throwable $e) {
            Log::error('API register unexpected error', ['error' => $e->getMessage()]);

            return response()->json([
                'message' => 'Terjadi kesalahan pada server saat memproses registrasi.',
            ], 500);
        }
    }

    /**
     * POST /api/login
     * Autentikasi pengguna (donatur, operator, admin) menggunakan email atau nomor handphone.
     */
    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'identifier'  => ['required_without_all:email,phone', 'nullable', 'string', 'max:150'],
            'email'       => ['required_without_all:identifier,phone', 'nullable', 'string', 'max:150'],
            'phone'       => ['required_without_all:identifier,email', 'nullable', 'string', 'max:20'],
            'password'    => ['required', 'string'],
            'role'        => ['nullable', 'in:donatur,operator,admin'],
            'device_name' => ['nullable', 'string', 'max:100'],
        ]);

        $loginId = trim((string) ($validated['identifier'] ?? $validated['email'] ?? $validated['phone'] ?? ''));

        if ($loginId === '') {
            return response()->json([
                'message' => 'Email atau nomor handphone wajib diisi.',
            ], 422);
        }

        try {
            $user = User::whereRaw('LOWER(email) = ?', [strtolower($loginId)])
                ->orWhere('phone', $loginId)
                ->first();

            if (!$user || !$this->verifyPassword($user, $validated['password'])) {
                return response()->json([
                    'message' => 'Email/nomor handphone atau kata sandi salah.',
                ], 401);
            }

            if (!empty($validated['role']) && $user->role !== $validated['role']) {
                return response()->json([
                    'message' => 'Jenis akses akun tidak sesuai.',
                ], 403);
            }

            if (!$user->is_active) {
                return response()->json([
                    'message' => 'Akun Anda tidak aktif.',
                ], 403);
            }

            $deviceName = $validated['device_name'] ?? ($request->userAgent() ?: 'benevo-api');
            $token = $user->createToken($deviceName)->plainTextToken;
            $userPayload = $this->formatUser($user);

            return response()->json([
                'message' => 'Login berhasil.',
                'token'   => $token,
                'user'    => $userPayload,
                'data'    => [
                    'token'      => $token,
                    'token_type' => 'Bearer',
                    'user'       => $userPayload,
                ],
            ]);
        } catch (QueryException $e) {
            Log::error('API login database error', ['error' => $e->getMessage()]);

            return response()->json([
                'message' => 'Tidak dapat terhubung ke database saat login.',
            ], 500);
        } catch (Throwable $e) {
            Log::error('API login unexpected error', ['error' => $e->getMessage()]);

            return response()->json([
                'message' => 'Terjadi kesalahan pada server saat memproses login.',
            ], 500);
        }
    }

    /**
     * POST /api/logout
     * Mencabut access token Sanctum yang sedang digunakan.
     */
    public function logout(Request $request): JsonResponse
    {
        $token = $request->user()?->currentAccessToken();

        if ($token instanceof PersonalAccessToken) {
            $token->delete();
        }

        return response()->json([
            'message' => 'Logout berhasil.',
        ]);
    }

    /**
     * GET /api/me
     * Mengambil profil pengguna yang sedang login.
     */
    public function me(Request $request): JsonResponse
    {
        $userPayload = $this->formatUser($request->user());

        return response()->json([
            'user' => $userPayload,
            'data' => $userPayload,
        ]);
    }

    /**
     * PUT/PATCH /api/profile
     * Memperbarui data profil pengguna yang sedang login.
     */
    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'name'        => ['required', 'string', 'max:100'],
            'email'       => ['required', 'email', 'max:150', 'unique:users,email,' . $user->user_id . ',user_id'],
            'phone'       => ['nullable', 'string', 'max:20'],
            'nik'         => ['nullable', 'string', 'max:20'],
            'gender'      => ['nullable', 'string', 'max:20'],
            'birth_place' => ['nullable', 'string', 'max:100'],
            'birth_date'  => ['nullable', 'string', 'max:50'],
            'avatar'      => ['nullable', 'image', 'max:2048'],
        ]);

        $avatarPath = $user->avatar;
        if ($request->hasFile('avatar')) {
            if ($avatarPath && \Illuminate\Support\Facades\Storage::disk('public')->exists($avatarPath)) {
                \Illuminate\Support\Facades\Storage::disk('public')->delete($avatarPath);
            }
            $avatarPath = $request->file('avatar')->store('avatars', 'public');
        }

        $updateData = [
            'name'  => trim($validated['name']),
            'email' => strtolower(trim($validated['email'])),
            'phone' => isset($validated['phone']) && trim($validated['phone']) !== ''
                ? trim($validated['phone'])
                : null,
        ];

        $optionalFields = [
            'nik'         => $validated['nik'] ?? null,
            'gender'      => $validated['gender'] ?? null,
            'birth_place' => $validated['birth_place'] ?? null,
            'birth_date'  => $validated['birth_date'] ?? null,
        ];

        foreach ($optionalFields as $column => $value) {
            if (Schema::hasColumn('users', $column) && isset($value) && trim((string) $value) !== '') {
                $updateData[$column] = trim((string) $value);
            }
        }

        if (Schema::hasColumn('users', 'avatar')) {
            $updateData['avatar'] = $avatarPath;
        }

        $user->update($updateData);

        return response()->json([
            'message' => 'Profil berhasil diperbarui.',
            'data'    => $this->formatUser($user->fresh()),
        ]);
    }

    /**
     * POST /api/forgot-password
     * Mengirimkan kode OTP 6 digit untuk reset kata sandi.
     */
    public function forgotPassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'identifier' => ['required', 'string', 'max:150'],
        ]);

        $loginId = trim($validated['identifier']);
        $user = User::where('email', $loginId)
            ->orWhere('phone', $loginId)
            ->first();

        if (!$user) {
            return response()->json([
                'message' => 'Akun dengan email atau nomor handphone tersebut tidak ditemukan.',
            ], 404);
        }

        $otp = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        Cache::put("password_reset_otp:{$user->user_id}", Hash::make($otp), now()->addMinutes(10));

        $data = ['expires_in_minutes' => 10];
        if (app()->environment('local', 'testing')) {
            $data['debug_otp'] = $otp;
        }

        return response()->json([
            'message' => 'Kode OTP berhasil dikirim.',
            'data'    => $data,
        ]);
    }

    /**
     * POST /api/verify-otp
     * Memverifikasi kode OTP 6 digit.
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'identifier' => ['required', 'string', 'max:150'],
            'otp'        => ['required', 'string', 'size:6'],
        ]);

        $loginId = trim($validated['identifier']);
        $user = User::where('email', $loginId)
            ->orWhere('phone', $loginId)
            ->first();

        $cachedHash = $user ? Cache::get("password_reset_otp:{$user->user_id}") : null;
        if (!$user || !$cachedHash || !Hash::check($validated['otp'], $cachedHash)) {
            return response()->json([
                'message' => 'Kode OTP tidak valid atau sudah kedaluwarsa.',
            ], 422);
        }

        return response()->json([
            'message' => 'Verifikasi OTP berhasil.',
        ]);
    }

    /**
     * POST /api/reset-password
     * Memperbarui kata sandi pengguna setelah OTP terverifikasi.
     */
    public function resetPassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'identifier' => ['required', 'string', 'max:150'],
            'otp'        => ['required', 'string', 'size:6'],
            'password'   => ['required', 'string', 'min:6', 'confirmed'],
        ]);

        $loginId = trim($validated['identifier']);
        $user = User::where('email', $loginId)
            ->orWhere('phone', $loginId)
            ->first();

        $cachedHash = $user ? Cache::get("password_reset_otp:{$user->user_id}") : null;
        if (!$user || !$cachedHash || !Hash::check($validated['otp'], $cachedHash)) {
            return response()->json([
                'message' => 'Kode OTP tidak valid atau sudah kedaluwarsa.',
            ], 422);
        }

        $user->password_hash = Hash::make($validated['password']);
        $user->save();

        Cache::forget("password_reset_otp:{$user->user_id}");
        $user->tokens()->delete();

        return response()->json([
            'message' => 'Kata sandi berhasil diperbarui.',
        ]);
    }

    
    private function verifyPassword(User $user, string $plainPassword): bool
    {
        $storedHash = (string) ($user->password_hash ?? '');
        if ($storedHash === '') {
            return false;
        }

        if (
            str_starts_with($storedHash, '$2y$')
            || str_starts_with($storedHash, '$2a$')
            || str_starts_with($storedHash, '$2b$')
        ) {
            return Hash::check($plainPassword, $storedHash);
        }

        // Dukungan kompatibilitas untuk akun lama yang masih memakai hash SHA-256 hex
        if (strlen($storedHash) === 64 && ctype_xdigit($storedHash)) {
            if (hash_equals(strtolower($storedHash), hash('sha256', $plainPassword))) {
                $user->password_hash = Hash::make($plainPassword);
                $user->save();
                return true;
            }
            return false;
        }

        return false;
    }

    private function formatUser(User $user): array
    {
        $paidStats = Donation::where('donor_id', $user->user_id)
            ->where('status', 'paid')
            ->selectRaw('
                COALESCE(SUM(amount), 0) as total_donated,
                COUNT(DISTINCT campaign_id) as campaigns_supported
            ')
            ->first();

        return [
            'user_id'             => $user->user_id,
            'name'                => $user->name,
            'email'               => $user->email,
            'phone'               => $user->phone,
            'nik'                 => $user->nik ?? null,
            'gender'              => $user->gender ?? null,
            'birth_place'         => $user->birth_place ?? null,
            'birth_date'          => $user->birth_date ?? null,
            'avatar'              => !empty($user->avatar) ? asset('storage/' . $user->avatar) : null,
            'role'                => $user->role,
            'is_active'           => (bool) $user->is_active,
            'total_donated'       => (int) ($paidStats->total_donated ?? 0),
            'campaigns_supported' => (int) ($paidStats->campaigns_supported ?? 0),
        ];
    }

}
