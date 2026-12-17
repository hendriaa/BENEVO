<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreCampaignUpdateRequest;
use App\Models\Campaign;
use App\Models\CampaignStatusLog;
use App\Models\Notification;
use App\Models\PayoutTransaction;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class CampaignUpdateController extends Controller
{
    public function __construct(
        private readonly NotificationService $notificationService
    ) {
    }

    public function index(Request $request, Campaign $campaign): JsonResponse
    {
        $perPage = max(1, min((int) $request->query('per_page', 10), 50));

        $updates = Notification::query()
            ->where('related_campaign_id', $campaign->campaign_id)
            ->whereIn('notification_type', Notification::KABAR_TYPES)
            ->select(['title', 'message', 'notification_type', 'created_at'])
            ->distinct()
            ->orderByDesc('created_at')
            ->paginate($perPage);

        return response()->json([
            'message' => 'Daftar kabar kampanye berhasil diambil.',
            'data' => $updates->items(),
            'pagination' => [
                'current_page' => $updates->currentPage(),
                'per_page' => $updates->perPage(),
                'total' => $updates->total(),
                'last_page' => $updates->lastPage(),
            ],
        ]);
    }

    public function store(StoreCampaignUpdateRequest $request, Campaign $campaign): JsonResponse
    {
        $user = $request->user();
        $isAuthorized = $user->role === 'admin' || (int) $campaign->operator_id === (int) $user->user_id;

        if (!$isAuthorized) {
            return response()->json([
                'message' => 'Hanya admin atau pengelola kampanye yang dapat menerbitkan kabar kampanye.',
            ], 403);
        }

        $validated = $request->validated();

        $result = DB::transaction(function () use ($validated, $campaign, $user) {
            $payout = null;

            if ($validated['update_type'] === 'pencairan_dana') {
                $payout = PayoutTransaction::create([
                    'campaign_id' => $campaign->campaign_id,
                    'created_by' => $user->user_id,
                    'provider' => $validated['provider'] ?? 'Bank Transfer',
                    'external_transaction_id' => sprintf('PAYOUT-%s-%d', now()->format('YmdHis'), $campaign->campaign_id),
                    'recipient_name' => $validated['recipient_name'] ?? 'Penerima Manfaat Kampanye',
                    'amount' => $validated['disbursed_amount'],
                    'description' => $validated['summary'],
                    'status' => 'success',
                    'paid_at' => now(),
                ]);

                DB::table('financial_records')->insert([
                    'payment_id' => null,
                    'payout_id' => $payout->payout_id,
                    'transaction_type' => 'expense',
                    'amount' => $validated['disbursed_amount'],
                    'description' => "Pencairan dana {$campaign->title}: {$validated['summary']}",
                    'transaction_date' => now(),
                    'created_at' => now(),
                ]);
            }

            if ($validated['update_type'] === 'kampanye_dihentikan' && $campaign->status !== 'cancelled') {
                $oldStatus = $campaign->status;
                $campaign->update(['status' => 'cancelled']);

                CampaignStatusLog::create([
                    'campaign_id' => $campaign->campaign_id,
                    'changed_by' => $user->user_id,
                    'old_status' => $oldStatus,
                    'new_status' => 'cancelled',
                    'reason' => $validated['summary'],
                    'changed_at' => now(),
                ]);
            }

            if ($validated['update_type'] === 'kampanye_selesai' && $campaign->status !== 'completed') {
                $oldStatus = $campaign->status;
                $campaign->update(['status' => 'completed']);

                CampaignStatusLog::create([
                    'campaign_id' => $campaign->campaign_id,
                    'changed_by' => $user->user_id,
                    'old_status' => $oldStatus,
                    'new_status' => 'completed',
                    'reason' => $validated['summary'],
                    'changed_at' => now(),
                ]);
            }

            $notifiedCount = $this->notificationService->notifyCampaignUpdate($campaign, $validated);

            return compact('payout', 'notifiedCount');
        });

        return response()->json([
            'message' => 'Kabar kampanye berhasil diterbitkan dan notifikasi dikirim ke donatur.',
            'notified_donors_count' => $result['notifiedCount'],
            'data' => [
                'campaign_id' => $campaign->campaign_id,
                'update_type' => $validated['update_type'],
                'title' => $validated['title'],
                'summary' => $validated['summary'],
                'detail_story' => $validated['detail_story'],
                'payout' => $result['payout'],
            ],
        ], 201);
    }
}
