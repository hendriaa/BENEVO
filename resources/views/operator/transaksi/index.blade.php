@extends('layouts.app')

@section('title', 'Kelola Transaksi Donasi')

@push('styles')
<style>
    .trx-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .trx-filter { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 18px; align-items: center; }
    .trx-input, .trx-select {
        padding: 8px 14px; border-radius: 999px; border: 1px solid #d8c9f0; background: #fff;
        font-family: inherit; font-size: 0.84rem; font-weight: 600; color: #2d174e;
    }
    .trx-btn { padding: 8px 18px; border-radius: 999px; border: none; background: #64409b; color: #fff; font-weight: 700; font-size: 0.84rem; cursor: pointer; }
    .trx-card { background: #fff; border-radius: 18px; padding: 24px; box-shadow: 0 2px 14px rgba(100,60,150,0.06); overflow-x: auto; }
    .trx-table { width: 100%; border-collapse: collapse; }
    .trx-table th { background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800; padding: 12px 14px; text-align: left; }
    .trx-table td { padding: 12px 14px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; vertical-align: middle; }
    .trx-badge { display: inline-flex; padding: 4px 12px; border-radius: 999px; font-size: 0.75rem; font-weight: 700; }
    .trx-badge.paid { background: #bbf7d0; color: #166534; }
    .trx-badge.pending { background: #fef08a; color: #854d0e; }
    .trx-badge.failed, .trx-badge.cancelled, .trx-badge.refunded { background: #fecaca; color: #991b1b; }
</style>
@endpush

@section('content')
    <h1 class="trx-title">Pengelolaan Transaksi Donasi</h1>

    <form method="GET" action="{{ route('operator.transaksi.index') }}" class="trx-filter">
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Cari kode transaksi, donatur, kampanye..." class="trx-input" style="min-width:240px;">
        <select name="campaign_id" class="trx-select">
            <option value="">Semua Kampanye</option>
            @foreach($campaigns as $c)
                <option value="{{ $c->campaign_id }}" {{ (string) request('campaign_id') === (string) $c->campaign_id ? 'selected' : '' }}>{{ $c->title }}</option>
            @endforeach
        </select>
        <select name="status" class="trx-select">
            <option value="">Semua Status</option>
            @foreach(['pending', 'paid', 'failed', 'cancelled', 'refunded'] as $st)
                <option value="{{ $st }}" {{ request('status') === $st ? 'selected' : '' }}>{{ ucfirst($st) }}</option>
            @endforeach
        </select>
        <select name="payment_method" class="trx-select">
            <option value="">Semua Metode</option>
            @foreach($paymentMethods as $m)
                <option value="{{ $m }}" {{ request('payment_method') === $m ? 'selected' : '' }}>{{ $m }}</option>
            @endforeach
        </select>
        <input type="date" name="start_date" value="{{ request('start_date') }}" class="trx-input" aria-label="Dari tanggal">
        <input type="date" name="end_date" value="{{ request('end_date') }}" class="trx-input" aria-label="Sampai tanggal">
        <button type="submit" class="trx-btn">Cari / Filter</button>
    </form>

    <div class="trx-card">
        <table class="trx-table">
            <thead>
                <tr>
                    <th>Kode Transaksi</th>
                    <th>Tanggal</th>
                    <th>Donatur</th>
                    <th>Kampanye</th>
                    <th>Metode</th>
                    <th>Nominal</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($donations as $d)
                    @php
                        $payment = $d->latestPaymentTransaction;
                        $txCode = $payment?->provider_transaction_id ?? ('#BNV-' . $d->donation_id);
                    @endphp
                    <tr>
                        <td><strong>{{ $txCode }}</strong></td>
                        <td>{{ $d->created_at?->format('d/m/Y H:i') }}</td>
                        <td>{{ $d->is_anonymous ? 'Orang Baik' : $d->donor_name }}</td>
                        <td>{{ $d->campaign?->title ?? '-' }}</td>
                        <td>{{ $payment?->payment_method ?? '-' }}</td>
                        <td><strong>Rp {{ number_format((float) $d->amount, 0, ',', '.') }}</strong></td>
                        <td><span class="trx-badge {{ $d->status }}">{{ ucfirst($d->status) }}</span></td>
                        <td>
                            <a href="{{ route('operator.transaksi.show', $d->donation_id) }}" style="color:#5b3296; font-weight:700; text-decoration:underline;">Detail</a>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8" style="text-align:center; color:#6e727e; padding: 24px;">Tidak ada transaksi yang cocok dengan filter.</td>
                    </tr>
                @endforelse
            </tbody>
        </table>

        <div style="margin-top:16px;">
            {{ $donations->links() }}
        </div>
    </div>
@endsection
