@extends('layouts.app')

@section('title', 'Detail Transaksi Donasi')

@push('styles')
<style>
    .td-title { font-size: 1.6rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .td-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 22px; align-items: start; }
    .td-card { background: #fff; border-radius: 18px; padding: 24px; box-shadow: 0 2px 14px rgba(100,60,150,0.06); }
    .td-row { padding: 10px 0; border-bottom: 1px solid #f0e8fc; font-size: 0.88rem; }
    .td-row:last-child { border-bottom: none; }
    .td-lbl { font-size: 0.78rem; font-weight: 700; color: #6e727e; margin-bottom: 3px; }
    .td-select { padding: 10px 13px; border-radius: 10px; border: 1px solid #d8c9f0; background: #f8f5fc; font-family: inherit; width: 100%; }
    .td-btn { padding: 10px 18px; border-radius: 10px; border: none; background: #64409b; color: #fff; font-weight: 700; cursor: pointer; font-family: inherit; }
    .td-btn-outline { padding: 10px 18px; border-radius: 10px; border: 1.5px solid #d8c9f0; background: #fff; color: #2d174e; font-weight: 700; text-decoration: none; }
    @media (max-width: 860px) { .td-grid { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom:18px;">
        <h1 class="td-title" style="margin-bottom:0;">Detail Transaksi #{{ $donation->donation_id }}</h1>
        <a href="{{ route('operator.transaksi.index') }}" class="td-btn-outline">&larr; Kembali ke Daftar Transaksi</a>
    </div>

    <div class="td-grid">
        <div class="td-card">
            <h2 style="font-size:1.08rem; font-weight:800; color:#2d174e; margin-bottom:12px;">Informasi Donasi</h2>
            <div class="td-row">
                <div class="td-lbl">Kode Transaksi</div>
                <strong>{{ $donation->latestPaymentTransaction?->provider_transaction_id ?? ('#BNV-' . $donation->donation_id) }}</strong>
            </div>
            <div class="td-row">
                <div class="td-lbl">Kampanye</div>
                <strong>{{ $donation->campaign->title }}</strong>
            </div>
            <div class="td-row">
                <div class="td-lbl">Donatur</div>
                <strong>{{ $donation->is_anonymous ? 'Orang Baik (Anonim)' : $donation->donor_name }}</strong>
                @if(!$donation->is_anonymous && $donation->donor_email)
                    <div style="font-size:0.8rem; color:#6e727e;">{{ $donation->donor_email }}</div>
                @endif
            </div>
            <div class="td-row">
                <div class="td-lbl">Nominal Donasi</div>
                <strong style="color:#5b3296; font-size:1.15rem;">Rp {{ number_format((float) $donation->amount, 0, ',', '.') }}</strong>
            </div>
            <div class="td-row">
                <div class="td-lbl">Status Donasi</div>
                <strong>{{ strtoupper($donation->status) }}</strong>
            </div>
            <div class="td-row">
                <div class="td-lbl">Pesan Donatur</div>
                <div>{{ $donation->donor_message ?? '-' }}</div>
            </div>
        </div>

        <div class="td-card">
            <h2 style="font-size:1.08rem; font-weight:800; color:#2d174e; margin-bottom:12px;">Pembayaran &amp; Pengelolaan Status</h2>

            @foreach($donation->paymentTransactions as $pay)
                <div class="td-row">
                    <div class="td-lbl">Payment #{{ $pay->payment_id }} ({{ $pay->provider }})</div>
                    <div>Metode: <strong>{{ $pay->payment_method }}</strong> &bull; Status: <strong>{{ strtoupper($pay->status) }}</strong></div>
                    <div style="font-size:0.78rem; color:#6e727e;">Dibayar: {{ $pay->paid_at ? $pay->paid_at->format('d M Y H:i') : '-' }}</div>
                </div>
            @endforeach

            @if($financialRecords->isNotEmpty())
                <div class="td-row">
                    <div class="td-lbl">Pencatatan Buku Keuangan (`financial_records`)</div>
                    @foreach($financialRecords as $fr)
                        <div>[{{ strtoupper($fr->transaction_type) }}] Rp {{ number_format((float) $fr->amount, 0, ',', '.') }} — {{ $fr->description }}</div>
                    @endforeach
                </div>
            @endif

            @if($donation->status === 'pending')
                <form action="{{ route('operator.transaksi.update-status', $donation->donation_id) }}" method="POST" style="margin-top:16px;">
                    @csrf
                    @method('PATCH')
                    <label for="status" class="td-lbl" style="display:block;">Perbarui Status Transaksi Pending</label>
                    <select name="status" id="status" class="td-select" style="margin-bottom:12px;" required>
                        <option value="paid">Konfirmasi Berhasil (Paid / Income)</option>
                        <option value="failed">Tandai Gagal (Failed)</option>
                        <option value="cancelled">Batalkan (Cancelled)</option>
                    </select>
                    <button type="submit" class="td-btn">Perbarui Status</button>
                </form>
            @else
                <p style="margin-top:14px; font-size:0.84rem; color:#6e727e;">
                    Transaksi berstatus <strong>{{ strtoupper($donation->status) }}</strong> bersifat final dan tidak dapat diubah lagi oleh Operator.
                </p>
            @endif
        </div>
    </div>
@endsection
