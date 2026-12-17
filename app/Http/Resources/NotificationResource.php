<?php

namespace App\Http\Resources;

use App\Models\Notification;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Notification */
class NotificationResource extends JsonResource
{
    private const INDONESIAN_DAYS = [
        'Sunday' => 'Minggu',
        'Monday' => 'Senin',
        'Tuesday' => 'Selasa',
        'Wednesday' => 'Rabu',
        'Thursday' => 'Kamis',
        'Friday' => 'Jumat',
        'Saturday' => 'Sabtu',
    ];

    private const INDONESIAN_MONTHS = [
        1 => 'Januari',
        2 => 'Februari',
        3 => 'Maret',
        4 => 'April',
        5 => 'Mei',
        6 => 'Juni',
        7 => 'Juli',
        8 => 'Agustus',
        9 => 'September',
        10 => 'Oktober',
        11 => 'November',
        12 => 'Desember',
    ];

    public function toArray(Request $request): array
    {
        $campaign = $this->whenLoaded('campaign', fn () => $this->campaign);
        $donation = $this->whenLoaded('donation', fn () => $this->donation);
        $payment = ($donation && $donation->relationLoaded('latestPaymentTransaction'))
            ? $donation->latestPaymentTransaction
            : null;

        $category = $this->category;
        $nominal = $this->resolveNominal($donation, $payment, $campaign);
        $paymentMethod = $this->resolvePaymentMethod($payment);
        $status = $this->resolveStatus($donation, $payment, $campaign);
        $statusLabel = $this->resolveStatusLabel($status);

        $isRefund = in_array($this->notification_type, [
            Notification::TYPE_DONATION_REFUND,
            Notification::TYPE_PAYMENT_REFUNDED,
        ], true);

        $nominalFormatted = $nominal !== null
            ? ($isRefund ? '+ ' : '') . 'Rp ' . number_format($nominal, 0, ',', '.')
            : null;

        $createdAt = $this->created_at?->copy()->timezone('Asia/Jakarta');

        [$summaryLine, $detailStory] = $this->splitKabarMessage((string) $this->message);

        return [
            'notification_id' => $this->notification_id,
            'user_id' => $this->user_id,
            'category' => $category,
            'notification_type' => $this->notification_type,
            'tanggal' => $createdAt?->toIso8601String(),
            'tanggal_formatted' => $createdAt ? $this->formatIndonesianDateTime($createdAt) : null,
            'tanggal_ringkas' => $createdAt ? $this->formatIndonesianDate($createdAt) : null,
            'judul' => $this->title,
            'title' => $this->title,
            'deskripsi' => $this->message,
            'message' => $this->message,
            'ringkasan' => $summaryLine,
            'detail_story' => $detailStory,
            'nominal' => $nominal,
            'nominal_formatted' => $nominalFormatted,
            'metode_pembayaran' => $paymentMethod,
            'status' => $status,
            'status_label' => $statusLabel,
            'is_read' => (bool) $this->is_read,
            'read_at' => $this->read_at?->copy()->timezone('Asia/Jakarta')->toIso8601String(),
            'campaign' => $campaign ? [
                'campaign_id' => $campaign->campaign_id,
                'title' => $campaign->title,
                'slug' => $campaign->slug,
                'status' => $campaign->status,
                'category_name' => $campaign->category?->category_name,
                'cover_image_url' => $campaign->cover_image_url,
                'target_amount' => (float) $campaign->target_amount,
                'collected_amount' => $campaign->collected_amount,
            ] : null,
            'donation' => $donation ? [
                'donation_id' => $donation->donation_id,
                'transaction_code' => $donation->transaction_code,
                'donor_name' => $donation->is_anonymous ? 'Hamba Allah' : $donation->donor_name,
                'amount' => (float) $donation->amount,
                'status' => $donation->status,
                'donor_message' => $donation->donor_message,
                'is_anonymous' => (bool) $donation->is_anonymous,
                'created_at' => $donation->created_at?->copy()->timezone('Asia/Jakarta')->toIso8601String(),
            ] : null,
            'payment' => $payment ? [
                'payment_id' => $payment->payment_id,
                'provider' => $payment->provider,
                'provider_transaction_id' => $payment->provider_transaction_id,
                'payment_method' => $payment->payment_method,
                'amount' => (float) $payment->amount,
                'status' => $payment->status,
                'payment_url' => $payment->payment_url,
                'paid_at' => $payment->paid_at?->copy()->timezone('Asia/Jakarta')->toIso8601String(),
            ] : null,
        ];
    }

