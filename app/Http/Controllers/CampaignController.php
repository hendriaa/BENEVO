<?php

namespace App\Http\Controllers;

use App\Models\Campaign;
use App\Models\Donation;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CampaignController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = max(1, min((int) $request->query('per_page', 10), 50));

        $campaigns = Campaign::query()
            ->with('category')
            ->withSum([
                'donations as paid_donations_sum_amount' => function ($q) {
                    $q->where('status', Donation::STATUS_PAID);
                },
            ], 'amount')
            ->orderByDesc('created_at')
            ->paginate($perPage);

        $items = collect($campaigns->items())->map(function (Campaign $campaign) {
            return [
                'campaign_id' => $campaign->campaign_id,
                'title' => $campaign->title,
                'slug' => $campaign->slug,
                'status' => $campaign->status,
                'category_name' => $campaign->category?->category_name,
                'target_amount' => (float) $campaign->target_amount,
                'collected_amount' => $campaign->collected_amount,
                'cover_image_url' => $campaign->cover_image_url,
                'start_date' => $campaign->start_date?->toDateString(),
                'end_date' => $campaign->end_date?->toDateString(),
            ];
        });

        return response()->json([
            'message' => 'Daftar kampanye berhasil diambil.',
            'data' => $items,
            'pagination' => [
                'current_page' => $campaigns->currentPage(),
                'per_page' => $campaigns->perPage(),
                'total' => $campaigns->total(),
                'last_page' => $campaigns->lastPage(),
            ],
        ]);
    }

    public function show(Campaign $campaign): JsonResponse
    {
        $campaign->load([
            'category',
            'payoutTransactions' => fn ($q) => $q->orderByDesc('paid_at'),
            'statusLogs' => fn ($q) => $q->orderByDesc('changed_at'),
        ]);
        $campaign->loadSum([
            'donations as paid_donations_sum_amount' => function ($q) {
                $q->where('status', Donation::STATUS_PAID);
            },
        ], 'amount');

        return response()->json([
            'message' => 'Detail kampanye berhasil diambil.',
            'data' => [
                'campaign_id' => $campaign->campaign_id,
                'title' => $campaign->title,
                'slug' => $campaign->slug,
                'description' => $campaign->description,
                'status' => $campaign->status,
                'category_name' => $campaign->category?->category_name,
                'target_amount' => (float) $campaign->target_amount,
                'collected_amount' => $campaign->collected_amount,
                'cover_image_url' => $campaign->cover_image_url,
                'payout_transactions' => $campaign->payoutTransactions,
                'status_logs' => $campaign->statusLogs,
            ],
        ]);
    }
}
