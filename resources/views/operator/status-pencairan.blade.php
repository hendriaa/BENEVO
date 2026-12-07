@extends('layouts.app')

@section('title', 'Riwayat & Status Pencairan Dana')

@push('styles')
<style>
    .sp-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .sp-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 16px; margin-bottom: 18px; }
    .sp-stat-card { background: #fff; border-radius: 16px; padding: 18px 22px; box-shadow: 0 2px 12px rgba(100,60,150,0.06); }
    .sp-stat-lbl { font-size: 0.82rem; font-weight: 700; color: #5b4876; margin-bottom: 6px; }
    .sp-stat-val { font-size: 1.4rem; font-weight: 800; color: #1f1b26; }
    .sp-filter { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 18px; align-items: center; }
    .sp-select { padding: 8px 16px; border-radius: 999px; border: 1px solid #d8c9f0; background: #fff; font-family: inherit; font-size: 0.84rem; font-weight: 600; color: #2d174e; }
    .sp-btn { padding: 8px 18px; border-radius: 999px; border: none; background: #64409b; color: #fff; font-weight: 700; font-size: 0.84rem; cursor: pointer; text-decoration: none; }
    .sp-card { background: #fff; border-radius: 18px; padding: 24px; box-shadow: 0 2px 14px rgba(100,60,150,0.06); overflow-x: auto; }
    .sp-table { width: 100%; border-collapse: collapse; }
    .sp-table th { background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800; padding: 12px 14px; text-align: left; }
    .sp-table td { padding: 12px 14px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; vertical-align: middle; }
    .sp-badge { display: inline-flex; padding: 4px 12px; border-radius: 999px; font-size: 0.75rem; font-weight: 700; }
    .sp-badge.pending { background: #fef08a; color: #854d0e; }
    .sp-badge.processing { background: #bae6fd; color: #075985; }
    .sp-badge.success { background: #bbf7d0; color: #166534; }
    .sp-badge.failed, .sp-badge.cancelled { background: #fecaca; color: #991b1b; }
</style>
@endpush

@section('content')
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom:18px;">
        <h1 class="sp-title" style="margin-bottom:0;">Riwayat Pengajuan Pencairan Dana</h1>
        <a href="{{ route('operator.pencairan-dana') }}" class="sp-btn">+ Ajukan Pencairan</a>
    </div>

    <div class="sp-stats">
        <div class="sp-stat-card">
            <div class="sp-stat-lbl">Dana Tersedia Saat Ini</div>
            <div class="sp-stat-val" style="color:#5b3296;">Rp {{ number_format($summary['dana_tersedia'], 0, ',', '.') }}</div>
        </div>
        <div class="sp-stat-card">
            <div class="sp-stat-lbl">Pencairan Dalam Proses</div>
            <div class="sp-stat-val" style="color:#ca8a04;">Rp {{ number_format($summary['total_pencairan_proses'], 0, ',', '.') }}</div>
        </div>
        <div class="sp-stat-card">
            <div class="sp-stat-lbl">Total Pencairan Sukses</div>
            <div class="sp-stat-val">Rp {{ number_format($summary['total_pencairan'], 0, ',', '.') }}</div>
        </div>
    </div>

    <form method="GET" action="{{ route('operator.status-pencairan') }}" class="sp-filter">
        <select name="campaign_id" class="sp-select">
            <option value="">Semua Kampanye</option>
            @foreach($campaigns as $c)
                <option value="{{ $c->campaign_id }}" {{ (string) request('campaign_id') === (string) $c->campaign_id ? 'selected' : '' }}>{{ $c->title }}</option>
            @endforeach
        </select>
        <select name="status" class="sp-select">
            <option value="">Semua Status</option>
            <option value="pending" {{ request('status') === 'pending' ? 'selected' : '' }}>Menunggu (Pending)</option>
            <option value="processing" {{ request('status') === 'processing' ? 'selected' : '' }}>Diproses (Processing)</option>
            <option value="success" {{ request('status') === 'success' ? 'selected' : '' }}>Dicairkan (Success)</option>
            <option value="failed" {{ request('status') === 'failed' ? 'selected' : '' }}>Ditolak / Gagal</option>
            <option value="cancelled" {{ request('status') === 'cancelled' ? 'selected' : '' }}>Dibatalkan</option>
        </select>
        <button type="submit" class="sp-btn">Filter</button>
    </form>

    <div class="sp-card">
        <table class="sp-table">
            <thead>
                <tr>
                    <th>ID Pengajuan</th>
                    <th>Tanggal</th>
                    <th>Kampanye</th>
                    <th>Tujuan / Rekening</th>
                    <th>Nominal</th>
                    <th>Status &amp; Keterangan</th>
                    <th>Detail</th>
                </tr>
            </thead>
            <tbody>
                @forelse($payouts as $p)
                    @php
                        $reason = $rejectionReasons[$p->payout_id] ?? null;
                    @endphp
                    <tr>
                        <td><strong>{{ $p->external_transaction_id ?? ('PD-' . $p->payout_id) }}</strong></td>
                        <td>{{ $p->created_at?->format('d/m/Y H:i') }}</td>
                        <td>{{ $p->campaign?->title ?? '-' }}</td>
                        <td>
                            <div>{{ $p->provider }} — {{ $p->recipient_name }}</div>
                            <div style="font-size:0.76rem; color:#6e727e;">{{ $p->description }}</div>
                        </td>
                        <td><strong>Rp {{ number_format((float) $p->amount, 0, ',', '.') }}</strong></td>
                        <td>
                            <span class="sp-badge {{ $p->status }}">{{ ucfirst($p->status) }}</span>
                            @if(in_array($p->status, ['failed', 'cancelled'], true) && $reason)
                                <div style="font-size:0.76rem; color:#991b1b; margin-top:4px;">Alasan: {{ $reason }}</div>
                            @endif
                        </td>
                        <td>
                            <a href="{{ route('operator.status-pencairan.show', $p->payout_id) }}" style="color:#5b3296; font-weight:700; text-decoration:underline;">Lihat</a>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="7" style="text-align:center; color:#6e727e; padding: 24px;">Belum ada riwayat pengajuan pencairan dana.</td>
                    </tr>
                @endforelse
            </tbody>
        </table>

        <div style="margin-top:16px;">
            {{ $payouts->links() }}
        </div>
    </div>
@endsection
