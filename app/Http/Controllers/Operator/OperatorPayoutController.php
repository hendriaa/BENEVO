<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\Donation;
use App\Models\Notification;
use App\Models\PayoutDocument;
use App\Models\PayoutTransaction;
use App\Services\OperatorCampaignService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class OperatorPayoutController extends Controller
{
    public function __construct(
        private readonly OperatorCampaignService $campaignService
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = max(1, min((int) $request->query('per_page', 20), 50));

        $payouts = PayoutTransaction::query()
            ->whereHas('campaign', function ($q) use ($user) {
                $q->where('operator_id', $user->user_id);
            })
            ->with(['campaign', 'documents'])
            ->orderByDesc('created_at')
            ->orderByDesc('payout_id')
            ->paginate($perPage);

        $items = collect($payouts->items())->map(fn (PayoutTransaction $p) => $this->formatPayout($p))->values();

        return response()->json([
            'message' => 'Daftar pengajuan pencairan dana berhasil diambil.',
            'data' => $items,
            'pagination' => [
                'current_page' => $payouts->currentPage(),
                'per_page' => $payouts->perPage(),
                'total' => $payouts->total(),
                'last_page' => $payouts->lastPage(),
            ],
        ]);
    }

    public function show(Request $request, PayoutTransaction $payout): JsonResponse
    {
        $payout->load(['campaign', 'documents']);

        if (!$payout->campaign || (int) $payout->campaign->operator_id !== (int) $request->user()->user_id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses ke pengajuan pencairan ini.',
            ], 403);
        }

        return response()->json([
            'message' => 'Detail status pencairan dana berhasil diambil.',
            'data' => $this->formatPayout($payout),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'campaign_id' => ['required', 'integer', 'exists:campaigns,campaign_id'],
            'amount' => ['nullable', 'numeric', 'min:1000'],
            'bank_name' => ['required', 'string', 'max:100'],
            'account_number' => ['required', 'string', 'max:100'],
            'owner_name' => ['required', 'string', 'max:150'],
            'purpose' => ['required', 'string', 'max:2000'],
            'update_news' => ['required', 'string', 'max:1000'],
            'documents' => ['nullable', 'array', 'max:5'],
            'documents.*' => ['file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
        ]);

        $campaign = Campaign::findOrFail($validated['campaign_id']);

        if ((int) $campaign->operator_id !== (int) $user->user_id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses untuk mencairkan dana kampanye ini.',
            ], 403);
        }

        $result = DB::transaction(function () use ($request, $validated, $user, $campaign) {
            $lockedCampaign = Campaign::query()
                ->where('campaign_id', $campaign->campaign_id)
                ->lockForUpdate()
                ->firstOrFail();

            $collectedAmount = (float) Donation::query()
                ->where('campaign_id', $lockedCampaign->campaign_id)
                ->where('status', Donation::STATUS_PAID)
                ->sum('amount');

            $availableBalance = $this->campaignService->computeAvailableBalance($lockedCampaign);

            if (!$this->campaignService->isEligibleForDisbursement($lockedCampaign, $collectedAmount, $availableBalance)) {
                return [
                    'error' => 'Kampanye belum memenuhi syarat pencairan atau saldo tersedia tidak mencukupi.',
                ];
            }

            // Jangan percaya nominal buta-buta dari client: pakai saldo tersedia jika kosong,
            // dan pastikan nominal tidak pernah melebihi saldo tersedia di backend.
            $requestedAmount = isset($validated['amount'])
                ? (float) $validated['amount']
                : $availableBalance;

            if ($requestedAmount < 1000 || $requestedAmount > $availableBalance) {
                return [
                    'error' => 'Nominal pencairan melebihi saldo tersedia (Rp ' . number_format($availableBalance, 0, ',', '.') . ').',
                ];
            }

            $payout = PayoutTransaction::create([
                'campaign_id' => $lockedCampaign->campaign_id,
                'created_by' => $user->user_id,
                'provider' => trim($validated['bank_name']),
                'external_transaction_id' => sprintf('REQ-PAYOUT-%s-%d-%d', now()->format('YmdHis'), $lockedCampaign->campaign_id, random_int(100, 999)),
                'recipient_name' => trim($validated['owner_name']),
                'account_number' => trim($validated['account_number']),
                'amount' => $requestedAmount,
                'description' => trim($validated['purpose']),
                'purpose' => trim($validated['purpose']),
                'update_news' => trim($validated['update_news']),
                'status' => 'pending',
                'paid_at' => null,
            ]);

            if ($request->hasFile('documents')) {
                foreach ($request->file('documents') as $docFile) {
                    $path = $docFile->store('payouts/documents', 'public');
                    PayoutDocument::create([
                        'payout_id' => $payout->payout_id,
                        'file_name' => $docFile->getClientOriginalName(),
                        'file_path' => '/storage/' . $path,
                        'file_type' => strtoupper($docFile->getClientOriginalExtension() ?: 'PDF'),
                        'file_size_bytes' => $docFile->getSize() ?: 0,
                    ]);
                }
            }

            if (Schema::hasTable('notifications')) {
                Notification::create([
                    'user_id' => $user->user_id,
                    'related_campaign_id' => $lockedCampaign->campaign_id,
                    'related_donation_id' => null,
                    'related_payout_id' => $payout->payout_id,
                    'title' => 'Pengajuan Pencairan Dikirim',
                    'message' => sprintf(
                        'Pengajuan pencairan pada kampanye "%s" sebesar Rp %s sedang menunggu verifikasi admin.',
                        $lockedCampaign->title,
                        number_format($requestedAmount, 0, ',', '.')
                    ),
                    'notification_type' => Notification::TYPE_OPERATOR_PAYOUT_PENDING,
                    'is_read' => false,
                ]);
            }

            return ['payout' => $payout];
        });

        if (isset($result['error'])) {
            return response()->json([
                'message' => $result['error'],
            ], 422);
        }

        /** @var PayoutTransaction $payout */
        $payout = $result['payout']->load(['campaign', 'documents']);

        return response()->json([
            'message' => 'Pengajuan pencairan dana berhasil dikirim dan menunggu verifikasi admin.',
            'data' => $this->formatPayout($payout),
        ], 201);
    }

    private function formatPayout(PayoutTransaction $payout): array
    {
        $statusLabel = match ($payout->status) {
            'pending' => 'menunggu verifikasi',
            'processing' => 'sedang diproses',
            'success' => 'disetujui',
            'failed', 'cancelled' => 'ditolak',
            default => $payout->status,
        };

        return [
            'payout_id' => $payout->payout_id,
            'campaign_id' => $payout->campaign_id,
            'campaign_title' => $payout->campaign?->title ?? '-',
            'amount' => (float) $payout->amount,
            'bank_name' => $payout->provider,
            'account_number' => $payout->account_number ?? '-',
            'owner_name' => $payout->recipient_name,
            'purpose' => $payout->purpose ?? $payout->description ?? '-',
            'update_news' => $payout->update_news ?? '',
            'status' => $payout->status,
            'status_label' => $statusLabel,
            'rejection_reason' => $payout->rejection_reason,
            'submitted_at' => $payout->created_at?->copy()->timezone('Asia/Jakarta')->format('d/m/Y H:i'),
            'paid_at' => $payout->paid_at?->copy()->timezone('Asia/Jakarta')->format('d/m/Y H:i'),
            'documents' => $payout->documents->map(fn (PayoutDocument $d) => [
                'document_id' => $d->document_id,
                'file_name' => $d->file_name,
                'file_path' => $d->file_path,
                'file_type' => $d->file_type,
                'file_size' => $this->formatBytes((int) $d->file_size_bytes),
            ])->values(),
        ];
    }

    private function formatBytes(int $bytes): string
    {
        if ($bytes >= 1048576) {
            return number_format($bytes / 1048576, 1) . ' MB';
        }
        if ($bytes >= 1024) {
            return number_format($bytes / 1024, 0) . ' KB';
        }

        return $bytes . ' B';
    }
}
