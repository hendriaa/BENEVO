@extends('layouts.app')

@section('title', 'Kelola Akun Operator')
@section('page_title', 'Manajemen Akun Operator')

@push('styles')
<style>
        /* Form Card */
        .suspend-card {
            background-color: var(--bg-card);
            border-radius: 24px;
            padding: 36px 40px;
            box-shadow: 0 4px 20px rgba(90, 50, 140, 0.05);
            max-width: 860px;
            display: flex;
            flex-direction: column;
        }

        .suspend-card-title {
            font-size: 1.45rem;
            font-weight: 800;
            color: #2b1d4c;
            margin-bottom: 22px;
            letter-spacing: -0.02em;
        }

        .operator-info-box {
            background-color: #ebe2f8;
            border-radius: 16px;
            padding: 22px 26px;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .operator-info-name {
            font-size: 1.4rem;
            font-weight: 800;
            color: #2b1d4c;
            letter-spacing: -0.02em;
        }

        .operator-info-desc {
            font-size: 0.94rem;
            color: #4b3d64;
            line-height: 1.45;
            font-weight: 500;
        }

        .form-group {
            margin-top: 24px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .form-label {
            font-size: 1rem;
            font-weight: 700;
            color: #2b1d4c;
        }

        .form-label .req {
            color: #d93838;
        }

        .form-input {
            width: 100%;
            height: 48px;
            border-radius: 14px;
            border: 1.5px solid #d5c8ed;
            background-color: #faf8fd;
            padding: 0 18px;
            font-family: inherit;
            font-size: 0.95rem;
            color: #2a1e46;
            outline: none;
            transition: all 0.2s ease;
        }

        .form-input:focus {
            border-color: #794ea8;
            background-color: #ffffff;
            box-shadow: 0 0 0 3px rgba(121, 78, 168, 0.15);
        }

        .form-input::placeholder,
        .form-textarea::placeholder {
            color: #a49cb5;
        }

        .textarea-wrap {
            position: relative;
            display: flex;
            flex-direction: column;
        }

        .form-textarea {
            width: 100%;
            min-height: 105px;
            border-radius: 14px;
            border: 1.5px solid #d5c8ed;
            background-color: #faf8fd;
            padding: 14px 18px 30px 18px;
            font-family: inherit;
            font-size: 0.95rem;
            color: #2a1e46;
            outline: none;
            resize: vertical;
            line-height: 1.45;
            transition: all 0.2s ease;
        }

        .form-textarea:focus {
            border-color: #794ea8;
            background-color: #ffffff;
            box-shadow: 0 0 0 3px rgba(121, 78, 168, 0.15);
        }

        .char-counter {
            position: absolute;
            right: 16px;
            bottom: 10px;
            font-size: 0.8rem;
            color: #8c829e;
            font-weight: 500;
            pointer-events: none;
        }

        /* Warning Box */
        .warning-box {
            margin-top: 24px;
            background-color: #faecc0;
            border: 1px solid #e7d38d;
            border-radius: 14px;
            padding: 20px 24px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .warning-title {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.98rem;
            font-weight: 800;
            color: #a54b10;
        }

        .warning-title svg {
            width: 18px;
            height: 18px;
            fill: #c6381e;
            flex-shrink: 0;
        }

        .warning-list {
            margin-left: 24px;
            display: flex;
            flex-direction: column;
            gap: 4px;
            color: #6e5424;
            font-size: 0.9rem;
            line-height: 1.5;
        }

        .warning-list strong {
            color: #4f3b14;
        }

        /* Form Actions */
        .form-actions-row {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 16px;
            margin-top: 32px;
        }

        .btn-cancel {
            height: 50px;
            border-radius: 14px;
            border: 1.5px solid #8e909e;
            background-color: #ffffff;
            color: #2c2938;
            font-size: 1rem;
            font-weight: 700;
            padding: 0 38px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.15s ease;
            font-family: inherit;
        }

        .btn-cancel:hover {
            background-color: #f7f6f9;
            border-color: #555869;
        }

        .btn-suspend-submit {
            height: 50px;
            border-radius: 14px;
            border: none;
            background-color: #c42b2b;
            color: #ffffff;
            font-size: 1.02rem;
            font-weight: 700;
            padding: 0 34px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 14px rgba(196, 43, 43, 0.35);
            transition: all 0.15s ease;
            font-family: inherit;
        }

        .btn-suspend-submit:hover {
            background-color: #a92020;
            transform: translateY(-1px);
            box-shadow: 0 6px 18px rgba(196, 43, 43, 0.45);
        }

        /* ========== CONFIRMATION MODAL POPUP (Image 3) ========== */
        .suspend-modal-backdrop {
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

        .suspend-modal-backdrop.show {
            display: flex !important;
            opacity: 1 !important;
            pointer-events: auto !important;
        }

        .suspend-modal-card {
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

        .suspend-modal-backdrop.show .suspend-modal-card {
            transform: scale(1);
        }

        .suspend-modal-title {
            font-size: 1.45rem;
            font-weight: 800;
            color: #2b1d4c;
            margin-bottom: 18px;
            letter-spacing: -0.02em;
        }

        .suspend-modal-actions {
            display: grid;
            grid-template-columns: 1fr 1.6fr;
            gap: 16px;
            margin-top: 26px;
        }

        .suspend-modal-btn-cancel {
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

        .suspend-modal-btn-cancel:hover {
            background-color: #f7f6f9;
        }

        .suspend-modal-btn-confirm {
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

        .suspend-modal-btn-confirm:hover {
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
                <!-- Suspend Operator Card (Image 2) -->
                <div class="suspend-card">
                    <h2 class="suspend-card-title">Tangguhkan Operator OP025</h2>

                    <!-- Operator Info Box -->
                    <div class="operator-info-box">
                        <div class="operator-info-name">Yira Saki</div>
                        <div class="operator-info-desc">Terdaftar 17 Agustus 2026 - terakhir aktif mengelola web kampanye 30 hari yang lalu - 1 kampanye aktif - dana kampanye belum dicairkan</div>
                    </div>

                    <!-- Form -->
                    <div class="form-group">
                        <label class="form-label" for="alasan">Alasan Penangguhan<span class="req">*</span></label>
                        <input type="text" id="alasan" class="form-input" placeholder="Alasan yang relevan...">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="catatan">Catatan untuk Operator<span class="req">*</span></label>
                        <div class="textarea-wrap">
                            <textarea id="catatan" class="form-textarea" placeholder="Pesan sebelum tindak lanjuti..." oninput="updateCharCount(this)"></textarea>
                            <span class="char-counter" id="counterText">0/100</span>
                        </div>
                    </div>

                    <!-- Warning Box -->
                    <div class="warning-box">
                        <div class="warning-title">
                            <svg viewBox="0 0 24 24"><path d="M1 21h22L12 2 1 21zm12-3h-2v-2h2v2zm0-4h-2v-4h2v4z"/></svg>
                            <span>Dampak Penangguhan</span>
                        </div>
                        <ul class="warning-list">
                            <li>Operator tidak dapat masuk dan sesi aktif diakhiri.</li>
                            <li>Penangguhan Operator, membuat kampanye operator tersebut <strong>dihentikan</strong>.</li>
                            <li>Kampanye yang telah dibekukan dan hendak dihentikan akan di <strong>refund</strong> kepada donatur.</li>
                        </ul>
                    </div>

                    <!-- Action Buttons -->
                    <div class="form-actions-row">
                        <a href="{{ route('kelola-akun-operator') }}" class="btn-cancel">Batal</a>
                        <button type="button" class="btn-suspend-submit" onclick="openSuspendModal()">Tangguhkan Operator</button>
                    </div>
                </div>
@endsection

    <!-- ================= CONFIRMATION MODAL POPUP (Image 3) ================= -->
    <div class="suspend-modal-backdrop" id="suspendModal" role="dialog" aria-modal="true" aria-labelledby="suspendModalTitle">
        <div class="suspend-modal-card">
            <h3 class="suspend-modal-title" id="suspendModalTitle">Konfirmasi Penangguhan Operator</h3>

            <!-- Operator Box -->
            <div class="operator-info-box">
                <div class="operator-info-name">Yira Saki</div>
                <div class="operator-info-desc">Terdaftar 17 Agustus 2026 - terakhir aktif mengelola web kampanye 30 hari yang lalu</div>
            </div>

            <!-- Warning Box -->
            <div class="warning-box">
                <div class="warning-title">
                    <svg viewBox="0 0 24 24"><path d="M1 21h22L12 2 1 21zm12-3h-2v-2h2v2zm0-4h-2v-4h2v4z"/></svg>
                    <span>Dampak Penangguhan</span>
                </div>
                <ul class="warning-list">
                    <li>Operator tidak dapat masuk dan sesi aktif diakhiri.</li>
                    <li>Penangguhan Operator, membuat kampanye operator tersebut <strong>dihentikan</strong>.</li>
                    <li>Kampanye yang telah dibekukan dan hendak dihentikan akan di <strong>refund</strong> kepada donatur.</li>
                </ul>
            </div>

            <!-- Modal Action Buttons -->
            <div class="suspend-modal-actions">
                <button type="button" class="suspend-modal-btn-cancel" onclick="closeSuspendModal()">Batal</button>
                <a href="{{ route('operator-refund') }}" class="suspend-modal-btn-confirm" onclick="localStorage.setItem('benevo_operator_suspended', 'true')">Ya, Tangguhkan Operator</a>
            </div>
        </div>
    </div>

    <!-- ================= LOGOUT MODAL POPUP ================= -->
    <div class="logout-modal-backdrop" id="logoutModal" role="dialog" aria-modal="true" aria-labelledby="logoutModalTitle">
        <div class="logout-modal-card">
            <div class="logout-modal-logo">
                <img src="{{ asset('images/benevo-logo.png') }}" alt="Benevo Logo" class="logout-modal-logo-img">
                <span class="logout-modal-logo-text">Benevo</span>
            </div>
            
            <h2 class="logout-modal-title" id="logoutModalTitle">Apakah anda yakin untuk Keluar?</h2>
            
            <div class="logout-modal-actions">
                <button type="button" class="logout-btn-cancel" onclick="closeLogoutModal()">Batal</button>
                <a href="{{ route('login') }}" class="logout-btn-confirm">Keluar</a>
            </div>
        </div>
    </div>

@push('scripts')
    <script>
        function updateCharCount(el) {
            const count = el.value.length;
            const counter = document.getElementById('counterText');
            if (counter) {
                counter.textContent = `${count}/100`;
            }
        }

        function openSuspendModal() {
            const modal = document.getElementById('suspendModal');
            if (modal) {
                modal.classList.add('show');
                document.body.style.overflow = 'hidden';
            }
        }

        function closeSuspendModal() {
            const modal = document.getElementById('suspendModal');
            if (modal) {
                modal.classList.remove('show');
                document.body.style.overflow = '';
            }
        }

        function openLogoutModal() {
            const modal = document.getElementById('logoutModal');
            if (modal) {
                modal.classList.add('show');
                document.body.style.overflow = 'hidden';
            }
        }

        function closeLogoutModal() {
            const modal = document.getElementById('logoutModal');
            if (modal) {
                modal.classList.remove('show');
                document.body.style.overflow = '';
            }
        }

        document.addEventListener('click', function(e) {
            const suspendModal = document.getElementById('suspendModal');
            if (e.target === suspendModal) {
                closeSuspendModal();
            }
            const logoutModal = document.getElementById('logoutModal');
            if (e.target === logoutModal) {
                closeLogoutModal();
            }
        });

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closeSuspendModal();
                closeLogoutModal();
            }
        });
    </script>
@endpush
