@extends('layouts.app')

@section('title', 'Dashboard Operator')

@push('styles')
<style>
    .op-page-title {
        font-size: 1.75rem;
        font-weight: 800;
        color: #2d174e;
        margin-bottom: 20px;
    }
    .op-stats-row {
        display: grid;
        grid-template-columns: repeat(3, minmax(0, 1fr));
        gap: 18px;
        margin-bottom: 24px;
    }
    .op-stat-card {
        background: #ffffff;
        border-radius: 16px;
        padding: 20px 24px;
        box-shadow: 0 2px 12px rgba(100, 60, 150, 0.06);
    }
    .op-stat-label {
        font-size: 0.85rem;
        font-weight: 700;
        color: #2d174e;
        margin-bottom: 8px;
    }
    .op-stat-value {
        font-size: 1.75rem;
        font-weight: 800;
        color: #1f1b26;
    }
    .op-card {
        background: #ffffff;
        border-radius: 18px;
        padding: 24px 28px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06);
        margin-bottom: 24px;
    }
    .op-card-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: 18px;
        flex-wrap: wrap;
        gap: 12px;
    }
    .op-card-title {
        font-size: 1.35rem;
        font-weight: 800;
        color: #2d174e;
    }
    .op-legend {
        display: flex;
        align-items: center;
        gap: 16px;
        font-size: 0.82rem;
        font-weight: 600;
        color: #5b4876;
    }
    .op-legend-dot {
        display: inline-block;
        width: 10px;
        height: 10px;
        border-radius: 50%;
        margin-right: 6px;
    }
    .op-chart-layout {
        display: flex;
        align-items: center;
        gap: 24px;
    }
    .op-chart-wrap {
        flex: 1;
        height: 240px;
        min-width: 0;
    }
    .op-side-stats {
        display: flex;
        flex-direction: column;
        gap: 14px;
        width: 170px;
        flex-shrink: 0;
    }
    .op-side-box {
        background: #faf8fd;
        border: 1px solid #e9e2f5;
        border-radius: 14px;
        padding: 16px 18px;
    }
    .op-side-label {
        font-size: 0.82rem;
        font-weight: 700;
        color: #2d174e;
        margin-bottom: 4px;
    }
    .op-side-value {
        font-size: 1.5rem;
        font-weight: 800;
        color: #1f1b26;
    }
    .op-campaign-list-card {
        background: #ffffff;
        border-radius: 18px;
        padding: 22px 26px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06);
        max-width: 680px;
    }
    .op-campaign-item {
        padding: 14px 0;
        border-bottom: 1px solid #f0e8fc;
    }
    .op-campaign-item:last-of-type {
        border-bottom: none;
    }
    .op-campaign-top {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: 10px;
        gap: 12px;
    }
    .op-campaign-name {
        font-size: 0.96rem;
        font-weight: 700;
        color: #1f1b26;
    }
    .op-days-pill {
        background: #f2f0f5;
        color: #5b4876;
        font-size: 0.78rem;
        font-weight: 700;
        padding: 4px 12px;
        border-radius: 6px;
        white-space: nowrap;
    }
    .op-progress-track {
        width: 100%;
        height: 8px;
        background: #ece7f5;
        border-radius: 999px;
        overflow: hidden;
        margin-bottom: 8px;
    }
    .op-progress-fill {
        height: 100%;
        background: #5b3296;
        border-radius: 999px;
    }
    .op-progress-text {
        font-size: 0.82rem;
        font-weight: 600;
        color: #5b4876;
    }
    .op-progress-text strong {
        color: #5b3296;
    }
    .op-list-footer {
        text-align: right;
        margin-top: 12px;
        padding-top: 10px;
        border-top: 1px solid #f0e8fc;
    }
    .op-list-footer a {
        color: #5b3296;
        font-size: 0.86rem;
        font-weight: 700;
        text-decoration: none;
    }
    .op-list-footer a:hover { text-decoration: underline; }
    @media (max-width: 900px) {
        .op-stats-row { grid-template-columns: 1fr; }
        .op-chart-layout { flex-direction: column; }
        .op-side-stats { width: 100%; flex-direction: row; }
        .op-side-box { flex: 1; }
    }
