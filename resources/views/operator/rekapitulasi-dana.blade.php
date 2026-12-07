@extends('layouts.app')

@section('title', 'Rekapitulasi Dana Operator')

@push('styles')
<style>
    .op-rk-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .op-rk-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 20px; }
    .op-rk-stat-card {
        background: #ffffff; border-radius: 16px; padding: 18px 22px;
        box-shadow: 0 2px 12px rgba(100, 60, 150, 0.06);
    }
    .op-rk-stat-label { font-size: 0.82rem; font-weight: 700; color: #5b4876; margin-bottom: 6px; }
    .op-rk-stat-val { font-size: 1.45rem; font-weight: 800; color: #1f1b26; }
    .op-rk-filter-bar {
        display: flex; gap: 10px; align-items: center; flex-wrap: wrap; margin-bottom: 20px;
        background: #ffffff; padding: 14px 18px; border-radius: 14px;
        box-shadow: 0 2px 10px rgba(100, 60, 150, 0.05);
    }
    .op-rk-select, .op-rk-input {
        padding: 8px 14px; border-radius: 10px; border: 1px solid #d8c9f0;
        background: #f8f5fc; color: #2d174e; font-family: inherit; font-size: 0.84rem; font-weight: 600;
    }
    .op-rk-btn {
        padding: 8px 18px; border-radius: 10px; border: none; background: #64409b;
        color: #ffffff; font-family: inherit; font-size: 0.84rem; font-weight: 700; cursor: pointer;
    }
    .op-rk-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06); margin-bottom: 24px; overflow-x: auto;
    }
    .op-rk-card-title { font-size: 1.05rem; font-weight: 800; color: #2d174e; margin-bottom: 16px; }
    .op-rk-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
    .op-rk-table thead th {
        background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800;
        padding: 13px 16px; text-align: left; border-right: 1px solid rgba(255,255,255,0.4);
    }
    .op-rk-table thead th:last-child { border-right: none; }
    .op-rk-table tbody td {
        padding: 14px 16px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; color: #1f1b26; vertical-align: middle;
    }
    .op-rk-table tfoot td {
        background: #8e59d2; color: #ffffff; font-size: 0.85rem; font-weight: 800; padding: 14px 16px;
    }
    .op-rk-badge { display: inline-flex; align-items: center; justify-content: center; padding: 5px 14px; border-radius: 999px; font-size: 0.76rem; font-weight: 700; min-width: 84px; }
    .op-rk-badge.active { background: #a7f3d0; color: #065f46; }
    .op-rk-badge.pending, .op-rk-badge.draft { background: #fef08a; color: #854d0e; }
    .op-rk-badge.completed { background: #bae6fd; color: #075985; }
    .op-rk-badge.rejected, .op-rk-badge.cancelled { background: #fecaca; color: #991b1b; }
    .op-rk-pie-card {
        background: #ffffff; border-radius: 18px; padding: 24px; max-width: 380px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06);
    }
    .op-rk-pie-wrap { height: 240px; position: relative; }
</style>
@endpush

@section('content')
    <h1 class="op-rk-title">Rekapitulasi Dana</h1>

    <form method="GET" action="{{ route('operator.rekapitulasi-dana') }}" class="op-rk-filter-bar">
        <label for="period" style="font-size:0.84rem; font-weight:700; color:#2d174e;">Periode:</label>
        <select name="period" id="period" class="op-rk-select">
            <option value="all" {{ $period === 'all' ? 'selected' : '' }}>Semua Waktu</option>
            <option value="7d" {{ $period === '7d' ? 'selected' : '' }}>7 Hari Terakhir</option>
            <option value="30d" {{ $period === '30d' ? 'selected' : '' }}>30 Hari Terakhir</option>
            <option value="month" {{ $period === 'month' ? 'selected' : '' }}>Bulan Ini</option>
            <option value="custom" {{ $period === 'custom' ? 'selected' : '' }}>Rentang Kustom</option>
        </select>
        <input type="date" name="start_date" value="{{ $startDate }}" class="op-rk-input" aria-label="Tanggal Mulai">
        <input type="date" name="end_date" value="{{ $endDate }}" class="op-rk-input" aria-label="Tanggal Selesai">
        <button type="submit" class="op-rk-btn">Terapkan</button>
    </form>

    <div class="op-rk-stats">
        <div class="op-rk-stat-card">
            <div class="op-rk-stat-label">Total Pemasukan</div>
            <div class="op-rk-stat-val">Rp {{ number_format($summary['total_pemasukan'], 0, ',', '.') }}</div>
        </div>
        <div class="op-rk-stat-card">
            <div class="op-rk-stat-label">Dana Tersedia</div>
            <div class="op-rk-stat-val" style="color:#5b3296;">Rp {{ number_format($summary['dana_tersedia'], 0, ',', '.') }}</div>
        </div>
        <div class="op-rk-stat-card">
            <div class="op-rk-stat-label">Total Pencairan Sukses</div>
            <div class="op-rk-stat-val">Rp {{ number_format($summary['total_pencairan'], 0, ',', '.') }}</div>
        </div>
        <div class="op-rk-stat-card">
            <div class="op-rk-stat-label">Total Pengeluaran</div>
            <div class="op-rk-stat-val">Rp {{ number_format($summary['total_pengeluaran'], 0, ',', '.') }}</div>
        </div>
    </div>

    <div class="op-rk-card">
        <div class="op-rk-card-title">Rekap seluruh penggunaan Dana pada Kampanye Anda</div>
        <table class="op-rk-table">
            <thead>
                <tr>
                    <th>Kampanye</th>
                    <th>Pemasukan / Target</th>
                    <th>Pencairan Sukses</th>
                    <th>Pengeluaran Tercatat</th>
                    <th>Saldo Tersedia</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                @forelse($breakdown as $row)
                    @php $c = $row['campaign']; @endphp
                    <tr>
                        <td>
                            <a href="{{ route('operator.detail-kampanye', $c->campaign_id) }}" style="font-weight:700; color:#2d174e;">{{ $c->title }}</a>
                            <div style="font-size:0.75rem; color:#6e727e;">{{ $c->category->category_name ?? '-' }}</div>
                        </td>
                        <td>
                            <strong style="color:#5b3296;">Rp {{ number_format($row['collected'], 0, ',', '.') }}</strong>
                            / Rp {{ number_format((float) $c->target_amount, 0, ',', '.') }}
                        </td>
                        <td><strong>Rp {{ number_format($row['disbursed'], 0, ',', '.') }}</strong></td>
                        <td><strong>Rp {{ number_format($row['expense'], 0, ',', '.') }}</strong></td>
                        <td><strong>Rp {{ number_format($row['available_balance'], 0, ',', '.') }}</strong></td>
                        <td><span class="op-rk-badge {{ $c->status }}">{{ ucfirst($c->status) }}</span></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" style="text-align:center; color:#6e727e; padding: 24px;">Belum ada data kampanye untuk direkap.</td>
                    </tr>
                @endforelse
            </tbody>
            <tfoot>
                <tr>
                    <td>Total seluruh Kampanye</td>
                    <td>Rp {{ number_format($totals['collected'], 0, ',', '.') }} / Rp {{ number_format($totals['target'], 0, ',', '.') }}</td>
                    <td>Rp {{ number_format($totals['disbursed'], 0, ',', '.') }}</td>
                    <td>Rp {{ number_format($totals['expense'], 0, ',', '.') }}</td>
                    <td>Rp {{ number_format($totals['available'], 0, ',', '.') }}</td>
                    <td></td>
                </tr>
            </tfoot>
        </table>
    </div>

    <div class="op-rk-pie-card">
        <div class="op-rk-card-title">Distribusi Pemasukan per Kategori</div>
        @if($categoryLabels->isEmpty())
            <p style="font-size:0.86rem; color:#6e727e;">Belum ada pemasukan terkonfirmasi pada periode ini.</p>
        @else
            <div class="op-rk-pie-wrap">
                <canvas id="operatorPieChart"></canvas>
            </div>
        @endif
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const ctx = document.getElementById('operatorPieChart');
        const labels = @json($categoryLabels);
        const values = @json($categoryValues);
        if (!ctx || typeof Chart === 'undefined' || !labels.length) return;
        new Chart(ctx, {
            type: 'pie',
            data: {
                labels: labels,
                datasets: [{
                    data: values,
                    backgroundColor: ['#8b5cf6', '#ca8a04', '#4c1d24', '#583296', '#10b981', '#0ea5e9'],
                    borderWidth: 2,
                    borderColor: '#ffffff'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { position: 'bottom', labels: { boxWidth: 12, font: { size: 11 } } }
                }
            }
        });
    })();
</script>
@endpush
