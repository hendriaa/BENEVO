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
    .op-pdd-stat-val { font-size: 1.75rem; font-weight: 800; color: #1f1b26; }
    .op-pdd-filters { display: flex; gap: 12px; margin-bottom: 20px; flex-wrap: wrap; }
    .op-pdd-select {
        padding: 8px 18px; border-radius: 999px; border: 1px solid #d8c9f0;
        background: #ffffff; color: #2d174e; font-family: inherit; font-size: 0.85rem; font-weight: 600;
        outline: none; cursor: pointer;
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
    .op-pdd-badge.berhasil { background: #bbf7d0; color: #166534; }
    .op-pdd-badge.pending { background: #fef08a; color: #854d0e; }
    .op-pdd-badge.gagal { background: #fecaca; color: #991b1b; }
    .op-pdd-pagination { display: flex; justify-content: flex-end; gap: 8px; margin-top: 18px; }
    .op-pdd-page-btn { width: 34px; height: 34px; border-radius: 8px; border: 1px solid #d8c9f0; background: #f3f0f8; color: #5b4876; font-weight: 700; cursor: pointer; }
</style>
@endpush

@section('content')
    <h1 class="op-pdd-title">Pemasukan Dana Donasi</h1>

    <div class="op-pdd-stats">
        <div class="op-pdd-stat-card">
            <div class="op-pdd-stat-label">Berhasil</div>
            <div class="op-pdd-stat-val">10</div>
        </div>
        <div class="op-pdd-stat-card">
            <div class="op-pdd-stat-label">Gagal / Kadaluarsa</div>
            <div class="op-pdd-stat-val">2</div>
        </div>
    </div>

    <div class="op-pdd-filters">
        <select class="op-pdd-select" id="pddFilterKampanye">
            <option value="">Kampanye</option>
            <option value="Bantu Korban Banjir Bandang Fontaine">Bantu Korban Banjir Bandang Fontaine</option>
            <option value="Sumbangan Berkah Panti Asuhan Fathul">Sumbangan Berkah Panti Asuhan Fathul</option>
            <option value="Pengecoran jalan desa purukan">Pengecoran jalan desa purukan</option>
            <option value="Penanaman 250.000 pohon di Sumatra">Penanaman 250.000 pohon di Sumatra</option>
            <option value="Beasiswa untuk anak-anak desa pelosok">Beasiswa untuk anak-anak desa pelosok</option>
        </select>
        <select class="op-pdd-select" id="pddFilterMetode">
            <option value="">Metode Pembayaran</option>
            <option value="QRIS">QRIS</option>
            <option value="GoPay">GoPay</option>
            <option value="DANA">DANA</option>
            <option value="ShopeePay">ShopeePay</option>
            <option value="SeaBank">SeaBank</option>
        </select>
    </div>

    <div class="op-pdd-card">
        <table class="op-pdd-table" id="pddTable">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Waktu</th>
                    <th>Donatur</th>
                    <th>Kampanye</th>
                    <th>Metode Pembayaran</th>
                    <th>Nominal</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <tr data-kampanye="Bantu Korban Banjir Bandang Fontaine" data-metode="QRIS">
                    <td>PDD-20261016-010</td><td>13:30</td><td>Hosieni</td><td>Bantu Korban Banjir Bandang Fontaine</td><td>QRIS</td><td><strong>Rp 100.000</strong></td><td><span class="op-pdd-badge berhasil">Berhasil</span></td>
                </tr>
                <tr data-kampanye="Sumbangan Berkah Panti Asuhan Fathul" data-metode="GoPay">
                    <td>PDD-20261016-009</td><td>13:20</td><td>anggun</td><td>Sumbangan Berkah Panti Asuhan Fathul</td><td>GoPay</td><td><strong>Rp 150.000</strong></td><td><span class="op-pdd-badge berhasil">Berhasil</span></td>
                </tr>
                <tr data-kampanye="Pengecoran jalan desa purukan" data-metode="DANA">
                    <td>PDD-20261016-008</td><td>13:00</td><td>dewanti</td><td>Pengecoran jalan desa purukan</td><td>DANA</td><td><strong>Rp 50.000</strong></td><td><span class="op-pdd-badge pending">Pending</span></td>
                </tr>
                <tr data-kampanye="Penanaman 250.000 pohon di Sumatra" data-metode="ShopeePay">
                    <td>PDD-20261016-007</td><td>12:59</td><td>agatha</td><td>Penanaman 250.000 pohon di Sumatra</td><td>ShopeePay</td><td><strong>Rp 500.000</strong></td><td><span class="op-pdd-badge gagal">Gagal</span></td>
                </tr>
                <tr data-kampanye="Beasiswa untuk anak-anak desa pelosok" data-metode="QRIS">
                    <td>PDD-20261016-006</td><td>11:47</td><td>Putri</td><td>Beasiswa untuk anak-anak desa pelosok</td><td>QRIS</td><td><strong>Rp 250.000</strong></td><td><span class="op-pdd-badge berhasil">Berhasil</span></td>
                </tr>
                <tr data-kampanye="Beasiswa untuk anak-anak desa pelosok" data-metode="SeaBank">
                    <td>PDD-20261016-005</td><td>11:31</td><td>Defiya</td><td>Beasiswa untuk anak-anak desa pelosok</td><td>SeaBank</td><td><strong>Rp 430.000</strong></td><td><span class="op-pdd-badge berhasil">Berhasil</span></td>
                </tr>
                <tr data-kampanye="Pengecoran jalan desa purukan" data-metode="GoPay">
                    <td>PDD-20261016-004</td><td>11:09</td><td>Fhara</td><td>Pengecoran jalan desa purukan</td><td>GoPay</td><td><strong>Rp 5.000</strong></td><td><span class="op-pdd-badge gagal">Gagal</span></td>
                </tr>
                <tr data-kampanye="Penanaman 250.000 pohon di Sumatra" data-metode="GoPay">
                    <td>PDD-20261016-003</td><td>11:09</td><td>Rasya</td><td>Penanaman 250.000 pohon di Sumatra</td><td>GoPay</td><td><strong>Rp 25.000</strong></td><td><span class="op-pdd-badge pending">Pending</span></td>
                </tr>
                <tr data-kampanye="Sumbangan Berkah Panti Asuhan Fathul" data-metode="DANA">
                    <td>PDD-20261016-002</td><td>10:30</td><td>Hendria</td><td>Sumbangan Berkah Panti Asuhan Fathul</td><td>DANA</td><td><strong>Rp 75.000</strong></td><td><span class="op-pdd-badge berhasil">Berhasil</span></td>
                </tr>
                <tr data-kampanye="Bantu Korban Banjir Bandang Fontaine" data-metode="SeaBank">
                    <td>PDD-20261016-001</td><td>10:00</td><td>Khayra</td><td>Bantu Korban Banjir Bandang Fontaine</td><td>SeaBank</td><td><strong>Rp 300.000</strong></td><td><span class="op-pdd-badge berhasil">Berhasil</span></td>
                </tr>
            </tbody>
        </table>

        <div class="op-pdd-pagination">
            <button type="button" class="op-pdd-page-btn">&lsaquo;</button>
            <button type="button" class="op-pdd-page-btn">1</button>
            <button type="button" class="op-pdd-page-btn">&rsaquo;</button>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const kSel = document.getElementById('pddFilterKampanye');
        const mSel = document.getElementById('pddFilterMetode');
        function applyFilter() {
            const k = kSel.value;
            const m = mSel.value;
            document.querySelectorAll('#pddTable tbody tr').forEach(row => {
                const matchK = !k || row.dataset.kampanye === k;
                const matchM = !m || row.dataset.metode === m;
                row.style.display = (matchK && matchM) ? '' : 'none';
            });
        }
        kSel?.addEventListener('change', applyFilter);
        mSel?.addEventListener('change', applyFilter);
    })();
</script>
@endpush
