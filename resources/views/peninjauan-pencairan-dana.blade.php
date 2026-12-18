<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Benevo CMS Platform - Peninjauan Pengajuan Pencairan</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-page: #f4effc;
            --bg-card: #ffffff;
            --brand-purple: #64409b;
            --brand-purple-dark: #2d174e;
            --brand-text-dark: #1f1b26;
            --brand-text-muted: #6e727e;
            --brand-border: #e9e2f5;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background-color: var(--bg-page);
            color: var(--brand-text-dark);
            min-height: 100vh;
            -webkit-font-smoothing: antialiased;
        }
        .topbar {
            background: #ffffff;
            border-bottom: 1px solid var(--brand-border);
            padding: 14px 32px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: sticky;
            top: 0;
            z-index: 50;
        }
        .topbar-left {
            display: flex;
            align-items: center;
            gap: 20px;
            flex-wrap: wrap;
        }
        .brand-link {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
        }
        .brand-logo-img {
            width: 36px;
            height: 36px;
            object-fit: contain;
        }
        .brand-title {
            font-size: 1.25rem;
            font-weight: 800;
            color: #4b2d7a;
            line-height: 1;
        }
        .brand-sub {
            font-size: 0.62rem;
            font-weight: 700;
            color: #6e727e;
            letter-spacing: 0.08em;
            margin-top: 2px;
        }
        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 0.9rem;
            font-weight: 600;
            color: #6e727e;
        }
        .breadcrumb a {
            color: #6e727e;
            text-decoration: none;
        }
        .breadcrumb a:hover {
            color: var(--brand-purple-dark);
        }
        .breadcrumb .current {
            color: var(--brand-purple-dark);
            font-weight: 700;
        }
        .avatar-circle {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background: #e9e2f5;
            color: var(--brand-purple-dark);
            font-weight: 800;
            font-size: 0.9rem;
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
        }
        .page-container {
            max-width: 820px;
            margin: 48px auto;
            padding: 0 20px;
        }
        .detail-card {
            background: #ffffff;
            border-radius: 20px;
            padding: 32px;
            box-shadow: 0 10px 30px rgba(75, 45, 122, 0.08);
        }
        .detail-card-title {
            font-size: 1.45rem;
            font-weight: 800;
            color: var(--brand-purple-dark);
            margin-bottom: 20px;
        }
        .detail-table {
            width: 100%;
            border-collapse: collapse;
            border-radius: 10px;
            overflow: hidden;
            margin-bottom: 24px;
            border: 1px solid #d8c9f0;
        }
        .detail-table th {
            background: linear-gradient(90deg, #4b2d7a 0%, #6d48a5 100%);
            color: #ffffff;
            font-size: 0.82rem;
            font-weight: 700;
            padding: 11px 14px;
            text-align: left;
            border-right: 1px solid rgba(255,255,255,0.15);
        }
        .detail-table td {
            padding: 14px;
            font-size: 0.86rem;
            font-weight: 600;
            color: #1f1b26;
            background: #dfd7ec;
            vertical-align: top;
            border-right: 1px solid #c9bce0;
        }
        .detail-table th:last-child,
        .detail-table td:last-child {
            border-right: none;
        }
        .doc-heading {
            font-size: 1.05rem;
            font-weight: 700;
            color: var(--brand-purple-dark);
            margin-bottom: 12px;
        }
        .doc-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-bottom: 28px;
        }
        .doc-card {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 16px;
            border: 1.5px solid #cbbbe6;
            border-radius: 10px;
            background: #ffffff;
            max-width: 440px;
        }
        .doc-badge {
            padding: 6px 8px;
            border-radius: 6px;
            font-size: 0.72rem;
            font-weight: 800;
            flex-shrink: 0;
        }
        .doc-badge.pdf { background: #fee4e2; color: #b42318; }
        .doc-badge.jpg { background: #e0f2fe; color: #026aa2; }
        .doc-name {
            font-size: 0.84rem;
            font-weight: 600;
            color: #2d174e;
        }
        .doc-size {
            font-size: 0.74rem;
            color: #6e727e;
            margin-top: 2px;
        }
        .action-row {
            display: flex;
            gap: 16px;
        }
        .btn-tolak {
            flex: 1;
            padding: 12px 20px;
            border-radius: 10px;
            border: 1.5px solid #f04438;
            background: #ffffff;
            color: #d92d20;
            font-family: inherit;
            font-size: 0.92rem;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.2s;
        }
        .btn-tolak:hover { background: #fef3f2; }
        .btn-setujui {
            flex: 1;
            padding: 12px 20px;
            border-radius: 10px;
            border: none;
            background: #5b3296;
            color: #ffffff;
            font-family: inherit;
            font-size: 0.92rem;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.2s;
        }
        .btn-setujui:hover { background: #48257a; }

        /* Modals */
        .benevo-modal-backdrop {
            position: fixed;
            inset: 0;
            background: rgba(31, 27, 38, 0.55);
            backdrop-filter: blur(3px);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 9999;
            padding: 20px;
        }
        .benevo-modal-backdrop.show { display: flex; }
        .benevo-modal-box {
            background: #ffffff;
            border-radius: 20px;
            width: 100%;
            max-width: 480px;
            padding: 28px;
            box-shadow: 0 20px 50px rgba(45, 23, 78, 0.25);
        }
        .benevo-modal-title { font-size: 1.25rem; font-weight: 800; color: #2d174e; margin-bottom: 4px; }
        .benevo-modal-subtitle { font-size: 0.86rem; font-weight: 600; color: #6e727e; margin-bottom: 18px; }
        .reject-textarea {
            width: 100%;
            min-height: 110px;
            padding: 12px;
            border-radius: 10px;
            border: 1.5px solid #d8c9f0;
            font-family: inherit;
            font-size: 0.86rem;
            resize: vertical;
            outline: none;
            margin-bottom: 12px;
        }
        .reject-textarea:focus { border-color: #64409b; }
        .reject-chips { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }
        .reject-chip {
            padding: 5px 12px;
            border-radius: 999px;
            border: 1px solid #d8c9f0;
            background: #faf8fd;
            font-size: 0.78rem;
            font-weight: 600;
            color: #5b4876;
            cursor: pointer;
        }
        .reject-chip:hover { border-color: #64409b; color: #2d174e; }
        .modal-warning-text { font-size: 0.78rem; color: #6e727e; line-height: 1.4; margin-bottom: 14px; }
        .modal-btn-col { display: flex; flex-direction: column; gap: 10px; }
        .btn-solid-danger {
            width: 100%; padding: 12px 18px; border-radius: 10px; border: none;
            background: #e62e2d; color: #fff; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer;
        }
        .btn-solid-purple {
            width: 100%; padding: 12px 18px; border-radius: 10px; border: none;
            background: #64409b; color: #fff; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer;
        }
        .btn-outline-neutral {
            width: 100%; padding: 11px 18px; border-radius: 10px; border: 1.5px solid #d8c9f0;
            background: #fff; color: #2d174e; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer;
        }
        .approve-info-box {
            background: #faf8fd; border: 1px solid #e9e2f5; border-radius: 12px; padding: 14px 16px; margin-bottom: 16px;
        }
        .approve-info-label { font-size: 0.76rem; font-weight: 700; color: #6e727e; text-transform: uppercase; margin-bottom: 2px; }
        .approve-info-val { font-size: 0.92rem; font-weight: 700; color: #2d174e; margin-bottom: 10px; }
        .approve-nominal { font-size: 1.35rem; font-weight: 800; color: #2d174e; }
        .approve-checklist { display: flex; flex-direction: column; gap: 10px; margin-bottom: 18px; }
        .approve-check-item { display: flex; align-items: flex-start; gap: 10px; font-size: 0.84rem; font-weight: 600; color: #1f1b26; cursor: pointer; }
        .approve-check-item input { margin-top: 3px; accent-color: #64409b; width: 16px; height: 16px; cursor: pointer; }
    </style>
</head>
<body>
    <header class="topbar">
        <div class="topbar-left">
            <a href="{{ route('dashboard') }}" class="brand-link">
                <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo Logo" class="brand-logo-img">
                <div>
                    <div class="brand-title" style="position:relative; display:inline-block; background:linear-gradient(90deg, #533088 0%, #8356b8 50%, #f8df64 100%); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; font-weight:800;">
                        Benevo
                        <span style="position:absolute; top:-2px; right:-13px; width:8px; height:8px; border-radius:50%; background:#f8e473;" aria-hidden="true"></span>
                    </div>
                    <div class="brand-sub" style="color:#533088; font-weight:500; letter-spacing:0.06em;">CMS PLATFORM</div>
                </div>
            </a>
            <nav class="breadcrumb" aria-label="Breadcrumb">
                <span>&rsaquo;</span>
                <a href="{{ route('rekapitulasi-dana') }}">Rekapitulasi Dana</a>
                <span>&rsaquo;</span>
                <a href="{{ route('rekapitulasi-dana') }}#pencairanDana">Pencairan Dana</a>
                <span>&rsaquo;</span>
                <span class="current">Peninjauan pengajuan pencairan</span>
            </nav>
        </div>
        <a href="{{ route('rekapitulasi-dana') }}" class="avatar-circle" title="Admin">
            {{ strtoupper(substr(auth()->user()->name ?? 'A', 0, 1)) }}
        </a>
    </header>

    <main class="page-container">
        <div class="detail-card">
            <h1 class="detail-card-title">Detail pengajuan pencairan dana</h1>

            <table class="detail-table">
                <thead>
                    <tr>
                        <th>Operator</th>
                        <th>Kampanye</th>
                        <th>Rekening Tujuan</th>
                        <th>Tujuan Penggunaan</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>{{ $selectedRequest->operator_name ?? request('operator', '-') }}</td>
                        <td>{{ $selectedRequest->campaign_title ?? request('kampanye', '-') }}</td>
                        <td>{{ request('rekening', 'Rekening Operator Terdaftar') }}</td>
                        <td>{{ $selectedRequest->reason ?? request('tujuan', '-') }}</td>
                    </tr>
                </tbody>
            </table>

            <h2 class="doc-heading">Dokumen Pendukung</h2>
            <div class="doc-list">
                <div class="doc-card" style="cursor:pointer;" onclick="openDocPreviewModal('RAB -Bantuan - Logistik - Fontaine.pdf', 'PDF', '1.2MB')">
                    <span class="doc-badge pdf">PDF</span>
                    <div>
                        <div class="doc-name">RAB - Bantuan - Logistik - Fontaine.pdf</div>
                        <div class="doc-size">1.2MB</div>
                    </div>
                </div>
                <div class="doc-card" style="cursor:pointer;" onclick="openDocPreviewModal('Nota - Pre-Order - Pembelian Sembako.JPG', 'JPG', '840KB')">
                    <span class="doc-badge jpg">JPG</span>
                    <div>
                        <div class="doc-name">Nota - Pre-Order - Pembelian Sembako.JPG</div>
                        <div class="doc-size">840KB</div>
                    </div>
                </div>
            </div>

            <div class="action-row">
                <button type="button" class="btn-tolak" onclick="openModal('tolakModal')">Tolak</button>
                <button type="button" class="btn-setujui" onclick="openModal('setujuModal')">Setujui</button>
            </div>
        </div>
    </main>

    <!-- Pop-up Tolak Pengajuan -->
    <div class="benevo-modal-backdrop" id="tolakModal" role="dialog" aria-modal="true">
        <div class="benevo-modal-box">
            <h2 class="benevo-modal-title">Tolak Pengajuan</h2>
            <p class="benevo-modal-subtitle">{{ $selectedRequest ? 'PD-' . $selectedRequest->id : request('id', '-') }}</p>

            <form method="POST" action="{{ route('admin.pencairan.tolak', ['id' => $selectedRequest->id ?? 0]) }}">
                @csrf
                <label for="tolakReasonInput" style="display:block; font-size:0.86rem; font-weight:700; color:#2d174e; margin-bottom:8px;">Alasan Penolakan (wajib)</label>
                <textarea id="tolakReasonInput" name="reason" class="reject-textarea" placeholder="Tuliskan alasan penolakan..." required></textarea>

                <div class="reject-chips">
                    <span class="reject-chip" onclick="setRejectReason('Nota tidak sesuai RAB')">Nota tidak sesuai RAB</span>
                    <span class="reject-chip" onclick="setRejectReason('Dokumen tidak valid')">Dokumen tidak valid</span>
                </div>

                <p class="modal-warning-text">Alasan yang ditampilkan akan <strong>terlihat oleh operator dalam Catatan Pengeluaran Donasi dalam status ditolak.</strong></p>

                <div class="modal-btn-col">
                    <button type="submit" class="btn-solid-danger">Tolak Pengajuan</button>
                    <button type="button" class="btn-outline-neutral" onclick="closeModal('tolakModal')">Batal</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Pop-up Setujui & Cairkan -->
    <div class="benevo-modal-backdrop" id="setujuModal" role="dialog" aria-modal="true">
        <div class="benevo-modal-box">
            <h2 class="benevo-modal-title">Setujui &amp; Cairkan</h2>
            <p class="benevo-modal-subtitle">{{ $selectedRequest ? 'PD-' . $selectedRequest->id : request('id', '-') }}</p>

            <div class="approve-info-box">
                <div class="approve-info-label">Rekening Tujuan</div>
                <div class="approve-info-val">{{ request('rekening', 'Rekening Operator Terdaftar') }}</div>
                <div class="approve-info-label">Nominal</div>
                <div class="approve-nominal">Rp {{ number_format($selectedRequest->amount ?? 0, 0, ',', '.') }}</div>
            </div>

            <div class="approve-checklist">
                <label class="approve-check-item">
                    <input type="checkbox" class="approve-check">
                    <span>Saya sudah melihat rincian dokumen pendukung.</span>
                </label>
                <label class="approve-check-item">
                    <input type="checkbox" class="approve-check">
                    <span>Nominal yang diajukan sesuai dengan target Kampanye.</span>
                </label>
                <label class="approve-check-item">
                    <input type="checkbox" class="approve-check">
                    <span>Tujuan Penggunaan Dana sesuai dalam tujuan kampanye.</span>
                </label>
                <label class="approve-check-item">
                    <input type="checkbox" class="approve-check">
                    <span>Rekening Operator untuk pencairan dana sesuai dan valid.</span>
                </label>
            </div>

            <div id="setujuWarning" style="display:none; background:#fef3f2; border:1px solid #fecdca; color:#b42318; padding:10px 14px; border-radius:10px; font-size:0.82rem; font-weight:600; margin-bottom:14px;">
                Harap centang semua poin verifikasi terlebih dahulu sebelum menyetujui.
            </div>

            <form id="setujuForm" method="POST" action="{{ route('admin.pencairan.setujui', ['id' => $selectedRequest->id ?? 0]) }}">
                @csrf
                <div class="modal-btn-col">
                    <button type="button" class="btn-solid-purple" onclick="const checks = document.querySelectorAll('.approve-check'); const allChecked = Array.from(checks).every(c => c.checked); if (!allChecked) { document.getElementById('setujuWarning').style.display = 'block'; return; } document.getElementById('setujuForm').submit();">Setujui</button>
                    <button type="button" class="btn-outline-neutral" onclick="closeModal('setujuModal')">Batal</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openModal(id) {
            document.getElementById(id).classList.add('show');
        }
        function closeModal(id) {
            document.getElementById(id).classList.remove('show');
        }
        function setRejectReason(text) {
            document.getElementById('tolakReasonInput').value = text;
        }
        function savePencairanStatus(status) {
            const id = "{{ request('id', 'PD-2026-041') }}";
            const statuses = JSON.parse(localStorage.getItem('benevo_pencairan_statuses') || '{}');
            statuses[id] = status;
            localStorage.setItem('benevo_pencairan_statuses', JSON.stringify(statuses));
        }
        function submitTolak() {
            const reason = document.getElementById('tolakReasonInput').value.trim();
            if (!reason) {
                alert('Silakan isi alasan penolakan terlebih dahulu.');
                return;
            }
            savePencairanStatus('ditolak');
            window.location.href = "{{ route('rekapitulasi-dana') }}";
        }
        function openDocPreviewModal(name, type, size) {
            let modal = document.getElementById('docPreviewModal');
            if (!modal) {
                modal = document.createElement('div');
                modal.id = 'docPreviewModal';
                modal.style.cssText = 'display:none; position:fixed; inset:0; background:rgba(28,16,51,0.45); backdrop-filter:blur(3px); z-index:9999; align-items:center; justify-content:center; padding:20px;';
                modal.onclick = function (e) { if (e.target === modal) closeDocPreviewModal(); };
                modal.innerHTML = `
                    <div style="background:#ffffff; border-radius:20px; width:100%; max-width:640px; padding:24px 28px; box-shadow:0 20px 50px rgba(45,27,78,0.22);">
                        <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:18px;">
                            <h3 id="docPreviewTitle" style="font-size:1.05rem; font-weight:800; color:#311e54; margin:0;"></h3>
                            <button type="button" onclick="closeDocPreviewModal()" style="width:32px; height:32px; border-radius:8px; border:none; background:#f3effa; color:#49297a; font-size:1.1rem; font-weight:700; cursor:pointer; display:flex; align-items:center; justify-content:center;">&times;</button>
                        </div>
                        <div style="border:1.5px dashed #cfc0ea; border-radius:14px; padding:56px 24px; text-align:center;">
                            <div id="docPreviewName" style="font-size:1.05rem; font-weight:800; color:#311e54; margin-bottom:6px;"></div>
                            <div id="docPreviewMeta" style="font-size:0.85rem; color:#7c748c; margin-bottom:10px;"></div>
                            <div style="font-size:0.82rem; font-weight:600; color:#6d44b8;">Pratinjau dokumen ditampilkan langsung di halaman ini</div>
                        </div>
                    </div>
                `;
                document.body.appendChild(modal);
            }
            document.getElementById('docPreviewTitle').textContent = name;
            document.getElementById('docPreviewName').textContent = name;
            document.getElementById('docPreviewMeta').textContent = type + ' • ' + size;
            modal.style.display = 'flex';
        }
        function closeDocPreviewModal() {
            const modal = document.getElementById('docPreviewModal');
            if (modal) modal.style.display = 'none';
        }
        function submitSetuju() {
            const checks = document.querySelectorAll('#setujuModal .approve-check');
            const warning = document.getElementById('setujuWarning');
            if (!Array.from(checks).every(cb => cb.checked)) {
                warning.style.display = 'block';
                return;
            }
            warning.style.display = 'none';
            savePencairanStatus('disetujui');
            window.location.href = "{{ route('rekapitulasi-dana') }}";
        }
        document.querySelectorAll('#setujuModal .approve-check').forEach(cb => {
            cb.addEventListener('change', function () {
                const checks = document.querySelectorAll('#setujuModal .approve-check');
                if (Array.from(checks).every(c => c.checked)) {
                    document.getElementById('setujuWarning').style.display = 'none';
                }
            });
        });
        document.querySelectorAll('.benevo-modal-backdrop').forEach(b => {
            b.addEventListener('click', function (e) {
                if (e.target === this) this.classList.remove('show');
            });
        });
    </script>
</body>
</html>