    private function resolveNominal($donation, $payment, $campaign): ?float
    {
        if ($payment && $payment->amount !== null) {
            return (float) $payment->amount;
        }
        if ($donation && $donation->amount !== null) {
            return (float) $donation->amount;
        }
        if ($this->notification_type === Notification::TYPE_CAMPAIGN_DISBURSEMENT && $campaign) {
            if ($campaign->relationLoaded('payoutTransactions') && $campaign->payoutTransactions->isNotEmpty()) {
                $latestPayout = $campaign->payoutTransactions->first();
                if ($latestPayout && $latestPayout->amount !== null) {
                    return (float) $latestPayout->amount;
                }
            }
        }

        return null;
    }

    private function resolvePaymentMethod($payment): ?string
    {
        if ($payment?->payment_method) {
            return $payment->payment_method;
        }

        if (in_array($this->notification_type, [
            Notification::TYPE_DONATION_REFUND,
            Notification::TYPE_PAYMENT_REFUNDED,
        ], true)) {
            return 'Celengan Benevo';
        }

        return null;
    }

    private function resolveStatus($donation, $payment, $campaign): ?string
    {
        if ($payment?->status) {
            return $payment->status;
        }
        if ($donation?->status) {
            return $donation->status;
        }

        return match ($this->notification_type) {
            Notification::TYPE_PAYMENT_SUCCESS, Notification::TYPE_DONATION_HISTORY => 'success',
            Notification::TYPE_PAYMENT_PENDING => 'pending',
            Notification::TYPE_PAYMENT_EXPIRED => 'expired',
            Notification::TYPE_PAYMENT_FAILED => 'failed',
            Notification::TYPE_PAYMENT_CANCELLED => 'cancelled',
            Notification::TYPE_PAYMENT_REFUNDED, Notification::TYPE_DONATION_REFUND => 'refunded',
            Notification::TYPE_CAMPAIGN_DISBURSEMENT => 'pencairan_dana',
            Notification::TYPE_CAMPAIGN_STOPPED => 'kampanye_dihentikan',
            Notification::TYPE_CAMPAIGN_COMPLETED => 'kampanye_selesai',
            Notification::TYPE_CAMPAIGN_UPDATE => 'kabar_terbaru',
            default => $campaign?->status,
        };
    }

    private function resolveStatusLabel(?string $status): ?string
    {
        return match ($this->notification_type) {
            Notification::TYPE_CAMPAIGN_DISBURSEMENT => 'Pencairan Dana',
            Notification::TYPE_CAMPAIGN_STOPPED => 'Kampanye dihentikan',
            Notification::TYPE_CAMPAIGN_COMPLETED => 'Kampanye Selesai',
            Notification::TYPE_CAMPAIGN_UPDATE => 'Kabar terbaru',
            Notification::TYPE_DONATION_REFUND => 'Refund Donasi',
            Notification::TYPE_PAYMENT_REFUNDED => 'Refund Donasi Berhasil',
            Notification::TYPE_DONATION_HISTORY => 'Lunas',
            Notification::TYPE_PAYMENT_SUCCESS => 'Donasi Berhasil disalurkan!',
            Notification::TYPE_PAYMENT_PENDING => 'Menunggu Pembayaran',
            Notification::TYPE_PAYMENT_FAILED,
            Notification::TYPE_PAYMENT_EXPIRED,
            Notification::TYPE_PAYMENT_CANCELLED => 'Transaksi Donasi Gagal',
            default => match ($status) {
                'success', 'paid' => 'Donasi Berhasil disalurkan!',
                'pending' => 'Menunggu Pembayaran',
                'failed', 'expired', 'cancelled' => 'Transaksi Donasi Gagal',
                'refunded' => 'Refund Donasi Berhasil',
                default => $status,
            },
        };
    }

    private function splitKabarMessage(string $message): array
    {
        $parts = preg_split("/\r\n\r\n|\n\n/", trim($message), 2);
        if (!$parts || count($parts) < 2) {
            return [$message, $message];
        }

        return [trim($parts[0]), trim($parts[1])];
    }

    private function formatIndonesianDateTime(Carbon $date): string
    {
        return sprintf('%s, %s WIB', $this->formatIndonesianDate($date), $date->format('H:i'));
    }

    private function formatIndonesianDate(Carbon $date): string
    {
        $dayName = self::INDONESIAN_DAYS[$date->format('l')] ?? $date->format('l');
        $monthName = self::INDONESIAN_MONTHS[$date->month] ?? $date->format('F');

        return sprintf('%s, %d %s %d', $dayName, $date->day, $monthName, $date->year);
    }
}
