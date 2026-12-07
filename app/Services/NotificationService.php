<?php

namespace App\Services;

use App\Models\Campaign;
use App\Models\Donation;
use App\Models\Notification;
use App\Models\PaymentTransaction;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

class NotificationService
{
    public function getUserNotifications(User $user, array $filters = []): LengthAwarePaginator
    {
        $category = $filters['category'] ?? ($filters['tab'] ?? 'semua');
        $perPage = (int) ($filters['per_page'] ?? 10);
        $perPage = max(1, min($perPage, 50));

        $query = Notification::query()
            ->forUser($user->user_id)
            ->byCategory($category)
            ->with([
                'campaign' => function ($q) {
                    $q->with([
                        'category',
                        'payoutTransactions' => fn ($pq) => $pq->orderByDesc('paid_at')->orderByDesc('payout_id'),
                        'statusLogs' => fn ($sq) => $sq->orderByDesc('changed_at'),
                    ])->withSum([
                        'donations as paid_donations_sum_amount' => function ($dq) {
                            $dq->where('status', Donation::STATUS_PAID);
                        },
                    ], 'amount');
                },
                'donation.latestPaymentTransaction',
            ]);

        if (array_key_exists('is_read', $filters) && $filters['is_read'] !== null) {
            $isRead = filter_var($filters['is_read'], FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE);
            if ($isRead !== null) {
                $query->where('is_read', $isRead);
            }
        }

        if (!empty($filters['status'])) {
            $status = $filters['status'];
            $paymentStatuses = $status === 'paid'
                ? [PaymentTransaction::STATUS_SUCCESS]
                : [$status];
            $donationStatuses = $status === 'success'
                ? [Donation::STATUS_PAID]
                : [$status];
            $matchingTypes = match ($status) {
                'success', 'paid' => [Notification::TYPE_PAYMENT_SUCCESS, Notification::TYPE_DONATION_HISTORY],
                'pending' => [Notification::TYPE_PAYMENT_PENDING],
                'failed' => [Notification::TYPE_PAYMENT_FAILED],
                'expired' => [Notification::TYPE_PAYMENT_EXPIRED, Notification::TYPE_PAYMENT_FAILED],
                'cancelled' => [Notification::TYPE_PAYMENT_CANCELLED, Notification::TYPE_PAYMENT_FAILED],
                'refunded' => [Notification::TYPE_PAYMENT_REFUNDED, Notification::TYPE_DONATION_REFUND],
                default => [],
            };

            $query->where(function ($subQuery) use ($paymentStatuses, $donationStatuses, $matchingTypes) {
                $subQuery
                    ->whereHas('donation.latestPaymentTransaction', function ($pq) use ($paymentStatuses) {
                        $pq->whereIn('status', $paymentStatuses);
                    })
                    ->orWhereHas('donation', function ($dq) use ($donationStatuses) {
                        $dq->whereIn('status', $donationStatuses);
                    });

                if (!empty($matchingTypes)) {
                    $subQuery->orWhereIn('notification_type', $matchingTypes);
                }
            });
        }

        if (!empty($filters['search'])) {
            $search = trim((string) $filters['search']);
            $query->where(function ($subQuery) use ($search) {
                $subQuery
                    ->where('title', 'like', "%{$search}%")
                    ->orWhere('message', 'like', "%{$search}%")
                    ->orWhereHas('campaign', function ($cq) use ($search) {
                        $cq->where('title', 'like', "%{$search}%");
                    });
            });
        }

        return $query
            ->orderByDesc('created_at')
            ->orderByDesc('notification_id')
            ->paginate($perPage);
    }

    public function getUnreadSummary(User $user): array
    {
        $countsByType = Notification::query()
            ->select('notification_type', DB::raw('COUNT(*) as total'))
            ->forUser($user->user_id)
            ->unread()
            ->groupBy('notification_type')
            ->pluck('total', 'notification_type');

        $riwayat = 0;
        $kabar = 0;
        $status = 0;

        foreach ($countsByType as $type => $count) {
            $category = Notification::resolveCategoryFromType((string) $type);
            match ($category) {
                Notification::CATEGORY_KABAR => $kabar += (int) $count,
                Notification::CATEGORY_STATUS => $status += (int) $count,
                default => $riwayat += (int) $count,
            };
        }

        $total = $riwayat + $kabar + $status;

        return [
            'total' => $total,
            'by_category' => [
                'semua' => $total,
                Notification::CATEGORY_RIWAYAT => $riwayat,
                Notification::CATEGORY_KABAR => $kabar,
                Notification::CATEGORY_STATUS => $status,
            ],
        ];
    }

