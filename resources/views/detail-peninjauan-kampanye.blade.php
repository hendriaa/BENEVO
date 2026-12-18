@extends('layouts.app')

@section('title', 'Peninjauan Kampanye')
@section('page_title', 'Peninjauan')

@push('styles')
<style>
        :root {
            --bg-page: #f2ecfa;
            --bg-sidebar: #ffffff;
            --bg-card: #ffffff;
            --brand-purple: #855cb8;
            --brand-purple-heading: #2d174e;
            --brand-text-dark: #1f1b26;
            --brand-text-muted: #6e727e;
            --brand-border: #e9e2f5;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background-color: var(--bg-page);
            color: var(--brand-text-dark);
            min-height: 100vh;
            display: flex;
            -webkit-font-smoothing: antialiased;
        }

        .app-wrapper {
            display: flex;
            width: 100vw;
            min-height: 100vh;
            overflow: hidden;
        }

        /* ========== SIDEBAR ========== */
        .sidebar {
            width: 275px;
            max-width: 275px;
            background-color: var(--bg-sidebar);
            border-right: 1px solid var(--brand-border);
            display: flex;
            flex-direction: column;
            padding: 24px 16px;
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
            line-height: 1;
        }

        .brand-wordmark-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
        }

        .brand-wordmark {
            font-size: 2.1rem;
            font-weight: 800;
            letter-spacing: -0.06em;
            line-height: 0.9;
        }

        .brand-gradient {
            background: linear-gradient(90deg, #6d3ca1 0%, #8e6bc6 40%, #c9a227 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .brand-yellow-dot {
            position: absolute;
            right: -8px;
            top: 5px;
            width: 9px;
            height: 9px;
            background-color: #f4d566;
            border-radius: 50%;
        }

        .brand-platform-sub {
            font-size: 0.62rem;
            font-weight: 800;
            letter-spacing: 0.12em;
            color: #7c5a9f;
            margin-top: 2px;
            text-transform: uppercase;
        }

        .mode-banner {
            margin-top: 24px;
            background-color: #f0e8fc;
            border-radius: 10px;
            padding: 10px 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .mode-left {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .mode-dot {
            width: 9px;
            height: 9px;
            background-color: #6a3ab2;
            border-radius: 50%;
        }

        .mode-title {
            font-size: 0.85rem;
            font-weight: 700;
            color: #3b2260;
            line-height: 1.2;
        }

        .mode-sub {
            font-size: 0.73rem;
            color: #7d6b97;
            font-weight: 500;
        }

        .mode-badge {
            background-color: #fde8db;
            color: #cb5d2c;
            font-size: 0.68rem;
            font-weight: 700;
            padding: 2px 7px;
            border-radius: 5px;
        }

        .nav-section {
            margin-top: 24px;
        }

        .nav-section-title {
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            color: #8c829e;
            padding-left: 10px;
            margin-bottom: 8px;
        }

        .nav-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 10px 12px;
            border-radius: 10px;
            color: #4b3d60;
            text-decoration: none;
            font-size: 0.88rem;
            font-weight: 600;
            transition: all 0.15s ease;
        }

        .nav-link:hover {
            background-color: #f7f2fc;
            color: #2b1647;
        }

        .nav-link.active {
            background-color: #8254bc;
            color: #ffffff;
            box-shadow: 0 4px 12px rgba(130, 84, 188, 0.3);
        }

        .nav-link svg {
            width: 18px;
            height: 18px;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
            flex-shrink: 0;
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

        /* ========== MAIN WRAPPER & TOPBAR ========== */
        .main-wrapper {
            flex: 1;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            overflow-y: auto;
        }

        .topbar {
            background-color: var(--bg-card);
            border-bottom: 1px solid var(--brand-border);
            padding: 18px 36px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            position: sticky;
            top: 0;
            z-index: 90;
        }

        .search-container {
            display: flex;
            align-items: center;
            background-color: #f7f4fc;
            border: 1px solid #ebdff8;
            border-radius: 99px;
            padding: 8px 18px;
            width: 100%;
            max-width: 360px;
            gap: 10px;
        }

        .search-icon {
            display: flex;
            align-items: center;
            color: #8c829e;
        }

        .search-icon svg {
            width: 16px;
            height: 16px;
        }

        .search-input {
            border: none;
            background: transparent;
            outline: none;
            font-family: inherit;
            font-size: 0.85rem;
            color: var(--brand-text-dark);
            width: 100%;
        }

        .search-input::placeholder {
            color: #9f98ae;
        }

        .topbar-right {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .date-picker-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            background-color: #ffffff;
            border: 1px solid #e2d8f0;
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 0.78rem;
            font-weight: 600;
            color: #433956;
            cursor: pointer;
            transition: all 0.15s;
        }

        .date-picker-btn svg {
            width: 15px;
            height: 15px;
        }

        .icon-action-btn {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            background: #ffffff;
            border: 1px solid #e2d8f0;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            position: relative;
            color: #55486d;
            transition: all 0.15s;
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

        /* ========== CONTENT AREA (Images 4 & 5) ========== */
        .content-area {
            padding: 30px 36px 60px 36px;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .back-nav-wrap {
            margin-bottom: -6px;
        }

        .back-nav-link {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            color: #794ea8;
            font-size: 0.88rem;
            font-weight: 700;
            text-decoration: none;
            transition: color 0.15s;
        }

        .back-nav-link:hover {
            color: #552d80;
            text-decoration: underline;
        }

        .page-title {
            font-size: 1.95rem;
            font-weight: 800;
            color: #2b1d4c;
            letter-spacing: -0.025em;
        }

        /* Review Card */
        .review-card {
            background-color: var(--bg-card);
            border-radius: 24px;
            padding: 36px 40px;
            box-shadow: 0 4px 20px rgba(90, 50, 140, 0.05);
            max-width: 880px;
            display: flex;
            flex-direction: column;
        }

        .review-card-title {
            font-size: 1.55rem;
            font-weight: 800;
            color: #2b1d4c;
            margin-bottom: 22px;
            letter-spacing: -0.02em;
        }

        .operator-box {
            background-color: #ebe2f8;
            border-radius: 12px;
            padding: 12px 20px;
            display: inline-flex;
            flex-direction: column;
            gap: 4px;
            align-self: flex-start;
            margin-bottom: 18px;
        }

        .operator-box-label {
            font-size: 0.82rem;
            color: #6d6282;
            font-weight: 500;
        }

        .operator-box-name {
            font-size: 1.15rem;
            font-weight: 800;
            color: #4b2679;
        }

        .detail-boxes-row {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 22px;
            flex-wrap: wrap;
        }

        .detail-box {
            background-color: #ebe2f8;
            border-radius: 12px;
            padding: 12px 20px;
            display: flex;
            flex-direction: column;
            gap: 4px;
            min-width: 240px;
            flex: 1;
        }

        .detail-box-label {
            font-size: 0.8rem;
            color: #6d6282;
            font-weight: 500;
        }

        .detail-box-value {
            font-size: 1.15rem;
            font-weight: 800;
            color: #2b1d4c;
        }

        .field-label {
            font-size: 1rem;
            font-weight: 800;
            color: #2b1d4c;
            margin-bottom: 8px;
        }

        .field-label .req {
            color: #d93838;
        }

        .report-type-pill {
            background-color: #ebe2f8;
            border-radius: 12px;
            padding: 12px 20px;
            font-size: 0.96rem;
            font-weight: 600;
            color: #4b2679;
            display: inline-block;
            margin-bottom: 20px;
            align-self: flex-start;
        }

        .report-content-box {
            background-color: #ebe2f8;
            border-radius: 14px;
            padding: 18px 22px;
            font-size: 0.96rem;
            color: #4b2679;
            font-weight: 500;
            line-height: 1.5;
            min-height: 95px;
            margin-bottom: 24px;
        }

        .decision-textarea {
            width: 100%;
            min-height: 110px;
            border-radius: 14px;
            border: 1.5px solid #d5c8ed;
            background-color: #faf8fd;
            padding: 16px 18px;
            font-family: inherit;
            font-size: 0.95rem;
            color: #2a1e46;
            outline: none;
            resize: vertical;
            line-height: 1.45;
            transition: all 0.2s ease;
        }

        .decision-textarea:focus {
            border-color: #794ea8;
            background-color: #ffffff;
            box-shadow: 0 0 0 3px rgba(121, 78, 168, 0.15);
        }

        .decision-textarea::placeholder {
            color: #a49cb5;
        }

        .actions-row {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 16px;
            margin-top: 32px;
        }

        .btn-abaikan {
            height: 50px;
            border-radius: 14px;
            border: 1.5px solid #8e909e;
            background-color: #ffffff;
            color: #2c2938;
            font-size: 1rem;
            font-weight: 700;
            padding: 0 36px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.15s ease;
            font-family: inherit;
        }

        .btn-abaikan:hover {
            background-color: #f7f6f9;
            border-color: #555869;
        }

        .btn-bekukan-action {
            height: 50px;
            border-radius: 14px;
            border: none;
            background-color: #c42b2b;
            color: #ffffff;
            font-size: 1.02rem;
            font-weight: 700;
            padding: 0 32px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 14px rgba(196, 43, 43, 0.35);
            transition: all 0.15s ease;
            font-family: inherit;
        }

        .btn-bekukan-action:hover {
            background-color: #a92020;
            transform: translateY(-1px);
            box-shadow: 0 6px 18px rgba(196, 43, 43, 0.45);
        }

        /* ========== CONFIRMATION MODAL POPUP (Image 5) ========== */
        .bekukan-modal-backdrop {
            position: fixed;
            inset: 0;
            background: rgba(30, 20, 50, 0.45);
            backdrop-filter: blur(4px);
            -webkit-backdrop-filter: blur(4px);
            z-index: 99999;
            display: none;
            align-items: center;
            justify-content: center;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.25s ease;
        }

        .bekukan-modal-backdrop.show {
            display: flex !important;
            opacity: 1 !important;
            pointer-events: auto !important;
        }

        .bekukan-modal-card {
            background: #ffffff;
            width: 90%;
            max-width: 580px;
            border-radius: 28px;
            padding: 36px 38px;
            box-shadow: 0 25px 60px rgba(0, 0, 0, 0.22);
            display: flex;
            flex-direction: column;
            transform: scale(0.92);
            transition: transform 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .bekukan-modal-backdrop.show .bekukan-modal-card {
            transform: scale(1);
        }

        .bekukan-modal-title {
            font-size: 1.45rem;
            font-weight: 800;
            color: #2b1d4c;
            margin-bottom: 18px;
            letter-spacing: -0.02em;
        }

        .modal-campaign-box {
            background-color: #ebe2f8;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 16px;
        }

        .modal-campaign-name {
            font-size: 1.15rem;
            font-weight: 800;
            color: #2b1d4c;
            margin-bottom: 4px;
        }

        .modal-campaign-operator {
            font-size: 0.92rem;
            color: #55486d;
            font-weight: 500;
        }

        .modal-field-label {
            font-size: 0.95rem;
            font-weight: 700;
            color: #2b1d4c;
            margin-bottom: 6px;
        }

        .modal-input {
            width: 100%;
            height: 44px;
            border-radius: 12px;
            border: 1.5px solid #d5c8ed;
            background-color: #faf8fd;
            padding: 0 16px;
            font-family: inherit;
            font-size: 0.92rem;
            color: #2a1e46;
            outline: none;
            margin-bottom: 14px;
        }

        .modal-textarea {
            width: 100%;
            min-height: 80px;
            border-radius: 12px;
            border: 1.5px solid #d5c8ed;
            background-color: #faf8fd;
            padding: 12px 16px;
            font-family: inherit;
            font-size: 0.92rem;
            color: #2a1e46;
            outline: none;
            resize: vertical;
            line-height: 1.45;
            margin-bottom: 16px;
        }

        .modal-dampak-box {
            background-color: #ebe2f8;
            border-radius: 14px;
            padding: 18px 20px;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .modal-dampak-title {
            font-size: 0.96rem;
            font-weight: 800;
            color: #2b1d4c;
        }

        .modal-dampak-list {
            margin-left: 20px;
            display: flex;
            flex-direction: column;
            gap: 4px;
            color: #4f4066;
            font-size: 0.88rem;
            line-height: 1.45;
        }

        .modal-disclaimer-text {
            margin-top: 10px;
            font-size: 0.86rem;
            font-weight: 700;
            color: #2b1d4c;
        }

        .modal-actions-row {
            display: grid;
            grid-template-columns: 1fr 1.6fr;
            gap: 16px;
            margin-top: 24px;
        }

        .modal-btn-cancel {
            height: 50px;
            border-radius: 14px;
            border: 1.5px solid #8e909e;
            background-color: #ffffff;
            color: #2c2938;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.15s ease;
            font-family: inherit;
        }

        .modal-btn-cancel:hover {
            background-color: #f7f6f9;
        }

        .modal-btn-confirm {
            height: 50px;
            border-radius: 14px;
            border: none;
            background-color: #c42b2b;
            color: #ffffff;
            font-size: 1.02rem;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 4px 14px rgba(196, 43, 43, 0.35);
            transition: all 0.15s ease;
            font-family: inherit;
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
        }

        .modal-btn-confirm:hover {
            background-color: #a92020;
            transform: translateY(-1px);
        }

        /* ========== LOGOUT MODAL ========== */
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
<div class="back-nav-wrap">
                    <a href="{{ route('kampanye-ditinjau') }}" class="back-nav-link">
                        <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="19" y1="12" x2="5" y2="12"></line><polyline points="12 19 5 12 12 5"></polyline></svg>
                        Kembali ke Kampanye perlu Ditinjau
                    </a>
                </div>

                <!-- Detail Review Card -->
                <div class="review-card">
                    <h2 class="review-card-title">K02 : Darurat Karhutla Kalimantan</h2>

                    <!-- Operator Box -->
                    <div class="operator-box">
                        <span class="operator-box-label">Operator</span>
                        <span class="operator-box-name">Komunitas Hijau Borneo</span>
                    </div>

                    <!-- Details Row -->
                    <div class="detail-boxes-row">
                        <div class="detail-box">
                            <span class="detail-box-label">Dana Terkumpul</span>
                            <span class="detail-box-value">Rp 97,7 jt / Rp 150jt</span>
                        </div>
                        <div class="detail-box">
                            <span class="detail-box-label">Periode waktu</span>
                            <span class="detail-box-value">20 hari</span>
                        </div>
                    </div>

                    <!-- Jenis Laporan -->
                    <div class="field-label">Jenis Laporan</div>
                    <div class="report-type-pill">Penggunaan dana tidak transparan</div>

                    <!-- Isi Laporan -->
                    <div class="field-label">isi laporan</div>
                    <div class="report-content-box">
                        Dana sudah terkumpul banyak, tetapi tidak ada pembaharuan kabar dalam penyaluran
                    </div>

                    <!-- Catatan Keputusan Admin -->
                    <div class="field-label">Catatan keputusan admin<span class="req">*</span></div>
                    <textarea class="decision-textarea" placeholder="isi pertimbangan singkat..."></textarea>

                    <!-- Action Buttons -->
                    <div class="actions-row">
                        <button type="button" class="btn-abaikan" onclick="openAbaikanModal()">Abaikan Laporan</button>
                        <button type="button" class="btn-bekukan-action" onclick="openBekukanModal()">Bekukan Kampanye</button>
                    </div>
                </div>

<!-- Modal Konfirmasi Pembekuan Kampanye -->
<div id="bekukanModal" style="display:none; position:fixed; inset:0; background:rgba(28,16,51,0.45); backdrop-filter:blur(3px); z-index:9999; align-items:center; justify-content:center; padding:20px;">
    <div style="background:#ffffff; border-radius:20px; width:100%; max-width:480px; padding:28px; box-shadow:0 20px 50px rgba(45,27,78,0.22); font-family:inherit;">
        <h3 style="font-size:1.35rem; font-weight:800; color:#311e54; margin-bottom:14px;">Konfirmasi Pembekuan Kampanye</h3>
        <div style="background:#e9dff7; border-radius:12px; padding:12px 16px; margin-bottom:16px;">
            <div style="font-size:0.78rem; color:#6d5490; font-weight:600;">Operator : {{ $kampanye['operator'] ?? 'Komunitas Hijau Borneo' }}</div>
            <div style="font-size:0.95rem; font-weight:800; color:#49297a; margin-top:2px;">{{ $kampanye['id'] ?? 'K02' }} : {{ $kampanye['judul'] ?? 'Darurat Karhutla Kalimantan' }}</div>
        </div>

        <div style="margin-bottom:14px;">
            <label style="display:block; font-size:0.85rem; font-weight:700; color:#232227; margin-bottom:6px;">Alasan Pembekuan<span style="color:#e53e3e;">*</span></label>
            <input type="text" id="alasanPembekuan" placeholder="Masukkan alasan pembekuan..." style="width:100%; padding:10px 14px; border:1.5px solid #d5cbe8; border-radius:10px; font-size:0.88rem; outline:none;">
            <div id="alasanError" style="display:none; color:#e53e3e; font-size:0.76rem; font-weight:600; margin-top:4px;">Alasan pembekuan harus diisi.</div>
        </div>

        <div style="margin-bottom:16px;">
            <label style="display:block; font-size:0.85rem; font-weight:700; color:#232227; margin-bottom:6px;">Catatan Untuk Operator<span style="color:#e53e3e;">*</span></label>
            <textarea id="catatanPembekuan" rows="3" placeholder="Masukkan catatan untuk operator..." style="width:100%; padding:10px 14px; border:1.5px solid #d5cbe8; border-radius:10px; font-size:0.88rem; resize:vertical; outline:none;"></textarea>
            <div id="catatanError" style="display:none; color:#e53e3e; font-size:0.76rem; font-weight:600; margin-top:4px;">Catatan untuk operator harus diisi.</div>
        </div>

        <div style="background:#efe8fa; border-radius:12px; padding:14px 16px; margin-bottom:14px;">
            <div style="font-size:0.85rem; font-weight:800; color:#49297a; margin-bottom:6px;">Dampak Pembekuan</div>
            <ul style="margin:0; padding-left:18px; font-size:0.78rem; color:#4f3d70; line-height:1.55;">
                <li>Kampanye tidak menerima donasi baru dari donatur.</li>
                <li>Dana yang sudah masuk ke rekening operator akan dibekukan juga.</li>
                <li>Operator menerima Notifikasi berisi alasan dan catatan diatas.</li>
            </ul>
        </div>

        <label style="display:flex; align-items:center; gap:8px; font-size:0.8rem; font-weight:700; color:#232227; cursor:pointer; margin-bottom:6px;">
            <input type="checkbox" id="confirmFreezeCheck" style="width:16px; height:16px; accent-color:#522d86;">
            <span>saya sudah meninjau laporan dan yakin perlu dibekukan</span>
        </label>
        <div id="freezeCheckError" style="display:none; color:#e53e3e; font-size:0.76rem; font-weight:600; margin-bottom:12px;">Centang konfirmasi terlebih dahulu.</div>

        <div style="display:flex; justify-content:center; gap:12px; margin-top:16px;">
            <button type="button" onclick="closeBekukanModal()" style="padding:10px 24px; border-radius:10px; border:1.5px solid #d5cbe8; background:#fff; color:#49297a; font-weight:700; cursor:pointer;">Batal</button>
            <button type="button" onclick="submitBekukan()" style="padding:10px 22px; border-radius:10px; border:none; background:#ff4747; color:#fff; font-weight:700; cursor:pointer;">Ya, Bekukan Kampanye</button>
        </div>
    </div>
</div>

<!-- Modal Konfirmasi Abaikan Laporan -->
<div id="abaikanModal" style="display:none; position:fixed; inset:0; background:rgba(28,16,51,0.45); backdrop-filter:blur(3px); z-index:9999; align-items:center; justify-content:center; padding:20px;">
    <div style="background:#ffffff; border-radius:20px; width:100%; max-width:440px; padding:28px; box-shadow:0 20px 50px rgba(45,27,78,0.22); text-align:center;">
        <h3 style="font-size:1.25rem; font-weight:800; color:#311e54; margin-bottom:10px;">Abaikan Laporan Kampanye?</h3>
        <p style="font-size:0.86rem; color:#5e5473; margin-bottom:14px;">Apakah Anda yakin ingin mengabaikan laporan ini?</p>
        <div style="background:#fff4e5; border:1px solid #ffd599; border-radius:12px; padding:12px 14px; text-align:left; font-size:0.8rem; color:#8a5300; margin-bottom:18px;">
            <strong>Peringatan:</strong> Laporan akan ditutup tanpa membekukan kampanye, dan kampanye akan tetap berjalan seperti biasa.
        </div>
        <div style="display:flex; justify-content:center; gap:12px;">
            <button type="button" onclick="closeAbaikanModal()" style="flex:1; padding:11px 18px; border-radius:10px; border:1.5px solid #d5cbe8; background:#fff; color:#49297a; font-family:inherit; font-size:0.88rem; font-weight:700; line-height:1.2; display:inline-flex; align-items:center; justify-content:center; cursor:pointer;">Tidak, Batal</button>
            <a href="{{ route('kampanye-ditinjau') }}" style="flex:1; padding:11px 18px; border-radius:10px; border:1.5px solid #522d86; background:#522d86; color:#fff; font-family:inherit; font-size:0.88rem; font-weight:700; line-height:1.2; display:inline-flex; align-items:center; justify-content:center; text-decoration:none;">Ya, Abaikan Laporan</a>
        </div>
    </div>
</div>

<!-- Pop-up Sukses Pembekuan -->
<div id="freezeSuccessPopup" style="display:none; position:fixed; inset:0; background:rgba(28,16,51,0.45); backdrop-filter:blur(3px); z-index:10000; align-items:center; justify-content:center; padding:20px;">
    <div style="background:#ffffff; border-radius:20px; width:100%; max-width:380px; padding:28px; text-align:center; box-shadow:0 20px 50px rgba(45,27,78,0.22);">
        <div style="width:54px; height:54px; border-radius:50%; background:#e6f9ed; color:#1ea958; display:flex; align-items:center; justify-content:center; margin:0 auto 14px; font-size:1.6rem; font-weight:800;">✓</div>
        <h3 style="font-size:1.2rem; font-weight:800; color:#311e54; margin-bottom:8px;">Kampanye Dibekukan</h3>
        <p style="font-size:0.86rem; color:#5e5473; margin-bottom:18px;">Kampanye berhasil dibekukan dan notifikasi telah dikirim ke operator.</p>
        <a href="{{ route('kampanye-ditinjau') }}" style="display:inline-block; padding:10px 26px; border-radius:10px; background:#522d86; color:#fff; font-weight:700; text-decoration:none;">Kembali ke Antrean</a>
    </div>
</div>

<script>
    function openBekukanModal() {
        document.getElementById('confirmFreezeCheck').checked = false;
        document.getElementById('bekukanModal').style.display = 'flex';
    }
    function closeBekukanModal() {
        document.getElementById('bekukanModal').style.display = 'none';
    }
    function submitBekukan() {
        const alasan = document.getElementById('alasanPembekuan');
        const catatan = document.getElementById('catatanPembekuan');
        const check = document.getElementById('confirmFreezeCheck');
        let valid = true;

        document.getElementById('alasanError').style.display = alasan.value.trim() ? 'none' : 'block';
        if (!alasan.value.trim()) valid = false;

        document.getElementById('catatanError').style.display = catatan.value.trim() ? 'none' : 'block';
        if (!catatan.value.trim()) valid = false;

        document.getElementById('freezeCheckError').style.display = check.checked ? 'none' : 'block';
        if (!check.checked) valid = false;

        if (valid) {
            closeBekukanModal();
            document.getElementById('freezeSuccessPopup').style.display = 'flex';
        }
    }
    function openAbaikanModal() {
        document.getElementById('abaikanModal').style.display = 'flex';
    }
    function closeAbaikanModal() {
        document.getElementById('abaikanModal').style.display = 'none';
    }
</script>
@endsection
