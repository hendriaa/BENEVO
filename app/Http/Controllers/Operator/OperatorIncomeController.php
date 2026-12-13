<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\Donation;
use App\Models\PaymentTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OperatorIncomeController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = max(1, min((int) $request->query('per_page', 10), 50));

        $operatorCampaigns = Campaign::query()
            ->where('operator_id', $user->user_id)
            ->orderBy('title')
            ->get(['campaign_id', 'title']);

        $campaignIds = $operatorCampaigns->pluck('campaign_id')->all();

        $baseQuery = Donation::query()
            ->whereIn('campaign_id', empty($campaignIds) ? [-1] : $campaignIds)
            ->with(['campaign', 'latestPaymentTransaction']);

        if ($request->filled('campaign_id')) {
            $baseQuery->where('campaign_id', (int) $request->query('campaign_id'));
        } elseif ($request->filled('campaign_title')) {
            $title = strtolower(trim((string) $request->query('campaign_title')));
            $baseQuery->whereHas('campaign', function ($q) use ($title) {
                $q->whereRaw('LOWER(title) = ?', [$title]);
            });
        }

        if ($request->filled('payment_method')) {
            $method = strtolower(trim((string) $request->query('payment_method')));
            $baseQuery->whereHas('latestPaymentTransaction', function ($q) use ($method) {
                $q->whereRaw('LOWER(payment_method) = ?', [$method]);
            });
        }

        // Hitung jumlah berhasil dan gagal sesuai filter kampanye & metode pembayaran
        // Hindari penghitungan ganda: setiap donasi hanya dihitung satu kali melalui latestPaymentTransaction.
        $successCount = (clone $baseQuery)
            ->where('status', Donation::STATUS_PAID)
            ->whereHas('latestPaymentTransaction', function ($q) {
                $q->where('status', PaymentTransaction::STATUS_SUCCESS);
            })
            ->count();

        $failedCount = (clone $baseQuery)
            ->where(function ($q) {
                $q->whereIn('status', [Donation::STATUS_FAILED, Donation::STATUS_CANCELLED])
                    ->orWhereHas('latestPaymentTransaction', function ($pq) {
                        $pq->whereIn('status', [
                            PaymentTransaction::STATUS_FAILED,
                            PaymentTransaction::STATUS_EXPIRED,
                            PaymentTransaction::STATUS_CANCELLED,
                        ]);
                    });
            })
            ->count();

        $listQuery = clone $baseQuery;
        if ($request->filled('status')) {
            $statusFilter = strtolower(trim((string) $request->query('status')));
            if ($statusFilter === 'success') {
                $listQuery
                    ->where('status', Donation::STATUS_PAID)
                    ->whereHas('latestPaymentTransaction', function ($q) {
                        $q->where('status', PaymentTransaction::STATUS_SUCCESS);
                    });
            } elseif ($statusFilter === 'failed') {
                $listQuery->where(function ($q) {
                    $q->whereIn('status', [Donation::STATUS_FAILED, Donation::STATUS_CANCELLED])
                        ->orWhereHas('latestPaymentTransaction', function ($pq) {
                            $pq->whereIn('status', [
                                PaymentTransaction::STATUS_FAILED,
                                PaymentTransaction::STATUS_EXPIRED,
                                PaymentTransaction::STATUS_CANCELLED,
                            ]);
                        });
                });
            }
        } else {
            // Tampilkan transaksi yang sudah final (berhasil atau gagal/expired/cancelled)
            $listQuery->where(function ($q) {
                $q->whereIn('status', [Donation::STATUS_PAID, Donation::STATUS_FAILED, Donation::STATUS_CANCELLED])
                    ->orWhereHas('latestPaymentTransaction', function ($pq) {
                        $pq->whereIn('status', [
                            PaymentTransaction::STATUS_SUCCESS,
                            PaymentTransaction::STATUS_FAILED,
                            PaymentTransaction::STATUS_EXPIRED,
                            PaymentTransaction::STATUS_CANCELLED,
                        ]);
                    });
            });
        }

        $donations = $listQuery
            ->orderByDesc('created_at')
            ->orderByDesc('donation_id')
            ->paginate($perPage);

        $items = collect($donations->items())->map(function (Donation $donation) {
            $payment = $donation->latestPaymentTransaction;
            $isSuccess = $donation->status === Donation::STATUS_PAID
                && ($payment === null || $payment->status === PaymentTransaction::STATUS_SUCCESS);

            return [
                'donation_id' => $donation->donation_id,
                'payment_id' => $payment?->payment_id,
                'nominal' => (float) ($payment?->amount ?? $donation->amount),
                'donor_name' => $donation->is_anonymous ? 'Hamba Allah' : $donation->donor_name,
                'is_anonymous' => (bool) $donation->is_anonymous,
                'campaign_id' => $donation->campaign_id,
                'campaign_title' => $donation->campaign?->title ?? 'Kampanye Benevo',
                'payment_method' => $payment?->payment_method ?? '-',
                'donation_status' => $donation->status,
                'payment_status' => $payment?->status ?? $donation->status,
                'is_success' => $isSuccess,
                'status_label' => $isSuccess ? 'Berhasil' : 'Gagal',
                'created_at' => $donation->created_at?->toIso8601String(),
            ];
        })->values();

        $availableMethods = PaymentTransaction::query()
            ->whereHas('donation', function ($q) use ($campaignIds) {
                $q->whereIn('campaign_id', empty($campaignIds) ? [-1] : $campaignIds);
            })
            ->distinct()
            ->pluck('payment_method')
            ->filter()
            ->values();

        return response()->json([
            'message' => 'Daftar pemasukan dana operator berhasil diambil.',
            'summary' => [
                'success_count' => $successCount,
                'failed_count' => $failedCount,
            ],
            'filters' => [
                'campaigns' => $operatorCampaigns,
                'payment_methods' => $availableMethods,
            ],
            'data' => $items,
            'pagination' => [
                'current_page' => $donations->currentPage(),
                'per_page' => $donations->perPage(),
                'total' => $donations->total(),
                'last_page' => $donations->lastPage(),
            ],
        ]);
    }
}
