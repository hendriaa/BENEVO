<?php

namespace App\Services;

use App\Models\Campaign;
use App\Models\Donation;
use App\Models\PayoutTransaction;
use Carbon\Carbon;

class OperatorCampaignService
{
    public function computeAvailableBalance(Campaign $campaign): float
    {
        $paidIncome = (float) Donation::query()
            ->where('campaign_id', $campaign->campaign_id)
            ->where('status', Donation::STATUS_PAID)
            ->sum('amount');

        $reservedPayout = (float) PayoutTransaction::query()
            ->where('campaign_id', $campaign->campaign_id)
            ->whereIn('status', ['pending', 'processing', 'success'])
            ->sum('amount');

        return max(0.0, $paidIncome - $reservedPayout);
    }

    public function isEligibleForDisbursement(
        Campaign $campaign,
        float $collectedAmount,
        float $availableBalance
    ): bool {
        if ($availableBalance < 1000) {
            return false;
        }

        if (!in_array($campaign->status, ['active', 'completed'], true)) {
            return false;
        }

        return $campaign->status === 'completed'
            || ((float) $campaign->target_amount > 0 && $collectedAmount >= (float) $campaign->target_amount);
    }

    public function mapStatusToUi(string $dbStatus): array
    {
        return match ($dbStatus) {
            'pending', 'draft' => ['key' => 'menunggu', 'label' => 'Menunggu'],
            'active' => ['key' => 'aktif', 'label' => 'Aktif'],
            'frozen', 'cancelled', 'rejected' => ['key' => 'dibekukan', 'label' => 'Dibekukan'],
            'completed' => ['key' => 'selesai', 'label' => 'Selesai'],
            default => ['key' => 'menunggu', 'label' => 'Menunggu'],
        };
    }

    public function resolveDbStatusesFromFilter(?string $filter): array
    {
        if (!$filter) {
            return [];
        }

        return match (strtolower(trim($filter))) {
            'menunggu', 'pending', 'draft' => ['pending', 'draft'],
            'aktif', 'active' => ['active'],
            'dibekukan', 'frozen', 'cancelled', 'rejected' => ['frozen', 'cancelled', 'rejected'],
            'selesai', 'completed' => ['completed'],
            default => [],
        };
    }

    public function computeRemainingDays(Campaign $campaign): int
    {
        if (!$campaign->end_date) {
            return 0;
        }

        $diff = Carbon::today()->diffInDays($campaign->end_date->copy()->startOfDay(), false);

        return max(0, (int) $diff);
    }

    public function formatCampaignSummary(Campaign $campaign): array
    {
        $collected = $campaign->collected_amount;
        $target = (float) $campaign->target_amount;
        $progress = $target > 0 ? (int) min(100, round(($collected / $target) * 100)) : 0;

        $reservedPayout = $campaign->relationLoaded('payoutTransactions')
            ? (float) $campaign->payoutTransactions
                ->whereIn('status', ['pending', 'processing', 'success'])
                ->sum('amount')
            : (float) $campaign->payoutTransactions()
                ->whereIn('status', ['pending', 'processing', 'success'])
                ->sum('amount');

        $availableBalance = max(0.0, $collected - $reservedPayout);
        $canDisburse = $this->isEligibleForDisbursement($campaign, $collected, $availableBalance);
        $statusUi = $this->mapStatusToUi($campaign->status);
        $detail = $campaign->relationLoaded('detail') ? $campaign->detail : null;

        return [
            'campaign_id' => $campaign->campaign_id,
            'category_id' => $campaign->category_id,
            'category_name' => $campaign->category?->category_name ?? 'Lainnya',
            'title' => $campaign->title,
            'slug' => $campaign->slug,
            'description' => $campaign->description,
            'status' => $campaign->status,
            'status_key' => $statusUi['key'],
            'status_label' => $statusUi['label'],
            'target_amount' => $target,
            'collected_amount' => $collected,
            'available_balance' => $availableBalance,
            'progress_percent' => $progress,
            'remaining_days' => $this->computeRemainingDays($campaign),
            'can_disburse' => $canDisburse,
            'cover_image_url' => $campaign->cover_image_url,
            'start_date' => $campaign->start_date?->format('d/m/Y'),
            'end_date' => $campaign->end_date?->format('d/m/Y'),
            'start_date_iso' => $campaign->start_date?->toDateString(),
            'end_date_iso' => $campaign->end_date?->toDateString(),
            'location' => $detail?->location ?? 'Indonesia',
            'beneficiary_name' => $detail?->beneficiary_name,
            'is_medical' => (bool) ($detail?->is_medical ?? false),
        ];
    }
}
