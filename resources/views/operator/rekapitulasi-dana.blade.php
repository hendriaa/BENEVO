@extends('layouts.app')

@section('title', 'Rekapitulasi Dana Operator')

@push('styles')
<style>
    .op-rk-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .op-rk-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06); margin-bottom: 24px; overflow-x: auto;
    }
    .op-rk-card-title { font-size: 1.05rem; font-weight: 800; color: #2d174e; margin-bottom: 16px; }
    .op-rk-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
    .op-rk-table thead th {
        background: #8e59d2; color: #ffffff; font-size: 0.84rem; font-weight: 700;
        padding: 13px 16px; text-align: left; border-right: 1px solid rgba(255,255,255,0.2);
    }
    .op-rk-table thead th:last-child { border-right: none; }
    .op-rk-table tbody td {
        padding: 14px 16px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; color: #1f1b26; vertical-align: middle;
    }
    .op-rk-table tfoot td {
        background: #8e59d2; color: #ffffff; font-size: 0.85rem; font-weight: 800; padding: 14px 16px;
    }
    .op-rk-badge { display: inline-flex; align-items: center; justify-content: center; padding: 5px 14px; border-radius: 999px; font-size: 0.76rem; font-weight: 700; min-width: 84px; }
    .op-rk-badge.aktif { background: #a7f3d0; color: #065f46; }
    .op-rk-badge.dibekukan { background: #bae6fd; color: #075985; }
    .op-rk-badge.selesai { background: #fef08a; color: #854d0e; }
    .op-rk-pie-card {
        background: #ffffff; border-radius: 18px; padding: 24px; max-width: 340px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06);
    }
    .op-rk-pie-wrap { height: 240px; position: relative; }
</style>
@endpush

@section('content')
    <h1 class="op-rk-title">Rekapitulasi Dana</h1>

    <div class="op-rk-card">
        <div class="op-rk-card-title">Rekap seluruh penggunaan Dana pada Kampanye</div>
        <table class="op-rk-table">
            <thead>
                <tr>
                    <th>Kampanye</th>
                    <th>Dana Terkumpul / Target</th>
                    <th>Tersalurkan</th>
                    <th>Saldo</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>Bantu Korban Banjir Bandang Fontaine</td>
                    <td><strong style="color:#5b3296;">Rp 40.000.000</strong> / Rp 65.000.000</td>
                    <td><strong>Rp 35.000.000</strong></td>
                    <td><strong>Rp 35.000.000</strong></td>
                    <td><span class="op-rk-badge aktif">Aktif</span></td>
                </tr>
                <tr>
                    <td>Sumbangan Berkah Panti Asuhan Fathul</td>
                    <td><strong style="color:#5b3296;">Rp 43.500.000</strong> / Rp 65.000.000</td>
                    <td><strong>Rp 10.000.000</strong></td>
                    <td><strong>Rp 33.500.000</strong></td>
                    <td><span class="op-rk-badge dibekukan">Dibekukan</span></td>
                </tr>
                <tr>
                    <td>Pengecoran jalan desa purukan</td>
                    <td><strong style="color:#5b3296;">Rp 51.900.000</strong> / Rp 67.000.000</td>
                    <td><strong>Rp 25.000.000</strong></td>
                    <td><strong>Rp 26.900.000</strong></td>
                    <td><span class="op-rk-badge selesai">Selesai</span></td>
                </tr>
                <tr>
                    <td>Penanaman 250.000 pohon di Sumatra</td>
                    <td><strong style="color:#5b3296;">Rp 89.300.000</strong> / Rp 100.000.000</td>
                    <td><strong>Rp 20.000.000</strong></td>
                    <td><strong>Rp 69.300.000</strong></td>
                    <td><span class="op-rk-badge aktif">Aktif</span></td>
                </tr>
                <tr>
                    <td>Beasiswa untuk anak-anak desa pelosok</td>
                    <td><strong style="color:#5b3296;">Rp 57.790.000</strong> / Rp 90.000.000</td>
                    <td><strong>Rp 17.000.000</strong></td>
                    <td><strong>Rp 40.790.000</strong></td>
                    <td><span class="op-rk-badge aktif">Aktif</span></td>
                </tr>
            </tbody>
            <tfoot>
                <tr>
                    <td>Total seluruh Kampanye</td>
                    <td>Rp 282.490.000 / Rp 387.000.000</td>
                    <td>Rp 107.000.000</td>
                    <td>Rp 175.490.000</td>
                    <td></td>
                </tr>
            </tfoot>
        </table>
    </div>

    <div class="op-rk-pie-card">
        <div class="op-rk-card-title">Penggunaan dana per kategori</div>
        <div class="op-rk-pie-wrap">
            <canvas id="operatorPieChart"></canvas>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const ctx = document.getElementById('operatorPieChart');
        if (!ctx || typeof Chart === 'undefined') return;
        new Chart(ctx, {
            type: 'pie',
            data: {
                labels: ['Perlengkapan', 'Kebutuhan Pokok', 'Pakaian', 'Obat-Obatan', 'Sembako'],
                datasets: [{
                    data: [22, 12, 18, 22, 26],
                    backgroundColor: ['#8b5cf6', '#ca8a04', '#4c1d24', '#581c24', '#5b3296'],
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
