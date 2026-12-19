@extends('layouts.app')

@section('title', 'Catatan Pengeluaran Donasi')

@push('styles')
<style>
    .cpd-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .cpd-stat-card {
        background: #ffffff; border-radius: 16px; padding: 20px 26px; display: inline-block; min-width: 240px;
        box-shadow: 0 2px 12px rgba(100, 60, 150, 0.06); margin-bottom: 24px;
    }
    .cpd-stat-label { font-size: 0.85rem; font-weight: 700; color: #2d174e; margin-bottom: 6px; }
    .cpd-stat-val { font-size: 1.75rem; font-weight: 800; color: #1f1b26; }
    .cpd-table-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06); overflow-x: auto;
    }
    .cpd-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
    .cpd-table thead th {
        background: #c5a8f0; color: #2d174e; font-size: 0.84rem; font-weight: 800;
        padding: 13px 16px; text-align: left; border-right: 1px solid rgba(255,255,255,0.4);
    }
    .cpd-table thead th:last-child { border-right: none; }
    .cpd-table tbody td {
        padding: 14px 16px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; color: #1f1b26; vertical-align: middle;
    }
    .cpd-time { font-size: 0.76rem; color: #6e727e; display: block; margin-top: 2px; }
    .cpd-badge { display: inline-flex; align-items: center; justify-content: center; padding: 5px 14px; border-radius: 999px; font-size: 0.76rem; font-weight: 700; min-width: 84px; }
    .cpd-badge.menunggu { background: #fef08a; color: #854d0e; }
    .cpd-badge.disetujui { background: #bbf7d0; color: #166534; }
    .cpd-badge.ditolak { background: #fecaca; color: #991b1b; }
    .cpd-pagination { display: flex; justify-content: flex-end; gap: 8px; margin-top: 18px; }
    .cpd-page-btn { width: 34px; height: 34px; border-radius: 8px; border: 1px solid #d8c9f0; background: #f3f0f8; color: #5b4876; font-weight: 700; cursor: pointer; }
</style>
@endpush

@section('content')
    <h1 class="cpd-title">Catatan Pengeluaran Donasi</h1>

    <div class="cpd-stat-card">
        <div class="cpd-stat-label">Pengeluaran</div>
        <div class="cpd-stat-val">Rp 56.000.000</div>
    </div>

    <div class="cpd-table-card">
        <table class="cpd-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Tanggal &amp; Waktu</th>
                    <th>Kampanye</th>
                    <th>Keterangan</th>
                    <th>Nominal</th>
                    <th>status</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>CPD-20261016-10</td>
                    <td>12 Sep 2026<span class="cpd-time">09:30</span></td>
                    <td>Bantu Korban Banjir Bandang Fontaine</td>
                    <td>Sembako, Peralatan Masak, Air Bersih</td>
                    <td><strong>- Rp 65.000.000</strong></td>
                    <td><span class="cpd-badge menunggu">menunggu</span></td>
                </tr>
                <tr>
                    <td>CPD-20261016-10</td>
                    <td>21 Sep 2026<span class="cpd-time">10:36</span></td>
                    <td>Sumbangan Berkah Panti Asuhan Fathul</td>
                    <td>Sembako &amp; Pakaian Layak</td>
                    <td><strong>-Rp 10.000.000</strong></td>
                    <td><span class="cpd-badge disetujui">disetujui</span></td>
                </tr>
                <tr>
                    <td>CPD-20261016-10</td>
                    <td>01 Okt 2026<span class="cpd-time">12:57</span></td>
                    <td>Penanaman 250.000 pohon di Sumatra</td>
                    <td>Alat Berkebun &amp; Bibit Pohon</td>
                    <td><strong>-Rp 20.000.000</strong></td>
                    <td><span class="cpd-badge disetujui">disetujui</span></td>
                </tr>
                <tr>
                    <td>CPD-20261018-10</td>
                    <td>10 Okt 2026<span class="cpd-time">09:42</span></td>
                    <td>Pengecoran jalan desa purukan</td>
                    <td>Semen, Pasir &amp; Peralatan</td>
                    <td><strong>-Rp 25.000.000</strong></td>
                    <td><span class="cpd-badge disetujui">disetujui</span></td>
                </tr>
                <tr>
                    <td>CPD-20261016-10</td>
                    <td>16 Okt 2026<span class="cpd-time">13:40</span></td>
                    <td>Beasiswa untuk anak-anak desa pelosok</td>
                    <td>Uang tunai, Peralatan Sekolah &amp; Alat Tulis</td>
                    <td><strong>-Rp 17.000.000</strong></td>
                    <td><span class="cpd-badge ditolak">ditolak</span></td>
                </tr>
            </tbody>
        </table>

        <div class="cpd-pagination">
            <button type="button" class="cpd-page-btn">&lsaquo;</button>
            <button type="button" class="cpd-page-btn">1</button>
            <button type="button" class="cpd-page-btn">&rsaquo;</button>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const raw = localStorage.getItem('benevo_new_pencairan');
        if (!raw) return;
        const item = JSON.parse(raw);
        const tbody = document.querySelector('.cpd-table tbody');
        if (tbody && item) {
            const tr = document.createElement('tr');
            tr.innerHTML = `
                <td>${item.id}</td>
                <td>${item.tanggal}<span class="cpd-time">${item.waktu}</span></td>
                <td>${item.kampanye}</td>
                <td>${item.keterangan}</td>
                <td><strong>${item.nominal}</strong></td>
                <td><span class="cpd-badge menunggu">${item.status}</span></td>
            `;
            tbody.insertBefore(tr, tbody.firstChild);
        }
        localStorage.removeItem('benevo_new_pencairan');
    })();
</script>
@endpush
