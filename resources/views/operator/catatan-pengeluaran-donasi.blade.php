@extends('layouts.app')

@section('title', 'Catatan Pengeluaran Donasi')

@push('styles')
<style>
    .cpd-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .cpd-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 16px; margin-bottom: 18px; }
    .cpd-stat-card { background: #fff; border-radius: 16px; padding: 18px 22px; box-shadow: 0 2px 12px rgba(100,60,150,0.06); }
    .cpd-stat-lbl { font-size: 0.82rem; font-weight: 700; color: #5b4876; margin-bottom: 6px; }
    .cpd-stat-val { font-size: 1.4rem; font-weight: 800; color: #1f1b26; }
    .cpd-grid { display: grid; grid-template-columns: 1fr 1.6fr; gap: 22px; align-items: start; }
    .cpd-card { background: #fff; border-radius: 18px; padding: 24px; box-shadow: 0 2px 14px rgba(100,60,150,0.06); overflow-x: auto; }
    .cpd-card-title { font-size: 1.05rem; font-weight: 800; color: #2d174e; margin-bottom: 14px; }
    .cpd-label { display: block; font-size: 0.83rem; font-weight: 700; color: #2d174e; margin: 12px 0 6px; }
    .cpd-input, .cpd-select, .cpd-textarea {
        width: 100%; padding: 10px 13px; border-radius: 10px; border: 1px solid #d8c9f0;
        background: #f8f5fc; font-family: inherit; font-size: 0.85rem; color: #1f1b26;
    }
    .cpd-btn { padding: 10px 18px; border-radius: 10px; border: none; background: #64409b; color: #fff; font-weight: 700; font-size: 0.86rem; cursor: pointer; font-family: inherit; }
    .cpd-table { width: 100%; border-collapse: collapse; }
    .cpd-table th { background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800; padding: 12px 14px; text-align: left; }
    .cpd-table td { padding: 12px 14px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; vertical-align: middle; }
    @media (max-width: 980px) { .cpd-grid { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <h1 class="cpd-title">Catatan Pengeluaran Donasi</h1>

    <div class="cpd-stats">
        <div class="cpd-stat-card">
            <div class="cpd-stat-lbl">Total Dana Pencairan Sukses</div>
            <div class="cpd-stat-val">Rp {{ number_format($totalSuccessPayout, 0, ',', '.') }}</div>
        </div>
        <div class="cpd-stat-card">
            <div class="cpd-stat-lbl">Total Pengeluaran Tercatat</div>
            <div class="cpd-stat-val" style="color:#5b3296;">Rp {{ number_format($totalExpense, 0, ',', '.') }}</div>
        </div>
        <div class="cpd-stat-card">
            <div class="cpd-stat-lbl">Sisa Pencairan Belum Dicatat</div>
            <div class="cpd-stat-val">Rp {{ number_format($remainingToRecord, 0, ',', '.') }}</div>
        </div>
    </div>

    <div class="cpd-grid">
        <div class="cpd-card">
            <h2 class="cpd-card-title">Catat Pengeluaran Baru</h2>
            @php
                $availablePayouts = $successfulPayouts->filter(fn ($row) => $row['remaining'] >= 1000);
            @endphp
            @if($availablePayouts->isEmpty())
                <p style="font-size:0.86rem; color:#6e727e;">
                    Belum ada dana pencairan berstatus <strong>Sukses</strong> yang memiliki sisa nominal untuk dicatat pengeluarannya.
                </p>
            @else
                <form action="{{ route('operator.pengeluaran.store') }}" method="POST">
                    @csrf
                    <label for="payout_id" class="cpd-label">Sumber Pencairan (Sukses)</label>
                    <select name="payout_id" id="payout_id" class="cpd-select" required>
                        @foreach($availablePayouts as $item)
                            @php $p = $item['payout']; @endphp
                            <option value="{{ $p->payout_id }}" {{ (string) old('payout_id') === (string) $p->payout_id ? 'selected' : '' }}>
                                {{ $p->campaign?->title }} — {{ $p->external_transaction_id ?? ('PD-' . $p->payout_id) }} (Sisa: Rp {{ number_format($item['remaining'], 0, ',', '.') }})
                            </option>
                        @endforeach
                    </select>

                    <label for="amount" class="cpd-label">Nominal Pengeluaran (Rp)</label>
                    <input type="number" name="amount" id="amount" value="{{ old('amount') }}" min="1000" step="100" class="cpd-input" required>

                    <label for="transaction_date" class="cpd-label">Tanggal Pengeluaran</label>
                    <input type="datetime-local" name="transaction_date" id="transaction_date" value="{{ old('transaction_date', now()->format('Y-m-d\TH:i')) }}" class="cpd-input" required>

                    <label for="description" class="cpd-label">Keterangan / Rincian Penggunaan</label>
                    <textarea name="description" id="description" rows="3" class="cpd-textarea" required placeholder="Contoh: Pembelian 100 paket sembako dan air bersih">{{ old('description') }}</textarea>

                    <div style="margin-top:16px;">
                        <button type="submit" class="cpd-btn">Simpan Pengeluaran</button>
                    </div>
                </form>
            @endif
        </div>

        <div class="cpd-card">
            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:14px;">
                <h2 class="cpd-card-title" style="margin-bottom:0;">Daftar Pengeluaran Tercatat</h2>
                <form method="GET" action="{{ route('operator.catatan-pengeluaran-donasi') }}" style="display:flex; gap:8px; flex-wrap:wrap;">
                    <select name="campaign_id" class="cpd-select" style="width:auto; padding:6px 12px;">
                        <option value="">Semua Kampanye</option>
                        @foreach($campaigns as $c)
                            <option value="{{ $c->campaign_id }}" {{ (string) request('campaign_id') === (string) $c->campaign_id ? 'selected' : '' }}>{{ $c->title }}</option>
                        @endforeach
                    </select>
                    <input type="text" name="q" value="{{ request('q') }}" placeholder="Cari keterangan..." class="cpd-input" style="width:160px; padding:6px 12px;">
                    <button type="submit" class="cpd-btn" style="padding:6px 14px;">Filter</button>
                </form>
            </div>

            <table class="cpd-table">
                <thead>
                    <tr>
                        <th>Tanggal</th>
                        <th>Kampanye &amp; Pencairan</th>
                        <th>Keterangan</th>
                        <th>Nominal</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($expenses as $exp)
                        <tr>
                            <td>{{ $exp->transaction_date?->format('d/m/Y H:i') }}</td>
                            <td>
                                <strong>{{ $exp->payoutTransaction?->campaign?->title ?? '-' }}</strong>
                                <div style="font-size:0.75rem; color:#6e727e;">{{ $exp->payoutTransaction?->external_transaction_id ?? ('PD-' . $exp->payout_id) }}</div>
                            </td>
                            <td>{{ $exp->description }}</td>
                            <td><strong style="color:#991b1b;">- Rp {{ number_format((float) $exp->amount, 0, ',', '.') }}</strong></td>
                            <td>
                                <a href="{{ route('operator.pengeluaran.show', $exp->record_id) }}" style="color:#5b3296; font-weight:700; text-decoration:underline;">Detail / Ubah</a>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" style="text-align:center; color:#6e727e; padding: 24px;">Belum ada catatan pengeluaran tercatat.</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>

            <div style="margin-top:14px;">
                {{ $expenses->links() }}
            </div>
        </div>
    </div>
@endsection
