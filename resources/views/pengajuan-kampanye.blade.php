@extends('layouts.app')

@section('title', 'Pengajuan Kampanye')

@push('styles')
<style>
        :root {
            --bg-page: #f2ecfa;
            --bg-sidebar: #ffffff;
            --bg-card: #ffffff;
            --brand-purple: #855cb8;
            --brand-purple-dark: #2d164d;
            --brand-purple-heading: #2d174e;
            --brand-text-dark: #1f1b26;
            --brand-text-muted: #6e727e;
            --brand-border: #ede6f5;
            --accent-green-bg: #daf7e5;
            --accent-green-text: #199447;
            --accent-peach-bg: #fde8db;
            --accent-peach-text: #cb5d2c;
            --accent-gray-bg: #ebe5f5;
            --accent-gray-text: #6c5490;
            --accent-red: #df584f;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
        }

        body {
            background-color: var(--bg-page);
            color: var(--brand-text-dark);
            min-height: 100vh;
            display: flex;
            -webkit-font-smoothing: antialiased;
        }

        /* ========== SIDEBAR ========== */
        .sidebar {
            width: 275px;
            max-width: 275px;
            background-color: var(--bg-sidebar);
            border-right: 1px solid var(--brand-border);
            display: flex;
            flex-direction: column;
            padding: 28px 20px 24px 20px;
            flex-shrink: 0;
            min-height: 100vh;
            height: 100vh;
            position: sticky;
            top: 0;
            align-self: flex-start;
            overflow-y: auto;
            z-index: 100;
        }

        .sidebar::-webkit-scrollbar {
            width: 4px;
        }

        .sidebar::-webkit-scrollbar-thumb {
            background: #e5daf3;
            border-radius: 4px;
        }

        .sidebar-brand {
            display: flex;
            align-items: center;
            gap: 12px;
            padding-left: 0;
            text-decoration: none;
        }

        .brand-logo-badge {
            width: 38px;
            height: 38px;
            background: transparent;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: none;
            flex-shrink: 0;
            overflow: hidden;
        }

        .brand-logo-badge img {
            width: 100%;
            height: 100%;
            display: block;
            object-fit: contain;
        }

        .brand-text-block {
            display: flex;
            flex-direction: column;
        }

        .brand-wordmark-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
        }

        .brand-wordmark {
            font-size: 1.65rem;
            font-weight: 800;
            letter-spacing: -0.025em;
            line-height: 1;
        }

        .brand-gradient {
            background: linear-gradient(90deg,
                #502b8d 0%,
                #593393 20%,
                #724da0 38%,
                #9670b3 56%,
                #b695b3 68%,
                #cbb082 82%,
                #ead45e 100%
            );
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .brand-yellow-dot {
            position: absolute;
            top: 1px;
            right: -10px;
            width: 7px;
            height: 7px;
            background-color: #f6e474;
            border-radius: 50%;
        }

        .brand-platform-sub {
            font-size: 0.65rem;
            font-weight: 800;
            letter-spacing: 0.08em;
            color: #796696;
            margin-top: 3px;
            text-transform: uppercase;
        }

        /* Modus Operasi */
        .mode-banner {
            margin-top: 24px;
            background-color: #f0e8fc;
            border-radius: 12px;
            padding: 12px 14px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .mode-left {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .mode-dot {
            width: 10px;
            height: 10px;
            background-color: #6a3ab2;
            border-radius: 50%;
        }

        .mode-title {
            font-size: 0.88rem;
            font-weight: 700;
            color: #3b2260;
            line-height: 1.2;
        }

        .mode-sub {
            font-size: 0.76rem;
            color: #7d6b97;
            font-weight: 500;
        }

        .mode-badge {
            background-color: var(--accent-peach-bg);
            color: var(--accent-peach-text);
            font-size: 0.72rem;
            font-weight: 700;
            padding: 3px 8px;
            border-radius: 6px;
        }

        /* Navigation Links */
        .nav-section {
            margin-top: 24px;
        }

        .nav-section-title {
            font-size: 0.85rem;
            font-weight: 600;
            color: #747783;
            margin-bottom: 12px;
            padding-left: 8px;
        }

        .nav-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 16px;
            border-radius: 10px;
            text-decoration: none;
            font-size: 0.92rem;
            font-weight: 600;
            color: #555966;
            transition: all 0.2s ease;
        }

        .nav-link svg {
            width: 20px;
            height: 20px;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
            flex-shrink: 0;
        }

        .nav-link:hover {
            background-color: #f6f0fc;
            color: #61389e;
        }

        .nav-link.active {
            background-color: var(--brand-purple);
            color: #ffffff;
            box-shadow: 0 4px 14px rgba(133, 92, 184, 0.35);
        }

        .nav-link.active svg {
            stroke: #ffffff;
        }

        /* Sidebar Footer Logout */
        .sidebar-footer {
            margin-top: auto;
            padding-top: 24px;
        }

        .logout-btn {
            display: flex;
            align-items: center;
            gap: 12px;
            background: none;
            border: none;
            cursor: pointer;
            padding: 10px 14px;
            border-radius: 10px;
            width: 100%;
            font-family: inherit;
            transition: all 0.2s ease;
            text-align: left;
        }

        .logout-btn:hover {
            background-color: #fff1f1;
        }

        .logout-btn svg {
            width: 20px;
            height: 20px;
            stroke: #1f1f1f;
            flex-shrink: 0;
            transition: stroke 0.2s;
        }

        .logout-btn span {
            font-size: 0.95rem;
            font-weight: 700;
            color: #db6e6e;
            transition: color 0.2s;
        }

        .logout-btn:hover svg {
            stroke: #d33838;
        }

        .logout-btn:hover span {
            color: #d33838;
        }

        /* ========== MAIN WRAPPER ========== */
        .main-wrapper {
            flex: 1;
            display: flex;
            flex-direction: column;
            min-width: 0;
            overflow-x: hidden;
        }

        /* Topbar Header */
        .topbar {
            height: 72px;
            background-color: #ffffff;
            border-bottom: 1px solid var(--brand-border);
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 36px;
            gap: 20px;
            flex-shrink: 0;
        }

        .search-container {
            position: relative;
            width: 100%;
            max-width: 380px;
        }

        .search-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: #9ea2ae;
            display: flex;
            align-items: center;
            pointer-events: none;
        }

        .search-icon svg {
            width: 18px;
            height: 18px;
        }

        .search-input {
            width: 100%;
            height: 42px;
            background-color: #fbf9fd;
            border: 1px solid #ece4f5;
            border-radius: 9999px;
            padding: 0 16px 0 40px;
            font-size: 0.88rem;
            color: #2b2e38;
            outline: none;
            transition: all 0.2s;
        }

        .search-input:focus {
            background-color: #ffffff;
            border-color: var(--brand-purple);
            box-shadow: 0 0 0 2px rgba(133, 92, 184, 0.15);
        }

        .search-input::placeholder {
            color: #9fa3af;
        }

        .topbar-right {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .date-picker-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            height: 40px;
            padding: 0 14px;
            background-color: #ffffff;
            border: 1px solid #e7dff2;
            border-radius: 8px;
            font-size: 0.82rem;
            font-weight: 600;
            color: #4b4f5a;
            cursor: pointer;
            transition: background 0.15s;
        }

        .date-picker-btn:hover {
            background-color: #faf7fd;
        }

        .date-picker-btn svg {
            width: 16px;
            height: 16px;
            color: #7957a7;
        }

        .icon-action-btn {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            background: #ffffff;
            border: 1px solid #e7dff2;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            color: #555866;
            position: relative;
            transition: all 0.15s;
        }

        .icon-action-btn:hover {
            background-color: #faf7fd;
            color: var(--brand-purple);
        }

        .icon-action-btn svg {
            width: 18px;
            height: 18px;
        }

        .notif-badge-dot {
            position: absolute;
            top: 7px;
            right: 7px;
            width: 7px;
            height: 7px;
            background-color: #e24b42;
            border-radius: 50%;
            border: 1.5px solid #ffffff;
        }

        .help-action-btn {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            background: #8b5fc2;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            color: #ffffff;
            font-size: 0.95rem;
            font-weight: 700;
            transition: background 0.15s;
        }

        .help-action-btn:hover {
            background-color: #794ea8;
        }

        .profile-pill {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-left: 6px;
            cursor: pointer;
        }

        .profile-avatar {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background-color: #dfd2f5;
            object-fit: cover;
            border: 2px solid #ede4f8;
        }

        .profile-info {
            display: flex;
            flex-direction: column;
        }

        .profile-name {
            font-size: 0.86rem;
            font-weight: 700;
            color: #232227;
            line-height: 1.2;
        }

        .profile-role {
            font-size: 0.72rem;
            font-weight: 500;
            color: #797c88;
        }

        /* ========== CONTENT AREA ========== */
        .content-area {
            padding: 30px 36px 40px 36px;
            display: flex;
            flex-direction: column;
            gap: 22px;
        }

        .page-title {
            font-size: 2.1rem;
            font-weight: 800;
            color: var(--brand-purple-heading);
            letter-spacing: -0.025em;
        }

        /* Filter Pills Row */
        .filter-pills-row {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .pill-btn-active {
            background-color: #5c3899;
            color: #ffffff;
            border: none;
            padding: 8px 20px;
            border-radius: 9999px;
            font-size: 0.88rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .pill-btn-active:hover {
            background-color: #4c2d82;
        }

        .pill-dropdown-btn {
            background-color: #ece4fa;
            color: #5c3899;
            border: none;
            padding: 8px 18px;
            border-radius: 9999px;
            font-size: 0.88rem;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s ease;
        }

        .pill-dropdown-btn:hover {
            background-color: #e2d6f5;
        }

        .pill-dropdown-btn svg {
            width: 13px;
            height: 13px;
            stroke: currentColor;
            fill: none;
            stroke-width: 2.5;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* Table Card */
        .table-card {
            background-color: var(--bg-card);
            border-radius: 24px;
            padding: 28px 30px 24px 30px;
            box-shadow: 0 4px 20px rgba(100, 60, 150, 0.07);
        }

        .table-card-title {
            font-size: 1.55rem;
            font-weight: 800;
            color: var(--brand-purple-heading);
            letter-spacing: -0.02em;
            margin-bottom: 22px;
        }

        /* Table styling */
        .submission-table {
            width: 100%;
            border-collapse: collapse;
        }

        .submission-table thead tr {
            background-color: #c8b7ea;
        }

        .submission-table thead th {
            padding: 14px 18px;
            text-align: left;
            font-size: 0.88rem;
            font-weight: 800;
            color: #211638;
            white-space: nowrap;
        }

        .submission-table thead th:first-child {
            border-radius: 12px 0 0 12px;
        }

        .submission-table thead th:last-child {
            border-radius: 0 12px 12px 0;
            text-align: center;
        }

        .submission-table tbody tr {
            border-bottom: 1px solid #f2ecfb;
            transition: background 0.15s;
        }

        .submission-table tbody tr:hover {
            background-color: #faf7ff;
        }

        .submission-table tbody tr:last-child {
            border-bottom: none;
        }

        .submission-table tbody td {
            padding: 18px 18px;
            font-size: 0.88rem;
            color: #2e2d35;
            vertical-align: middle;
        }

        .td-pengaju {
            font-weight: 600;
            color: #2b2933;
        }

        .td-kampanye {
            font-weight: 500;
            color: #2b2933;
        }

        .td-kategori {
            color: #3b3745;
        }

        .td-dikirim {
            color: #3b3745;
            white-space: nowrap;
        }

        .td-action {
            text-align: center;
        }

        /* Detail Action Buttons */
        .btn-periksa-outline {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 6px 20px;
            border-radius: 8px;
            border: 1.5px solid #855cb8;
            background-color: #ffffff;
            color: #643fa3;
            font-size: 0.82rem;
            font-weight: 700;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.15s ease;
        }

        .btn-periksa-outline:hover {
            background-color: #412275;
            border-color: #412275;
            color: #ffffff;
            box-shadow: 0 4px 12px rgba(65, 34, 117, 0.25);
        }

        .btn-periksa-solid {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 7px 22px;
            border-radius: 8px;
            border: none;
            background-color: #522f8f;
            color: #ffffff;
            font-size: 0.82rem;
            font-weight: 700;
            text-decoration: none;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(82, 47, 143, 0.3);
            transition: all 0.15s ease;
        }

        .btn-periksa-solid:hover {
            background-color: #412275;
            transform: translateY(-1px);
            box-shadow: 0 6px 16px rgba(82, 47, 143, 0.4);
        }

        /* Table Footer */
        .table-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 24px;
            padding-top: 18px;
            border-top: 1px solid #f0eafa;
        }

        .table-info {
            font-size: 0.85rem;
            color: #6e727e;
        }

        .table-info strong {
            color: #2e2d35;
            font-weight: 700;
        }

        .pagination {
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .page-btn {
            width: 34px;
            height: 34px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.85rem;
            font-weight: 600;
            border: 1.5px solid #e0d8f0;
            background: #ffffff;
            color: #555776;
            cursor: pointer;
            transition: all 0.15s;
        }

        .page-btn svg {
            width: 15px;
            height: 15px;
            stroke: currentColor;
            fill: none;
            stroke-width: 2.5;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .page-btn:hover {
            background-color: #f3ecfc;
            border-color: var(--brand-purple);
            color: var(--brand-purple);
        }

        .page-btn.active {
            background-color: #a891ce;
            border-color: #a891ce;
            color: #ffffff;
        }

        /* Modal Logout Styles */
        .logout-modal-backdrop {
            position: fixed;
            inset: 0;
            background: rgba(30, 20, 50, 0.45);
            backdrop-filter: blur(2px);
            -webkit-backdrop-filter: blur(2px);
            z-index: 99999;
            display: none;
            align-items: center;
            justify-content: center;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.25s ease;
        }

        .logout-modal-backdrop.show {
            display: flex !important;
            opacity: 1 !important;
            pointer-events: auto !important;
        }

        .logout-modal-card {
            background: #ffffff;
            width: 90%;
            max-width: 580px;
            border-radius: 28px;
            padding: 38px 40px 34px 40px;
            box-shadow: 0 25px 60px -10px rgba(0, 0, 0, 0.22);
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            transform: scale(0.92);
            transition: transform 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .logout-modal-backdrop.show .logout-modal-card {
            transform: scale(1);
        }

        .logout-modal-logo {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 4px;
            margin-bottom: 20px;
        }

        .logout-modal-logo-img {
            width: 48px;
            height: 48px;
            object-fit: contain;
            display: block;
        }

        .logout-modal-logo-text {
            font-size: 1.55rem;
            font-weight: 800;
            letter-spacing: -0.025em;
            background: linear-gradient(90deg, #502b8d 0%, #855cb8 50%, #e2c044 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            display: inline-block;
            line-height: 1.2;
        }

        .logout-modal-title {
            font-size: 1.7rem;
            font-weight: 800;
            color: #1f1b26;
            margin-bottom: 30px;
            letter-spacing: -0.02em;
        }

        .logout-modal-actions {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            width: 100%;
        }

        .logout-btn-cancel {
            height: 54px;
            border-radius: 16px;
            border: 2px solid #cfcfcf;
            background: #ffffff;
            color: #4a4e5a;
            font-size: 1.45rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
            font-family: inherit;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .logout-btn-cancel:hover {
            background-color: #f5f5f7;
            border-color: #b0b0b0;
            color: #222;
        }

        .logout-btn-confirm {
            height: 54px;
            border-radius: 16px;
            border: none;
            background: #ff4040;
            color: #ffffff;
            font-size: 1.45rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s ease;
            font-family: inherit;
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            box-shadow: 0 6px 18px rgba(255, 64, 64, 0.35);
        }

        .logout-btn-confirm:hover {
            background: #e62e2e;
            transform: translateY(-1px);
            box-shadow: 0 8px 22px rgba(255, 64, 64, 0.45);
        }
    </style>
@endpush

@section('content')
<h1 class="page-title">Pengajuan Kampanye</h1>

        <!-- Table Card -->
        <div class="table-card">
            <div class="table-card-title">Kampanye</div>

            <table class="submission-table">
                <thead>
                    <tr>
                        <th>Pengaju</th>
                        <th>Kampanye</th>
                        <th>Kategori</th>
                        <th>Dikirim</th>
                        <th>Detail</th>
                    </tr>
                </thead>
                <tbody>
                    <!-- Row 1 -->
                    <tr>
                        <td class="td-pengaju">Jerehmy Owen</td>
                        <td class="td-kampanye">Reboisasi Hutan Indonesia</td>
                        <td class="td-kategori">Lingkungan</td>
                        <td class="td-dikirim">09/10/2026</td>
                        <td class="td-action">
                            <a href="{{ route('detail-pengajuan-kampanye') }}" class="btn-periksa-outline">Periksa</a>
                        </td>
                    </tr>
                    <!-- Row 2 -->
                    <tr>
                        <td class="td-pengaju">Harelyn Laluan Madani</td>
                        <td class="td-kampanye">Bantuan Operasi Kanker Pak Anton</td>
                        <td class="td-kategori">Bantuan Medis</td>
                        <td class="td-dikirim">19/10/2026</td>
                        <td class="td-action">
                            <a href="{{ route('detail-pengajuan-kampanye') }}" class="btn-periksa-outline">Periksa</a>
                        </td>
                    </tr>
                    <!-- Row 3 -->
                    <tr>
                        <td class="td-pengaju">Nuraini</td>
                        <td class="td-kampanye">Bantu Operasi Jantung Adik Vasya</td>
                        <td class="td-kategori">Balita dan Anak Sakit</td>
                        <td class="td-dikirim">24/10/2026</td>
                        <td class="td-action">
                            <a href="{{ route('detail-pengajuan-kampanye') }}" class="btn-periksa-outline">Periksa</a>
                        </td>
                    </tr>
                    <!-- Row 4 (Active / Highlighted with solid purple button) -->
                    <tr>
                        <td class="td-pengaju">Vinka Fatma</td>
                        <td class="td-kampanye">Banjir Bandang Fontaine</td>
                        <td class="td-kategori">Bencana Alam</td>
                        <td class="td-dikirim">30/09/2026</td>
                        <td class="td-action">
                            <a href="{{ route('detail-pengajuan-kampanye') }}" class="btn-periksa-outline">Periksa</a>
                        </td>
                    </tr>
                    <!-- Row 5 -->
                    <tr>
                        <td class="td-pengaju">Farah Qanita</td>
                        <td class="td-kampanye">Mengadopsi Orang Utan</td>
                        <td class="td-kategori">Menolong Hewan</td>
                        <td class="td-dikirim">05/10/2026</td>
                        <td class="td-action">
                            <a href="{{ route('detail-pengajuan-kampanye') }}" class="btn-periksa-outline">Periksa</a>
                        </td>
                    </tr>
                </tbody>
            </table>

            <!-- Table Footer -->
            <div class="table-footer">
                <div class="table-info">
                    Menampilkan <strong>5</strong> dari <strong>115</strong> Lainnya
                </div>
                <div class="pagination">
                    <button class="page-btn">
                        <svg viewBox="0 0 24 24"><polyline points="15 18 9 12 15 6"/></svg>
                    </button>
                    <button class="page-btn active">1</button>
                    <button class="page-btn">
                        <svg viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg>
                    </button>
                </div>
            </div>
        </div>
@endsection

@push('scripts')
<script>
    (function () {
        const handled = JSON.parse(localStorage.getItem('benevo_handled_submissions') || '[]');
        const handledNames = handled.map(item => item.kampanye);

        document.querySelectorAll('table tbody tr').forEach(row => {
            const cells = row.querySelectorAll('td');
            if (cells.length >= 4) {
                const pengaju = cells[0].textContent.trim();
                const kampanye = cells[1].textContent.trim();
                const kategori = cells[2].textContent.trim();
                const dikirim = cells[3].textContent.trim();

                if (handledNames.includes(kampanye)) {
                    row.remove();
                    return;
                }

                const link = row.querySelector('a.btn-periksa-outline, a.btn-periksa-solid');
                if (link) {
                    const params = new URLSearchParams({ pengaju, kampanye, kategori, dikirim });
                    link.href = link.href.split('?')[0] + '?' + params.toString();
                }
            }
        });
        localStorage.removeItem('benevo_handled_submissions');
    })();
</script>
@endpush
