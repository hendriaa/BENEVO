@extends('layouts.app')

@section('title', 'Rekapitulasi Dana')

@push('styles')
<style>
        :root {
            --bg-page: #f5f0fa;
            --bg-sidebar: #ffffff;
            --bg-card: #ffffff;
            --brand-purple: #855cb8;
            --brand-purple-dark: #2d164d;
            --brand-purple-header: #8b63c7;
            --brand-yellow: #f4d566;
            --brand-text-dark: #1f1b26;
            --brand-text-muted: #6e727e;
            --brand-border: #ede6f5;
            --brand-border-card: #e8dfef;
            --badge-green-bg: #cbf9d9;
            --badge-green-text: #199447;
            --badge-blue-bg: #bae6fd;
            --badge-blue-text: #0284c7;
            --badge-orange-bg: #fed7aa;
            --badge-orange-text: #ea580c;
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

        /* ----------------- SIDEBAR ----------------- */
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

        .sidebar-brand {
            display: flex;
            align-items: center;
            gap: 12px;
            padding-left: 0;
            text-decoration: none;
            margin-bottom: 28px;
        }

        .brand-logo-badge {
            width: 44px;
            height: 44px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            overflow: hidden;
        }

        .brand-logo-badge img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        .brand-text-block {
            display: flex;
            flex-direction: column;
            line-height: 1;
        }

        .brand-wordmark-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
        }

        .brand-wordmark {
            font-size: 2.15rem;
            font-weight: 800;
            letter-spacing: -0.04em;
            line-height: 0.95;
            color: #6d3ca1;
        }

        .brand-yellow-dot {
            position: absolute;
            right: -8px;
            top: 4px;
            width: 9px;
            height: 9px;
            background-color: var(--brand-yellow);
            border-radius: 50%;
        }

        .brand-platform-sub {
            font-size: 0.62rem;
            font-weight: 800;
            letter-spacing: 0.12em;
            color: #6d3ca1;
            margin-top: 2px;
            text-transform: uppercase;
        }

        /* Modus Operasi Banner */
        .mode-banner {
            margin-top: 28px;
            background-color: #f0e8fc;
            border-radius: 12px;
            padding: 12px 14px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }

        .mode-left {
            display: flex;
            align-items: center;
            gap: 10px;
            min-width: 0;
        }

        .mode-dot {
            width: 10px;
            height: 10px;
            background-color: #61389e;
            border-radius: 50%;
            display: inline-block;
            flex-shrink: 0;
        }

        .mode-title {
            font-size: 0.88rem;
            font-weight: 700;
            color: #3b2260;
            line-height: 1.2;
        }

        .mode-sub {
            font-size: 0.76rem;
            color: #6d3ca1;
            font-weight: 500;
            line-height: 1.2;
            margin-top: 2px;
        }

        .mode-badge {
            background-color: #f2d8b4;
            color: #8a5515;
            font-size: 0.72rem;
            font-weight: 700;
            padding: 3px 8px;
            border-radius: 6px;
            box-shadow: inset 0 0 0 1px rgba(112, 78, 22, 0.08);
            flex-shrink: 0;
        }

        .nav-section {
            margin-top: 24px;
        }

        .nav-section-title {
            font-size: 0.85rem;
            font-weight: 600;
            color: #747783;
            margin-bottom: 14px;
            padding-left: 6px;
        }

        .nav-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 12px 16px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 0.92rem;
            font-weight: 600;
            color: #555966;
            transition: all 0.2s ease;
        }

        .nav-link svg {
            width: 20px;
            height: 20px;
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
            fill: none;
        }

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
            text-decoration: none;
        }

        .logout-btn:hover {
            background-color: #fff1f1;
        }

        .logout-btn svg {
            width: 20px;
            height: 20px;
            stroke: #df584f;
            flex-shrink: 0;
        }

        .logout-btn span {
            font-size: 0.95rem;
            font-weight: 700;
            color: #df584f;
        }

        /* ----------------- MAIN WRAPPER ----------------- */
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
            max-width: 420px;
        }

        .search-icon {
            position: absolute;
            left: 16px;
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
            background-color: #ffffff;
            border: 1px solid #e7dff2;
            border-radius: 9999px;
            padding: 0 16px 0 44px;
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

        .topbar-right {
            display: flex;
            align-items: center;
            gap: 14px;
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
        }

        .date-picker-btn svg {
            width: 16px;
            height: 16px;
        }

        .icon-action-btn {
            width: 40px;
            height: 40px;
            border-radius: 8px;
            background-color: #ffffff;
            border: 1px solid #e7dff2;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #555966;
            cursor: pointer;
            position: relative;
        }

        .notif-badge-dot {
            position: absolute;
            top: 7px;
            right: 8px;
            width: 7px;
            height: 7px;
            background-color: #ef4444;
            border-radius: 50%;
            border: 1.5px solid #ffffff;
        }

        .help-action-btn {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background-color: #8c68c2;
            color: #ffffff;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.88rem;
            font-weight: 800;
            cursor: pointer;
        }

        .profile-pill {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 4px 10px 4px 4px;
            border-radius: 20px;
            cursor: pointer;
        }

        .profile-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            object-fit: cover;
            border: 1.5px solid #d4c2ed;
            background: #e7dfd5;
        }

        .profile-info {
            display: flex;
            flex-direction: column;
            line-height: 1.15;
        }

        .profile-name {
            font-size: 0.86rem;
            font-weight: 700;
            color: #1f1b26;
        }

        .profile-role {
            font-size: 0.72rem;
            color: #757987;
            font-weight: 500;
        }

        /* ----------------- PAGE CONTENT ----------------- */
        .content-area {
            padding: 30px 36px 40px 36px;
            display: flex;
            flex-direction: column;
            gap: 24px;
        }

        .page-title {
            font-size: 2.15rem;
            font-weight: 800;
            color: var(--brand-purple-dark);
            letter-spacing: -0.025em;
        }

        /* Top 2 Metric Cards */
        .metrics-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
        }

        .metric-card {
            background-color: var(--bg-card);
            border-radius: 20px;
            padding: 24px 28px;
            box-shadow: 0 4px 18px rgba(100, 60, 150, 0.05);
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .metric-label {
            font-size: 0.88rem;
            font-weight: 700;
            color: #2b2c34;
        }

        .metric-val-wrap {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .metric-val {
            font-size: 1.85rem;
            font-weight: 800;
            color: #1f1b26;
            letter-spacing: -0.02em;
        }

        .trend-arrow {
            width: 24px;
            height: 24px;
            color: #5c3899;
        }

        /* Generic Content Card */
        .content-card {
            background-color: var(--bg-card);
            border-radius: 20px;
            padding: 26px 28px;
            box-shadow: 0 4px 18px rgba(100, 60, 150, 0.05);
            display: flex;
            flex-direction: column;
            gap: 18px;
        }

        .card-header-flex {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 16px;
            flex-wrap: wrap;
        }

        .card-title {
            font-size: 1.45rem;
            font-weight: 800;
            color: var(--brand-purple-dark);
            letter-spacing: -0.02em;
            line-height: 1.2;
        }

        .card-subtitle {
            font-size: 0.8rem;
            color: #888c99;
            font-weight: 500;
            margin-top: 3px;
        }

        .card-header-controls {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .ctrl-pill {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #ffffff;
            border: 1px solid #dcd3ea;
            border-radius: 8px;
            padding: 6px 14px;
            font-size: 0.82rem;
            font-weight: 600;
            color: #4a4e5a;
            cursor: pointer;
            font-family: inherit;
        }

        .ctrl-pill svg {
            width: 14px;
            height: 14px;
            color: #6d3ca1;
        }

        .ctrl-pill .caret {
            font-size: 0.7rem;
            color: #797c88;
            margin-left: 2px;
        }

        .legend-group {
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .legend-item {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 0.82rem;
            font-weight: 600;
            color: #3b3c44;
        }

        .legend-dot {
            width: 9px;
            height: 9px;
            border-radius: 50%;
            display: inline-block;
        }

        .dot-yellow {
            background-color: #f2be3b;
        }

        .dot-purple {
            background-color: #5a3994;
        }

        .dot-purple-bright {
            background-color: #873be8;
        }

        /* Card 2: Aktivitas Dana */
        .aktivitas-body {
            display: flex;
            gap: 28px;
            align-items: center;
        }

        .chart-with-arrows {
            display: flex;
            align-items: center;
            gap: 12px;
            flex: 1;
            min-width: 0;
        }

        .carousel-arrow {
            width: 34px;
            height: 34px;
            border-radius: 50%;
            border: none;
            background-color: #e5e0ed;
            color: #797c88;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            flex-shrink: 0;
            transition: background 0.15s;
        }

        .carousel-arrow:hover {
            background-color: #d8d1e3;
            color: #333;
        }

        .carousel-arrow svg {
            width: 16px;
            height: 16px;
        }

        .aktivitas-side-stats {
            width: 230px;
            flex-shrink: 0;
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .stat-pill-box {
            background: #ffffff;
            border: 1.5px solid #ece4f6;
            border-radius: 16px;
            padding: 16px 18px;
            box-shadow: 0 2px 10px rgba(100, 60, 150, 0.04);
        }

        .stat-pill-label {
            font-size: 0.82rem;
            font-weight: 700;
            color: #4b4e5a;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .stat-inline-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
        }

        .stat-pill-amount {
            font-size: 1.22rem;
            font-weight: 800;
            color: #1f1b26;
            margin: 6px 0 10px 0;
        }

        .stat-segments {
            display: flex;
            gap: 4px;
            width: 100%;
        }

        .stat-segments .seg {
            flex: 1;
            height: 8px;
            border-radius: 3px;
        }

        .seg-purple {
            background-color: #522d86;
        }

        .seg-yellow {
            background-color: #f2be3b;
        }

        .seg-gray {
            background-color: #e8e3f0;
        }

        /* Card 3: Data Mutasi Table */
        .action-filter-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #ffffff;
            border: 1.5px solid #d9cfee;
            border-radius: 8px;
            padding: 8px 14px;
            font-size: 0.82rem;
            font-weight: 600;
            color: #4a4e5a;
            cursor: pointer;
            font-family: inherit;
            transition: all 0.15s;
        }

        .action-filter-btn:hover {
            border-color: #855cb8;
            color: #855cb8;
        }

        .action-filter-btn svg {
            width: 15px;
            height: 15px;
            color: #6d3ca1;
        }

        .table-container {
            width: 100%;
            overflow-x: auto;
        }

        .mutasi-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            text-align: left;
        }

        .mutasi-table th {
            background-color: #cbbde4;
            color: #1f1b26;
            font-size: 0.85rem;
            font-weight: 800;
            padding: 12px 16px;
            border: none;
            letter-spacing: -0.01em;
        }

        .mutasi-table th:first-child {
            border-top-left-radius: 10px;
            border-bottom-left-radius: 10px;
        }

        .mutasi-table th:last-child {
            border-top-right-radius: 10px;
            border-bottom-right-radius: 10px;
        }

        .mutasi-table td {
            padding: 14px 16px;
            font-size: 0.88rem;
            color: #1f1b26;
            vertical-align: middle;
            border-bottom: 1px solid #f0eaf7;
        }

        .mutasi-table tr:hover td {
            background-color: #faf7fd;
        }

        .mutasi-table .td-id {
            font-weight: 700;
            color: #1f1b26;
            font-size: 0.82rem;
        }

        .mutasi-table .td-time,
        .mutasi-table .td-donor {
            font-weight: 600;
            color: #1f1b26;
            line-height: 1.35;
        }

        .mutasi-table .sub-line {
            display: block;
            font-size: 0.74rem;
            font-weight: 500;
            color: #888c99;
            margin-top: 2px;
        }

        .mutasi-table .td-campaign {
            font-weight: 600;
            color: #272132;
        }

        .mutasi-table .td-channel {
            font-weight: 600;
            color: #333;
        }

        .mutasi-table .td-amount {
            font-weight: 700;
            color: #1f1b26;
        }

        /* Pagination */
        .table-pagination-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-top: 12px;
        }

        .pagination-info {
            font-size: 0.8rem;
            color: #888c99;
            font-weight: 500;
        }

        .pagination-buttons {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .pg-arrow-btn,
        .pg-num-btn {
            width: 32px;
            height: 32px;
            border-radius: 8px;
            border: 1px solid #e0d7ee;
            background: #ffffff;
            color: #555866;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.82rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.15s;
        }

        .pg-arrow-btn svg {
            width: 14px;
            height: 14px;
        }

        .pg-num-btn.active {
            background-color: #855cb8;
            border-color: #855cb8;
            color: #ffffff;
        }

        .pg-arrow-btn:hover,
        .pg-num-btn:hover {
            border-color: #855cb8;
            color: #855cb8;
        }
        .pg-num-btn.active:hover {
            color: #ffffff;
        }

        /* ================= LOGOUT MODAL ================= */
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
            width: 52px;
            height: 52px;
            object-fit: contain;
            display: block;
        }

        .logout-modal-logo-text {
            font-size: 1.65rem;
            font-weight: 800;
            letter-spacing: -0.025em;
            background: linear-gradient(90deg, #502b8d 0%, #855cb8 50%, #e2c044 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            display: inline-block;
            line-height: 1.2;
        }

        .logout-modal-title {
            font-size: 1.75rem;
            font-weight: 800;
            color: #1f1b26;
            margin-bottom: 32px;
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
            box-shadow: 0 2px 6px rgba(0,0,0,0.05);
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
        /* ========== PENCAIRAN DANA & MODALS ========== */
        .pencairan-section-title { font-size: 1.25rem; font-weight: 800; color: #2d174e; margin-top: 28px; margin-bottom: 14px; }
        .pencairan-filter-tabs { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 18px; }
        .pencairan-tab { padding: 7px 20px; border-radius: 10px; border: 1.5px solid #d8c9f0; background: #ffffff; color: #5b4876; font-family: inherit; font-size: 0.85rem; font-weight: 700; cursor: pointer; transition: all 0.2s; }
        .pencairan-tab:hover { border-color: #855cb8; color: #2d174e; }
        .pencairan-tab.active { background: #64409b; border-color: #64409b; color: #ffffff; }
        .pencairan-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
        .pencairan-table thead th { background: linear-gradient(90deg, #4b2d7a 0%, #7652ad 100%); color: #ffffff; font-size: 0.82rem; font-weight: 700; padding: 13px 16px; text-align: left; }
        .pencairan-table tbody td { padding: 14px 16px; border-bottom: 1px solid #f0e8fc; font-size: 0.86rem; color: #1f1b26; vertical-align: middle; }
        .pencairan-table tbody tr:hover td { background-color: #faf6ff; }
        .pencairan-id { font-weight: 700; color: #2d174e; font-size: 0.84rem; }
        .pencairan-badge { display: inline-flex; align-items: center; justify-content: center; padding: 5px 14px; border-radius: 8px; font-size: 0.78rem; font-weight: 700; min-width: 92px; }
        .pencairan-badge.menunggu { background: #fef0c7; color: #b54708; }
        .pencairan-badge.disetujui { background: #d1fadf; color: #027a48; }
        .pencairan-badge.ditolak { background: #fee4e2; color: #b42318; }
        .pencairan-action-btn { background: none; border: none; color: #64409b; cursor: pointer; padding: 6px; border-radius: 8px; display: inline-flex; align-items: center; justify-content: center; transition: background 0.2s; }
        .pencairan-action-btn:hover { background: #f3ecfc; }
        .pencairan-action-btn svg { width: 18px; height: 18px; }
        .pencairan-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 16px; padding-top: 12px; border-top: 1px solid #f0e8fc; font-size: 0.84rem; font-weight: 600; color: #5b4876; }
        .pencairan-pagination { display: flex; gap: 6px; align-items: center; }
        .pencairan-page-btn { width: 34px; height: 34px; border-radius: 8px; border: 1px solid #d8c9f0; background: #fff; color: #64409b; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; }
        .pencairan-page-btn.active { background: #64409b; border-color: #64409b; color: #fff; }

        /* Modals */
        .benevo-modal-backdrop { position: fixed; inset: 0; background: rgba(31, 27, 38, 0.55); backdrop-filter: blur(3px); display: none; align-items: center; justify-content: center; z-index: 9999; padding: 20px; }
        .benevo-modal-backdrop.show { display: flex; }
        .benevo-modal-box { background: #ffffff; border-radius: 20px; width: 100%; max-width: 680px; padding: 28px; box-shadow: 0 20px 50px rgba(45, 23, 78, 0.25); position: relative; max-height: 90vh; overflow-y: auto; }
        .benevo-modal-box.narrow { max-width: 480px; }
        .benevo-modal-title { font-size: 1.25rem; font-weight: 800; color: #2d174e; margin-bottom: 4px; }
        .benevo-modal-subtitle { font-size: 0.86rem; font-weight: 600; color: #6e727e; margin-bottom: 18px; }
        .detail-summary-table { width: 100%; border-collapse: collapse; border-radius: 10px; overflow: hidden; margin-bottom: 20px; border: 1px solid #e9e2f5; }
        .detail-summary-table th { background: linear-gradient(90deg, #4b2d7a 0%, #7652ad 100%); color: #fff; font-size: 0.78rem; font-weight: 700; padding: 10px 12px; text-align: left; }
        .detail-summary-table td { padding: 12px; font-size: 0.84rem; color: #1f1b26; background: #faf8fd; font-weight: 600; }
        .doc-section-label { font-size: 0.9rem; font-weight: 700; color: #2d174e; margin-bottom: 10px; }
        .doc-item { display: flex; align-items: center; gap: 12px; padding: 11px 14px; border: 1.5px solid #d8c9f0; border-radius: 10px; margin-bottom: 10px; font-size: 0.86rem; font-weight: 600; color: #2d174e; background: #fff; }
        .doc-item-badge { padding: 3px 8px; border-radius: 6px; font-size: 0.72rem; font-weight: 800; }
        .doc-item-badge.pdf { background: #fee4e2; color: #b42318; }
        .doc-item-badge.doc { background: #e0f2fe; color: #026aa2; }
        .modal-btn-row { display: flex; gap: 12px; margin-top: 22px; }
        .modal-btn-row.vertical { flex-direction: column; gap: 10px; }
        .btn-outline-danger { flex: 1; padding: 11px 18px; border-radius: 10px; border: 1.5px solid #f04438; background: #fff; color: #d92d20; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
        .btn-outline-danger:hover { background: #fef3f2; }
        .btn-solid-purple { flex: 1; padding: 11px 18px; border-radius: 10px; border: none; background: #64409b; color: #fff; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
        .btn-solid-purple:hover { background: #523382; }
        .btn-solid-danger { width: 100%; padding: 12px 18px; border-radius: 10px; border: none; background: #e62e2d; color: #fff; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
        .btn-solid-danger:hover { background: #c81e1e; }
        .btn-outline-neutral { width: 100%; padding: 11px 18px; border-radius: 10px; border: 1.5px solid #d8c9f0; background: #fff; color: #2d174e; font-family: inherit; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
        .btn-outline-neutral:hover { background: #faf6ff; }
        .reject-textarea { width: 100%; min-height: 110px; padding: 12px; border-radius: 10px; border: 1.5px solid #d8c9f0; font-family: inherit; font-size: 0.86rem; resize: vertical; outline: none; margin-bottom: 12px; }
        .reject-textarea:focus { border-color: #64409b; }
        .reject-chips { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }
        .reject-chip { padding: 5px 12px; border-radius: 999px; border: 1px solid #d8c9f0; background: #faf8fd; font-size: 0.78rem; font-weight: 600; color: #5b4876; cursor: pointer; }
        .reject-chip:hover { border-color: #64409b; color: #2d174e; }
        .modal-warning-text { font-size: 0.78rem; color: #6e727e; line-height: 1.4; margin-bottom: 14px; }
        .approve-info-box { background: #faf8fd; border: 1px solid #e9e2f5; border-radius: 12px; padding: 14px 16px; margin-bottom: 16px; }
        .approve-info-label { font-size: 0.76rem; font-weight: 700; color: #6e727e; text-transform: uppercase; margin-bottom: 2px; }
        .approve-info-val { font-size: 0.92rem; font-weight: 700; color: #2d174e; margin-bottom: 10px; }
        .approve-nominal { font-size: 1.35rem; font-weight: 800; color: #2d174e; }
        .approve-checklist { display: flex; flex-direction: column; gap: 10px; margin-bottom: 18px; }
        .approve-check-item { display: flex; align-items: flex-start; gap: 10px; font-size: 0.84rem; font-weight: 600; color: #1f1b26; cursor: pointer; }
        .approve-check-item input { margin-top: 3px; accent-color: #64409b; width: 16px; height: 16px; cursor: pointer; }
    </style>
@endpush

@section('content')
            <!-- Top 2 Metric Cards -->
            <div class="metrics-row">
                <div class="metric-card">
                    <div class="metric-label">Total Dana Terkumpul</div>
                    <div class="metric-val-wrap">
                        <span class="metric-val">RP 689.721.095</span>
                        <svg class="trend-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                            <line x1="7" y1="17" x2="17" y2="7"></line>
                            <polyline points="7 7 17 7 17 17"></polyline>
                        </svg>
                    </div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">Total Dana Tersalurkan</div>
                    <div class="metric-val-wrap">
                        <span class="metric-val">RP 532.775.241</span>
                        <svg class="trend-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                            <line x1="7" y1="17" x2="17" y2="7"></line>
                            <polyline points="7 7 17 7 17 17"></polyline>
                        </svg>
                    </div>
                </div>
            </div>

            <!-- Card 1: Arus Dana (Line Chart) -->
            <div class="content-card">
                <div class="card-header-flex">
                    <div>
                        <h2 class="card-title">Arus Dana</h2>
                        <p class="card-subtitle">rekapitulasi dana yang terkumpul dan telah tersalurkan selama 30 hari</p>
                    </div>
                    <div class="card-header-controls">
                        <div class="month-dropdown-wrap" style="position:relative; display:inline-block;">
                            <button type="button" class="ctrl-pill" onclick="toggleMonthMenu(this)">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                                <span class="month-label">October</span>
                                <span class="caret">▾</span>
                            </button>
                            <div class="month-menu" style="display:none; position:absolute; top:calc(100% + 6px); right:0; background:#fff; border:1px solid #e2d8f3; border-radius:12px; box-shadow:0 10px 25px rgba(82,45,134,0.14); padding:6px; z-index:50; min-width:145px; max-height:240px; overflow-y:auto;"></div>
                        </div>
                        <div class="legend-group">
                            <span class="legend-item"><span class="legend-dot dot-yellow"></span>Terkumpul</span>
                            <span class="legend-item"><span class="legend-dot dot-purple"></span>Tersalurkan</span>
                        </div>
                    </div>
                </div>
                <div style="height: 250px; width: 100%; position: relative;">
                    <canvas id="arusDanaChart"></canvas>
                </div>
            </div>

            <!-- Card 2: Aktivitas Dana (Grouped Bar Chart + Side Stats) -->
            <div class="content-card">
                <div class="card-header-flex">
                    <div>
                        <h2 class="card-title">Aktivitas Dana</h2>
                        <p class="card-subtitle">Rekapitulasi dana yang masuk dan cair setiap minggu</p>
                    </div>
                    <div class="card-header-controls">
                        <div class="month-dropdown-wrap" style="position:relative; display:inline-block;">
                            <button type="button" class="ctrl-pill" onclick="toggleMonthMenu(this)">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                                <span class="month-label">October</span>
                                <span class="caret">▾</span>
                            </button>
                            <div class="month-menu" style="display:none; position:absolute; top:calc(100% + 6px); right:0; background:#fff; border:1px solid #e2d8f3; border-radius:12px; box-shadow:0 10px 25px rgba(82,45,134,0.14); padding:6px; z-index:50; min-width:145px; max-height:240px; overflow-y:auto;"></div>
                        </div>
                        <div class="legend-group">
                            <span class="legend-item"><span class="legend-dot dot-yellow"></span>Pencairan</span>
                            <span class="legend-item"><span class="legend-dot dot-purple-bright"></span>Pemasukan</span>
                        </div>
                    </div>
                </div>
                <div class="aktivitas-body">
                    <div class="chart-with-arrows">
                        <button type="button" class="carousel-arrow" aria-label="Sebelumnya">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="15 18 9 12 15 6"/></svg>
                        </button>
                        <div style="height: 230px; flex: 1; position: relative;">
                            <canvas id="aktivitasDanaChart"></canvas>
                        </div>
                        <button type="button" class="carousel-arrow" aria-label="Selanjutnya">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="9 18 15 12 9 6"/></svg>
                        </button>
                    </div>
                    <div class="aktivitas-side-stats">
                        <div class="stat-pill-box">
                            <div class="stat-pill-label">Pemasukan <span class="stat-inline-dot dot-purple-bright"></span></div>
                            <div class="stat-pill-amount">Rp 12.450.761</div>
                            <div class="stat-segments">
                                <span class="seg seg-purple"></span>
                                <span class="seg seg-purple"></span>
                                <span class="seg seg-purple"></span>
                                <span class="seg seg-purple"></span>
                                <span class="seg seg-purple"></span>
                                <span class="seg seg-purple"></span>
                                <span class="seg seg-purple"></span>
                            </div>
                        </div>
                        <div class="stat-pill-box">
                            <div class="stat-pill-label">Pencairan <span class="stat-inline-dot dot-yellow"></span></div>
                            <div class="stat-pill-amount">Rp 9.323.117</div>
                            <div class="stat-segments">
                                <span class="seg seg-yellow"></span>
                                <span class="seg seg-yellow"></span>
                                <span class="seg seg-yellow"></span>
                                <span class="seg seg-yellow"></span>
                                <span class="seg seg-yellow"></span>
                                <span class="seg seg-gray"></span>
                                <span class="seg seg-gray"></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Card: Pencairan Dana (Daftar Pengajuan) -->
            <h2 class="pencairan-section-title" id="pencairanDana">Pencairan Dana</h2>
            <div class="content-card" style="margin-bottom: 24px;">
                <div class="pencairan-filter-tabs" id="pencairanFilterTabs">
                    <button type="button" class="pencairan-tab active" data-filter="semua">Semua</button>
                    <button type="button" class="pencairan-tab" data-filter="menunggu">Menunggu</button>
                    <button type="button" class="pencairan-tab" data-filter="disetujui">Disetujui</button>
                    <button type="button" class="pencairan-tab" data-filter="ditolak">Ditolak</button>
                </div>

                <div class="table-container">
                    <table class="pencairan-table" id="pencairanTable">
                        <thead>
                            <tr>
                                <th style="width: 14%;">ID</th>
                                <th style="width: 34%;">Nama Kampanye</th>
                                <th style="width: 22%;">Jumlah</th>
                                <th style="width: 18%;">Status</th>
                                <th style="width: 12%; text-align: center;">Aksi</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr data-status="menunggu" data-id="PD-2026-041" data-kampanye="Bantu Anak Yatim Dhuafa untuk Pendidikan" data-jumlah="Rp 65.000.000" data-rekening="Bank BCA 10***7890 - Surya Cahya" data-tujuan="Pembayaran SPP & perlengkapan sekolah 50 anak yatim">
                                <td class="pencairan-id">PD-2026-041</td>
                                <td>Bantu Anak Yatim Dhuafa untuk Pendidikan</td>
                                <td><strong>Rp 65.000.000</strong></td>
                                <td><span class="pencairan-badge menunggu">Menunggu</span></td>
                                <td style="text-align: center;">
                                    <button type="button" class="pencairan-action-btn" onclick="openDetailPencairan(this)" title="Lihat Detail Pengajuan">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
                                    </button>
                                </td>
                            </tr>
                            <tr data-status="disetujui" data-id="PD-2026-040" data-kampanye="Renovasi Masjid Al-Ikhlas" data-jumlah="Rp 42.500.000" data-rekening="Bank Mandiri 13***4421 - Yayasan Al-Ikhlas" data-tujuan="Pembelian material bangunan tahap 2">
                                <td class="pencairan-id">PD-2026-040</td>
                                <td>Renovasi Masjid Al-Ikhlas</td>
                                <td><strong>Rp 42.500.000</strong></td>
                                <td><span class="pencairan-badge disetujui">Disetujui</span></td>
                                <td style="text-align: center;">
                                    <button type="button" class="pencairan-action-btn" onclick="openDetailPencairan(this)" title="Lihat Detail Pengajuan">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
                                    </button>
                                </td>
                            </tr>
                            <tr data-status="disetujui" data-id="PD-2026-039" data-kampanye="Bantu Korban Banjir Bandang Demak" data-jumlah="Rp 30.000.000" data-rekening="Bank BRI 02***9912 - Posko Peduli Demak" data-tujuan="Pengadaan sembako, selimut, dan obat-obatan">
                                <td class="pencairan-id">PD-2026-039</td>
                                <td>Bantu Korban Banjir Bandang Demak</td>
                                <td><strong>Rp 30.000.000</strong></td>
                                <td><span class="pencairan-badge disetujui">Disetujui</span></td>
                                <td style="text-align: center;">
                                    <button type="button" class="pencairan-action-btn" onclick="openDetailPencairan(this)" title="Lihat Detail Pengajuan">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
                                    </button>
                                </td>
                            </tr>
                            <tr data-status="ditolak" data-id="PD-2026-038" data-kampanye="Pengadaan Ambulans Gratis Daerah" data-jumlah="Rp 120.000.000" data-rekening="Bank BNI 08***3310 - Komunitas Sehat" data-tujuan="Pembelian 1 unit mobil ambulans">
                                <td class="pencairan-id">PD-2026-038</td>
                                <td>Pengadaan Ambulans Gratis Daerah</td>
                                <td><strong>Rp 120.000.000</strong></td>
                                <td><span class="pencairan-badge ditolak">Ditolak</span></td>
                                <td style="text-align: center;">
                                    <button type="button" class="pencairan-action-btn" onclick="openDetailPencairan(this)" title="Lihat Detail Pengajuan">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
                                    </button>
                                </td>
                            </tr>
                            <tr data-status="menunggu" data-id="PD-2026-037" data-kampanye="Beasiswa Santri Berprestasi" data-jumlah="Rp 25.000.000" data-rekening="Bank BSI 71***5540 - Pondok Nurul Huda" data-tujuan="Beasiswa semester ganjil 20 santri">
                                <td class="pencairan-id">PD-2026-037</td>
                                <td>Beasiswa Santri Berprestasi</td>
                                <td><strong>Rp 25.000.000</strong></td>
                                <td><span class="pencairan-badge menunggu">Menunggu</span></td>
                                <td style="text-align: center;">
                                    <button type="button" class="pencairan-action-btn" onclick="openDetailPencairan(this)" title="Lihat Detail Pengajuan">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
                                    </button>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <div class="pencairan-footer">
                    <span id="pencairanCountInfo">Menampilkan 5 dari 10 Lainnya</span>
                    <div class="pencairan-pagination">
                        <button type="button" class="pencairan-page-btn">&lsaquo;</button>
                        <button type="button" class="pencairan-page-btn active">1</button>
                        <button type="button" class="pencairan-page-btn">&rsaquo;</button>
                    </div>
                </div>
            </div>
@endsection

@push('scripts')
<script>
        // 1. Arus Dana Line Chart
        (function () {
            const ctx1 = document.getElementById('arusDanaChart');
            if (ctx1 && typeof Chart !== 'undefined') {
                new Chart(ctx1, {
                    type: 'line',
                    data: {
                        labels: ['0','1','2','3','4','5','6','7','8','9','11','13','15','17','18','21','23','25','27','29'],
                        datasets: [
                            {
                                label: 'Terkumpul',
                                data: [580, 800, 720, 930, 750, 690, 310, 380, 75, 740, 110, 910, 600, 770, 105, 420, 290, 380, 75, 870],
                                borderColor: '#f5c443',
                                backgroundColor: '#ffffff',
                                borderWidth: 2,
                                pointRadius: 4,
                                tension: 0.25
                            },
                            {
                                label: 'Tersalurkan',
                                data: [710, 210, 520, 440, 930, 450, 650, 300, 410, 715, 830, 760, 840, 450, 930, 460, 760, 890, 860, 710],
                                borderColor: '#5b3296',
                                backgroundColor: '#ffffff',
                                borderWidth: 2,
                                pointRadius: 4,
                                tension: 0.25
                            }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { display: false } },
                        scales: {
                            y: { beginAtZero: true, max: 1000, ticks: { stepSize: 250 } },
                            x: { grid: { display: false } }
                        }
                    }
                });
            }

            // 2. Aktivitas Dana Grouped Bar Chart
            const ctx2 = document.getElementById('aktivitasDanaChart');
            if (ctx2 && typeof Chart !== 'undefined') {
                new Chart(ctx2, {
                    type: 'bar',
                    data: {
                        labels: ['0', '1', '2', '3', '4', '5', '6', '7'],
                        datasets: [
                            { label: 'Pencairan', data: [70, 20, 50, 75, 85, 10, 14, 2], backgroundColor: '#f5c443', borderRadius: 4, barThickness: 14 },
                            { label: 'Pemasukan', data: [25, 95, 60, 44, 80, 6, 26, 3], backgroundColor: '#8b2cf5', borderRadius: 4, barThickness: 14 }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { display: false } },
                        scales: {
                            y: { beginAtZero: true, max: 100, ticks: { stepSize: 25 } },
                            x: { grid: { display: false } }
                        }
                    }
                });
            }
        })();

        let currentPencairanRow = null;

        // Terapkan status tersimpan dari halaman peninjauan (sekali pakai / temporary)
        (function applySavedPencairanStatuses() {
            const statuses = JSON.parse(localStorage.getItem('benevo_pencairan_statuses') || '{}');
            document.querySelectorAll('#pencairanTable tbody tr').forEach(row => {
                const saved = statuses[row.dataset.id];
                if (saved === 'disetujui' || saved === 'ditolak') {
                    row.dataset.status = saved;
                    const badge = row.querySelector('.pencairan-badge');
                    if (badge) {
                        badge.className = 'pencairan-badge ' + saved;
                        badge.textContent = saved === 'disetujui' ? 'Disetujui' : 'Ditolak';
                    }
                }
            });
            localStorage.removeItem('benevo_pencairan_statuses');
        })();

        // Filter tabs Pencairan Dana
        document.querySelectorAll('#pencairanFilterTabs .pencairan-tab').forEach(tab => {
            tab.addEventListener('click', function () {
                document.querySelectorAll('#pencairanFilterTabs .pencairan-tab').forEach(t => t.classList.remove('active'));
                this.classList.add('active');
                const filter = this.dataset.filter;
                const rows = document.querySelectorAll('#pencairanTable tbody tr');
                let visibleCount = 0;
                rows.forEach(row => {
                    const match = filter === 'semua' || row.dataset.status === filter;
                    row.style.display = match ? '' : 'none';
                    if (match) visibleCount++;
                });
                document.getElementById('pencairanCountInfo').textContent = `Menampilkan ${visibleCount} pengajuan`;
            });
        });

        // Otomatis aktifkan tab jika ada parameter ?tab=menunggu
        (function () {
            const tabParam = new URLSearchParams(window.location.search).get('tab');
            if (tabParam) {
                const targetTab = document.querySelector(`#pencairanFilterTabs .pencairan-tab[data-filter="${tabParam}"]`);
                if (targetTab) targetTab.click();
            }
        })();

        function openModal(id) {
            document.getElementById(id).classList.add('show');
        }

        function closeModal(id) {
            document.getElementById(id).classList.remove('show');
        }

        function openDetailPencairan(btn) {
            currentPencairanRow = btn.closest('tr');
            const d = currentPencairanRow.dataset;
            const params = new URLSearchParams({
                id: d.id,
                kampanye: d.kampanye,
                jumlah: d.jumlah,
                rekening: d.rekening,
                tujuan: d.tujuan
            });
            window.location.href = "{{ route('peninjauan-pencairan-dana') }}?" + params.toString();
        }

        function openTolakModal() {
            if (!currentPencairanRow) return;
            document.getElementById('tolakModalId').textContent = currentPencairanRow.dataset.id;
            document.getElementById('tolakReasonInput').value = '';
            closeModal('detailPencairanModal');
            openModal('tolakPencairanModal');
        }

        function openSetujuModal() {
            if (!currentPencairanRow) return;
            const d = currentPencairanRow.dataset;
            document.getElementById('setujuModalId').textContent = d.id;
            document.getElementById('setujuRekening').textContent = d.rekening;
            document.getElementById('setujuNominal').textContent = d.jumlah;
            document.querySelectorAll('#setujuPencairanModal .approve-check').forEach(cb => cb.checked = false);
            closeModal('detailPencairanModal');
            openModal('setujuPencairanModal');
        }

        function setRejectReason(text) {
            document.getElementById('tolakReasonInput').value = text;
        }

        function confirmTolakPencairan() {
            const reason = document.getElementById('tolakReasonInput').value.trim();
            if (!reason) {
                alert('Silakan isi alasan penolakan terlebih dahulu.');
                return;
            }
            if (currentPencairanRow) {
                currentPencairanRow.dataset.status = 'ditolak';
                const badge = currentPencairanRow.querySelector('.pencairan-badge');
                badge.className = 'pencairan-badge ditolak';
                badge.textContent = 'Ditolak';
            }
            closeModal('tolakPencairanModal');
        }

        function confirmSetujuPencairan() {
            const checks = document.querySelectorAll('#setujuPencairanModal .approve-check');
            const allChecked = Array.from(checks).every(cb => cb.checked);
            if (!allChecked) {
                alert('Harap centang semua poin verifikasi terlebih dahulu.');
                return;
            }
            if (currentPencairanRow) {
                currentPencairanRow.dataset.status = 'disetujui';
                const badge = currentPencairanRow.querySelector('.pencairan-badge');
                badge.className = 'pencairan-badge disetujui';
                badge.textContent = 'Disetujui';
            }
            closeModal('setujuPencairanModal');
        }

        // Event delegation untuk tombol aksi Pencairan Dana
        document.addEventListener('click', function (e) {
            const actionBtn = e.target.closest('.pencairan-action-btn');
            if (actionBtn) {
                e.preventDefault();
                openDetailPencairan(actionBtn);
            }
        });

        // Tutup modal jika klik backdrop
        document.querySelectorAll('.benevo-modal-backdrop').forEach(backdrop => {
            backdrop.addEventListener('click', function (e) {
                if (e.target === this) this.classList.remove('show');
            });
        });

        const monthNames = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
        document.querySelectorAll('.month-menu').forEach(menu => {
            monthNames.forEach(m => {
                const item = document.createElement('div');
                item.textContent = m;
                item.style.cssText = 'padding:7px 12px; font-size:0.84rem; font-weight:600; color:#352650; border-radius:8px; cursor:pointer;';
                item.addEventListener('mouseenter', () => item.style.background = '#f3effa');
                item.addEventListener('mouseleave', () => item.style.background = 'transparent');
                item.addEventListener('click', () => {
                    const wrap = menu.closest('.month-dropdown-wrap');
                    wrap.querySelector('.month-label').textContent = m;
                    menu.style.display = 'none';
                });
                menu.appendChild(item);
            });
        });

        function toggleMonthMenu(btn) {
            const menu = btn.parentElement.querySelector('.month-menu');
            const isOpen = menu.style.display === 'block';
            document.querySelectorAll('.month-menu').forEach(m => m.style.display = 'none');
            menu.style.display = isOpen ? 'none' : 'block';
        }

        document.addEventListener('click', function (e) {
            if (!e.target.closest('.month-dropdown-wrap')) {
                document.querySelectorAll('.month-menu').forEach(m => m.style.display = 'none');
            }
        });
    </script>
@endpush
