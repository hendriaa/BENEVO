<header class="app-topbar">
    <h1 class="app-topbar-title">
        @hasSection('page_title')
            @yield('page_title')
        @else
            @yield('title', 'Dashboard')
        @endif
    </h1>

    <div class="app-topbar-right">
        <button class="icon-action-btn" type="button" aria-label="Notifikasi">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
            </svg>
            <span class="notif-badge-dot" style="width:8px; height:8px; top:8px; right:8px;"></span>
        </button>

        <div class="app-profile-pill">
            <img src="https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=120&q=80" alt="Avatar" class="app-profile-avatar">
            <div>
                <div class="app-profile-name">{{ auth()->user()->name ?? 'Harry Vaughan' }}</div>
                <div class="app-profile-role">{{ ucfirst(auth()->user()->role ?? 'Admin') }}</div>
            </div>
        </div>
    </div>
</header>
