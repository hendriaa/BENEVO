<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\Donation;
use App\Models\FinancialRecord;
use App\Models\Notification;
use App\Services\OperatorCampaignService;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Schema;

class OperatorDashboardController extends Controller
{
    public function __construct(
        private readonly OperatorCampaignService $campaignService
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $campaigns = Campaign::query()
            ->where('operator_id', $user->user_id)
            ->with(['category', 'detail', 'payoutTransactions'])
            ->withSum([
                'donations as paid_donations_sum_amount' => function ($q) {
                    $q->where('status', Donation::STATUS_PAID);
                },
            ], 'amount')
            ->orderByDesc('created_at')
            ->get();

        $activeCampaignsCount = $campaigns->where('status', 'active')->count();
        $totalCollectedAmount = (float) $campaigns->sum(fn (Campaign $c) => $c->collected_amount);

        $unreadNotificationsCount = Schema::hasTable('notifications')
            ? Notification::query()
                ->where('user_id', $user->user_id)
                ->where('is_read', false)
                ->count()
            : 0;

        $weeklyActivity = $this->buildWeeklyActivity($campaigns->pluck('campaign_id')->all());

        $myCampaigns = $campaigns->map(function (Campaign $campaign) {
            return $this->campaignService->formatCampaignSummary($campaign);
        })->values();

        return response()->json([
            'message' => 'Data dashboard operator berhasil diambil.',
            'data' => [
                'operator' => [
                    'user_id' => $user->user_id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'role' => $user->role,
                ],
                'active_campaigns_count' => $activeCampaignsCount,
                'total_collected_amount' => $totalCollectedAmount,
                'unread_notifications_count' => $unreadNotificationsCount,
                'weekly_activity' => $weeklyActivity,
                'my_campaigns' => $myCampaigns,
            ],
        ]);
    }

    private function buildWeeklyActivity(array $campaignIds): array
    {
        $days = [
            1 => 'Senin',
            2 => 'Selasa',
            3 => 'Rabu',
            4 => 'Kamis',
            5 => 'Jumat',
            6 => 'Sabtu',
            7 => 'Minggu',
        ];

        $weekStart = Carbon::now()->startOfWeek(Carbon::MONDAY);
        $weekEnd = Carbon::now()->endOfWeek(Carbon::SUNDAY);

        $incomeByDate = [];
        $expenseByDate = [];

        if (!empty($campaignIds)) {
            $paidDonations = Donation::query()
                ->whereIn('campaign_id', $campaignIds)
                ->where('status', Donation::STATUS_PAID)
                ->whereBetween('created_at', [$weekStart, $weekEnd])
                ->get(['amount', 'created_at']);

            foreach ($paidDonations as $donation) {
                $dateKey = Carbon::parse($donation->created_at)->toDateString();
                $incomeByDate[$dateKey] = ($incomeByDate[$dateKey] ?? 0) + (float) $donation->amount;
            }

            if (Schema::hasTable('financial_records')) {
                $expenses = FinancialRecord::query()
                    ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
                    ->whereBetween('transaction_date', [$weekStart, $weekEnd])
                    ->whereHas('payoutTransaction', function ($q) use ($campaignIds) {
                        $q->whereIn('campaign_id', $campaignIds)
                            ->where('status', 'success');
                    })
                    ->get(['amount', 'transaction_date']);

                foreach ($expenses as $expense) {
                    $dateKey = Carbon::parse($expense->transaction_date)->toDateString();
                    $expenseByDate[$dateKey] = ($expenseByDate[$dateKey] ?? 0) + (float) $expense->amount;
                }
            }
        }

        $result = [];
        for ($i = 0; $i < 7; $i++) {
            $date = $weekStart->copy()->addDays($i);
            $dateKey = $date->toDateString();
            $dayName = $days[$date->dayOfWeekIso] ?? $date->format('l');

            $result[] = [
                'day' => $dayName,
                'date' => $dateKey,
                'terkumpul' => (float) ($incomeByDate[$dateKey] ?? 0),
                'tersalurkan' => (float) ($expenseByDate[$dateKey] ?? 0),
            ];
        }

        return $result;
    }
}
