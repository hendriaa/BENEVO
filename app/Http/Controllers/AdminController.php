<?php

namespace App\Http\Controllers;

use App\Models\Campaign;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class AdminController extends Controller
{
    /**
     * F012: Dashboard Admin & ringkasan metrik BENEVO.
     */
    public function dashboard(): View
    {
        $totalDanaTerkumpul = (int) DB::table('donations')
            ->where('status', 'paid')
            ->sum('amount');

        $jumlahKampanye = (int) DB::table('campaigns')->count();

        $jumlahDonatur = (int) DB::table('users')
            ->where('role', 'donatur')
            ->count();

        $totalPencairan = (int) DB::table('payout_transactions')
            ->where('status', 'success')
            ->sum('amount');

        $kampanyeTerbaru = Campaign::with(['operator:user_id,name', 'category:category_id,category_name'])
            ->withSum(['donations as dana_terkumpul' => fn ($q) => $q->where('status', 'paid')], 'amount')
            ->orderByDesc('created_at')
            ->limit(3)
            ->get();

        $donasiTerkini = DB::table('donations as d')
            ->join('campaigns as c', 'c.campaign_id', '=', 'd.campaign_id')
            ->leftJoin('categories as cat', 'cat.category_id', '=', 'c.category_id')
            ->where('d.status', 'paid')
            ->select(
                'd.donation_id',
                'd.donor_name',
                'd.is_anonymous',
                'd.amount',
                'd.created_at',
                'c.title as campaign_title',
                'cat.category_name'
            )
            ->orderByDesc('d.created_at')
            ->limit(4)
            ->get();

        $totalDays = max(1, (int) DB::table('donations')->where('status', 'paid')->selectRaw('COUNT(DISTINCT DATE(created_at)) as cnt')->value('cnt'));
        $totalMonths = max(1, (int) DB::table('donations')->where('status', 'paid')->selectRaw("COUNT(DISTINCT DATE_FORMAT(created_at, '%Y-%m')) as cnt")->value('cnt'));
        $rataRataHarian = (int) round($totalDanaTerkumpul / $totalDays);
        $rataRataBulanan = (int) round($totalDanaTerkumpul / $totalMonths);

        return view('dashboard', compact(
            'totalDanaTerkumpul',
            'jumlahKampanye',
            'jumlahDonatur',
            'totalPencairan',
            'kampanyeTerbaru',
            'donasiTerkini',
            'rataRataHarian',
            'rataRataBulanan'
        ));
    }

    /**
     * F012: Rekapitulasi Dana BENEVO.
     */
    public function rekapitulasiDana(Request $request): View
    {
        $selectedMonth = $request->query('month') ? (int) $request->query('month') : null;

        $totalMasuk = (int) DB::table('donations')
            ->where('status', 'paid')
            ->sum('amount');

        $totalKeluar = (int) DB::table('payout_transactions')
            ->where('status', 'success')
            ->sum('amount');

        $saldoBersih = max(0, $totalMasuk - $totalKeluar);

        $pemasukanBulan = (int) DB::table('donations')
            ->where('status', 'paid')
            ->when($selectedMonth, fn ($q) => $q->whereMonth('created_at', $selectedMonth))
            ->sum('amount');

        $pencairanBulan = (int) DB::table('payout_transactions')
            ->where('status', 'success')
            ->when($selectedMonth, fn ($q) => $q->whereMonth('created_at', $selectedMonth))
            ->sum('amount');

        $transaksi = DB::table('financial_records')
            ->when($selectedMonth, fn ($q) => $q->whereMonth('transaction_date', $selectedMonth))
            ->orderByDesc('transaction_date')
            ->limit(20)
            ->get();

        $pencairanDana = DB::table('payout_requests as pr')
            ->join('campaigns as c', 'c.campaign_id', '=', 'pr.campaign_id')
            ->select(
                'pr.id',
                'pr.amount',
                'pr.status',
                'pr.reason',
                'pr.created_at',
                'c.title as campaign_title'
            )
            ->when($selectedMonth, fn ($q) => $q->whereMonth('pr.created_at', $selectedMonth))
            ->orderByDesc('pr.created_at')
            ->get();

        return view('rekapitulasi-dana', compact(
            'totalMasuk',
            'totalKeluar',
            'saldoBersih',
            'pemasukanBulan',
            'pencairanBulan',
            'selectedMonth',
            'transaksi',
            'pencairanDana'
        ));
    }

    /**
     * F013: Daftar kampanye yang dilaporkan / ditinjau.
     */
    public function kampanyeDitinjau(): View
    {
        $laporan = DB::table('campaign_reports as cr')
            ->join('campaigns as c', 'c.campaign_id', '=', 'cr.campaign_id')
            ->leftJoin('users as u', 'u.user_id', '=', 'c.operator_id')
            ->leftJoin('users as rep', 'rep.user_id', '=', 'cr.user_id')
            ->select(
                'cr.id as report_id',
                'cr.reason',
                'cr.description as report_description',
                'cr.status as report_status',
                'cr.created_at as reported_at',
                'c.campaign_id',
                'c.title',
                'c.status as campaign_status',
                'u.name as operator_name',
                'rep.name as reporter_name'
            )
            ->orderByDesc('cr.created_at')
            ->get();

        return view('kampanye-ditinjau', compact('laporan'));
    }

    /**
     * F013: Detail peninjauan laporan kampanye.
     */
    public function detailPeninjauanKampanye(Request $request): View
    {
        $reportId = $request->query('id');

        $query = DB::table('campaign_reports as cr')
            ->join('campaigns as c', 'c.campaign_id', '=', 'cr.campaign_id')
            ->leftJoin('users as u', 'u.user_id', '=', 'c.operator_id')
            ->leftJoin('users as rep', 'rep.user_id', '=', 'cr.user_id')
            ->select(
                'cr.id as report_id',
                'cr.reason',
                'cr.description as report_description',
                'cr.status as report_status',
                'cr.created_at as reported_at',
                'c.campaign_id',
                'c.title',
                'c.description as campaign_description',
                'c.target_amount',
                'c.status as campaign_status',
                'u.user_id as operator_id',
                'u.name as operator_name',
                'rep.name as reporter_name'
            );

        $detail = $reportId
            ? $query->where('cr.id', $reportId)->first()
            : $query->orderByDesc('cr.created_at')->first();

        return view('detail-peninjauan-kampanye', compact('detail'));
    }

    /**
     * F013 (+ F015 auto-suspend >= 3 kampanye bermasalah): Bekukan kampanye melanggar.
     */
    public function bekukanKampanye(Request $request, int $id): RedirectResponse
    {
        $campaign = Campaign::find($id);
        if (!$campaign) {
            return back()->with('error', 'Kampanye tidak ditemukan.');
        }

        $reason = trim((string) $request->input('reason', 'Terbukti melanggar ketentuan BENEVO'));

        DB::transaction(function () use ($campaign, $reason) {
            $oldStatus = $campaign->status;
            $campaign->status = 'cancelled';
            $campaign->save();

            DB::table('campaign_status_logs')->insert([
                'campaign_id' => $campaign->campaign_id,
                'changed_by'  => auth()->id(),
                'old_status'  => $oldStatus,
                'new_status'  => 'cancelled',
                'reason'      => $reason,
                'changed_at'  => now(),
            ]);

            DB::table('campaign_reports')
                ->where('campaign_id', $campaign->campaign_id)
                ->update([
                    'status'     => 'resolved',
                    'checked_by' => auth()->id(),
                ]);

            // F015: Otomatis tangguhkan operator jika memiliki >= 3 kampanye bermasalah
            $problemCount = Campaign::where('operator_id', $campaign->operator_id)
                ->whereIn('status', ['cancelled', 'rejected'])
                ->count();

            if ($problemCount >= 3) {
                User::where('user_id', $campaign->operator_id)
                    ->where('role', 'operator')
                    ->update(['is_active' => false]);
            }
        });

        return redirect()
            ->route('kampanye-ditinjau')
            ->with('success', 'Kampanye berhasil dibekukan.');
    }

    /**
     * F014: Halaman peninjauan pengajuan pencairan dana dari Operator.
     */
    public function peninjauanPencairanDana(Request $request): View
    {
        $requestId = $request->query('id');

        $payoutRequests = DB::table('payout_requests as pr')
            ->join('campaigns as c', 'c.campaign_id', '=', 'pr.campaign_id')
            ->leftJoin('users as u', 'u.user_id', '=', 'pr.user_id')
            ->select(
                'pr.id',
                'pr.campaign_id',
                'pr.user_id',
                'pr.amount',
                'pr.reason',
                'pr.status',
                'pr.created_at',
                'c.title as campaign_title',
                'u.name as operator_name'
            )
            ->orderByDesc('pr.created_at')
            ->get();

        $selectedRequest = $requestId
            ? $payoutRequests->firstWhere('id', (int) $requestId)
            : $payoutRequests->first();

        return view('peninjauan-pencairan-dana', compact('payoutRequests', 'selectedRequest'));
    }

    /**
     * F014: Setujui & cairkan pengajuan dana Operator.
     */
    public function setujuiPencairan(Request $request, int $id): RedirectResponse
    {
        $payoutReq = DB::table('payout_requests')->where('id', $id)->first();
        if (!$payoutReq) {
            return back()->with('error', 'Pengajuan pencairan tidak ditemukan.');
        }

        $operator = User::find($payoutReq->user_id);

        DB::transaction(function () use ($payoutReq, $operator) {
            DB::table('payout_requests')
                ->where('id', $payoutReq->id)
                ->update([
                    'status'      => 'approved',
                    'approved_by' => auth()->id(),
                    'approved_at' => now(),
                ]);

            DB::table('payout_transactions')->insert([
                'campaign_id'             => $payoutReq->campaign_id,
                'created_by'              => auth()->id(),
                'provider'                => 'bank_transfer',
                'external_transaction_id' => 'PO-REQ-' . $payoutReq->id . '-' . time(),
                'recipient_name'          => $operator?->name ?? 'Operator Kampanye',
                'amount'                  => $payoutReq->amount,
                'description'             => $payoutReq->reason ?? 'Pencairan dana kampanye',
                'status'                  => 'success',
                'paid_at'                 => now(),
                'created_at'              => now(),
                'updated_at'              => now(),
            ]);
        });

        return redirect()
            ->route('peninjauan-pencairan-dana')
            ->with('success', 'Pengajuan pencairan dana berhasil disetujui.');
    }

    /**
     * F014: Tolak pengajuan pencairan dana Operator.
     */
    public function tolakPencairan(Request $request, int $id): RedirectResponse
    {
        $payoutReq = DB::table('payout_requests')->where('id', $id)->first();
        if (!$payoutReq) {
            return back()->with('error', 'Pengajuan pencairan tidak ditemukan.');
        }

        $reason = trim((string) $request->input('reason', 'Ditolak oleh Admin'));

        DB::table('payout_requests')
            ->where('id', $id)
            ->update([
                'status'      => 'rejected',
                'approved_by' => auth()->id(),
                'reason'      => $reason,
            ]);

        return redirect()
            ->route('peninjauan-pencairan-dana')
            ->with('success', 'Pengajuan pencairan dana ditolak.');
    }

    /**
     * F015: Kelola akun Operator (melihat, mengubah, menangguhkan).
     */
    public function kelolaAkunOperator(): View
    {
        $operators = User::where('role', 'operator')
            ->orderBy('user_id')
            ->get()
            ->map(function (User $op) {
                $op->total_campaigns = Campaign::where('operator_id', $op->user_id)->count();
                $op->problem_campaigns = Campaign::where('operator_id', $op->user_id)
                    ->whereIn('status', ['cancelled', 'rejected'])
                    ->count();
                return $op;
            });

        $totalOperator = $operators->count();
        $aktifCount = $operators->where('is_active', true)->count();
        $ditangguhkanCount = $operators->where('is_active', false)->count();
        $pendaftaranCount = User::where('role', 'donatur')
            ->whereNotNull('nik')
            ->count();
        $refundCount = Campaign::whereHas('operator', fn ($q) => $q->where('is_active', false))
            ->count();

        return view('kelola-akun-operator', compact(
            'operators',
            'totalOperator',
            'aktifCount',
            'ditangguhkanCount',
            'pendaftaranCount',
            'refundCount'
        ));
    }

    /**
     * Daftar pendaftaran calon Operator yang menunggu tinjauan Admin.
     */
    public function pendaftaranOperator(): View
    {
        $pendaftar = User::where('role', 'donatur')
            ->whereNotNull('nik')
            ->orderByDesc('created_at')
            ->get();

        return view('pendaftaran-operator', compact('pendaftar'));
    }

    /**
     * Detail pendaftaran calon Operator.
     */
    public function detailPendaftaranOperator(Request $request): View
    {
        $id = $request->query('id');
        $pendaftar = $id
            ? User::find($id)
            : User::where('role', 'donatur')->whereNotNull('nik')->orderByDesc('created_at')->first();

        return view('detail-pendaftaran-operator', compact('pendaftar'));
    }

    /**
     * Setujui pendaftaran calon Operator -> ubah role menjadi operator.
     */
    public function setujuiPendaftaranOperator(int $id): RedirectResponse
    {
        $user = User::find($id);
        if (!$user) {
            return back()->with('error', 'Data pendaftar tidak ditemukan.');
        }

        $user->role = 'operator';
        $user->is_active = true;
        $user->save();

        return redirect()
            ->route('pendaftaran-operator')
            ->with('success', 'Pendaftaran operator disetujui.');
    }

    /**
     * Tolak pendaftaran calon Operator.
     */
    public function tolakPendaftaranOperator(Request $request, int $id): RedirectResponse
    {
        $user = User::find($id);
        if (!$user) {
            return back()->with('error', 'Data pendaftar tidak ditemukan.');
        }

        $user->nik = null;
        $user->save();

        return redirect()
            ->route('pendaftaran-operator')
            ->with('success', 'Pendaftaran operator ditolak.');
    }

    /**
     * F015: Ubah data akun Operator.
     */
    public function updateOperator(Request $request, int $id): RedirectResponse
    {
        $operator = User::where('role', 'operator')->find($id);
        if (!$operator) {
            return back()->with('error', 'Akun operator tidak ditemukan.');
        }

        $validated = $request->validate([
            'name'  => ['required', 'string', 'max:100'],
            'email' => ['required', 'email', 'max:150', 'unique:users,email,' . $operator->user_id . ',user_id'],
            'phone' => ['nullable', 'string', 'max:20'],
        ]);

        $operator->update([
            'name'  => trim($validated['name']),
            'email' => strtolower(trim($validated['email'])),
            'phone' => isset($validated['phone']) && trim($validated['phone']) !== ''
                ? trim($validated['phone'])
                : null,
        ]);

        return redirect()
            ->route('kelola-akun-operator')
            ->with('success', 'Data akun operator berhasil diperbarui.');
    }

    /**
     * F015: Halaman konfirmasi penangguhan akun Operator.
     */
    public function tangguhkanOperatorView(Request $request): View
    {
        $operatorId = $request->query('id');
        $operator = $operatorId
            ? User::where('role', 'operator')->find($operatorId)
            : User::where('role', 'operator')->first();

        $problemCount = $operator
            ? Campaign::where('operator_id', $operator->user_id)
                ->whereIn('status', ['cancelled', 'rejected'])
                ->count()
            : 0;

        return view('tangguhkan-operator', compact('operator', 'problemCount'));
    }

    /**
     * F015: Tangguhkan akun Operator.
     */
    public function tangguhkanOperator(Request $request, int $id): RedirectResponse
    {
        $request->validate([
            'reason' => ['required', 'string', 'max:500'],
        ]);

        $operator = User::where('role', 'operator')->find($id);
        if (!$operator) {
            return back()->with('error', 'Akun operator tidak ditemukan.');
        }

        DB::transaction(function () use ($operator) {
            $operator->is_active = false;
            $operator->save();

            $campaigns = Campaign::where('operator_id', $operator->user_id)->get();
            foreach ($campaigns as $campaign) {
                $campaign->status = 'cancelled';
                $campaign->save();

                $donations = DB::table('donations')
                    ->where('campaign_id', $campaign->campaign_id)
                    ->where('status', 'paid')
                    ->whereNotNull('user_id')
                    ->get();

                foreach ($donations as $don) {
                    $wallet = DB::table('celengan_wallets')->where('user_id', $don->user_id)->first();
                    if (!$wallet) {
                        $walletId = DB::table('celengan_wallets')->insertGetId([
                            'user_id' => $don->user_id,
                            'balance' => $don->amount,
                            'created_at' => now(),
                            'updated_at' => now(),
                        ]);
                    } else {
                        $walletId = $wallet->id;
                        DB::table('celengan_wallets')->where('id', $walletId)->increment('balance', $don->amount, ['updated_at' => now()]);
                    }

                    DB::table('celengan_transactions')->insert([
                        'wallet_id' => $walletId,
                        'type' => 'refund',
                        'amount' => $don->amount,
                        'description' => 'Refund otomatis penangguhan operator: ' . $campaign->title,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }
            }
        });

        return redirect()
            ->route('operator-refund', ['id' => $operator->user_id])
            ->with('success', 'Akun operator ditangguhkan dan seluruh dana kampanye otomatis direfund ke celengan donatur.');
    }

    /**
     * F015: Aktifkan kembali akun Operator.
     */
    public function aktifkanOperator(int $id): RedirectResponse
    {
        $operator = User::where('role', 'operator')->find($id);
        if (!$operator) {
            return back()->with('error', 'Akun operator tidak ditemukan.');
        }

        $operator->is_active = true;
        $operator->save();

        return redirect()
            ->route('kelola-akun-operator')
            ->with('success', 'Akun operator berhasil diaktifkan kembali.');
    }

    /**
     * Manajemen Kampanye: ringkasan statistik & daftar kampanye.
     */
    public function manajemenKampanye(): View
    {
        $totalBerjalan = Campaign::where('status', 'active')->count();
        $totalDibekukan = Campaign::where('status', 'frozen')->count();
        $totalDitinjau = DB::table('campaign_reports')->where('status', 'pending')->count();
        $totalPengajuan = Campaign::where('status', 'pending')->count();

        $kampanye = Campaign::with(['operator:user_id,name', 'category:category_id,category_name'])
            ->withSum(['donations as dana_terkumpul' => fn ($q) => $q->where('status', 'paid')], 'amount')
            ->withCount(['donations as jumlah_donatur' => fn ($q) => $q->where('status', 'paid')])
            ->orderByDesc('created_at')
            ->paginate(10);

        return view('manajemen-kampanye', compact(
            'totalBerjalan',
            'totalDibekukan',
            'totalDitinjau',
            'totalPengajuan',
            'kampanye'
        ));
    }

    /**
     * Daftar pengajuan kampanye baru yang menunggu persetujuan.
     */
    public function pengajuanKampanye(): View
    {
        $pengajuan = Campaign::with(['operator:user_id,name', 'category:category_id,category_name'])
            ->where('status', 'pending')
            ->orderByDesc('created_at')
            ->paginate(10);

        return view('pengajuan-kampanye', compact('pengajuan'));
    }

    /**
     * F016: Setujui pengajuan kampanye baru.
     */
    public function setujuiPengajuanKampanye(int $id): RedirectResponse
    {
        $campaign = Campaign::where('status', 'pending')->find($id);
        if (!$campaign) {
            return back()->with('error', 'Pengajuan kampanye tidak ditemukan atau sudah diproses.');
        }

        $campaign->status = 'active';
        $campaign->save();

        return redirect()
            ->route('pengajuan-kampanye')
            ->with('success', 'Pengajuan kampanye berhasil disetujui.');
    }

    /**
     * F016: Tolak pengajuan kampanye baru.
     */
    public function tolakPengajuanKampanye(Request $request, int $id): RedirectResponse
    {
        $campaign = Campaign::where('status', 'pending')->find($id);
        if (!$campaign) {
            return back()->with('error', 'Pengajuan kampanye tidak ditemukan atau sudah diproses.');
        }

        $campaign->status = 'rejected';
        $campaign->save();

        return redirect()
            ->route('pengajuan-kampanye')
            ->with('success', 'Pengajuan kampanye berhasil ditolak.');
    }

    /**
     * Daftar refund dari operator yang ditangguhkan.
     */
    public function operatorRefund(): View
    {
        $suspendedOperators = User::where('role', 'operator')
            ->where('is_active', false)
            ->orderBy('user_id')
            ->get();

        $refundCampaigns = Campaign::with('operator:user_id,name')
            ->whereHas('operator', fn ($q) => $q->where('is_active', false))
            ->withSum(['donations as dana_terkumpul' => fn ($q) => $q->where('status', 'paid')], 'amount')
            ->orderByDesc('created_at')
            ->get();

        return view('operator-refund', compact('suspendedOperators', 'refundCampaigns'));
    }

    /**
     * Daftar donatur dan ringkasan donasi.
     */
    public function donatur(Request $request): View
    {
        $filter = $request->query('filter');
        $totalDonatur = User::where('role', 'donatur')->count();
        $anonymousCount = \Illuminate\Support\Facades\Schema::hasColumn('donations', 'is_anonymous')
            ? (int) DB::table('donations')->where('status', 'paid')->where('is_anonymous', true)->count()
            : 0;

        $donatur = User::where('role', 'donatur')
            ->when($filter === 'anonymous', function ($q) {
                $q->whereHas('donations', fn ($d) => $d->where('status', 'paid')->where('is_anonymous', true));
            })
            ->withCount(['donations as total_donasi' => fn ($q) => $q->where('status', 'paid')])
            ->withSum(['donations as total_nominal' => fn ($q) => $q->where('status', 'paid')], 'amount')
            ->orderByDesc('created_at')
            ->paginate(10);

        $celengan = DB::table('celengan_wallets as cw')
            ->join('users as u', 'u.user_id', '=', 'cw.user_id')
            ->leftJoin('celengan_transactions as ct', 'ct.wallet_id', '=', 'cw.id')
            ->select(
                'cw.id',
                'cw.user_id',
                'u.name as donor_name',
                'cw.balance',
                'cw.updated_at',
                DB::raw("COALESCE(SUM(CASE WHEN ct.type IN ('debit', 'use', 'used') THEN ct.amount ELSE 0 END), 0) as total_digunakan"),
                DB::raw("COALESCE(SUM(CASE WHEN ct.type IN ('refund', 'credit') THEN ct.amount ELSE 0 END), 0) as refund_masuk")
            )
            ->groupBy('cw.id', 'cw.user_id', 'u.name', 'cw.balance', 'cw.updated_at')
            ->orderByDesc('cw.updated_at')
            ->get();

        return view('donatur', compact('totalDonatur', 'anonymousCount', 'donatur', 'celengan'));
    }
}
