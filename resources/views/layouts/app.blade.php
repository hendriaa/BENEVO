<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Benevo CMS Platform - @yield('title', 'Dashboard')</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
    <style>
        :root {
            --bg-page: #f2ecfa;
            --bg-sidebar: #ffffff;
            --bg-card: #ffffff;
            --brand-purple: #855cb8;
            --brand-purple-dark: #2d174e;
            --brand-purple-heading: #2d174e;
            --brand-text-dark: #1f1b26;
            --brand-text-muted: #6e727e;
            --brand-border: #e9e2f5;
            --sidebar-width: 273px;
            --navbar-height: 74px;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background-color: var(--bg-page);
            color: var(--brand-text-dark);
            min-height: 100vh;
            -webkit-font-smoothing: antialiased;
        }

        /* ========== FIXED SIDEBAR ========== */
        .app-sidebar {
            position: fixed;
            top: 0;
            left: 0;
            width: var(--sidebar-width);
            height: 100vh;
            background-color: var(--bg-sidebar);
            border-right: 1px solid var(--brand-border);
            display: flex;
            flex-direction: column;
            padding: 24px 16px;
            overflow-y: auto;
            z-index: 100;
        }

        .app-sidebar-brand {
            display: flex;
            align-items: center;
            gap: 12px;
            text-decoration: none;
            margin-bottom: 28px;
            padding: 0 6px;
        }

        .app-brand-logo {
            width: 38px;
            height: 38px;
            border-radius: 10px;
            object-fit: contain;
            flex-shrink: 0;
        }

        .app-brand-title {
            font-size: 1.45rem;
            font-weight: 800;
            color: #5b3296;
            line-height: 1;
            letter-spacing: -0.02em;
        }

        .app-brand-sub {
            font-size: 0.62rem;
            font-weight: 700;
            color: #6e727e;
            letter-spacing: 0.08em;
            margin-top: 3px;
        }

        .app-nav-section {
            font-size: 0.78rem;
            font-weight: 700;
            color: #8c8598;
            padding: 0 12px;
            margin: 14px 0 8px;
        }

        .app-nav-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .app-nav-link {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 14px;
            border-radius: 12px;
            text-decoration: none;
            color: #3f3a4a;
            font-size: 0.9rem;
            font-weight: 600;
            transition: all 0.2s ease;
        }

        .app-nav-link svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .app-nav-link:hover {
            background-color: #f3ecfc;
            color: #2d174e;
        }

        .app-nav-link.active {
            background: linear-gradient(90deg, #7f53b5 0%, #986ed0 100%);
            color: #ffffff;
            box-shadow: 0 4px 14px rgba(133, 92, 184, 0.28);
        }

        .app-sidebar-footer {
            margin-top: auto;
            padding-top: 20px;
        }

        .app-logout-btn {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            padding: 10px 14px;
            border-radius: 10px;
            border: none;
            background: none;
            color: #e04f4f;
            font-family: inherit;
            font-size: 0.9rem;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.2s;
        }

        .app-logout-btn:hover { background-color: #fff1f1; }
        .app-logout-btn svg { width: 20px; height: 20px; flex-shrink: 0; }

        /* ========== MAIN WRAPPER & STICKY NAVBAR ========== */
        .app-main-wrapper {
            margin-left: var(--sidebar-width);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            width: calc(100% - var(--sidebar-width));
        }

        .app-topbar {
            position: sticky;
            top: 0;
            height: var(--navbar-height);
            background-color: #ffffff;
            border-bottom: 1px solid var(--brand-border);
            padding: 0 32px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            z-index: 60;
        }

        .app-search-box {
            display: flex;
            align-items: center;
            gap: 10px;
            background-color: #f8f5fc;
            border: 1px solid var(--brand-border);
            border-radius: 999px;
            padding: 9px 18px;
            width: 340px;
            max-width: 100%;
        }

        .app-search-box svg { width: 18px; height: 18px; color: #8c8598; flex-shrink: 0; }
        .app-search-box input {
            border: none;
            background: transparent;
            outline: none;
            width: 100%;
            font-family: inherit;
            font-size: 0.86rem;
            color: var(--brand-text-dark);
        }

        .app-topbar-right {
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .app-profile-pill {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .app-profile-avatar {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            object-fit: cover;
            border: 1.5px solid #d8c9f0;
        }

        .app-profile-name { font-size: 0.86rem; font-weight: 700; color: var(--brand-text-dark); line-height: 1.2; }
        .app-profile-role { font-size: 0.74rem; font-weight: 600; color: var(--brand-text-muted); }

        .app-content-area {
            padding: 28px 32px;
            flex: 1;
        }
        .app-content-area > h1,
        .app-content-area > .page-title {
            margin-bottom: 20px !important;
        }

        /* Alert banners */
        .app-alert-success {
            background: #dcfce7;
            border: 1px solid #86efac;
            color: #166534;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 0.88rem;
            font-weight: 600;
            margin-bottom: 18px;
        }
        .app-alert-error {
            background: #fee2e2;
            border: 1px solid #fca5a5;
            color: #991b1b;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 0.88rem;
            font-weight: 600;
            margin-bottom: 18px;
        }

        /* Logout Modal */
        .logout-modal-backdrop {
            position: fixed; inset: 0; background: rgba(31, 27, 38, 0.5);
            display: none; align-items: center; justify-content: center; z-index: 9999;
        }
        .logout-modal-backdrop.show { display: flex; }
        .logout-modal-card {
            background: #fff; border-radius: 20px; padding: 28px 32px; width: 100%; max-width: 400px;
            text-align: center; box-shadow: 0 20px 50px rgba(45, 23, 78, 0.2);
        }
        .logout-modal-logo { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 16px; }
        .logout-modal-logo-img { width: 34px; height: 34px; object-fit: contain; }
        .logout-modal-logo-text { font-size: 1.3rem; font-weight: 800; color: #5b3296; }
        .logout-modal-title { font-size: 1.05rem; font-weight: 700; color: #2d174e; margin-bottom: 22px; }
        .logout-modal-actions { display: flex; gap: 12px; }
        .logout-btn-cancel {
            flex: 1; padding: 10px; border-radius: 10px; border: 1.5px solid #d8c9f0;
            background: #fff; color: #2d174e; font-weight: 700; cursor: pointer; font-family: inherit;
        }
        .logout-btn-confirm {
            flex: 1; padding: 10px; border-radius: 10px; border: none;
            background: #e04f4f; color: #fff; font-weight: 700; cursor: pointer; font-family: inherit;
        }

        @media (max-width: 768px) {
            .app-sidebar { display: none; }
            .app-main-wrapper { margin-left: 0; width: 100%; }
            .app-topbar { padding: 0 16px; }
            .app-content-area { padding: 20px 16px; }
        }
    </style>
    @stack('styles')
</head>
<body>
    @include('partials.sidebar')

    <div class="app-main-wrapper">
        @include('partials.navbar')

        <main class="app-content-area">
            @if(session('success'))
                <div class="app-alert-success">{{ session('success') }}</div>
            @endif
            @if(session('error'))
                <div class="app-alert-error">{{ session('error') }}</div>
            @endif
            @if($errors->any())
                <div class="app-alert-error">
                    <ul style="margin-left: 18px;">
                        @foreach($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif

            @yield('content')
        </main>
    </div>

    <div class="logout-modal-backdrop" id="logoutModal" role="dialog" aria-modal="true" aria-labelledby="logoutModalTitle">
        <div class="logout-modal-card">
            <div class="logout-modal-logo">
                <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo Logo" class="logout-modal-logo-img">
                <span class="logout-modal-logo-text">Benevo</span>
            </div>
            <h2 class="logout-modal-title" id="logoutModalTitle">Apakah anda yakin untuk Keluar?</h2>
            <div class="logout-modal-actions">
                <button type="button" class="logout-btn-cancel" onclick="closeLogoutModal()">Batal</button>
                <form action="{{ route('logout') }}" method="POST" style="display:contents;">
                    @csrf
                    <button type="submit" class="logout-btn-confirm">Keluar</button>
                </form>
            </div>
        </div>
    </div>

    <script>
        function openLogoutModal() {
            const modal = document.getElementById('logoutModal');
            if (modal) modal.classList.add('show');
        }
        function closeLogoutModal() {
            const modal = document.getElementById('logoutModal');
            if (modal) modal.classList.remove('show');
        }
        document.addEventListener('click', function (e) {
            const modal = document.getElementById('logoutModal');
            if (e.target === modal) closeLogoutModal();
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') closeLogoutModal();
        });
    </script>
    @stack('scripts')
</body>
</html>
