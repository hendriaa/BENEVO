<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Benevo CMS Platform - Status Pengajuan Pencairan</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #f4effc; color: #1f1b26; min-height: 100vh; }
        .topbar {
            background: #ffffff; border-bottom: 1px solid #e9e2f5; padding: 14px 32px;
            display: flex; align-items: center; justify-content: space-between;
        }
        .topbar-left { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; }
        .brand { display: flex; align-items: center; gap: 10px; text-decoration: none; }
        .brand img { width: 36px; height: 36px; object-fit: contain; }
        .brand-t { font-size: 1.25rem; font-weight: 800; color: #4b2d7a; line-height: 1; }
        .brand-s { font-size: 0.62rem; font-weight: 700; color: #6e727e; letter-spacing: 0.08em; }
        .breadcrumb { display: flex; align-items: center; gap: 10px; font-size: 0.88rem; font-weight: 600; color: #6e727e; }
        .breadcrumb a { color: #6e727e; text-decoration: none; }
        .breadcrumb .current { color: #2d174e; font-weight: 700; }
        .avatar {
            width: 38px; height: 38px; border-radius: 50%; background: #e9e2f5;
            color: #2d174e; font-weight: 800; display: flex; align-items: center; justify-content: center;
        }
        .container { max-width: 820px; margin: 36px auto; padding: 0 20px; }
        .page-title { font-size: 1.55rem; font-weight: 800; color: #2d174e; text-align: center; margin-bottom: 24px; }
        .stats-row { display: flex; justify-content: center; gap: 20px; margin-bottom: 26px; flex-wrap: wrap; }
        .stat-box { background: #ffffff; border-radius: 16px; padding: 18px 26px; min-width: 220px; box-shadow: 0 4px 16px rgba(100,60,150,0.08); }
        .stat-lbl { font-size: 0.78rem; font-weight: 700; color: #6e727e; margin-bottom: 4px; }
        .stat-val { font-size: 1.5rem; font-weight: 800; color: #2d174e; }
        .status-card { background: #ffffff; border-radius: 20px; padding: 28px; box-shadow: 0 4px 20px rgba(100,60,150,0.08); }
        .status-card-head { display: flex; align-items: center; gap: 14px; margin-bottom: 18px; }
        .status-card-title { font-size: 1.35rem; font-weight: 800; color: #2d174e; }
        .badge-diajukan { background: #bbf7d0; color: #166534; padding: 5px 16px; border-radius: 8px; font-size: 0.82rem; font-weight: 700; }
        .summary-table { width: 100%; border-collapse: collapse; border-radius: 10px; overflow: hidden; margin-bottom: 22px; border: 1px solid #d8c9f0; }
        .summary-table th { background: #d6c5f0; color: #2d174e; font-size: 0.8rem; font-weight: 700; padding: 10px 14px; text-align: left; }
        .summary-table td { padding: 14px; font-size: 0.88rem; font-weight: 700; color: #2d174e; background: #ffffff; }
        .bottom-grid { display: grid; grid-template-columns: 1.2fr 1fr; gap: 24px; }
        .sub-lbl { font-size: 0.82rem; font-weight: 700; color: #5b4876; margin-bottom: 8px; }
        .doc-item { padding: 10px 14px; border: 1px solid #d8c9f0; border-radius: 10px; font-size: 0.8rem; margin-bottom: 8px; }
        .status-menunggu { display: inline-flex; align-items: center; gap: 8px; font-size: 0.95rem; font-weight: 800; color: #ca8a04; margin-top: 4px; }
        .dot-yellow { width: 10px; height: 10px; border-radius: 50%; background: #eab308; }
        @media (max-width: 700px) { .bottom-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
    <header class="topbar">
        <div class="topbar-left">
            <a href="{{ route('operator.dashboard') }}" class="brand">
                <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo">
                <div>
                    <div class="brand-t">Benevo</div>
                    <div class="brand-s">CMS PLATFORM</div>
                </div>
            </a>
            <nav class="breadcrumb">
                <span>&rsaquo;</span>
                <a href="{{ route('operator.manajemen-kampanye') }}">Manajemen Kampanye</a>
                <span>&rsaquo;</span>
                <a href="{{ route('operator.detail-kampanye') }}">Detail Kampanye</a>
                <span>&rsaquo;</span>
                <span class="current">Pencairan Dana</span>
            </nav>
        </div>
        <div class="avatar">{{ strtoupper(substr(auth()->user()->name ?? 'O', 0, 1)) }}</div>
    </header>

    <main class="container">
        <h1 class="page-title">Kampanye : {{ request('kampanye', 'Bantu Korban Banjir Bandang Fontaine') }}</h1>

        <div class="stats-row">
            <div class="stat-box">
                <div class="stat-lbl">Total Terkumpul</div>
                <div class="stat-val">{{ request('jumlah', 'Rp 65.000.000') }}</div>
            </div>
            <div class="stat-box">
                <div class="stat-lbl" style="color:#ca8a04;">Pencairan dalam proses &#9201;</div>
                <div class="stat-val" style="color:#eab308;">{{ request('jumlah', 'Rp 65.000.000') }}</div>
            </div>
        </div>

        <div class="status-card">
            <div class="status-card-head">
                <h2 class="status-card-title">Status Pengajuan Pencairan</h2>
                <span class="badge-diajukan">Diajukan</span>
            </div>

            <table class="summary-table">
                <thead>
                    <tr>
                        <th>ID Pengajuan</th>
                        <th>Diajukan</th>
                        <th>Jumlah</th>
                        <th>Rekening Tujuan</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>PD - 2026-267</td>
                        <td>25/11/2026 | 10:39</td>
                        <td>{{ request('jumlah', 'Rp 65.000.000') }}</td>
                        <td>Bank BCA - 70****7890<br><span style="font-weight:500; font-size:0.8rem;">Rasya Defiya</span></td>
                    </tr>
                </tbody>
            </table>

            <div class="bottom-grid">
                <div>
                    <div class="sub-lbl">Dokumen pendukung</div>
                    <div class="doc-item"><strong style="color:#b42318;">PDF</strong> RAB - Bantuan - Logistik - Fontaine.pdf (1.2MB)</div>
                    <div class="doc-item"><strong style="color:#026aa2;">JPG</strong> Nota - Pre-Order - Pembelian Sembako.JPG (840KB)</div>
                </div>
                <div>
                    <div class="sub-lbl">Tujuan Penggunaan Dana</div>
                    <div style="font-weight:700; color:#2d174e; margin-bottom:16px;">{{ request('tujuan', 'Bantuan Logistik dan kebutuhan pokok') }}</div>
                    <div class="sub-lbl">Status <span class="dot-yellow" style="display:inline-block; margin-left:4px;"></span></div>
                    <div class="status-menunggu">Menunggu</div>
                </div>
            </div>
        </div>

        <p style="text-align:center; margin-top:20px; font-size:0.86rem; color:#2d174e; font-weight:500;">
            untuk melihat Queue hasil pengajuan pencairan dana, dapat dilihat dalam
            <a href="{{ route('operator.catatan-pengeluaran-donasi') }}" onclick="saveToCatatanPengeluaran()" style="color:#2d174e; font-weight:800; text-decoration:underline;">Catatan Pengeluaran Donasi</a>
        </p>
    </main>

    <script>
        function saveToCatatanPengeluaran() {
            const item = {
                id: 'PD-2026-267',
                tanggal: '01 Des 2026',
                waktu: '15:35',
                kampanye: "{{ request('kampanye', 'Bantu Korban Banjir Bandang Fontaine') }}",
                keterangan: "{{ request('tujuan', 'Bantuan Logistik dan kebutuhan pokok') }}",
                nominal: "- {{ request('jumlah', 'Rp 65.000.000') }}",
                status: 'menunggu'
            };
            localStorage.setItem('benevo_new_pencairan', JSON.stringify(item));
        }
    </script>
</body>
</html>
