<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\Donation;
use App\Services\OperatorFinanceService;
use Illuminate\Http\Request;
use Illuminate\View\View;

class FinancialReportController extends Controller
{
    public function __construct(
        private readonly OperatorFinanceService $financeService
    ) {
    }

    /**
     * F008: Rekapitulasi dana per periode dan per kampanye/kategori.
     */
    public function recap(Request $request): View
    {
        $operator = $request->user();
        $range = $this->financeService->resolveDateRange(
            $request->query('period', 'all'),
            $request->query('start_date'),
            $request->query('end_date')
        );

        $summary = $this->financeService->getOperatorSummary(
            (int) $operator->user_id,
            $range['from'],
            $range['to']
        );

        $breakdown = $this->financeService->getCampaignBreakdown(
            (int) $operator->user_id,
            $range['from'],
            $range['to']
        );

        $totalTarget = (float) $breakdown->sum(fn (array $row) => (float) $row['campaign']->target_amount);
        $totalCollected = (float) $breakdown->sum('collected');
        $totalDisbursed = (float) $breakdown->sum('disbursed');
        $totalExpense = (float) $breakdown->sum('expense');
        $totalAvailable = (float) $breakdown->sum('available_balance');

        $categoryChart = $breakdown
            ->groupBy(fn (array $row) => $row['campaign']->category->category_name ?? 'Lainnya')
            ->map(fn ($rows) => (float) $rows->sum('collected'))
            ->filter(fn (float $val) => $val > 0);

        return view('operator.rekapitulasi-dana', [
            'period' => $range['period'],
            'startDate' => $request->query('start_date'),
            'endDate' => $request->query('end_date'),
            'summary' => $summary,
            'breakdown' => $breakdown,
            'totals' => [
                'target' => $totalTarget,
                'collected' => $totalCollected,
                'disbursed' => $totalDisbursed,
                'expense' => $totalExpense,
                'available' => $totalAvailable,
            ],
            'categoryLabels' => $categoryChart->keys()->values(),
            'categoryValues' => $categoryChart->values()->values(),
        ]);
    }

    /**
     * F008: Pemantauan pemasukan dana donasi.
     */
    public function income(Request $request): View
    {
        $operator = $request->user();
        $campaigns = Campaign::query()
            ->where('operator_id', $operator->user_id)
            ->orderBy('title')
            ->get(['campaign_id', 'title']);

        $campaignIds = $campaigns->pluck('campaign_id');

        $query = Donation::query()
            ->whereIn('campaign_id', $campaignIds->isEmpty() ? [-1] : $campaignIds)
            ->with(['campaign:campaign_id,title', 'latestPaymentTransaction']);

        if ($request->filled('campaign_id')) {
            $query->where('campaign_id', (int) $request->query('campaign_id'));
        }

        if ($request->filled('status')) {
            $query->where('status', $request->query('status'));
        }

        if ($request->filled('payment_method')) {
            $method = $request->query('payment_method');
            $query->whereHas('latestPaymentTransaction', fn ($q) => $q->where('payment_method', $method));
        }

        if ($request->filled('q')) {
            $search = trim((string) $request->query('q'));
            $query->where(function ($sub) use ($search) {
                $sub->where('donor_name', 'like', "%{$search}%")
                    ->orWhereHas('campaign', fn ($cq) => $cq->where('title', 'like', "%{$search}%"))
                    ->orWhereHas('latestPaymentTransaction', fn ($pq) => $pq->where('provider_transaction_id', 'like', "%{$search}%"));
            });
        }

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $range = $this->financeService->resolveDateRange('custom', $request->query('start_date'), $request->query('end_date'));
            $query->whereBetween('created_at', [$range['from'], $range['to']]);
        }

        $donations = $query->orderByDesc('created_at')->orderByDesc('donation_id')->paginate(12)->withQueryString();

        $paidCount = $campaignIds->isEmpty() ? 0 : Donation::whereIn('campaign_id', $campaignIds)->where('status', Donation::STATUS_PAID)->count();
        $pendingCount = $campaignIds->isEmpty() ? 0 : Donation::whereIn('campaign_id', $campaignIds)->where('status', Donation::STATUS_PENDING)->count();
        $failedCount = $campaignIds->isEmpty() ? 0 : Donation::whereIn('campaign_id', $campaignIds)->whereIn('status', [Donation::STATUS_FAILED, Donation::STATUS_CANCELLED, Donation::STATUS_REFUNDED])->count();
        $paidAmount = $campaignIds->isEmpty() ? 0.0 : (float) Donation::whereIn('campaign_id', $campaignIds)->where('status', Donation::STATUS_PAID)->sum('amount');

        $paymentMethods = $campaignIds->isEmpty()
            ? collect()
            : \App\Models\PaymentTransaction::query()
                ->whereHas('donation', fn ($q) => $q->whereIn('campaign_id', $campaignIds))
                ->distinct()
                ->orderBy('payment_method')
                ->pluck('payment_method');

        return view('operator.pemasukan-dana-donasi', [
            'campaigns' => $campaigns,
            'donations' => $donations,
            'paymentMethods' => $paymentMethods,
            'stats' => [
                'paid_count' => $paidCount,
                'pending_count' => $pendingCount,
                'failed_count' => $failedCount,
                'paid_amount' => $paidAmount,
            ],
        ]);
    }
}
