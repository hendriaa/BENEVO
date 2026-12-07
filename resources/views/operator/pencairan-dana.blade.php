@extends('layouts.app')

@section('title', 'Pencairan Dana')

@push('styles')
<style>
    .pd-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .pd-card {
        background: #ffffff; border-radius: 20px; padding: 28px 32px; max-width: 780px;
        box-shadow: 0 4px 18px rgba(100, 60, 150, 0.08);
    }
    .pd-card-heading { font-size: 1.05rem; font-weight: 800; color: #2d174e; margin-bottom: 14px; }
    .pd-label { display: block; font-size: 0.84rem; font-weight: 700; color: #2d174e; margin-bottom: 6px; margin-top: 14px; }
    .pd-input, .pd-select, .pd-textarea {
        width: 100%; padding: 11px 14px; border-radius: 10px; border: 1px solid #e9e2f5;
        background: #f5f2fa; font-family: inherit; font-size: 0.86rem; color: #1f1b26; outline: none;
    }
    .pd-textarea { min-height: 100px; resize: vertical; }
    .pd-balance-banner {
        background: #f3ecfc; border: 1px solid #d8c9f0; border-radius: 12px;
        padding: 12px 16px; margin-top: 10px; display: flex; justify-content: space-between; align-items: center;
    }
    .pd-row { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
    .pd-check-row { display: flex; align-items: center; gap: 10px; margin: 18px 0 22px; font-size: 0.84rem; font-weight: 600; color: #2d174e; cursor: pointer; }
    .pd-check-row input { width: 16px; height: 16px; accent-color: #64409b; }
    .pd-actions { display: flex; justify-content: flex-end; gap: 12px; }
    .pd-btn-batal {
        padding: 10px 26px; border-radius: 10px; border: 1.5px solid #d8c9f0;
        background: #ffffff; color: #2d174e; font-weight: 700; text-decoration: none; font-size: 0.88rem;
    }
    .pd-btn-submit {
        padding: 10px 26px; border-radius: 10px; border: none;
        background: #64409b; color: #ffffff; font-weight: 700; font-size: 0.88rem; cursor: pointer; font-family: inherit;
    }
    @media (max-width: 700px) { .pd-row { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom:18px;">
        <h1 class="pd-title" style="margin-bottom:0;">Pencairan Dana</h1>
        <a href="{{ route('operator.status-pencairan') }}" class="pd-btn-batal">Lihat Riwayat &amp; Status Pengajuan</a>
    </div>

    <div class="pd-card">
        <div class="pd-card-heading">Formulir Pengajuan Pencairan Dana</div>

        @if($campaignsData->isEmpty())
            <p style="font-size:0.9rem; color:#6e727e;">
                Belum ada kampanye aktif atau selesai milik Anda yang dapat diajukan pencairannya.
            </p>
        @else
            <form action="{{ route('operator.pencairan.store') }}" method="POST">
                @csrf
                <input type="hidden" name="idempotency_token" value="{{ old('idempotency_token', $idempotencyToken) }}">

                <label for="campaign_id" class="pd-label">Kampanye</label>
                <select name="campaign_id" id="campaign_id" class="pd-select" required onchange="updateCampaignBalance()">
                    @foreach($campaignsData as $item)
                        @php $c = $item['campaign']; @endphp
                        <option value="{{ $c->campaign_id }}"
                                data-available="{{ (int) $item['available'] }}"
                                data-collected="{{ (int) $item['collected'] }}"
                                {{ (string) old('campaign_id', $selectedCampaignId) === (string) $c->campaign_id ? 'selected' : '' }}>
                            {{ $c->title }} (Tersedia: Rp {{ number_format($item['available'], 0, ',', '.') }})
                        </option>
                    @endforeach
                </select>

                <div class="pd-balance-banner">
                    <div>
                        <div style="font-size:0.78rem; color:#6e727e; font-weight:600;">Dana Tersedia untuk Dicairkan</div>
                        <div id="availableBalanceDisplay" style="font-size:1.25rem; font-weight:800; color:#5b3296;">Rp 0</div>
                    </div>
                    <div style="text-align:right;">
                        <div style="font-size:0.78rem; color:#6e727e; font-weight:600;">Total Donasi Terkumpul (Paid)</div>
                        <div id="collectedBalanceDisplay" style="font-size:1rem; font-weight:700; color:#2d174e;">Rp 0</div>
                    </div>
                </div>

                <label for="amount" class="pd-label">Nominal Pengajuan Pencairan (Rp)</label>
                <input type="number" id="amount" name="amount" value="{{ old('amount') }}" min="10000" step="1000" class="pd-input" required placeholder="Minimal Rp 10.000 dan tidak melebihi dana tersedia">

                <div class="pd-row">
                    <div>
                        <label for="provider" class="pd-label">Bank / Metode Tujuan</label>
                        <select id="provider" name="provider" class="pd-select" required>
                            @foreach(['Bank BCA', 'Bank Mandiri', 'Bank BNI', 'Bank BRI', 'Bank Syariah Indonesia', 'QRIS', 'GoPay', 'DANA', 'OVO'] as $prov)
                                <option value="{{ $prov }}" {{ old('provider') === $prov ? 'selected' : '' }}>{{ $prov }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div>
                        <label for="account_number" class="pd-label">Nomor Rekening / E-Wallet</label>
                        <input type="text" id="account_number" name="account_number" value="{{ old('account_number') }}" class="pd-input" required placeholder="Contoh: 701234567890">
                    </div>
                </div>

                <label for="recipient_name" class="pd-label">Nama Pemilik Rekening / Penerima</label>
                <input type="text" id="recipient_name" name="recipient_name" value="{{ old('recipient_name', $operator->name) }}" class="pd-input" required>

                <label for="purpose" class="pd-label">Tujuan Penggunaan &amp; Keterangan Pencairan</label>
                <textarea id="purpose" name="purpose" class="pd-textarea" required placeholder="Tuliskan rincian kebutuhan penggunaan dana untuk kampanye...">{{ old('purpose') }}</textarea>

                <label class="pd-check-row">
                    <input type="checkbox" name="agree_terms" value="1" {{ old('agree_terms') ? 'checked' : '' }} required>
                    <span>Saya menyatakan dana digunakan sesuai tujuan kampanye, pengajuan akan diproses oleh Admin, dan realisasinya dicatat di Catatan Pengeluaran Donasi.</span>
                </label>

                <div class="pd-actions">
                    <a href="{{ route('operator.manajemen-kampanye') }}" class="pd-btn-batal">Batal</a>
                    <button type="submit" class="pd-btn-submit">Ajukan Pencairan</button>
                </div>
            </form>
        @endif
    </div>
@endsection

@push('scripts')
<script>
    function updateCampaignBalance() {
        const sel = document.getElementById('campaign_id');
        if (!sel || !sel.options.length) return;
        const opt = sel.options[sel.selectedIndex];
        const available = Number(opt.dataset.available || 0);
        const collected = Number(opt.dataset.collected || 0);
        document.getElementById('availableBalanceDisplay').textContent = 'Rp ' + available.toLocaleString('id-ID');
        document.getElementById('collectedBalanceDisplay').textContent = 'Rp ' + collected.toLocaleString('id-ID');
    }
    document.addEventListener('DOMContentLoaded', updateCampaignBalance);
</script>
@endpush
