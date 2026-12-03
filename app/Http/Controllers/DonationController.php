<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreDonationRequest;
use App\Http\Requests\UpdateDonationStatusRequest;
use App\Http\Resources\NotificationResource;
use App\Models\Campaign;
use App\Models\CelenganTransaction;
use App\Models\CelenganWallet;
use App\Models\Donation;
use App\Models\PaymentTransaction;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DonationController extends Controller
{
    public function __construct(
        private readonly NotificationService $notificationService
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        $perPage = max(1, min((int) $request->query('per_page', 10), 50));

        $donations = Donation::query()
            ->where('donor_id', $request->user()->user_id)
            ->with(['campaign.category', 'latestPaymentTransaction'])
            ->orderByDesc('created_at')
            ->orderByDesc('donation_id')
            ->paginate($perPage);

        return response()->json([
            'message' => 'Riwayat transaksi donasi berhasil diambil.',
            'data' => $donations->items(),
            'pagination' => [
                'current_page' => $donations->currentPage(),
                'per_page' => $donations->perPage(),
                'total' => $donations->total(),
                'last_page' => $donations->lastPage(),
            ],
        ]);
    }

    public function store(StoreDonationRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $user = $request->user();
        $campaign = Campaign::findOrFail($validated['campaign_id']);

        if ($campaign->status !== 'active') {
            return response()->json([
                'message' => 'Kampanye sedang tidak aktif dan tidak dapat menerima donasi.',
            ], 422);
        }

        $result = DB::transaction(function () use ($validated, $user, $campaign) {
            $donation = Donation::create([
                'campaign_id' => $campaign->campaign_id,
                'donor_id' => $user->user_id,
                'donor_name' => $user->name,
                'donor_email' => $user->email,
                'amount' => $validated['amount'],
                'donor_message' => $validated['donor_message'] ?? null,
                'is_anonymous' => (bool) ($validated['is_anonymous'] ?? false),
                'status' => Donation::STATUS_PENDING,
            ]);

            $provider = $validated['provider'] ?? 'Midtrans';
            $txCode = sprintf('#BNV-%s-%06d', now()->format('Ymd'), $donation->donation_id);

            $payment = PaymentTransaction::create([
                'donation_id' => $donation->donation_id,
                'provider' => $provider,
                'provider_transaction_id' => $txCode,
                'payment_method' => $validated['payment_method'],
                'amount' => $validated['amount'],
                'status' => PaymentTransaction::STATUS_PENDING,
                'payment_url' => url("/api/payments/{$txCode}"),
            ]);

            $notification = $this->notificationService->notifyDonationPending($donation, $payment);

            return compact('donation', 'payment', 'notification');
        });

        $notification = $result['notification']
            ? $this->notificationService->loadNotificationRelations($result['notification'])
            : null;

        return response()->json([
            'message' => 'Transaksi donasi berhasil dibuat dan menunggu pembayaran.',
            'data' => [
                'donation' => $result['donation'],
                'payment' => $result['payment'],
                'notification' => $notification ? (new NotificationResource($notification))->resolve($request) : null,
            ],
        ], 201);
    }

    public function updateStatus(UpdateDonationStatusRequest $request, Donation $donation): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $targetStatus = $validated['status'];

        $isAdminOrOperator = in_array($user->role, ['admin', 'operator'], true);
        $isOwnerCancellingPending = (int) $donation->donor_id === (int) $user->user_id
            && $targetStatus === Donation::STATUS_CANCELLED
            && $donation->status === Donation::STATUS_PENDING;

        if (!$isAdminOrOperator && !$isOwnerCancellingPending) {
            return response()->json([
                'message' => 'Anda tidak memiliki izin untuk mengubah status transaksi donasi ini.',
            ], 403);
        }

        $result = DB::transaction(function () use ($donation, $targetStatus, $validated) {
            $donationStatus = match ($targetStatus) {
                'success', 'paid' => Donation::STATUS_PAID,
                'expired', 'failed' => Donation::STATUS_FAILED,
                'cancelled' => Donation::STATUS_CANCELLED,
                'refunded' => Donation::STATUS_REFUNDED,
                default => Donation::STATUS_PENDING,
            };

            $paymentStatus = match ($targetStatus) {
                'success', 'paid' => PaymentTransaction::STATUS_SUCCESS,
                'expired' => PaymentTransaction::STATUS_EXPIRED,
                'failed' => PaymentTransaction::STATUS_FAILED,
                'cancelled' => PaymentTransaction::STATUS_CANCELLED,
                'refunded' => PaymentTransaction::STATUS_REFUNDED,
                default => PaymentTransaction::STATUS_PENDING,
            };

            $donation->update(['status' => $donationStatus]);

            $payment = $donation->latestPaymentTransaction()->first();
            if (!$payment) {
                $payment = PaymentTransaction::create([
                    'donation_id' => $donation->donation_id,
                    'provider' => 'Midtrans',
                    'provider_transaction_id' => sprintf('#BNV-%s-%06d', now()->format('Ymd'), $donation->donation_id),
                    'payment_method' => 'QRIS',
                    'amount' => $donation->amount,
                    'status' => $paymentStatus,
                    'paid_at' => $paymentStatus === PaymentTransaction::STATUS_SUCCESS ? now() : null,
                ]);
            } else {
                $payment->update([
                    'status' => $paymentStatus,
                    'paid_at' => $paymentStatus === PaymentTransaction::STATUS_SUCCESS
                        ? ($payment->paid_at ?? now())
                        : $payment->paid_at,
                ]);
            }

            if ($paymentStatus === PaymentTransaction::STATUS_SUCCESS) {
                $alreadyLogged = DB::table('financial_records')
                    ->where('payment_id', $payment->payment_id)
                    ->where('transaction_type', 'income')
                    ->exists();

                if (!$alreadyLogged) {
                    DB::table('financial_records')->insert([
                        'payment_id' => $payment->payment_id,
                        'payout_id' => null,
                        'transaction_type' => 'income',
                        'amount' => $payment->amount,
                        'description' => "Donasi #{$donation->donation_id} melalui {$payment->payment_method}",
                        'transaction_date' => now(),
                        'created_at' => now(),
                    ]);
                }
            }

            if ($paymentStatus === PaymentTransaction::STATUS_REFUNDED && $donation->donor_id) {
                $wallet = CelenganWallet::firstOrCreate(
                    ['user_id' => $donation->donor_id],
                    ['balance' => 0]
                );

                $alreadyRefunded = CelenganTransaction::query()
                    ->where('wallet_id', $wallet->id)
                    ->where('donation_id', $donation->donation_id)
                    ->where('type', 'refund')
                    ->exists();

                if (!$alreadyRefunded) {
                    $wallet->increment('balance', (float) $donation->amount);
                    CelenganTransaction::create([
                        'wallet_id' => $wallet->id,
                        'donation_id' => $donation->donation_id,
                        'type' => 'refund',
                        'amount' => $donation->amount,
                        'description' => "Refund 100% donasi #{$donation->donation_id}",
                    ]);
                }
            }

            $notifications = $this->notificationService->notifyPaymentStatusChanged(
                $donation,
                $payment,
                $validated['failure_reason'] ?? null
            );

            return compact('donation', 'payment', 'notifications');
        });

        $loadedNotifications = collect($result['notifications'])
            ->map(fn ($n) => $this->notificationService->loadNotificationRelations($n));

        return response()->json([
            'message' => 'Status transaksi donasi berhasil diperbarui.',
            'data' => [
                'donation' => $result['donation']->fresh(),
                'payment' => $result['payment']->fresh(),
                'notifications' => NotificationResource::collection($loadedNotifications)->resolve($request),
            ],
        ]);
    }
}
