@extends('layouts.app')

@section('title', 'Detail Pengeluaran Donasi')

@push('styles')
<style>
    .dp-title { font-size: 1.6rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .dp-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 22px; align-items: start; }
    .dp-card { background: #fff; border-radius: 18px; padding: 24px; box-shadow: 0 2px 14px rgba(100,60,150,0.06); }
    .dp-row { padding: 10px 0; border-bottom: 1px solid #f0e8fc; font-size: 0.88rem; }
    .dp-row:last-child { border-bottom: none; }
    .dp-lbl { font-size: 0.78rem; font-weight: 700; color: #6e727e; margin-bottom: 3px; }
    .dp-input, .dp-textarea {
        width: 100%; padding: 10px 13px; border-radius: 10px; border: 1px solid #d8c9f0;
        background: #f8f5fc; font-family: inherit; font-size: 0.86rem; color: #1f1b26;
    }
    .dp-btn { padding: 10px 20px; border-radius: 10px; border: none; background: #64409b; color: #fff; font-weight: 700; cursor: pointer; font-family: inherit; }
    .dp-btn-outline { padding: 10px 18px; border-radius: 10px; border: 1.5px solid #d8c9f0; background: #fff; color: #2d174e; font-weight: 700; text-decoration: none; }
    @media (max-width: 860px) { .dp-grid { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom:18px;">
        <h1 class="dp-title" style="margin-bottom:0;">Detail Pengeluaran #{{ $record->record_id }}</h1>
        <a href="{{ route('operator.catatan-pengeluaran-donasi') }}" class="dp-btn-outline">&larr; Kembali ke Catatan Pengeluaran</a>
    </div>

    <div class="dp-grid">
        <div class="dp-card">
            <h2 style="font-size:1.08rem; font-weight:800; color:#2d174e; margin-bottom:12px;">Informasi Pengeluaran</h2>
            <div class="dp-row">
                <div class="dp-lbl">Kampanye</div>
                <strong>{{ $campaign->title }}</strong>
            </div>
            <div class="dp-row">
                <div class="dp-lbl">Referensi Pencairan</div>
                <strong>{{ $payout->external_transaction_id ?? ('PD-' . $payout->payout_id) }}</strong>
                (Total dicairkan: Rp {{ number_format((float) $payout->amount, 0, ',', '.') }})
            </div>
            <div class="dp-row">
                <div class="dp-lbl">Nominal Pengeluaran</div>
                <strong style="color:#991b1b; font-size:1.15rem;">Rp {{ number_format((float) $record->amount, 0, ',', '.') }}</strong>
            </div>
            <div class="dp-row">
                <div class="dp-lbl">Tanggal Pengeluaran</div>
                <strong>{{ $record->transaction_date?->format('d M Y H:i') }}</strong>
            </div>
            <div class="dp-row">
                <div class="dp-lbl">Keterangan</div>
                <div>{{ $record->description }}</div>
            </div>
        </div>

        <div class="dp-card">
            <h2 style="font-size:1.08rem; font-weight:800; color:#2d174e; margin-bottom:12px;">Ubah Catatan Pengeluaran</h2>
            @if(!$canEdit)
                <p style="font-size:0.86rem; color:#991b1b;">Pengeluaran pada kampanye yang dibatalkan atau ditolak tidak dapat diubah.</p>
            @else
                <form action="{{ route('operator.pengeluaran.update', $record->record_id) }}" method="POST">
                    @csrf
                    @method('PUT')

                    <div style="margin-bottom:12px;">
                        <label for="amount" class="dp-lbl" style="display:block;">Nominal (Maks: Rp {{ number_format($maxEditableAmount, 0, ',', '.') }})</label>
                        <input type="number" id="amount" name="amount" value="{{ old('amount', (int) $record->amount) }}" min="1000" step="100" class="dp-input" required>
                    </div>

                    <div style="margin-bottom:12px;">
                        <label for="transaction_date" class="dp-lbl" style="display:block;">Tanggal Pengeluaran</label>
                        <input type="datetime-local" id="transaction_date" name="transaction_date" value="{{ old('transaction_date', $record->transaction_date?->format('Y-m-d\TH:i')) }}" class="dp-input" required>
                    </div>

                    <div style="margin-bottom:16px;">
                        <label for="description" class="dp-lbl" style="display:block;">Keterangan</label>
                        <textarea id="description" name="description" rows="3" class="dp-textarea" required>{{ old('description', $record->description) }}</textarea>
                    </div>

                    <button type="submit" class="dp-btn">Simpan Perubahan</button>
                </form>
            @endif
        </div>
    </div>
@endsection
