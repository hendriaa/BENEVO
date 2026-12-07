@extends('layouts.app')

@section('title', 'Pemasukan Dana Donasi')

@push('styles')
<style>
    .op-pdd-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .op-pdd-stats { display: flex; gap: 18px; margin-bottom: 18px; flex-wrap: wrap; }
    .op-pdd-stat-card {
        background: #ffffff; border-radius: 16px; padding: 18px 24px; min-width: 190px;
        box-shadow: 0 2px 12px rgba(100, 60, 150, 0.06);
    }
    .op-pdd-stat-label { font-size: 0.84rem; font-weight: 700; color: #2d174e; margin-bottom: 6px; }
    .op-pdd-stat-val { font-size: 1.55rem; font-weight: 800; color: #1f1b26; }
    .op-pdd-filters { display: flex; gap: 10px; margin-bottom: 20px; flex-wrap: wrap; align-items: center; }
    .op-pdd-select, .op-pdd-input {
        padding: 8px 14px; border-radius: 999px; border: 1px solid #d8c9f0;
        background: #ffffff; color: #2d174e; font-family: inherit; font-size: 0.84rem; font-weight: 600;
        outline: none;
    }
    .op-pdd-btn {
        padding: 8px 18px; border-radius: 999px; border: none; background: #64409b;
        color: #ffffff; font-family: inherit; font-size: 0.84rem; font-weight: 700; cursor: pointer;
    }
    .op-pdd-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06); overflow-x: auto;
    }
    .op-pdd-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
    .op-pdd-table thead th {
        background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800;
        padding: 12px 14px; text-align: left; border-right: 1px solid rgba(255,255,255,0.4);
    }
    .op-pdd-table thead th:last-child { border-right: none; }
    .op-pdd-table tbody td {
        padding: 12px 14px; border-bottom: 1px solid #f0e8fc; font-size: 0.82rem; color: #1f1b26; vertical-align: middle;
    }
    .op-pdd-badge { display: inline-flex; align-items: center; justify-content: center; padding: 4px 12px; border-radius: 999px; font-size: 0.74rem; font-weight: 700; min-width: 78px; }
    .op-pdd-badge.paid { background: #bbf7d0; color: #166534; }
    .op-pdd-badge.pending { background: #fef08a; color: #854d0e; }
    .op-pdd-badge.failed, .op-pdd-badge.cancelled, .op-pdd-badge.refunded { background: #fecaca; color: #991b1b; }
</style>
@endpush

@section('content')
    <h1 class="op-pdd-title">Pemasukan Dana Donasi</h1>

    <div class="op-pdd-stats">
        <div class="op-pdd-stat-card">
            <div class="op-pdd-stat-label">Total Dana Masuk (Berhasil)</div>
            <div class="op-pdd-stat-val" style="color:#5b3296;">Rp {{ number_format($stats['paid_amount'], 0, ',', '.') }}</div>
        </div>
        <div class="op-pdd-stat-card">
            <div class="op-pdd-stat-label">Transaksi Berhasil</div>
            <div class="op-pdd-stat-val">{{ $stats['paid_count'] }}</div>
        </div>
        <div class="op-pdd-stat-card">
            <div class="op-pdd-stat-label">Menunggu Pembayaran</div>
            <div class="op-pdd-stat-val">{{ $stats['pending_count'] }}</div>
        </div>
        <div class="op-pdd-stat-card">
            <div class="op-pdd-stat-label">Gagal / Batal / Refund</div>
            <div class="op-pdd-stat-val">{{ $stats['failed_count'] }}</div>
        </div>
    </div>

    <form method="GET" action="{{ route('operator.pemasukan-dana-donasi') }}" class="op-pdd-filters">
        <select class="op-pdd-select" name="campaign_id">
            <option value="">Semua Kampanye</option>
            @foreach($campaigns as $c)
                <option value="{{ $c->campaign_id }}" {{ (string) request('campaign_id') === (string) $c->campaign_id ? 'selected' : '' }}>
                    {{ $c->title }}
                </option>
            @endforeach
        </select>
        <select class="op-pdd-select" name="payment_method">
            <option value="">Semua Metode</option>
            @foreach($paymentMethods as $method)
                <option value="{{ $method }}" {{ request('payment_method') === $method ? 'selected' : '' }}>{{ $method }}</option>
            @endforeach
        </select>
        <select class="op-pdd-select" name="status">
            <option value="">Semua Status</option>
            <option value="paid" {{ request('status') === 'paid' ? 'selected' : '' }}>Berhasil (Paid)</option>
            <option value="pending" {{ request('status') === 'pending' ? 'selected' : '' }}>Menunggu (Pending)</option>
            <option value="failed" {{ request('status') === 'failed' ? 'selected' : '' }}>Gagal (Failed)</option>
            <option value="cancelled" {{ request('status') === 'cancelled' ? 'selected' : '' }}>Dibatalkan</option>
            <option value="refunded" {{ request('status') === 'refunded' ? 'selected' : '' }}>Refunded</option>
        </select>
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Cari donatur / ID..." class="op-pdd-input">
        <input type="date" name="start_date" value="{{ request('start_date') }}" class="op-pdd-input" aria-label="Dari tanggal">
        <input type="date" name="end_date" value="{{ request('end_date') }}" class="op-pdd-input" aria-label="Sampai tanggal">
        <button type="submit" class="op-pdd-btn">Filter</button>
    </form>

    <div class="op-pdd-card">
        <table class="op-pdd-table" id="pddTable">
            <thead>
                <tr>
                    <th>Kode Transaksi</th>
                    <th>Waktu</th>
                    <th>Donatur</th>
                    <th>Kampanye</th>
                    <th>Metode Pembayaran</th>
                    <th>Nominal</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($donations as $donation)
                    @php
                        $payment = $donation->latestPaymentTransaction;
                        $txCode = $payment?->provider_transaction_id ?? ('#BNV-' . $donation->donation_id);
                    @endphp
                    <tr>
                        <td>{{ $txCode }}</td>
                        <td>{{ $donation->created_at?->format('d/m/Y H:i') }}</td>
                        <td>{{ $donation->is_anonymous ? 'Orang Baik' : $donation->donor_name }}</td>
                        <td>{{ $donation->campaign?->title ?? '-' }}</td>
                        <td>{{ $payment?->payment_method ?? '-' }}</td>
                        <td><strong>Rp {{ number_format((float) $donation->amount, 0, ',', '.') }}</strong></td>
                        <td><span class="op-pdd-badge {{ $donation->status }}">{{ ucfirst($donation->status) }}</span></td>
                        <td>
                            <a href="{{ route('operator.transaksi.show', $donation->donation_id) }}" style="color:#5b3296; font-weight:700; text-decoration:underline;">Detail</a>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8" style="text-align:center; color:#6e727e; padding: 24px;">Belum ada data pemasukan donasi.</td>
                    </tr>
                @endforelse
            </tbody>
        </table>

        <div style="margin-top: 16px;">
            {{ $donations->links() }}
        </div>
    </div>
@endsection
