<style>
    /* Sinkronisasi ukuran & style topbar & sidebar di semua halaman admin */
    .icon-action-btn[aria-label="Notifikasi"] {
        width: 38px !important;
        height: 38px !important;
        padding: 0 !important;
        border-radius: 10px !important;
        border: 1px solid #e9e2f5 !important;
        background: #ffffff !important;
        display: inline-flex !important;
        align-items: center !important;
        justify-content: center !important;
        position: relative !important;
    }
    .icon-action-btn[aria-label="Notifikasi"] svg {
        width: 18px !important;
        height: 18px !important;
    }
    .profile-avatar {
        width: 38px !important;
        height: 38px !important;
        border-radius: 50% !important;
        object-fit: cover !important;
        flex-shrink: 0 !important;
    }
    .nav-link svg {
        width: 18px !important;
        height: 18px !important;
        flex-shrink: 0 !important;
    }
    .mode-banner, .mode-card, .modus-card {
        display: none !important;
    }

    .notif-wrapper { position: relative; display: inline-flex; }
    .notif-dropdown {
        position: absolute;
        top: calc(100% + 12px);
        right: 0;
        width: 370px;
        background: #ffffff;
        border-radius: 16px;
        box-shadow: 0 14px 40px rgba(45, 23, 78, 0.18);
        border: 1px solid #e9e2f5;
        z-index: 9999;
        display: none;
        overflow: hidden;
    }
    .notif-dropdown.show { display: block; }
    .notif-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 16px 18px 12px;
        border-bottom: 1px solid #f0e8fc;
    }
    .notif-header-title { font-size: 1rem; font-weight: 800; color: #2d174e; }
    .notif-count-pill {
        background: #ede5fa;
        color: #64409b;
        font-size: 0.74rem;
        font-weight: 700;
        padding: 3px 10px;
        border-radius: 999px;
    }
    .notif-list { max-height: 360px; overflow-y: auto; }
    .notif-item {
        display: flex;
        align-items: flex-start;
        gap: 12px;
        padding: 13px 18px;
        text-decoration: none;
        border-bottom: 1px solid #f5f0fc;
        transition: background 0.15s;
        cursor: pointer;
    }
    .notif-item.unread { background: #f6f1fc; }
    .notif-item:hover { background: #ede5fa; }
    .notif-icon {
        width: 36px;
        height: 36px;
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
        color: #ffffff;
    }
    .notif-icon.purple { background: #9333ea; }
    .notif-icon.orange { background: #f59e0b; }
    .notif-icon.pink { background: #ec4899; }
    .notif-icon.red { background: #ef4444; }
    .notif-icon svg { width: 18px; height: 18px; }
    .notif-body { flex: 1; min-width: 0; }
    .notif-item-title { font-size: 0.84rem; font-weight: 700; color: #1f1b26; margin-bottom: 2px; }
    .notif-item-desc { font-size: 0.76rem; color: #5b4876; line-height: 1.35; }
    .notif-item-time { font-size: 0.7rem; color: #8c8598; margin-top: 4px; }
    .notif-unread-dot {
        width: 8px;
        height: 8px;
        border-radius: 50%;
        background: #5b3296;
        flex-shrink: 0;
        margin-top: 6px;
    }
    .notif-item:not(.unread) .notif-unread-dot { display: none; }
    .notif-footer {
        padding: 12px 18px;
        text-align: center;
        border-top: 1px solid #f0e8fc;
        background: #ffffff;
    }
    .notif-mark-all-btn {
        background: none;
        border: none;
        color: #2d174e;
        font-family: inherit;
        font-size: 0.82rem;
        font-weight: 700;
        cursor: pointer;
    }
    .notif-mark-all-btn:hover { color: #64409b; text-decoration: underline; }
</style>

<div class="notif-dropdown" id="adminNotifDropdown" role="dialog" aria-label="Notifikasi">
    <div class="notif-header">
        <span class="notif-header-title">Notifikasi</span>
        <span class="notif-count-pill" id="notifCountPill">3 baru</span>
    </div>
    <div class="notif-list">
        <a href="{{ route('rekapitulasi-dana') }}?tab=menunggu#pencairanDana" class="notif-item unread" data-notif-id="n1">
            <div class="notif-icon purple">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2"/></svg>
            </div>
            <div class="notif-body">
                <div class="notif-item-title">Pengajuan Pencairan Dana</div>
                <div class="notif-item-desc">Operator 025 : Kampanye Bantuan Pendidikan Provinsi Papua</div>
                <div class="notif-item-time">1 menit yang lalu</div>
            </div>
            <span class="notif-unread-dot"></span>
        </a>

        <a href="{{ route('kampanye-ditinjau') }}" class="notif-item unread" data-notif-id="n2">
            <div class="notif-icon orange">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg>
            </div>
            <div class="notif-body">
                <div class="notif-item-title">Kampanye dilaporkan</div>
                <div class="notif-item-desc">"Sumbangan Panti Asuhan" dilaporkan donatur dan menunggu tinjauan</div>
                <div class="notif-item-time">1 menit yang lalu</div>
            </div>
            <span class="notif-unread-dot"></span>
        </a>

        <a href="{{ route('pengajuan-kampanye') }}" class="notif-item unread" data-notif-id="n3">
            <div class="notif-icon pink">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="5" width="18" height="14" rx="2"/><polyline points="3 7 12 13 21 7"/></svg>
            </div>
            <div class="notif-body">
                <div class="notif-item-title">Pengajuan Kampanye</div>
                <div class="notif-item-desc">Pengajuan pada kampanye "Pemadaman Karhutla" Nominal "Rp8.000.000" dapat dilihat selengkapnya.</div>
                <div class="notif-item-time">5 menit yang lalu</div>
            </div>
            <span class="notif-unread-dot"></span>
        </a>

        <a href="{{ route('kelola-akun-operator') }}" class="notif-item" data-notif-id="n4">
            <div class="notif-icon red">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
            </div>
            <div class="notif-body">
                <div class="notif-item-title">Operator harap ditangguhkan</div>
                <div class="notif-item-desc">Operator 025 telah melanggar ketentuan serta 3 kampanye yang telah dibekukan.</div>
                <div class="notif-item-time">20 menit yang lalu</div>
            </div>
            <span class="notif-unread-dot"></span>
        </a>
    </div>
    <div class="notif-footer">
        <button type="button" class="notif-mark-all-btn" id="markAllNotifReadBtn">Tandai semua sudah dibaca</button>
    </div>
</div>

<script>
    // Sinkronisasi icon sidebar agar sama persis di semua halaman admin
    (function () {
        const iconMap = [
            { match: 'dashboard', svg: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>' },
            { match: 'rekapitulasi', svg: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 7V4a1 1 0 0 0-1-1H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1"/><path d="M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4"/></svg>' },
            { match: 'kampanye', svg: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m3 11 18-5v12L3 14v-3z"/><path d="M11.6 16.8a3 3 0 1 1-5.8-1.6"/></svg>' },
            { match: 'donatur', svg: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>' },
            { match: 'operator', svg: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>' }
        ];
        document.querySelectorAll('.sidebar .nav-link').forEach(link => {
            const href = (link.getAttribute('href') || '').toLowerCase();
            const found = iconMap.find(item => href.includes(item.match));
            const oldSvg = link.querySelector('svg');
            if (found && oldSvg) {
                oldSvg.outerHTML = found.svg;
            }
        });
    })();

    (function () {
        const bellBtn = document.querySelector('.icon-action-btn[aria-label="Notifikasi"]');
        const dropdown = document.getElementById('adminNotifDropdown');
        if (!bellBtn || !dropdown) return;

        // Bungkus bellBtn agar dropdown menempel rapi di bawahnya
        const wrapper = document.createElement('div');
        wrapper.className = 'notif-wrapper';
        bellBtn.parentNode.insertBefore(wrapper, bellBtn);
        wrapper.appendChild(bellBtn);
        wrapper.appendChild(dropdown);

        const bellDot = bellBtn.querySelector('.notif-badge-dot');
        const countPill = document.getElementById('notifCountPill');

        function updateNotifBadge() {
            const unreadCount = dropdown.querySelectorAll('.notif-item.unread').length;
            if (countPill) {
                countPill.textContent = unreadCount > 0 ? `${unreadCount} baru` : '0 baru';
                countPill.style.display = unreadCount > 0 ? 'inline-block' : 'none';
            }
            if (bellDot) {
                bellDot.style.display = unreadCount > 0 ? 'block' : 'none';
            }
        }

        bellBtn.addEventListener('click', function (e) {
            e.preventDefault();
            e.stopPropagation();
            dropdown.classList.toggle('show');
        });

        dropdown.querySelectorAll('.notif-item').forEach(item => {
            item.addEventListener('click', function () {
                this.classList.remove('unread');
                updateNotifBadge();
            });
        });

        const markAllBtn = document.getElementById('markAllNotifReadBtn');
        if (markAllBtn) {
            markAllBtn.addEventListener('click', function (e) {
                e.stopPropagation();
                dropdown.querySelectorAll('.notif-item.unread').forEach(item => item.classList.remove('unread'));
                updateNotifBadge();
            });
        }

        document.addEventListener('click', function (e) {
            if (!wrapper.contains(e.target)) {
                dropdown.classList.remove('show');
            }
        });

        updateNotifBadge();
    })();
</script>
