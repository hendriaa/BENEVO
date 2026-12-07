<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\Donation;
use App\Services\OperatorFinanceService;
use Illuminate\Http\Request;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function __construct(
        private readonly OperatorFinanceService $financeService
    ) {
    }

    public function index(Request $request): View
    {
        $operator = $request->user();
        $period = $request->query('period', '7d');
        $days = match ($period) {
            '30d' => 30,
            '14d' => 14,
            default => 7,
        };

        $range = $this->financeService->resolveDateRange(
            $period === 'all' ? 'all' : ($period === '30d' ? '30d' : '7d')
        );
        $summary = $this->financeService->getOperatorSummary(
            (int) $operator->user_id,
            $period === 'all' ? null : $range['from'],
            $period === 'all' ? null : $range['to']
        );

        $activeCampaignCount = Campaign::query()
            ->where('operator_id', $operator->user_id)
            ->where('status', Campaign::STATUS_ACTIVE)
            ->count();

        $series = $this->financeService->getDailySeries((int) $operator->user_id, $days);

        $myCampaigns = Campaign::query()
            ->where('operator_id', $operator->user_id)
            ->with('category')
            ->withSum([
                'donations as paid_donations_sum_amount' => fn ($q) => $q->where('status', Donation::STATUS_PAID),
            ], 'amount')
            ->orderByDesc('created_at')
            ->limit(4)
            ->get();

        $campaignIds = Campaign::where('operator_id', $operator->user_id)->pluck('campaign_id');

        $recentTransactions = $campaignIds->isEmpty()
            ? collect()
            : Donation::query()
                ->whereIn('campaign_id', $campaignIds)
                ->with(['campaign:campaign_id,title', 'latestPaymentTransaction'])
                ->orderByDesc('created_at')
                ->limit(6)
                ->get();

        return view('operator.dashboard', [
            'operator' => $operator,
            'period' => $period,
            'activeCampaignCount' => $activeCampaignCount,
            'summary' => $summary,
            'series' => $series,
            'myCampaigns' => $myCampaigns,
            'recentTransactions' => $recentTransactions,
        ]);
    }
}
