@extends('layouts.app')

@section('title', 'Status Pengajuan Pencairan')

@push('styles')
<style>
    .spd-title { font-size: 1.55rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .spd-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 18px; margin-bottom: 20px; }
    .spd-stat-box { background: #ffffff; border-radius: 16px; padding: 20px 24px; box-shadow: 0 2px 12px rgba(100,60,150,0.06); }
    .spd-stat-lbl { font-size: 0.84rem; font-weight: 700; color: #2d174e; margin-bottom: 6px; }
    .spd-stat-val { font-size: 1.45rem; font-weight: 800; color: #1f1b26; }
    .spd-card { background: #ffffff; border-radius: 20px; padding: 28px; box-shadow: 0 4px 20px rgba(100,60,150,0.08); }
    .spd-head { display: flex; align-items: center; gap: 14px; margin-bottom: 18px; flex-wrap: wrap; }
    .spd-card-title { font-size: 1.3rem; font-weight: 800; color: #2d174e; }
    .spd-badge { padding: 5px 14px; border-radius: 999px; font-size: 0.8rem; font-weight: 700; }
    .spd-badge.pending { background: #fef08a; color: #854d0e; }
    .spd-badge.processing { background: #bae6fd; color: #075985; }
    .spd-badge.success { background: #bbf7d0; color: #166534; }
    .spd-badge.failed, .spd-badge.cancelled { background: #fecaca; color: #991b1b; }
    .spd-table { width: 100%; border-collapse: collapse; margin-bottom: 22px; }
    .spd-table th { background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800; padding: 12px 14px; text-align: left; }
    .spd-table td { padding: 14px; font-size: 0.86rem; font-weight: 600; color: #1f1b26; border-bottom: 1px solid #f0e8fc; }
    .spd-reject-box {
        background: #fef2f2; border: 1px solid #fecaca; border-radius: 12px; padding: 14px 18px;
        color: #991b1b; font-size: 0.88rem; margin-bottom: 16px;
    }
    .spd-actions { display: flex; gap: 12px; flex-wrap: wrap; margin-top: 18px; }
    .spd-btn { padding: 10px 20px; border-radius: 10px; font-weight: 700; font-size: 0.86rem; text-decoration: none; background: #64409b; color: #fff; }
    .spd-btn-outline { padding: 10px 20px; border-radius: 10px; font-weight: 700; font-size: 0.86rem; text-decoration: none; border: 1.5px solid #d8c9f0; background: #fff; color: #2d174e; }
</style>
@endpush

@section('content')
    <h1 class="spd-title">Kampanye: {{ $payout->campaign->title }}</h1>

    <div class="spd-stats">
        <div class="spd-stat-box">
            <div class="spd-stat-lbl">Total Terkumpul (Paid)</div>
            <div class="spd-stat-val">Rp {{ number_format($collected, 0, ',', '.') }}</div>
        </div>
        <div class="spd-stat-box">
            <div class="spd-stat-lbl">Dana Tersedia</div>
            <div class="spd-stat-val" style="color:#5b3296;">Rp {{ number_format($available, 0, ',', '.') }}</div>
        </div>
        <div class="spd-stat-box">
            <div class="spd-stat-lbl" style="color:#ca8a04;">Pencairan Dalam Proses</div>
            <div class="spd-stat-val" style="color:#eab308;">Rp {{ number_format($inProcess, 0, ',', '.') }}</div>
        </div>
    </div>

    <div class="spd-card">
        <div class="spd-head">
            <h2 class="spd-card-title">Status Pengajuan Pencairan</h2>
            <span class="spd-badge {{ $payout->status }}">
                @switch($payout->status)
                    @case('pending') Menunggu Verifikasi Admin @break
                    @case('processing') Sedang Diproses @break
                    @case('success') Dicairkan @break
                    @case('failed') Ditolak / Gagal @break
                    @case('cancelled') Dibatalkan @break
                    @default {{ ucfirst($payout->status) }}
                @endswitch
            </span>
        </div>

        @if(in_array($payout->status, ['failed', 'cancelled'], true))
            <div class="spd-reject-box">
                <strong>Alasan Penolakan / Pembatalan:</strong>
                {{ $rejectionReason ?? 'Pengajuan tidak disetujui atau dibatalkan oleh Admin.' }}
            </div>
        @endif

        <table class="spd-table">
            <thead>
                <tr>
                    <th>ID Pengajuan</th>
                    <th>Diajukan</th>
                    <th>Jumlah</th>
                    <th>Rekening / Provider Tujuan</th>
                    <th>Tanggal Dicairkan</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>{{ $payout->external_transaction_id ?? ('PD-' . $payout->payout_id) }}</td>
                    <td>{{ $payout->created_at?->format('d/m/Y H:i') }}</td>
                    <td>Rp {{ number_format((float) $payout->amount, 0, ',', '.') }}</td>
                    <td>{{ $payout->provider }} — {{ $payout->recipient_name }}</td>
                    <td>{{ $payout->paid_at ? $payout->paid_at->format('d/m/Y H:i') : '-' }}</td>
                </tr>
            </tbody>
        </table>

        <div style="margin-bottom: 10px;">
            <div style="font-size:0.78rem; font-weight:700; color:#6e727e; margin-bottom:4px;">Tujuan Penggunaan &amp; Keterangan</div>
            <div style="font-size:0.92rem; font-weight:700; color:#2d174e;">{{ $payout->description ?? '-' }}</div>
        </div>

        <div class="spd-actions">
            <a href="{{ route('operator.status-pencairan') }}" class="spd-btn-outline">Semua Riwayat Pencairan</a>
            <a href="{{ route('operator.detail-kampanye', $payout->campaign->campaign_id) }}" class="spd-btn-outline">Detail Kampanye</a>
            @if($payout->status === 'success')
                <a href="{{ route('operator.catatan-pengeluaran-donasi') }}" class="spd-btn">Catat / Lihat Pengeluaran Donasi</a>
            @endif
        </div>
    </div>
@endsection
