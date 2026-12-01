@extends('layouts.app')

@section('title', 'Manajemen Kampanye Operator')

@push('styles')
<style>
    .op-mk-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .op-btn-buat {
        display: inline-flex; align-items: center; gap: 10px;
        background: #8b5cf6; color: #ffffff; text-decoration: none;
        padding: 12px 24px; border-radius: 12px; font-size: 0.96rem; font-weight: 700;
        box-shadow: 0 4px 14px rgba(139, 92, 246, 0.28); margin-bottom: 18px;
        transition: background 0.2s;
    }
    .op-btn-buat:hover { background: #7c3aed; }
    .op-filter-row { display: flex; gap: 12px; margin-bottom: 20px; flex-wrap: wrap; }
    .op-filter-select {
        padding: 8px 18px; border-radius: 999px; border: 1px solid #d8c9f0;
        background: #ffffff; color: #2d174e; font-family: inherit; font-size: 0.85rem; font-weight: 600;
        outline: none; cursor: pointer;
    }
    .op-table-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06);
    }
    .op-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
    .op-table thead th {
        background: #c5a8f0; color: #2d174e; font-size: 0.84rem; font-weight: 800;
        padding: 13px 16px; text-align: left; border-right: 1px solid rgba(255,255,255,0.4);
    }
    .op-table thead th:last-child { border-right: none; }
    .op-table tbody td {
        padding: 14px 16px; border-bottom: 1px solid #f0e8fc; font-size: 0.85rem; color: #1f1b26; vertical-align: middle;
    }
    .op-camp-cell { display: flex; align-items: center; gap: 12px; }
    .op-camp-thumb { width: 40px; height: 40px; border-radius: 8px; object-fit: cover; background: #ede5fa; flex-shrink: 0; }
    .op-camp-name { font-weight: 700; color: #2d174e; text-decoration: underline; }
    .op-dana-raised { font-weight: 800; color: #5b3296; }
    .op-dana-target { font-size: 0.78rem; color: #6e727e; }
    .op-badge { display: inline-flex; align-items: center; justify-content: center; padding: 5px 14px; border-radius: 999px; font-size: 0.76rem; font-weight: 700; min-width: 84px; }
    .op-badge.aktif { background: #a7f3d0; color: #065f46; }
    .op-badge.dibekukan { background: #bae6fd; color: #075985; }
    .op-badge.selesai { background: #fef08a; color: #854d0e; }
    .op-badge.menunggu { background: #fed7aa; color: #9a3412; }
    .op-pagination { display: flex; justify-content: flex-end; gap: 8px; margin-top: 18px; }
    .op-page-btn { width: 34px; height: 34px; border-radius: 8px; border: 1px solid #d8c9f0; background: #f3f0f8; color: #5b4876; font-weight: 700; cursor: pointer; }
</style>
@endpush

@section('content')
    <h1 class="op-mk-title">Manajemen Kampanye</h1>

    <a href="{{ route('operator.buat-kampanye') }}" class="op-btn-buat">
        <span>+</span>
        <span>Buat Kampanye</span>
    </a>

    <div class="op-filter-row">
        <select class="op-filter-select" id="opFilterKategori">
            <option value="">Kategori</option>
            <option value="Bencana Alam">Bencana Alam</option>
            <option value="Panti Asuhan">Panti Asuhan</option>
            <option value="Infrastruktur Umum">Infrastruktur Umum</option>
            <option value="Lingkungan">Lingkungan</option>
            <option value="Pendidikan">Pendidikan</option>
        </select>
        <select class="op-filter-select" id="opFilterStatus">
            <option value="">Status</option>
            <option value="Aktif">Aktif</option>
            <option value="Dibekukan">Dibekukan</option>
            <option value="Selesai">Selesai</option>
            <option value="Menunggu">Menunggu</option>
        </select>
    </div>

    <div class="op-table-card">
        <table class="op-table" id="opCampaignTable">
            <thead>
                <tr>
                    <th>Kampanye</th>
                    <th>Dana Terkumpul</th>
                    <th>Kategori</th>
                    <th>Sisa Waktu</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <tr data-kategori="Bencana Alam" data-status="Aktif">
                    <td>
                        <div class="op-camp-cell">
                            <img src="https://images.unsplash.com/photo-1547683905-f686c993aae5?auto=format&fit=crop&w=100&q=80" alt="Thumb" class="op-camp-thumb">
                            <a href="{{ route('operator.detail-kampanye', ['kampanye' => 'Bantu Korban Banjir Bandang Fontaine', 'kategori' => 'Bencana Alam', 'target' => 'Rp65.000.000']) }}" class="op-camp-name">Bantu Korban Banjir Bandang Fontaine</a>
                        </div>
                    </td>
                    <td><div class="op-dana-raised">40.000.000/</div><div class="op-dana-target">65.000.000</div></td>
                    <td>Bencana Alam</td>
                    <td>4 hari</td>
                    <td><span class="op-badge aktif">Aktif</span></td>
                </tr>
                <tr data-kategori="Panti Asuhan" data-status="Dibekukan">
                    <td>
                        <div class="op-camp-cell">
                            <img src="https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?auto=format&fit=crop&w=100&q=80" alt="Thumb" class="op-camp-thumb">
                            <span class="op-camp-name">Sumbangan Berkah Panti Asuhan Fathul</span>
                        </div>
                    </td>
                    <td><div class="op-dana-raised">43.500.000/</div><div class="op-dana-target">65.000.000</div></td>
                    <td>Panti Asuhan</td>
                    <td>dihentikan</td>
                    <td><span class="op-badge dibekukan">dibekukan</span></td>
                </tr>
                <tr data-kategori="Infrastruktur Umum" data-status="Selesai">
                    <td>
                        <div class="op-camp-cell">
                            <img src="https://images.unsplash.com/photo-1590496793929-36417d3117de?auto=format&fit=crop&w=100&q=80" alt="Thumb" class="op-camp-thumb">
                            <span class="op-camp-name">Pengecoran jalan desa purukan</span>
                        </div>
                    </td>
                    <td><div class="op-dana-raised">51.900.000/</div><div class="op-dana-target">67.000.000</div></td>
                    <td>Infrastruktur Umum</td>
                    <td>5 hari</td>
                    <td><span class="op-badge selesai">Selesai</span></td>
                </tr>
                <tr data-kategori="Lingkungan" data-status="Aktif">
                    <td>
                        <div class="op-camp-cell">
                            <img src="https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?auto=format&fit=crop&w=100&q=80" alt="Thumb" class="op-camp-thumb">
                            <span class="op-camp-name">Penanaman 250.000 pohon di Sumatra</span>
                        </div>
                    </td>
                    <td><div class="op-dana-raised">89.300.000/</div><div class="op-dana-target">100.000.000</div></td>
                    <td>Lingkungan</td>
                    <td>10 hari</td>
                    <td><span class="op-badge aktif">Aktif</span></td>
                </tr>
                <tr data-kategori="Pendidikan" data-status="Menunggu">
                    <td>
                        <div class="op-camp-cell">
                            <img src="https://images.unsplash.com/photo-1503676260728-1c00da094a0b?auto=format&fit=crop&w=100&q=80" alt="Thumb" class="op-camp-thumb">
                            <span class="op-camp-name">Beasiswa untuk anak-anak desa pelosok</span>
                        </div>
                    </td>
                    <td><div class="op-dana-raised">57.790.000/</div><div class="op-dana-target">90.000.000</div></td>
                    <td>Pendidikan</td>
                    <td>20 hari</td>
                    <td><span class="op-badge menunggu">Menunggu</span></td>
                </tr>
            </tbody>
        </table>

        <div class="op-pagination">
            <button type="button" class="op-page-btn">&lsaquo;</button>
            <button type="button" class="op-page-btn">1</button>
            <button type="button" class="op-page-btn">&rsaquo;</button>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const katSel = document.getElementById('opFilterKategori');
        const statSel = document.getElementById('opFilterStatus');
        function applyFilter() {
            const k = katSel.value;
            const s = statSel.value;
            document.querySelectorAll('#opCampaignTable tbody tr').forEach(row => {
                const matchK = !k || row.dataset.kategori === k;
                const matchS = !s || row.dataset.status === s;
                row.style.display = (matchK && matchS) ? '' : 'none';
            });
        }
        katSel?.addEventListener('change', applyFilter);
        statSel?.addEventListener('change', applyFilter);
    })();
</script>
@endpush
