<?php

namespace App\Services;

use App\Models\Campaign;
use App\Models\Donation;
use App\Models\FinancialRecord;
use App\Models\PayoutTransaction;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class OperatorFinanceService
{
    /**
     * Resolve period presets or custom date range into [?Carbon $from, ?Carbon $to, string $resolvedPeriod].
     *
     * @return array{from: ?Carbon, to: ?Carbon, period: string}
     */
    public function resolveDateRange(?string $period, ?string $startDate = null, ?string $endDate = null): array
    {
        $period = $period ?: '30d';

        if ($period === 'custom' && $startDate && $endDate) {
            return [
                'from' => Carbon::parse($startDate)->startOfDay(),
                'to' => Carbon::parse($endDate)->endOfDay(),
                'period' => 'custom',
            ];
        }

        return match ($period) {
            '7d' => ['from' => now()->subDays(6)->startOfDay(), 'to' => now()->endOfDay(), 'period' => '7d'],
            'month' => ['from' => now()->startOfMonth(), 'to' => now()->endOfDay(), 'period' => 'month'],
            'all' => ['from' => null, 'to' => null, 'period' => 'all'],
            default => ['from' => now()->subDays(29)->startOfDay(), 'to' => now()->endOfDay(), 'period' => '30d'],
        };
    }

    /**
     * Get summary figures for an operator across all their campaigns.
     *
     * @return array<string, float|int>
     */
    public function getOperatorSummary(int $operatorId, ?Carbon $from = null, ?Carbon $to = null): array
    {
        $campaignIds = Campaign::where('operator_id', $operatorId)->pluck('campaign_id');

        if ($campaignIds->isEmpty()) {
            return [
                'total_pemasukan' => 0.0,
                'total_pencairan' => 0.0,
                'total_pencairan_proses' => 0.0,
                'total_pengeluaran' => 0.0,
                'dana_tersedia' => 0.0,
                'donasi_hari_ini' => 0.0,
            ];
        }

        $incomeQuery = Donation::query()
            ->whereIn('campaign_id', $campaignIds)
            ->where('status', Donation::STATUS_PAID);

        if ($from && $to) {
            $incomeQuery->whereBetween('created_at', [$from, $to]);
        }

        $totalPemasukan = (float) $incomeQuery->sum('amount');

        $payoutSuccessQuery = PayoutTransaction::query()
            ->whereIn('campaign_id', $campaignIds)
            ->where('status', PayoutTransaction::STATUS_SUCCESS);

        if ($from && $to) {
            $payoutSuccessQuery->whereBetween(DB::raw('COALESCE(paid_at, created_at)'), [$from, $to]);
        }

        $totalPencairan = (float) $payoutSuccessQuery->sum('amount');

        $payoutProcessQuery = PayoutTransaction::query()
            ->whereIn('campaign_id', $campaignIds)
            ->whereIn('status', [PayoutTransaction::STATUS_PENDING, PayoutTransaction::STATUS_PROCESSING]);

        if ($from && $to) {
            $payoutProcessQuery->whereBetween('created_at', [$from, $to]);
        }

        $totalPencairanProses = (float) $payoutProcessQuery->sum('amount');

        $expenseQuery = FinancialRecord::query()
            ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
            ->whereHas('payoutTransaction', function ($q) use ($campaignIds) {
                $q->whereIn('campaign_id', $campaignIds);
            });

        if ($from && $to) {
            $expenseQuery->whereBetween('transaction_date', [$from, $to]);
        }

        $totalPengeluaran = (float) $expenseQuery->sum('amount');

        // Available balance is cumulative all-time paid donations minus all-time reserved/success payouts
        $allTimeIncome = (float) Donation::query()
            ->whereIn('campaign_id', $campaignIds)
            ->where('status', Donation::STATUS_PAID)
            ->sum('amount');

        $allTimeReservedOrSuccessPayouts = (float) PayoutTransaction::query()
            ->whereIn('campaign_id', $campaignIds)
            ->whereIn('status', [
                PayoutTransaction::STATUS_PENDING,
                PayoutTransaction::STATUS_PROCESSING,
                PayoutTransaction::STATUS_SUCCESS,
            ])
            ->sum('amount');

        $danaTersedia = max(0.0, $allTimeIncome - $allTimeReservedOrSuccessPayouts);

        $donasiHariIni = (float) Donation::query()
            ->whereIn('campaign_id', $campaignIds)
            ->where('status', Donation::STATUS_PAID)
            ->whereDate('created_at', today())
            ->sum('amount');

        return [
            'total_pemasukan' => $totalPemasukan,
            'total_pencairan' => $totalPencairan,
            'total_pencairan_proses' => $totalPencairanProses,
            'total_pengeluaran' => $totalPengeluaran,
            'dana_tersedia' => $danaTersedia,
            'donasi_hari_ini' => $donasiHariIni,
        ];
    }

    /**
     * Available balance for a single campaign (paid donations minus pending/processing/success payouts).
     */
    public function getCampaignAvailableBalance(int $campaignId): float
    {
        $paidTotal = (float) Donation::query()
            ->where('campaign_id', $campaignId)
            ->where('status', Donation::STATUS_PAID)
            ->sum('amount');

        $reservedOrPaidPayouts = (float) PayoutTransaction::query()
            ->where('campaign_id', $campaignId)
            ->whereIn('status', [
                PayoutTransaction::STATUS_PENDING,
                PayoutTransaction::STATUS_PROCESSING,
                PayoutTransaction::STATUS_SUCCESS,
            ])
            ->sum('amount');

        return max(0.0, $paidTotal - $reservedOrPaidPayouts);
    }

    /**
     * Build per-campaign financial breakdown for an operator.
     */
    public function getCampaignBreakdown(int $operatorId, ?Carbon $from = null, ?Carbon $to = null): Collection
    {
        $campaigns = Campaign::query()
            ->where('operator_id', $operatorId)
            ->with('category')
            ->orderByDesc('created_at')
            ->get();

        return $campaigns->map(function (Campaign $campaign) use ($from, $to) {
            $paidQuery = Donation::query()
                ->where('campaign_id', $campaign->campaign_id)
                ->where('status', Donation::STATUS_PAID);
            if ($from && $to) {
                $paidQuery->whereBetween('created_at', [$from, $to]);
            }
            $periodCollected = (float) $paidQuery->sum('amount');

            $payoutQuery = PayoutTransaction::query()
                ->where('campaign_id', $campaign->campaign_id)
                ->where('status', PayoutTransaction::STATUS_SUCCESS);
            if ($from && $to) {
                $payoutQuery->whereBetween(DB::raw('COALESCE(paid_at, created_at)'), [$from, $to]);
            }
            $periodDisbursed = (float) $payoutQuery->sum('amount');

            $expenseQuery = FinancialRecord::query()
                ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
                ->whereHas('payoutTransaction', function ($q) use ($campaign) {
                    $q->where('campaign_id', $campaign->campaign_id);
                });
            if ($from && $to) {
                $expenseQuery->whereBetween('transaction_date', [$from, $to]);
            }
            $periodExpense = (float) $expenseQuery->sum('amount');

            $availableBalance = $this->getCampaignAvailableBalance($campaign->campaign_id);

            return [
                'campaign' => $campaign,
                'collected' => $periodCollected,
                'disbursed' => $periodDisbursed,
                'expense' => $periodExpense,
                'available_balance' => $availableBalance,
            ];
        });
    }

    /**
     * Build daily chart series for donations (income) and disbursements (expense).
     *
     * @return array{labels: array<int, string>, income: array<int, float>, disbursed: array<int, float>}
     */
    public function getDailySeries(int $operatorId, int $days = 7): array
    {
        $days = max(3, min($days, 31));
        $startDate = now()->subDays($days - 1)->startOfDay();
        $endDate = now()->endOfDay();

        $campaignIds = Campaign::where('operator_id', $operatorId)->pluck('campaign_id');

        $incomeByDate = collect();
        $disbursedByDate = collect();

        if ($campaignIds->isNotEmpty()) {
            $incomeByDate = Donation::query()
                ->selectRaw('DATE(created_at) as dt, SUM(amount) as total')
                ->whereIn('campaign_id', $campaignIds)
                ->where('status', Donation::STATUS_PAID)
                ->whereBetween('created_at', [$startDate, $endDate])
                ->groupBy('dt')
                ->pluck('total', 'dt');

            $disbursedByDate = PayoutTransaction::query()
                ->selectRaw('DATE(COALESCE(paid_at, created_at)) as dt, SUM(amount) as total')
                ->whereIn('campaign_id', $campaignIds)
                ->where('status', PayoutTransaction::STATUS_SUCCESS)
                ->whereBetween(DB::raw('COALESCE(paid_at, created_at)'), [$startDate, $endDate])
                ->groupBy('dt')
                ->pluck('total', 'dt');
        }

        $labels = [];
        $income = [];
        $disbursed = [];

        for ($i = 0; $i < $days; $i++) {
            $day = $startDate->copy()->addDays($i);
            $key = $day->toDateString();
            $labels[] = $day->translatedFormat('d M');
            $income[] = (float) ($incomeByDate[$key] ?? 0);
            $disbursed[] = (float) ($disbursedByDate[$key] ?? 0);
        }

        return [
            'labels' => $labels,
            'income' => $income,
            'disbursed' => $disbursed,
        ];
    }
}
