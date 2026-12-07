<header class="app-topbar">
    <form method="GET" action="{{ auth()->check() && auth()->user()->role === 'operator' ? route('operator.manajemen-kampanye') : route('manajemen-kampanye') }}" class="app-search-box">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Cari Kampanye..." aria-label="Cari Kampanye">
    </form>

    <div class="app-topbar-right">
        <div class="app-profile-pill">
            <img src="https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=120&q=80" alt="Avatar" class="app-profile-avatar">
            <div>
                <div class="app-profile-name">{{ auth()->user()->name ?? 'Operator Benevo' }}</div>
                <div class="app-profile-role">{{ ucfirst(auth()->user()->role ?? 'Operator') }}</div>
            </div>
        </div>
    </div>
</header>
