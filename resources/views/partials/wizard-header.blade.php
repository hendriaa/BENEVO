<header class="wizard-topbar">
    <div class="wizard-topbar-left">
        <a href="{{ route('operator.dashboard') }}" class="wizard-brand">
            <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo Logo" class="wizard-brand-img">
            <div>
                <div class="wizard-brand-title" style="position:relative; display:inline-block; background:linear-gradient(90deg, #533088 0%, #8356b8 50%, #f8df64 100%); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; font-weight:800;">
                    Benevo
                    <span style="position:absolute; top:-2px; right:-13px; width:8px; height:8px; border-radius:50%; background:#f8e473;" aria-hidden="true"></span>
                </div>
                <div class="wizard-brand-sub" style="color:#533088; font-weight:500; letter-spacing:0.06em;">CMS PLATFORM</div>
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
