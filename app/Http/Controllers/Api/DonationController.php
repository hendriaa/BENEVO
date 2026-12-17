<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\Donation;
use App\Models\PaymentTransaction;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DonationController extends Controller
{
    /**
     * POST /api/donations
     * Membuat transaksi donasi baru (mendukung donatur login maupun anonim)
     * serta pemotongan saldo Celengan jika dipilih.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'campaign_id'    => ['required', 'integer', 'exists:campaigns,campaign_id'],
            'amount'         => ['required', 'numeric', 'min:1000'],
            'payment_method' => ['required', 'string', 'max:50'],
            'donor_name'     => ['nullable', 'string', 'max:100'],
            'donor_email'    => ['nullable', 'email', 'max:150'],
            'donor_message'  => ['nullable', 'string', 'max:500'],
            'is_anonymous'   => ['nullable', 'boolean'],
            'use_celengan'   => ['nullable', 'boolean'],
        ]);

        $campaign = Campaign::find($validated['campaign_id']);
        if (!$campaign || $campaign->status !== 'active') {
            return response()->json([
                'message' => 'Kampanye tidak aktif atau tidak ditemukan.',
            ], 422);
        }

        $user = $request->user('sanctum');
        $isAnonymous = (bool) ($validated['is_anonymous'] ?? false);
        $useCelengan = (bool) ($validated['use_celengan'] ?? false);
        $amount = (float) $validated['amount'];

        $donorName = $isAnonymous
            ? 'Orang Baik'
            : trim((string) ($validated['donor_name'] ?? $user?->name ?? 'Orang Baik'));
        $donorEmail = $validated['donor_email'] ?? $user?->email;

        $result = DB::transaction(function () use (
            $campaign,
            $user,
            $donorName,
            $donorEmail,
            $amount,
            $validated,
            $isAnonymous,
            $useCelengan
        ) {
            $celenganUsed = 0.0;

            $donation = new Donation();
            $donation->campaign_id = $campaign->campaign_id;
            $donation->donor_id = $user?->user_id;
            $donation->donor_name = $donorName !== '' ? $donorName : 'Orang Baik';
            $donation->donor_email = $donorEmail;
            $donation->amount = $amount;
            $donation->donor_message = $validated['donor_message'] ?? null;
            $donation->is_anonymous = $isAnonymous;
            $donation->status = 'pending';
            $donation->save();

            if ($useCelengan && $user) {
                $wallet = DB::table('celengan_wallets')
                    ->where('user_id', $user->user_id)
                    ->lockForUpdate()
                    ->first();

                if ($wallet && (float) $wallet->balance > 0) {
                    $celenganUsed = min((float) $wallet->balance, $amount);
                    DB::table('celengan_wallets')
                        ->where('id', $wallet->id)
                        ->update([
                            'balance'    => (float) $wallet->balance - $celenganUsed,
                            'updated_at' => now(),
                        ]);

                    DB::table('celengan_transactions')->insert([
                        'wallet_id'   => $wallet->id,
                        'donation_id' => $donation->donation_id,
                        'type'        => 'debit',
                        'amount'      => $celenganUsed,
                        'description' => 'Penggunaan saldo Celengan untuk donasi #' . $donation->donation_id,
                        'created_at'  => now(),
                    ]);
                }
            }

            $payableAmount = max(0, $amount - $celenganUsed);

            $paymentId = DB::table('payment_transactions')->insertGetId([
                'donation_id'             => $donation->donation_id,
                'provider'                => 'benevo_pay',
                'provider_transaction_id' => 'PAY-' . strtoupper(uniqid()),
                'payment_method'          => $validated['payment_method'],
                'amount'                  => $payableAmount,
                'status'                  => $payableAmount <= 0 ? 'success' : 'pending',
                'paid_at'                 => $payableAmount <= 0 ? now() : null,
                'created_at'              => now(),
                'updated_at'              => now(),
            ]);

            if ($payableAmount <= 0) {
                $donation->status = 'paid';
                $donation->save();
            }

            return [
                'donation_id'    => $donation->donation_id,
                'payment_id'     => $paymentId,
                'campaign_id'    => $campaign->campaign_id,
                'amount'         => (int) $amount,
                'celengan_used'  => (int) $celenganUsed,
                'payable_amount' => (int) $payableAmount,
                'payment_method' => $validated['payment_method'],
                'status'         => $donation->status,
            ];
        });

        return response()->json([
            'message' => 'Transaksi donasi berhasil dibuat.',
            'data'    => $result,
        ], 201);
    }

    /**
     * POST /api/donations/{id}/confirm
     * Mengonfirmasi pembayaran donasi menjadi paid/success.
     */
    public function confirm(int $id): JsonResponse
    {
        $donation = Donation::find($id);
        if (!$donation) {
            return response()->json(['message' => 'Donasi tidak ditemukan.'], 404);
        }

        $wasAlreadyPaid = $donation->status === 'paid';

        DB::transaction(function () use ($donation) {
            $donation->status = 'paid';
            $donation->save();

            DB::table('payment_transactions')
                ->where('donation_id', $donation->donation_id)
                ->update([
                    'status'     => 'success',
                    'paid_at'    => now(),
                    'updated_at' => now(),
                ]);
        });

        if (!$wasAlreadyPaid && $donation->donor_id !== null) {
            $payment = PaymentTransaction::where('donation_id', $donation->donation_id)
                ->latest('payment_id')
                ->first();

            app(NotificationService::class)->notifyDonationStatus(
                $donation->fresh(),
                $payment,
                Donation::STATUS_PAID
            );
        }

        return response()->json([
            'message' => 'Pembayaran donasi berhasil dikonfirmasi.',
            'data'    => [
                'donation_id' => $donation->donation_id,
                'status'      => 'paid',
            ],
        ]);
    }

    /**
     * GET /api/celengan
     * Mengambil saldo dan riwayat transaksi Celengan milik donatur yang login.
     */
    public function celengan(Request $request): JsonResponse
    {
        $user = $request->user();
        $wallet = DB::table('celengan_wallets')
            ->where('user_id', $user->user_id)
            ->first();

        $transactions = $wallet
            ? DB::table('celengan_transactions')
                ->where('wallet_id', $wallet->id)
                ->orderByDesc('created_at')
                ->limit(20)
                ->get(['id', 'donation_id', 'type', 'amount', 'description', 'created_at'])
            : collect();

        return response()->json([
            'data' => [
                'balance'      => (int) ($wallet->balance ?? 0),
                'transactions' => $transactions,
            ],
        ]);
    }
}