    public function markAsRead(Notification $notification): Notification
    {
        $notification->markAsRead();

        return $this->loadNotificationRelations($notification);
    }

    public function markAsUnread(Notification $notification): Notification
    {
        $notification->markAsUnread();

        return $this->loadNotificationRelations($notification);
    }

    public function markAllAsRead(User $user, ?string $category = null): int
    {
        $query = Notification::query()
            ->forUser($user->user_id)
            ->byCategory($category)
            ->unread();

        return $query->update([
            'is_read' => true,
            'read_at' => now(),
        ]);
    }

    public function loadNotificationRelations(Notification $notification): Notification
    {
        return $notification->load([
            'campaign' => function ($q) {
                $q->with([
                    'category',
                    'payoutTransactions' => fn ($pq) => $pq->orderByDesc('paid_at')->orderByDesc('payout_id'),
                    'statusLogs' => fn ($sq) => $sq->orderByDesc('changed_at'),
                ])->withSum([
                    'donations as paid_donations_sum_amount' => function ($dq) {
                        $dq->where('status', Donation::STATUS_PAID);
                    },
                ], 'amount');
            },
            'donation.latestPaymentTransaction',
        ]);
    }

    public function notifyDonationPending(Donation $donation, PaymentTransaction $payment): ?Notification
    {
        if (!$donation->donor_id) {
            return null;
        }

        $donation->loadMissing('campaign');
        $campaignTitle = $donation->campaign?->title ?? 'Kampanye Benevo';
        $amountText = $this->formatRupiah((float) $donation->amount);

        return Notification::create([
            'user_id' => $donation->donor_id,
            'related_campaign_id' => $donation->campaign_id,
            'related_donation_id' => $donation->donation_id,
            'title' => 'Menunggu Pembayaran',
            'message' => "Selesaikan pembayaran donasi sebesar {$amountText} untuk {$campaignTitle} melalui {$payment->payment_method}.",
            'notification_type' => Notification::TYPE_PAYMENT_PENDING,
            'is_read' => false,
        ]);
    }

