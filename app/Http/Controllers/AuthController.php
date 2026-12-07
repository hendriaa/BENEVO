<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\View\View;

class AuthController extends Controller
{
    private const MAX_LOGIN_ATTEMPTS = 5;
    private const DECAY_SECONDS = 60;

    // Tampilkan halaman login
    public function showLogin(): View
    {
        return view('login');
    }

    // Proses login admin & operator
    public function login(Request $request): RedirectResponse
    {
        $credentials = $request->validate([
            'email'    => ['required', 'string', 'max:150'],
            'password' => ['required', 'string'],
            'role'     => ['required', 'in:admin,operator'],
        ]);

        $identifier = trim($credentials['email']);
        $throttleKey = $this->throttleKey($identifier, $request->ip());

        if (RateLimiter::tooManyAttempts($throttleKey, self::MAX_LOGIN_ATTEMPTS)) {
            return $this->failedLoginResponse(
                'Terlalu banyak percobaan login. Silakan coba lagi beberapa saat lagi.'
            );
        }

        $user = $this->findUserByIdentifier($identifier);

        if (
            !$user ||
            !Hash::check($credentials['password'], (string) $user->password_hash) ||
            $user->role !== $credentials['role'] ||
            !$user->is_active
        ) {
            RateLimiter::hit($throttleKey, self::DECAY_SECONDS);

            return $this->failedLoginResponse(
                'Email/ID, kata sandi, atau jenis akses salah.'
            );
        }

        RateLimiter::clear($throttleKey);

        Auth::login($user);
        $request->session()->regenerate();

        return $user->role === 'admin'
            ? redirect()->route('dashboard')
            : redirect()->route('operator.dashboard');
    }

    // Logout
    public function logout(Request $request): RedirectResponse
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }

    private function findUserByIdentifier(string $identifier): ?User
    {
        if (filter_var($identifier, FILTER_VALIDATE_EMAIL)) {
            return User::where('email', $identifier)->first();
        }

        if (ctype_digit($identifier)) {
            return User::where('user_id', (int) $identifier)->first();
        }

        return null;
    }

    private function throttleKey(string $identifier, ?string $ip): string
    {
        return Str::lower($identifier) . '|' . ($ip ?? 'unknown');
    }

    private function failedLoginResponse(string $message): RedirectResponse
    {
        return back()
            ->withErrors(['email' => $message])
            ->onlyInput('email', 'role');
    }
}
