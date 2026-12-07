@extends('layouts.app')

@section('title', 'Detail Kampanye')

@push('styles')
<style>
    .dk-grid { display: grid; grid-template-columns: 1.2fr 1fr; gap: 22px; align-items: start; }
    .dk-card {
        background: #ffffff; border-radius: 20px; padding: 28px 32px;
        box-shadow: 0 4px 18px rgba(100, 60, 150, 0.08);
    }
    .dk-title { font-size: 1.5rem; font-weight: 800; color: #2d174e; margin-bottom: 16px; }
    .dk-label { font-size: 0.84rem; font-weight: 700; color: #5b3296; margin: 14px 0 6px; }
    .dk-portfolio-img { width: 100%; height: 210px; object-fit: cover; border-radius: 12px; background: #ede5fa; }
    .dk-judul { font-size: 1.1rem; font-weight: 800; color: #1f1b26; }
    .dk-pill-box {
        display: inline-flex; align-items: center; gap: 10px; background: #f3ecfc;
        padding: 8px 16px; border-radius: 10px; font-size: 0.9rem; font-weight: 700; color: #2d174e;
    }
    .dk-desc-box {
        background: #f8f5fc; border: 1px solid #e9e2f5; padding: 14px 16px; border-radius: 12px;
        font-size: 0.86rem; line-height: 1.6; color: #1f1b26; white-space: pre-line;
    }
    .dk-date-row { display: flex; gap: 16px; }
    .dk-date-col { flex: 1; }
    .dk-date-sub { font-size: 0.74rem; font-weight: 700; color: #2d174e; margin-bottom: 4px; }
    .dk-date-box {
        background: #f3ecfc; padding: 9px 14px; border-radius: 10px;
        font-size: 0.85rem; font-weight: 600; color: #1f1b26;
    }
    .dk-actions { display: flex; flex-direction: column; gap: 10px; margin-top: 22px; }
    .dk-btn-cairkan {
        display: block; text-align: center; text-decoration: none; padding: 12px;
        border-radius: 10px; background: #64409b; color: #ffffff; font-weight: 700; font-size: 0.95rem;
    }
    .dk-btn-cairkan:hover { background: #503180; }
    .dk-btn-edit {
        display: block; text-align: center; text-decoration: none; padding: 12px;
        border-radius: 10px; background: #ede5fa; color: #2d174e; font-weight: 700; font-size: 0.95rem;
    }
    .dk-btn-tutup {
        display: block; text-align: center; text-decoration: none; padding: 12px;
        border-radius: 10px; border: 1.5px solid #d8c9f0; background: #ffffff; color: #2d174e; font-weight: 700; font-size: 0.95rem;
    }
    .dk-stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 16px; }
    .dk-stat-box { background: #f8f5fc; border: 1px solid #e9e2f5; border-radius: 12px; padding: 14px; }
    .dk-stat-lbl { font-size: 0.76rem; font-weight: 700; color: #6e727e; margin-bottom: 4px; }
    .dk-stat-val { font-size: 1.05rem; font-weight: 800; color: #2d174e; }
    .dk-log-item { padding: 10px 0; border-bottom: 1px solid #f0e8fc; font-size: 0.82rem; }
    .dk-log-item:last-child { border-bottom: none; }
    @media (max-width: 960px) { .dk-grid { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <div class="dk-grid">
        <div class="dk-card">
            <h1 class="dk-title">Detail Kampanye</h1>

            @if($campaign->cover_image_url)
                <div class="dk-label">Portofolio</div>
                <img src="{{ $campaign->cover_image_url }}" alt="{{ $campaign->title }}" class="dk-portfolio-img">
            @endif

            <div class="dk-label">Judul</div>
            <div class="dk-judul">{{ $campaign->title }}</div>

            <div class="dk-label">Kategori &amp; Status</div>
            <div style="display:flex; gap:10px; flex-wrap:wrap;">
                <span class="dk-pill-box">{{ $campaign->category?->category_name ?? '-' }}</span>
                <span class="dk-pill-box">Status: {{ ucfirst($campaign->status) }}</span>
            </div>

            <div class="dk-label">Deskripsi</div>
            <div class="dk-desc-box">{{ $campaign->description }}</div>

            <div class="dk-label">Jumlah Target Donasi</div>
            <div class="dk-pill-box">Rp {{ number_format((float) $campaign->target_amount, 0, ',', '.') }}</div>

            <div class="dk-label">Tanggal Penggalangan Dana</div>
            <div class="dk-date-row">
                <div class="dk-date-col">
                    <div class="dk-date-sub">Mulai</div>
                    <div class="dk-date-box">{{ $campaign->start_date?->format('d/m/Y') }}</div>
                </div>
                <div class="dk-date-col">
                    <div class="dk-date-sub">Berakhir</div>
                    <div class="dk-date-box">{{ $campaign->end_date ? $campaign->end_date->format('d/m/Y') : 'Tidak dibatasi' }}</div>
                </div>
            </div>

            <div class="dk-actions">
                @if($availableBalance > 0)
                    <a href="{{ route('operator.pencairan.create', $campaign->campaign_id) }}" class="dk-btn-cairkan">Ajukan Pencairan Dana</a>
                @endif
                <a href="{{ route('operator.kampanye.edit', $campaign->campaign_id) }}" class="dk-btn-edit">Ubah Kampanye</a>
                <a href="{{ route('operator.manajemen-kampanye') }}" class="dk-btn-tutup">Kembali ke Daftar</a>
            </div>
        </div>

        <div class="dk-card">
            <h2 class="dk-title" style="font-size:1.2rem;">Ringkasan Dana &amp; Riwayat</h2>

            <div class="dk-stat-grid">
                <div class="dk-stat-box">
                    <div class="dk-stat-lbl">Dana Terkumpul (Paid)</div>
                    <div class="dk-stat-val">Rp {{ number_format($collectedAmount, 0, ',', '.') }}</div>
                </div>
                <div class="dk-stat-box">
                    <div class="dk-stat-lbl">Dana Tersedia</div>
                    <div class="dk-stat-val" style="color:#5b3296;">Rp {{ number_format($availableBalance, 0, ',', '.') }}</div>
                </div>
                <div class="dk-stat-box">
                    <div class="dk-stat-lbl">Sudah Dicairkan</div>
                    <div class="dk-stat-val">Rp {{ number_format($disbursedAmount, 0, ',', '.') }}</div>
                </div>
                <div class="dk-stat-box">
                    <div class="dk-stat-lbl">Jumlah Donatur (Paid)</div>
                    <div class="dk-stat-val">{{ $donorCount }}</div>
                </div>
            </div>

            <div class="dk-label">Riwayat Status Kampanye</div>
            @forelse($campaign->statusLogs as $log)
                <div class="dk-log-item">
                    <strong>{{ $log->old_status ?? 'baru' }} &rarr; {{ $log->new_status }}</strong>
                    <div style="color:#6e727e;">{{ $log->reason ?? '-' }} &bull; {{ $log->changed_at?->format('d M Y H:i') }}</div>
                </div>
            @empty
                <p style="font-size:0.84rem; color:#6e727e;">Belum ada riwayat perubahan status.</p>
            @endforelse

            <div class="dk-label" style="margin-top: 20px;">Riwayat Pengajuan Pencairan</div>
            @forelse($campaign->payoutTransactions as $payout)
                <div class="dk-log-item">
                    <a href="{{ route('operator.status-pencairan.show', $payout->payout_id) }}" style="font-weight:700; color:#2d174e;">
                        {{ $payout->external_transaction_id ?? ('PD-' . $payout->payout_id) }}
                    </a>
                    — Rp {{ number_format((float) $payout->amount, 0, ',', '.') }}
                    ({{ strtoupper($payout->status) }})
                </div>
            @empty
                <p style="font-size:0.84rem; color:#6e727e;">Belum ada pengajuan pencairan untuk kampanye ini.</p>
            @endforelse
        </div>
    </div>
@endsection