    public function notifyPaymentStatusChanged(
        Donation $donation,
        PaymentTransaction $payment,
        ?string $failureReason = null
    ): array {
        if (!$donation->donor_id) {
            return [];
        }

        $donation->loadMissing('campaign');
        $campaignTitle = $donation->campaign?->title ?? 'Kampanye Benevo';
        $amountText = $this->formatRupiah((float) $donation->amount);
        $created = [];

        if ($payment->status === PaymentTransaction::STATUS_SUCCESS || $donation->status === Donation::STATUS_PAID) {
            $created[] = Notification::create([
                'user_id' => $donation->donor_id,
                'related_campaign_id' => $donation->campaign_id,
                'related_donation_id' => $donation->donation_id,
                'title' => 'Donasi Berhasil disalurkan!',
                'message' => "Donasi sebesar {$amountText} untuk {$campaignTitle} melalui {$payment->payment_method} telah berhasil diproses.",
                'notification_type' => Notification::TYPE_PAYMENT_SUCCESS,
                'is_read' => false,
            ]);

            $created[] = Notification::create([
                'user_id' => $donation->donor_id,
                'related_campaign_id' => $donation->campaign_id,
                'related_donation_id' => $donation->donation_id,
                'title' => $campaignTitle,
                'message' => "Riwayat donasi sebesar {$amountText} menggunakan {$payment->payment_method} telah tercatat.",
                'notification_type' => Notification::TYPE_DONATION_HISTORY,
                'is_read' => false,
            ]);
        } elseif (in_array($payment->status, [
            PaymentTransaction::STATUS_FAILED,
            PaymentTransaction::STATUS_EXPIRED,
            PaymentTransaction::STATUS_CANCELLED,
        ], true)) {
            $reason = $failureReason ?: 'Sesi pembayaran berakhir atau transaksi dibatalkan oleh sistem bank.';
            $type = match ($payment->status) {
                PaymentTransaction::STATUS_EXPIRED => Notification::TYPE_PAYMENT_EXPIRED,
                PaymentTransaction::STATUS_CANCELLED => Notification::TYPE_PAYMENT_CANCELLED,
                default => Notification::TYPE_PAYMENT_FAILED,
            };

            $created[] = Notification::create([
                'user_id' => $donation->donor_id,
                'related_campaign_id' => $donation->campaign_id,
                'related_donation_id' => $donation->donation_id,
                'title' => 'Transaksi Donasi Gagal',
                'message' => "Pembayaran donasi sebesar {$amountText} untuk {$campaignTitle} via {$payment->payment_method} gagal. Alasan: {$reason}",
                'notification_type' => $type,
                'is_read' => false,
            ]);
        } elseif ($payment->status === PaymentTransaction::STATUS_REFUNDED || $donation->status === Donation::STATUS_REFUNDED) {
            $created[] = Notification::create([
                'user_id' => $donation->donor_id,
                'related_campaign_id' => $donation->campaign_id,
                'related_donation_id' => $donation->donation_id,
                'title' => 'Refund Donasi Berhasil',
                'message' => "Dana donasi sebesar {$amountText} dari {$campaignTitle} telah dikembalikan 100% ke Celengan Benevo Anda.",
                'notification_type' => Notification::TYPE_PAYMENT_REFUNDED,
                'is_read' => false,
            ]);

            $created[] = Notification::create([
                'user_id' => $donation->donor_id,
                'related_campaign_id' => $donation->campaign_id,
                'related_donation_id' => $donation->donation_id,
                'title' => $campaignTitle,
                'message' => "Refund 100% sebesar {$amountText} dari kampanye telah masuk ke Celengan Benevo.",
                'notification_type' => Notification::TYPE_DONATION_REFUND,
                'is_read' => false,
            ]);
        }

        return $created;
    }

    public function notifyCampaignUpdate(Campaign $campaign, array $updateData): int
    {
        $donorIds = Donation::query()
            ->where('campaign_id', $campaign->campaign_id)
            ->whereNotNull('donor_id')
            ->whereIn('status', [Donation::STATUS_PAID, Donation::STATUS_REFUNDED])
            ->distinct()
            ->pluck('donor_id');

        if ($donorIds->isEmpty()) {
            return 0;
        }

        $updateType = $updateData['update_type'] ?? 'kabar_terbaru';
        $notificationType = match ($updateType) {
            'pencairan_dana' => Notification::TYPE_CAMPAIGN_DISBURSEMENT,
            'kampanye_dihentikan' => Notification::TYPE_CAMPAIGN_STOPPED,
            'kampanye_selesai' => Notification::TYPE_CAMPAIGN_COMPLETED,
            default => Notification::TYPE_CAMPAIGN_UPDATE,
        };

        $title = $updateData['title'] ?? $campaign->title;
        $summary = trim((string) ($updateData['summary'] ?? ''));
        $story = trim((string) ($updateData['detail_story'] ?? ''));
        $message = $summary !== '' && $story !== '' && $summary !== $story
            ? "{$summary}\n\n{$story}"
            : ($story !== '' ? $story : $summary);

        $publishedAt = $updateData['published_at'] ?? now();

        $count = 0;
        foreach ($donorIds as $donorId) {
            Notification::create([
                'user_id' => $donorId,
                'related_campaign_id' => $campaign->campaign_id,
                'related_donation_id' => null,
                'title' => $title,
                'message' => $message,
                'notification_type' => $notificationType,
                'is_read' => false,
                'created_at' => $publishedAt,
            ]);
            $count++;
        }

        return $count;
    }

    public function formatRupiah(float $amount): string
    {
        return 'Rp ' . number_format($amount, 0, ',', '.');
    }
}
