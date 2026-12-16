<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\CampaignReport;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CampaignReportController extends Controller
{
    public const REASONS = [
        'Dugaan Penyalahgunaan Dana',
        'Penggunaan dana tidak transparan',
        'Foto atau Konten menyesatkan',
        'Informasi Kampanye tidak jelas',
        'Indikasi Kampanye palsu',
        'Lainnya',
    ];

    /**
     * GET /api/report-reasons
     * Daftar alasan standar pelaporan kampanye.
     */
    public function reasons(): JsonResponse
    {
        return response()->json([
            'data' => self::REASONS,
        ]);
    }

    /**
     * POST /api/campaigns/{id}/report
     * Donatur melaporkan kampanye yang mencurigakan atau melanggar ketentuan.
     */
    public function store(Request $request, int $id): JsonResponse
    {
        $campaign = Campaign::find($id);
        if (!$campaign) {
            return response()->json([
                'message' => 'Kampanye tidak ditemukan.',
            ], 404);
        }

        $validated = $request->validate([
            'reason'      => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:2000'],
        ]);

        $user = $request->user();

        $alreadyReported = CampaignReport::where('user_id', $user->user_id)
            ->where('campaign_id', $campaign->campaign_id)
            ->where('status', 'pending')
            ->exists();

        if ($alreadyReported) {
            return response()->json([
                'message' => 'Anda sudah melaporkan kampanye ini dan laporan sedang ditinjau.',
            ], 422);
        }

        $report = CampaignReport::create([
            'user_id'     => $user->user_id,
            'campaign_id' => $campaign->campaign_id,
            'reason'      => trim($validated['reason']),
            'description' => isset($validated['description']) && trim($validated['description']) !== ''
                ? trim($validated['description'])
                : null,
            'status'      => 'pending',
        ]);

        return response()->json([
            'message' => 'Laporan kampanye berhasil dikirim dan akan ditinjau admin.',
            'data'    => [
                'id'          => $report->id,
                'campaign_id' => $report->campaign_id,
                'user_id'     => $report->user_id,
                'reason'      => $report->reason,
                'description' => $report->description,
                'status'      => $report->status,
                'created_at'  => $report->created_at?->toIso8601String(),
            ],
        ], 201);
    }

    /**
     * GET /api/my-reports
     * Daftar laporan kampanye yang pernah dikirim oleh donatur yang sedang login.
     */
    public function myReports(Request $request): JsonResponse
    {
        $reports = CampaignReport::with('campaign:campaign_id,title,cover_image_url,status')
            ->where('user_id', $request->user()->user_id)
            ->orderByDesc('created_at')
            ->get()
            ->map(function (CampaignReport $report) {
                return [
                    'id'          => $report->id,
                    'campaign_id' => $report->campaign_id,
                    'campaign'    => $report->campaign ? [
                        'campaign_id'     => $report->campaign->campaign_id,
                        'title'           => $report->campaign->title,
                        'cover_image_url' => $report->campaign->cover_image_url,
                        'status'          => $report->campaign->status,
                    ] : null,
                    'reason'      => $report->reason,
                    'description' => $report->description,
                    'status'      => $report->status,
                    'created_at'  => $report->created_at?->toIso8601String(),
                ];
            });

        return response()->json([
            'data' => $reports,
        ]);
    }
}
