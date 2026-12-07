<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Campaign;
use App\Models\Donation;
use App\Models\FinancialRecord;
use App\Models\PaymentTransaction;
use App\Models\PayoutTransaction;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class TransactionController extends Controller
{
    /**
     * F011: Daftar & form pencatatan pengeluaran dana milik operator.
     */
    public function expenses(Request $request): View
    {
        $operator = $request->user();
        $campaigns = Campaign::where('operator_id', $operator->user_id)
            ->orderBy('title')
            ->get(['campaign_id', 'title']);

        $campaignIds = $campaigns->pluck('campaign_id');

        $query = FinancialRecord::query()
            ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
            ->whereHas('payoutTransaction', fn ($q) => $q->whereIn('campaign_id', $campaignIds->isEmpty() ? [-1] : $campaignIds))
            ->with(['payoutTransaction.campaign:campaign_id,title']);

        if ($request->filled('campaign_id')) {
            $cid = (int) $request->query('campaign_id');
            $query->whereHas('payoutTransaction', fn ($q) => $q->where('campaign_id', $cid));
        }

        if ($request->filled('q')) {
            $search = trim((string) $request->query('q'));
            $query->where(function ($sub) use ($search) {
                $sub->where('description', 'like', "%{$search}%")
                    ->orWhereHas('payoutTransaction', function ($pq) use ($search) {
                        $pq->where('external_transaction_id', 'like', "%{$search}%")
                            ->orWhereHas('campaign', fn ($cq) => $cq->where('title', 'like', "%{$search}%"));
                    });
            });
        }

        $expenses = $query->orderByDesc('transaction_date')->orderByDesc('record_id')->paginate(10)->withQueryString();

        // Daftar pencairan berstatus success yang masih punya sisa dana untuk dicatat pengeluarannya
        $successfulPayouts = $campaignIds->isEmpty()
            ? collect()
            : PayoutTransaction::query()
                ->whereIn('campaign_id', $campaignIds)
                ->where('status', PayoutTransaction::STATUS_SUCCESS)
                ->with('campaign:campaign_id,title')
                ->withSum([
                    'financialRecord as recorded_expense_sum' => fn ($q) => $q->where('transaction_type', FinancialRecord::TYPE_EXPENSE),
                ], 'amount')
                ->orderByDesc('paid_at')
                ->get()
                ->map(function (PayoutTransaction $p) {
                    $recorded = (float) ($p->recorded_expense_sum ?? 0);
                    $remaining = max(0.0, (float) $p->amount - $recorded);
                    return [
                        'payout' => $p,
                        'recorded' => $recorded,
                        'remaining' => $remaining,
                    ];
                });

        $totalExpense = $campaignIds->isEmpty()
            ? 0.0
            : (float) FinancialRecord::query()
                ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
                ->whereHas('payoutTransaction', fn ($q) => $q->whereIn('campaign_id', $campaignIds))
                ->sum('amount');

        $totalSuccessPayout = $campaignIds->isEmpty()
            ? 0.0
            : (float) PayoutTransaction::query()
                ->whereIn('campaign_id', $campaignIds)
                ->where('status', PayoutTransaction::STATUS_SUCCESS)
                ->sum('amount');

        return view('operator.catatan-pengeluaran-donasi', [
            'campaigns' => $campaigns,
            'expenses' => $expenses,
            'successfulPayouts' => $successfulPayouts,
            'totalExpense' => $totalExpense,
            'totalSuccessPayout' => $totalSuccessPayout,
            'remainingToRecord' => max(0.0, $totalSuccessPayout - $totalExpense),
            'idempotencyToken' => Str::uuid()->toString(),
        ]);
    }

    /**
     * F011: Simpan catatan pengeluaran baru atas pencairan yang sudah success.
     */
    public function storeExpense(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'payout_id' => ['required', 'integer', 'exists:payout_transactions,payout_id'],
            'amount' => ['required', 'numeric', 'min:1000'],
            'description' => ['required', 'string', 'min:5', 'max:1000'],
            'transaction_date' => ['required', 'date'],
        ]);

        $operator = $request->user();

        $record = DB::transaction(function () use ($validated, $operator, $request) {
            $payout = PayoutTransaction::query()
                ->where('payout_id', (int) $validated['payout_id'])
                ->lockForUpdate()
                ->firstOrFail();

            $campaign = Campaign::find($payout->campaign_id);
            abort_if(!$campaign || (int) $campaign->operator_id !== (int) $operator->user_id, 403, 'Anda tidak berhak mencatat pengeluaran untuk pencairan ini.');

            if ($payout->status !== PayoutTransaction::STATUS_SUCCESS) {
                throw ValidationException::withMessages([
                    'payout_id' => 'Pengeluaran hanya dapat dicatat untuk pencairan yang sudah berstatus Sukses (Dicairkan).',
                ]);
            }

            if (in_array($campaign->status, [Campaign::STATUS_CANCELLED, Campaign::STATUS_REJECTED], true)) {
                throw ValidationException::withMessages([
                    'payout_id' => 'Tidak dapat mencatat pengeluaran untuk kampanye yang dibatalkan atau ditolak.',
                ]);
            }

            $alreadyRecorded = (float) FinancialRecord::query()
                ->where('payout_id', $payout->payout_id)
                ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
                ->lockForUpdate()
                ->sum('amount');

            $remaining = max(0.0, (float) $payout->amount - $alreadyRecorded);
            $amount = (float) $validated['amount'];

            if ($amount > $remaining) {
                throw ValidationException::withMessages([
                    'amount' => 'Nominal pengeluaran melebihi sisa dana pencairan yang tersedia (Rp ' . number_format($remaining, 0, ',', '.') . ').',
                ]);
            }

            $record = FinancialRecord::create([
                'payment_id' => null,
                'payout_id' => $payout->payout_id,
                'transaction_type' => FinancialRecord::TYPE_EXPENSE,
                'amount' => $amount,
                'description' => trim($validated['description']),
                'transaction_date' => $validated['transaction_date'],
            ]);

            AuditLog::create([
                'user_id' => $operator->user_id,
                'action' => 'EXPENSE_RECORDED',
                'entity_type' => 'financial_record',
                'entity_id' => $record->record_id,
                'details' => [
                    'payout_id' => $payout->payout_id,
                    'campaign_id' => $campaign->campaign_id,
                    'amount' => $amount,
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);

            return $record;
        });

        return redirect()
            ->route('operator.pengeluaran.show', $record->record_id)
            ->with('success', 'Catatan pengeluaran donasi berhasil disimpan.');
    }

    /**
     * F011: Detail catatan pengeluaran.
     */
    public function showExpense(Request $request, FinancialRecord $record): View
    {
        $record->load('payoutTransaction.campaign');
        $campaign = $record->payoutTransaction?->campaign;

        abort_if(
            $record->transaction_type !== FinancialRecord::TYPE_EXPENSE
            || !$campaign
            || (int) $campaign->operator_id !== (int) $request->user()->user_id,
            403,
            'Anda tidak memiliki akses ke catatan pengeluaran ini.'
        );

        $payout = $record->payoutTransaction;
        $otherExpenses = (float) FinancialRecord::query()
            ->where('payout_id', $payout->payout_id)
            ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
            ->where('record_id', '!=', $record->record_id)
            ->sum('amount');

        $maxEditableAmount = max(0.0, (float) $payout->amount - $otherExpenses);
        $canEdit = !in_array($campaign->status, [Campaign::STATUS_CANCELLED, Campaign::STATUS_REJECTED], true);

        return view('operator.pengeluaran-detail', [
            'record' => $record,
            'payout' => $payout,
            'campaign' => $campaign,
            'maxEditableAmount' => $maxEditableAmount,
            'canEdit' => $canEdit,
        ]);
    }

    /**
     * F011: Ubah catatan pengeluaran sesuai aturan bisnis & batas dana pencairan.
     */
    public function updateExpense(Request $request, FinancialRecord $record): RedirectResponse
    {
        $validated = $request->validate([
            'amount' => ['required', 'numeric', 'min:1000'],
            'description' => ['required', 'string', 'min:5', 'max:1000'],
            'transaction_date' => ['required', 'date'],
        ]);

        $operator = $request->user();

        DB::transaction(function () use ($record, $validated, $operator, $request) {
            $lockedRecord = FinancialRecord::where('record_id', $record->record_id)
                ->lockForUpdate()
                ->firstOrFail();

            $payout = PayoutTransaction::where('payout_id', $lockedRecord->payout_id)
                ->lockForUpdate()
                ->first();

            $campaign = $payout ? Campaign::find($payout->campaign_id) : null;

            abort_if(
                $lockedRecord->transaction_type !== FinancialRecord::TYPE_EXPENSE
                || !$payout
                || !$campaign
                || (int) $campaign->operator_id !== (int) $operator->user_id,
                403,
                'Anda tidak berhak mengubah catatan pengeluaran ini.'
            );

            if (in_array($campaign->status, [Campaign::STATUS_CANCELLED, Campaign::STATUS_REJECTED], true)) {
                throw ValidationException::withMessages([
                    'amount' => 'Pengeluaran pada kampanye yang dibatalkan atau ditolak tidak dapat diubah.',
                ]);
            }

            $otherExpenses = (float) FinancialRecord::query()
                ->where('payout_id', $payout->payout_id)
                ->where('transaction_type', FinancialRecord::TYPE_EXPENSE)
                ->where('record_id', '!=', $lockedRecord->record_id)
                ->lockForUpdate()
                ->sum('amount');

            $maxAllowed = max(0.0, (float) $payout->amount - $otherExpenses);
            $newAmount = (float) $validated['amount'];

            if ($newAmount > $maxAllowed) {
                throw ValidationException::withMessages([
                    'amount' => 'Nominal baru melebihi sisa batas pencairan terkait (maks. Rp ' . number_format($maxAllowed, 0, ',', '.') . ').',
                ]);
            }

            $oldAmount = (float) $lockedRecord->amount;
            $lockedRecord->update([
                'amount' => $newAmount,
                'description' => trim($validated['description']),
                'transaction_date' => $validated['transaction_date'],
            ]);

            AuditLog::create([
                'user_id' => $operator->user_id,
                'action' => 'EXPENSE_UPDATED',
                'entity_type' => 'financial_record',
                'entity_id' => $lockedRecord->record_id,
                'details' => [
                    'old_amount' => $oldAmount,
                    'new_amount' => $newAmount,
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);
        });

        return redirect()
            ->route('operator.pengeluaran.show', $record->record_id)
            ->with('success', 'Catatan pengeluaran berhasil diperbarui.');
    }

    /**
     * F011: Daftar & pencarian/filter transaksi donasi pada kampanye milik operator.
     */
    public function transactions(Request $request): View
    {
        $operator = $request->user();
        $campaigns = Campaign::where('operator_id', $operator->user_id)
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

        if ($request->filled('start_date')) {
            $query->whereDate('created_at', '>=', $request->query('start_date'));
        }

        if ($request->filled('end_date')) {
            $query->whereDate('created_at', '<=', $request->query('end_date'));
        }

        if ($request->filled('q')) {
            $search = trim((string) $request->query('q'));
            $query->where(function ($sub) use ($search) {
                $sub->where('donor_name', 'like', "%{$search}%")
                    ->orWhere('donor_email', 'like', "%{$search}%")
                    ->orWhereHas('campaign', fn ($cq) => $cq->where('title', 'like', "%{$search}%"))
                    ->orWhereHas('latestPaymentTransaction', fn ($pq) => $pq->where('provider_transaction_id', 'like', "%{$search}%"));
            });
        }

        $donations = $query->orderByDesc('created_at')->orderByDesc('donation_id')->paginate(12)->withQueryString();

        $paymentMethods = $campaignIds->isEmpty()
            ? collect()
            : PaymentTransaction::query()
                ->whereHas('donation', fn ($q) => $q->whereIn('campaign_id', $campaignIds))
                ->distinct()
                ->orderBy('payment_method')
                ->pluck('payment_method');

        return view('operator.transaksi.index', [
            'campaigns' => $campaigns,
            'donations' => $donations,
            'paymentMethods' => $paymentMethods,
        ]);
    }

    /**
     * F011: Detail transaksi donasi & log pencatatan keuangan.
     */
    public function showTransaction(Request $request, Donation $donation): View
    {
        $donation->load(['campaign', 'paymentTransactions', 'latestPaymentTransaction']);
        abort_if(
            !$donation->campaign || (int) $donation->campaign->operator_id !== (int) $request->user()->user_id,
            403,
            'Anda tidak memiliki akses ke transaksi ini.'
        );

        $paymentIds = $donation->paymentTransactions->pluck('payment_id');
        $financialRecords = $paymentIds->isEmpty()
            ? collect()
            : FinancialRecord::whereIn('payment_id', $paymentIds)->orderByDesc('created_at')->get();

        return view('operator.transaksi.show', [
            'donation' => $donation,
            'financialRecords' => $financialRecords,
        ]);
    }

    /**
     * F011: Pengelolaan status transaksi donasi pending (idempoten, sesuai aturan Mobile).
     */
    public function updateTransactionStatus(Request $request, Donation $donation): RedirectResponse
    {
        $validated = $request->validate([
            'status' => ['required', Rule::in([Donation::STATUS_PAID, Donation::STATUS_FAILED, Donation::STATUS_CANCELLED])],
        ]);

        $operator = $request->user();
        $targetStatus = $validated['status'];

        DB::transaction(function () use ($donation, $targetStatus, $operator, $request) {
            $lockedDonation = Donation::where('donation_id', $donation->donation_id)
                ->lockForUpdate()
                ->firstOrFail();

            $campaign = Campaign::find($lockedDonation->campaign_id);
            abort_if(!$campaign || (int) $campaign->operator_id !== (int) $operator->user_id, 403, 'Anda tidak berhak mengubah transaksi ini.');

            if ($lockedDonation->status !== Donation::STATUS_PENDING) {
                throw ValidationException::withMessages([
                    'status' => 'Hanya transaksi berstatus pending yang dapat diperbarui statusnya.',
                ]);
            }

            $paymentStatus = match ($targetStatus) {
                Donation::STATUS_PAID => PaymentTransaction::STATUS_SUCCESS,
                Donation::STATUS_FAILED => PaymentTransaction::STATUS_FAILED,
                Donation::STATUS_CANCELLED => PaymentTransaction::STATUS_CANCELLED,
            };

            $lockedDonation->update(['status' => $targetStatus]);

            $payment = PaymentTransaction::where('donation_id', $lockedDonation->donation_id)
                ->orderByDesc('payment_id')
                ->lockForUpdate()
                ->first();

            if (!$payment) {
                $payment = PaymentTransaction::create([
                    'donation_id' => $lockedDonation->donation_id,
                    'provider' => 'benevo_pay',
                    'provider_transaction_id' => sprintf('#BNV-%s-%06d', now()->format('Ymd'), $lockedDonation->donation_id),
                    'payment_method' => 'Manual/QRIS',
                    'amount' => $lockedDonation->amount,
                    'status' => $paymentStatus,
                    'paid_at' => $paymentStatus === PaymentTransaction::STATUS_SUCCESS ? now() : null,
                ]);
            } else {
                $payment->update([
                    'status' => $paymentStatus,
                    'paid_at' => $paymentStatus === PaymentTransaction::STATUS_SUCCESS
                        ? ($payment->paid_at ?? now())
                        : $payment->paid_at,
                ]);
            }

            if ($paymentStatus === PaymentTransaction::STATUS_SUCCESS) {
                $alreadyLogged = FinancialRecord::query()
                    ->where('payment_id', $payment->payment_id)
                    ->where('transaction_type', FinancialRecord::TYPE_INCOME)
                    ->lockForUpdate()
                    ->exists();

                if (!$alreadyLogged) {
                    FinancialRecord::create([
                        'payment_id' => $payment->payment_id,
                        'payout_id' => null,
                        'transaction_type' => FinancialRecord::TYPE_INCOME,
                        'amount' => $payment->amount,
                        'description' => "Donasi #{$lockedDonation->donation_id} melalui {$payment->payment_method}",
                        'transaction_date' => now(),
                    ]);
                }
            }

            AuditLog::create([
                'user_id' => $operator->user_id,
                'action' => 'DONATION_STATUS_UPDATED',
                'entity_type' => 'donation',
                'entity_id' => $lockedDonation->donation_id,
                'details' => [
                    'new_status' => $targetStatus,
                    'payment_status' => $paymentStatus,
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);
        });

        return redirect()
            ->route('operator.transaksi.show', $donation->donation_id)
            ->with('success', 'Status transaksi berhasil diperbarui.');
    }
}
