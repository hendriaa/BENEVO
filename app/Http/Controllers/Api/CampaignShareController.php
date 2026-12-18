<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\CampaignShareLink;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class CampaignShareController extends Controller
{
    /**
     * POST /api/campaigns/{id}/share
     * Menghasilkan atau mengambil link unik berbagi kampanye dari database.
     */
    public function store(Request $request, int $id): JsonResponse
    {
        $campaign = Campaign::whereIn('status', ['active', 'completed'])->find($id);
        if (!$campaign) {
            return response()->json([
                'message' => 'Kampanye tidak ditemukan.',
            ], 404);
        }

        $shareLink = CampaignShareLink::where('campaign_id', $campaign->campaign_id)->first();
        $wasCreated = false;

        if (!$shareLink) {
            $user = auth('sanctum')->user();
            $shareLink = CampaignShareLink::create([
                'campaign_id' => $campaign->campaign_id,
                'share_code' => $this->generateUniqueCode(),
                'click_count' => 0,
                'created_by' => $user?->user_id,
            ]);
            $wasCreated = true;
        }

        return response()->json([
            'message' => 'Link berbagi kampanye siap digunakan.',
            'data' => [
                'id' => $shareLink->id,
                'campaign_id' => $campaign->campaign_id,
                'share_code' => $shareLink->share_code,
                'share_url' => url('/s/' . $shareLink->share_code),
                'app_link' => 'benevo://campaign/' . $shareLink->share_code,
                'click_count' => (int) $shareLink->click_count,
            ],
        ], $wasCreated ? 201 : 200);
    }

    /**
     * GET /api/share/{shareCode}
     * Membuka detail kampanye berdasarkan kode link unik yang dibagikan.
     */
    public function showByCode(string $shareCode): JsonResponse
    {
        $resolved = $this->resolveCampaignByCode($shareCode);
        if (!$resolved) {
            return response()->json([
                'message' => 'Link kampanye tidak ditemukan atau sudah tidak tersedia.',
            ], 404);
        }

        [$shareLink, $payload] = $resolved;

        return response()->json([
            'data' => array_merge($payload, [
                'share_code' => $shareLink->share_code,
                'share_url' => url('/s/' . $shareLink->share_code),
                'click_count' => (int) $shareLink->click_count,
            ]),
        ]);
    }

    /**
     * GET /s/{shareCode}
     * Endpoint web publik agar link yang dibagikan dapat diakses langsung oleh pengguna lain.
     */
    public function openWeb(string $shareCode)
    {
        $resolved = $this->resolveCampaignByCode($shareCode);
        if (!$resolved) {
            abort(404, 'Link kampanye tidak ditemukan.');
        }

        [$shareLink, $payload] = $resolved;

        return view('campaign-share', [
            'campaign' => $payload,
            'shareCode' => $shareLink->share_code,
            'shareUrl' => url('/s/' . $shareLink->share_code),
            'appLink' => 'benevo://campaign/' . $shareLink->share_code,
        ]);
    }

    private function resolveCampaignByCode(string $shareCode): ?array
    {
        $shareLink = CampaignShareLink::where('share_code', $shareCode)->first();
        if (!$shareLink) {
            return null;
        }

        $paid = fn ($q) => $q->where('status', 'paid');

        $c = Campaign::with([
                'operator:user_id,name',
                'category:category_id,category_name',
            ])
            ->withSum(['donations as dana_terkumpul' => $paid], 'amount')
            ->withCount(['donations as jumlah_donatur' => $paid])
            ->whereIn('status', ['active', 'completed'])
            ->find($shareLink->campaign_id);

        if (!$c) {
            return null;
        }

        $shareLink->increment('click_count');
        $shareLink->refresh();

        $terkumpul = (int) ($c->dana_terkumpul ?? 0);
        $target = (int) $c->target_amount;

        $jumlahPencairan = DB::table('payout_transactions')
            ->where('campaign_id', $c->campaign_id)
            ->where('status', 'success')
            ->count();

        $payload = [
            'campaign_id' => $c->campaign_id,
            'title' => $c->title,
            'description' => $c->description,
            'cover_image_url' => $c->cover_image_url,
            'status' => $c->status,
            'category' => [
                'category_id' => $c->category_id,
                'category_name' => $c->category->category_name ?? null,
            ],
            'penggalang' => $c->operator->name ?? null,
            'target_amount' => $target,
            'dana_terkumpul' => $terkumpul,
            'persentase' => $target > 0 ? min(100, (int) round($terkumpul / $target * 100)) : 0,
            'jumlah_donatur' => (int) $c->jumlah_donatur,
            'jumlah_pencairan' => $jumlahPencairan,
            'start_date' => $c->start_date?->format('Y-m-d'),
            'end_date' => $c->end_date?->format('Y-m-d'),
            'sisa_hari' => $c->end_date
                ? max(0, (int) today()->diffInDays($c->end_date, false))
                : null,
        ];

        return [$shareLink, $payload];
    }

    private function generateUniqueCode(): string
    {
        do {
            $code = Str::lower(Str::random(10));
        } while (CampaignShareLink::where('share_code', $code)->exists());

        return $code;
    }
}
