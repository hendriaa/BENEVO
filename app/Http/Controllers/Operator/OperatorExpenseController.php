<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\FinancialRecord;
use App\Models\PayoutTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OperatorExpenseController extends Controller
{
    private const INDONESIAN_MONTHS = [
        1 => 'Jan',
        2 => 'Feb',
        3 => 'Mar',
        4 => 'Apr',
        5 => 'Mei',
        6 => 'Jun',
        7 => 'Jul',
        8 => 'Agu',
        9 => 'Sep',
        10 => 'Okt',
        11 => 'Nov',
        12 => 'Des',
    ];

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = max(1, min((int) $request->query('per_page', 30), 100));

        $payouts = PayoutTransaction::query()
            ->whereHas('campaign', function ($q) use ($user) {
                $q->where('operator_id', $user->user_id);
            })
            ->with(['campaign', 'financialRecord'])
            ->orderByDesc('created_at')
            ->orderByDesc('payout_id')
            ->paginate($perPage);

        // Hitung pengeluaran yang benar-benar terealisasi dari financial_records (hanya untuk payout berstatus success)
        $totalRealizedExpense = (float) FinancialRecord::query()
            ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
            ->whereHas('payoutTransaction', function ($q) use ($user) {
                $q->where('status', 'success')
                    ->whereHas('campaign', fn ($cq) => $cq->where('operator_id', $user->user_id));
            })
            ->sum('amount');

        $totalPendingPayout = (float) PayoutTransaction::query()
            ->whereIn('status', ['pending', 'processing'])
            ->whereHas('campaign', fn ($q) => $q->where('operator_id', $user->user_id))
            ->sum('amount');

        $items = collect($payouts->items())->map(function (PayoutTransaction $payout) {
            $dt = ($payout->paid_at ?? $payout->created_at)?->copy()->timezone('Asia/Jakarta');
            $dateStr = $dt
                ? sprintf('%02d %s %d', $dt->day, self::INDONESIAN_MONTHS[$dt->month] ?? $dt->format('M'), $dt->year)
                : '-';
            $timeStr = $dt ? $dt->format('H:i') : '-';

            $uiStatus = match ($payout->status) {
                'success' => 'disetujui',
                'failed', 'cancelled' => 'ditolak',
                default => 'menunggu',
            };

            $isRealized = $payout->status === 'success' && $payout->financialRecord !== null;

            return [
                'payout_id' => $payout->payout_id,
                'record_id' => $payout->financialRecord?->record_id,
                'campaign_id' => $payout->campaign_id,
                'date' => $dateStr,
                'time' => $timeStr,
                'disbursement_method' => $payout->provider,
                'campaign_title' => $payout->campaign?->title ?? '-',
                'description' => $payout->purpose ?? $payout->description ?? '-',
                'amount' => (float) $payout->amount,
                'db_status' => $payout->status,
                'status' => $uiStatus,
                'is_realized' => $isRealized,
            ];
        })->values();

        return response()->json([
            'message' => 'Catatan pengeluaran operator berhasil diambil.',
            'summary' => [
                'total_realized_expense' => $totalRealizedExpense,
                'total_pending_payout' => $totalPendingPayout,
            ],
            'data' => $items,
            'pagination' => [
                'current_page' => $payouts->currentPage(),
                'per_page' => $payouts->perPage(),
                'total' => $payouts->total(),
                'last_page' => $payouts->lastPage(),
            ],
        ]);
    }
}
