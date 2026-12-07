<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Campaign;
use App\Models\Donation;
use App\Models\PayoutTransaction;
use App\Services\OperatorFinanceService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class PayoutController extends Controller
{
    public function __construct(
        private readonly OperatorFinanceService $financeService
    ) {
    }

    /**
     * Riwayat & status pengajuan pencairan dana milik operator.
     */
    public function index(Request $request): View
    {
        $operator = $request->user();
        $campaigns = Campaign::where('operator_id', $operator->user_id)
            ->orderBy('title')
            ->get(['campaign_id', 'title']);

        $campaignIds = $campaigns->pluck('campaign_id');

        $query = PayoutTransaction::query()
            ->whereIn('campaign_id', $campaignIds->isEmpty() ? [-1] : $campaignIds)
            ->with('campaign:campaign_id,title');

        if ($request->filled('campaign_id')) {
            $query->where('campaign_id', (int) $request->query('campaign_id'));
        }

        if ($request->filled('status')) {
            $query->where('status', $request->query('status'));
        }

        $payouts = $query->orderByDesc('created_at')->orderByDesc('payout_id')->paginate(10)->withQueryString();
        $summary = $this->financeService->getOperatorSummary((int) $operator->user_id);

        // Ambil alasan penolakan dari audit_logs bila tersedia
        $rejectionReasons = $this->getRejectionReasons($payouts->pluck('payout_id')->all());

        return view('operator.status-pencairan', [
            'campaigns' => $campaigns,
            'payouts' => $payouts,
            'summary' => $summary,
            'rejectionReasons' => $rejectionReasons,
        ]);
    }

    /**
     * Form pengajuan pencairan dana.
     */
    public function create(Request $request, ?Campaign $campaign = null): View
    {
        $operator = $request->user();

        if ($campaign) {
            abort_if((int) $campaign->operator_id !== (int) $operator->user_id, 403, 'Anda tidak memiliki akses ke kampanye ini.');
        }

        $campaigns = Campaign::query()
            ->where('operator_id', $operator->user_id)
            ->whereIn('status', [Campaign::STATUS_ACTIVE, Campaign::STATUS_COMPLETED])
            ->orderBy('title')
            ->get()
            ->map(function (Campaign $c) {
                return [
                    'campaign' => $c,
                    'collected' => (float) $c->donations()->where('status', Donation::STATUS_PAID)->sum('amount'),
                    'available' => $this->financeService->getCampaignAvailableBalance($c->campaign_id),
                ];
            });

        $selectedCampaignId = $campaign?->campaign_id ?? ($request->query('campaign_id') ? (int) $request->query('campaign_id') : ($campaigns->first()['campaign']->campaign_id ?? null));

        return view('operator.pencairan-dana', [
            'campaignsData' => $campaigns,
            'selectedCampaignId' => $selectedCampaignId,
            'operator' => $operator,
            'idempotencyToken' => Str::uuid()->toString(),
        ]);
    }

    /**
     * Simpan pengajuan pencairan dana dengan lockForUpdate agar saldo tidak negatif & tidak duplikat.
     */
    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'campaign_id' => ['required', 'integer', 'exists:campaigns,campaign_id'],
            'amount' => ['required', 'numeric', 'min:10000'],
            'provider' => ['required', 'string', 'max:100'],
            'account_number' => ['required', 'string', 'min:5', 'max:60'],
            'recipient_name' => ['required', 'string', 'min:3', 'max:150'],
            'purpose' => ['required', 'string', 'min:5', 'max:1000'],
            'agree_terms' => ['accepted'],
            'idempotency_token' => ['nullable', 'string', 'max:64'],
        ], [
            'agree_terms.accepted' => 'Anda wajib menyetujui pernyataan pertanggungjawaban penggunaan dana.',
        ]);

        $operator = $request->user();
        $token = $validated['idempotency_token'] ?? null;

        if ($token) {
            $alreadyExists = PayoutTransaction::where('external_transaction_id', 'REQ-' . substr(hash('sha256', $token), 0, 16))->exists();
            if ($alreadyExists) {
                return redirect()
                    ->route('operator.status-pencairan')
                    ->with('error', 'Pengajuan pencairan ini sudah dikirim sebelumnya.');
            }
        }

        $payout = DB::transaction(function () use ($validated, $operator, $request, $token) {
            $campaign = Campaign::where('campaign_id', (int) $validated['campaign_id'])
                ->lockForUpdate()
                ->firstOrFail();

            abort_if((int) $campaign->operator_id !== (int) $operator->user_id, 403, 'Anda tidak memiliki akses ke kampanye ini.');

            if (!in_array($campaign->status, [Campaign::STATUS_ACTIVE, Campaign::STATUS_COMPLETED], true)) {
                throw ValidationException::withMessages([
                    'campaign_id' => 'Pencairan hanya dapat diajukan untuk kampanye berstatus Aktif atau Selesai.',
                ]);
            }

            $paidDonations = (float) Donation::query()
                ->where('campaign_id', $campaign->campaign_id)
                ->where('status', Donation::STATUS_PAID)
                ->sum('amount');

            $reservedOrPaidPayouts = (float) PayoutTransaction::query()
                ->where('campaign_id', $campaign->campaign_id)
                ->whereIn('status', [
                    PayoutTransaction::STATUS_PENDING,
                    PayoutTransaction::STATUS_PROCESSING,
                    PayoutTransaction::STATUS_SUCCESS,
                ])
                ->lockForUpdate()
                ->sum('amount');

            $availableBalance = max(0.0, $paidDonations - $reservedOrPaidPayouts);
            $requestedAmount = (float) $validated['amount'];

            if ($requestedAmount > $availableBalance) {
                throw ValidationException::withMessages([
                    'amount' => 'Nominal pengajuan melebihi dana tersedia kampanye (Rp ' . number_format($availableBalance, 0, ',', '.') . ').',
                ]);
            }

            $externalId = $token
                ? 'REQ-' . substr(hash('sha256', $token), 0, 16)
                : 'PD-' . now()->format('YmdHis') . '-' . strtoupper(Str::random(4));

            $description = trim($validated['purpose']) . ' | Rek: ' . trim($validated['account_number']);

            $payout = PayoutTransaction::create([
                'campaign_id' => $campaign->campaign_id,
                'created_by' => $operator->user_id,
                'provider' => trim($validated['provider']),
                'external_transaction_id' => $externalId,
                'recipient_name' => trim($validated['recipient_name']),
                'amount' => $requestedAmount,
                'description' => $description,
                'status' => PayoutTransaction::STATUS_PENDING,
                'paid_at' => null,
            ]);

            AuditLog::create([
                'user_id' => $operator->user_id,
                'action' => 'PAYOUT_REQUESTED',
                'entity_type' => 'payout_transaction',
                'entity_id' => $payout->payout_id,
                'details' => [
                    'campaign_id' => $campaign->campaign_id,
                    'amount' => $requestedAmount,
                    'provider' => $payout->provider,
                    'status' => PayoutTransaction::STATUS_PENDING,
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);

            return $payout;
        });

        return redirect()
            ->route('operator.status-pencairan.show', $payout->payout_id)
            ->with('success', 'Pengajuan pencairan dana berhasil dikirim dan menunggu verifikasi Admin.');
    }

    /**
     * Detail status pengajuan pencairan (termasuk alasan penolakan bila ditolak).
     */
    public function show(Request $request, PayoutTransaction $payout): View
    {
        $payout->load('campaign');
        abort_if(
            !$payout->campaign || (int) $payout->campaign->operator_id !== (int) $request->user()->user_id,
            403,
            'Anda tidak memiliki akses ke pengajuan pencairan ini.'
        );

        $collected = (float) $payout->campaign->donations()->where('status', Donation::STATUS_PAID)->sum('amount');
        $available = $this->financeService->getCampaignAvailableBalance($payout->campaign->campaign_id);
        $inProcess = (float) PayoutTransaction::query()
            ->where('campaign_id', $payout->campaign->campaign_id)
            ->whereIn('status', [PayoutTransaction::STATUS_PENDING, PayoutTransaction::STATUS_PROCESSING])
            ->sum('amount');

        $rejectionReasons = $this->getRejectionReasons([$payout->payout_id]);

        return view('operator.status-pencairan-detail', [
            'payout' => $payout,
            'collected' => $collected,
            'available' => $available,
            'inProcess' => $inProcess,
            'rejectionReason' => $rejectionReasons[$payout->payout_id] ?? null,
        ]);
    }

    /**
     * Extract rejection/cancellation reason from audit_logs if Admin recorded one.
     *
     * @param array<int, int> $payoutIds
     * @return array<int, string>
     */
    private function getRejectionReasons(array $payoutIds): array
    {
        if (empty($payoutIds)) {
            return [];
        }

        $logs = AuditLog::query()
            ->where('entity_type', 'payout_transaction')
            ->whereIn('entity_id', $payoutIds)
            ->orderByDesc('created_at')
            ->get();

        $reasons = [];
        foreach ($logs as $log) {
            if (isset($reasons[$log->entity_id])) {
                continue;
            }
            $details = is_array($log->details) ? $log->details : [];
            $reason = $details['rejection_reason'] ?? $details['reason'] ?? null;
            if ($reason) {
                $reasons[(int) $log->entity_id] = (string) $reason;
            }
        }

        return $reasons;
    }
}
