<header class="wizard-topbar">
    <div class="wizard-topbar-left">
        <a href="{{ route('operator.dashboard') }}" class="wizard-brand">
            <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo Logo" class="wizard-brand-img">
            <div>
                <div class="wizard-brand-title">Benevo</div>
                <div class="wizard-brand-sub">CMS PLATFORM</div>
            </div>
        </a>
        <nav class="wizard-breadcrumb" aria-label="Breadcrumb">
            <span>&rsaquo;</span>
            <a href="{{ route('operator.manajemen-kampanye') }}">Manajemen Kampanye</a>
            <span>&rsaquo;</span>
            <span class="current">Buat Kampanye</span>
        </nav>
    </div>
    <div class="wizard-avatar" title="{{ auth()->user()->name ?? 'Operator' }}">
        {{ strtoupper(substr(auth()->user()->name ?? 'O', 0, 1)) }}
    </div>
</header>