</style>
@endpush

@section('content')
    <h1 class="op-page-title">Dashboard</h1>

    <div class="op-stats-row">
        <div class="op-stat-card">
            <div class="op-stat-label">Kampanye Aktif</div>
            <div class="op-stat-value">5</div>
        </div>
        <div class="op-stat-card">
            <div class="op-stat-label">Donasi hari ini</div>
            <div class="op-stat-value">Rp 9.596.221</div>
        </div>
        <div class="op-stat-card">
            <div class="op-stat-label">Dana Terkumpul</div>
            <div class="op-stat-value">Rp 26.761.604</div>
        </div>
    </div>

    <div class="op-card">
        <div class="op-card-header">
            <h2 class="op-card-title">Aktivitas seluruh Kampanye</h2>
            <div class="op-legend">
                <span><span class="op-legend-dot" style="background:#f5d042;"></span>Terkumpul</span>
                <span><span class="op-legend-dot" style="background:#5b3296;"></span>Tersalurkan</span>
            </div>
        </div>
        <div class="op-chart-layout">
            <div class="op-chart-wrap">
                <canvas id="operatorActivityChart"></canvas>
            </div>
            <div class="op-side-stats">
                <div class="op-side-box">
                    <div class="op-side-label">Target</div>
                    <div class="op-side-value">78%</div>
                </div>
                <div class="op-side-box">
                    <div class="op-side-label">Durasi</div>
                    <div class="op-side-value">30 d</div>
                </div>
            </div>
        </div>
    </div>

    <div class="op-campaign-list-card">
        <div class="op-campaign-item">
            <div class="op-campaign-top">
                <span class="op-campaign-name">Bantu Korban Banjir Bandang Fontaine</span>
                <span class="op-days-pill">4 hari</span>
            </div>
            <div class="op-progress-track">
                <div class="op-progress-fill" style="width: 60%;"></div>
            </div>
            <div class="op-progress-text"><strong>60%</strong> dari 65.000.000</div>
        </div>

        <div class="op-campaign-item">
            <div class="op-campaign-top">
                <span class="op-campaign-name">Sumbangan Berkah Panti Asuhan Fathul</span>
                <span class="op-days-pill">4 hari</span>
            </div>
            <div class="op-progress-track">
                <div class="op-progress-fill" style="width: 87%;"></div>
            </div>
            <div class="op-progress-text"><strong>87%</strong> dari 50.000.000</div>
        </div>

        <div class="op-list-footer">
            <a href="{{ route('operator.buat-kampanye') }}">Lihat Selengkapnya &rarr;</a>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const ctx = document.getElementById('operatorActivityChart');
        if (!ctx || typeof Chart === 'undefined') return;
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: ['Sen, 12 Okt', 'Sel, 13 Okt', 'Wed, 14 Okt', 'Thu, 15 Okt', 'Fri, 16 Okt', 'Sat, 17 Okt', 'Sun, 17 Okt'],
                datasets: [
                    {
                        label: 'Tersalurkan',
                        data: [40, 70, 52, 48, 55, 56, 54],
                        backgroundColor: '#5b3296',
                        borderRadius: 4,
                        barPercentage: 0.75
                    },
                    {
                        label: 'Terkumpul',
                        data: [92, 55, 25, 60, 12, 46, 35],
                        backgroundColor: '#f5d042',
                        borderRadius: 4,
                        barPercentage: 0.75
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    y: { beginAtZero: true, max: 100, ticks: { display: false }, grid: { color: '#f0e8fc' } },
                    x: { grid: { display: false }, ticks: { font: { size: 11 } } }
                }
            }
        });
    })();
</script>
@endpush
