<aside class="app-sidebar">
    <a href="{{ route('dashboard') }}" class="app-sidebar-brand">
        <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo Logo" class="app-brand-logo">
        <div>
            <div class="app-brand-title" style="position:relative; display:inline-block; background:linear-gradient(90deg, #533088 0%, #8356b8 50%, #f8df64 100%); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; font-weight:800;">
                Benevo
                <span style="position:absolute; top:-2px; right:-13px; width:8px; height:8px; border-radius:50%; background:#f8e473;" aria-hidden="true"></span>
            </div>
            <div class="app-brand-sub" style="color:#533088; font-weight:500; letter-spacing:0.06em;">CMS PLATFORM</div>
        </div>
    </a>

    <div class="app-nav-section">Menu Utama</div>
    <ul class="app-nav-list">
        @if(auth()->check() && auth()->user()->role === 'operator')
            <li>
                <a href="{{ route('operator.dashboard') }}"
                   class="app-nav-link {{ request()->routeIs('operator.dashboard') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
                    <span>Dashboard</span>
                </a>
            </li>
            <li>
                <a href="{{ route('operator.manajemen-kampanye') }}"
                   class="app-nav-link {{ request()->routeIs('operator.manajemen-kampanye') || request()->routeIs('operator.buat-kampanye') || request()->routeIs('buat-kampanye') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="15" height="12" rx="2"/><path d="M3 8h15"/><circle cx="7.5" cy="11.5" r="1"/><path d="M10.5 11.5h4.5"/><circle cx="19" cy="15" r="2.2" fill="currentColor" stroke="none"/><path d="M15.2 20.5c.4-1.8 1.9-3 3.8-3s3.4 1.2 3.8 3H15.2z" fill="currentColor" stroke="none"/></svg>
                    <span>Manajemen Kampanye</span>
                </a>
            </li>
            <li>
                <a href="{{ route('operator.pemasukan-dana-donasi') }}"
                   class="app-nav-link {{ request()->routeIs('operator.pemasukan-dana-donasi') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
                    <span>Pemasukan Dana Donasi</span>
                </a>
            </li>
            <li>
                <a href="{{ route('operator.catatan-pengeluaran-donasi') }}"
                   class="app-nav-link {{ request()->routeIs('operator.catatan-pengeluaran-donasi') || request()->routeIs('catatan-pengeluaran-donasi') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                    <span>Catatan Pengeluaran Donasi</span>
                </a>
            </li>
            <li>
                <a href="{{ route('operator.rekapitulasi-dana') }}"
                   class="app-nav-link {{ request()->routeIs('operator.rekapitulasi-dana') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 7V4a1 1 0 0 0-1-1H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1"/><path d="M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4"/></svg>
                    <span>Rekapitulasi Dana</span>
                </a>
            </li>
        @else
            <li>
                <a href="{{ route('dashboard') }}"
                   class="app-nav-link {{ request()->routeIs('dashboard') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
                    <span>Dashboard</span>
                </a>
            </li>
            <li>
                <a href="{{ route('rekapitulasi-dana') }}"
                   class="app-nav-link {{ request()->routeIs('rekapitulasi-dana') || request()->routeIs('peninjauan-pencairan-dana') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 7V4a1 1 0 0 0-1-1H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1"/><path d="M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4"/></svg>
                    <span>Rekapitulasi Dana</span>
                </a>
            </li>
            <li>
                <a href="{{ route('manajemen-kampanye') }}"
                   class="app-nav-link {{ request()->routeIs('manajemen-kampanye') || request()->routeIs('pengajuan-kampanye') || request()->routeIs('detail-pengajuan-kampanye') || request()->routeIs('kampanye-ditinjau') || request()->routeIs('detail-peninjauan-kampanye') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="15" height="12" rx="2"/><path d="M3 8h15"/><circle cx="7.5" cy="11.5" r="1"/><path d="M10.5 11.5h4.5"/><circle cx="19" cy="15" r="2.2" fill="currentColor" stroke="none"/><path d="M15.2 20.5c.4-1.8 1.9-3 3.8-3s3.4 1.2 3.8 3H15.2z" fill="currentColor" stroke="none"/></svg>
                    <span>Manajemen Kampanye</span>
                </a>
            </li>
            <li>
                <a href="{{ route('donatur') }}"
                   class="app-nav-link {{ request()->routeIs('donatur') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="currentColor" stroke="none"><circle cx="12" cy="7.5" r="4"/><path d="M4 20c0-3.8 3.6-6.5 8-6.5s8 2.7 8 6.5v1H4v-1z"/></svg>
                    <span>Donatur</span>
                </a>
            </li>
        @endif
    </ul>

    @if(auth()->check() && auth()->user()->role === 'admin')
        <div class="app-nav-section">Admin</div>
        <ul class="app-nav-list">
            <li>
                <a href="{{ route('kelola-akun-operator') }}"
                   class="app-nav-link {{ request()->routeIs('kelola-akun-operator') || request()->routeIs('tangguhkan-operator') || request()->routeIs('operator-refund') || request()->routeIs('pendaftaran-operator') || request()->routeIs('detail-pendaftaran-operator') ? 'active' : '' }}">
                    <svg viewBox="0 0 24 24" fill="currentColor" stroke="none"><circle cx="9.5" cy="7.5" r="3.5"/><path d="M3 19.5c0-3.2 2.9-5.5 6.5-5.5 1.1 0 2.1.2 3 .6-.4.8-.6 1.7-.6 2.7 0 .8.2 1.5.5 2.2H3z"/><path d="M18.5 13.5l.6 1.2c.3.1.6.2.9.4l1.2-.4.8 1.4-1 .8c.1.3.1.7 0 1l1 .8-.8 1.4-1.2-.4c-.3.2-.6.3-.9.4l-.6 1.2h-1.6l-.6-1.2c-.3-.1-.6-.2-.9-.4l-1.2.4-.8-1.4 1-.8c-.1-.3-.1-.7 0-1l-1-.8.8-1.4 1.2.4c.3-.2.6-.3.9-.4l.6-1.2h1.6zm-.8 2.8a1.4 1.4 0 1 0 0 2.8 1.4 1.4 0 0 0 0-2.8z"/></svg>
                    <span>Kelola Akun Operator</span>
                </a>
            </li>
        </ul>
    @endif

    <div class="app-sidebar-footer">
        <button type="button" class="app-logout-btn" onclick="openLogoutModal()">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
            <span>Log out</span>
        </button>
    </div>
</aside>
