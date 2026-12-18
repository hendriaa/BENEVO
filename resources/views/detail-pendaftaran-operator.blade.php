@extends('layouts.app')

@section('title', 'Detail Pendaftaran Operator')
@section('page_title', 'Pendaftaran Operator')

@push('styles')
<style>
    :root {
        --bg-page: #f2ecfa;
        --bg-card: #ffffff;
        --brand-purple: #855cb8;
        --brand-purple-dark: #522c88;
        --brand-purple-heading: #2d174e;
        --brand-text-dark: #1f1b26;
        --brand-text-muted: #6e727e;
        --brand-border: #e9e2f5;
    }

    .page-header {
        margin-bottom: 24px;
        display: flex;
        align-items: center;
        justify-content: space-between;
    }

    .page-title {
        font-size: 1.75rem;
        font-weight: 800;
        color: var(--brand-purple-heading);
        letter-spacing: -0.02em;
    }

    .detail-grid {
        display: grid;
        grid-template-columns: 1fr 310px;
        gap: 24px;
        align-items: start;
    }

    @media (max-width: 992px) {
        .detail-grid {
            grid-template-columns: 1fr;
        }
    }

    .left-column {
        display: flex;
        flex-direction: column;
        gap: 20px;
    }

    .info-card {
        background-color: var(--bg-card);
        border-radius: 16px;
        padding: 24px 28px;
        box-shadow: 0 4px 20px rgba(45, 23, 78, 0.05);
        border: 1px solid var(--brand-border);
    }

    .card-heading {
        font-size: 1.05rem;
        font-weight: 700;
        color: var(--brand-purple-heading);
        margin-bottom: 18px;
    }

    .profile-list {
        display: flex;
        flex-direction: column;
        gap: 14px;
    }

    .profile-row {
        font-size: 0.96rem;
        color: var(--brand-purple-heading);
        line-height: 1.6;
    }

    .profile-label {
        font-weight: 700;
    }

    .profile-value {
        font-weight: 500;
    }

    .doc-list {
        display: flex;
        flex-direction: column;
        gap: 12px;
    }

    .doc-item {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 12px 16px;
        background-color: #ebe4f6;
        border: 1px solid #cdbde9;
        border-radius: 10px;
    }

    .doc-left {
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .doc-badge {
        width: 34px;
        height: 38px;
        background-color: #855cb8;
        color: #ffffff;
        border-radius: 6px;
        display: flex;
        align-items: flex-end;
        justify-content: center;
        padding-bottom: 5px;
        font-size: 0.62rem;
        font-weight: 800;
        letter-spacing: 0.02em;
        position: relative;
        flex-shrink: 0;
    }

    .doc-meta {
        display: flex;
        flex-direction: column;
        gap: 2px;
    }

    .doc-name {
        font-size: 0.85rem;
        font-weight: 700;
        color: var(--brand-purple-heading);
    }

    .doc-size {
        font-size: 0.75rem;
        font-weight: 500;
        color: #6a558c;
    }

    .doc-open-btn {
        background: transparent;
        border: none;
        color: #5a3c85;
        cursor: pointer;
        padding: 4px;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        border-radius: 6px;
        transition: background-color 0.15s ease;
    }

    .doc-open-btn:hover {
        background-color: rgba(133, 92, 184, 0.14);
    }

    .doc-open-btn svg {
        width: 18px;
        height: 18px;
    }

    /* Peninjauan Card */
    .review-card {
        background-color: var(--bg-card);
        border-radius: 16px;
        padding: 22px 22px 24px;
        box-shadow: 0 4px 20px rgba(45, 23, 78, 0.05);
        border: 1px solid var(--brand-border);
    }

    .review-checkbox-group {
        display: flex;
        flex-direction: column;
        gap: 10px;
        margin-bottom: 16px;
    }

    .review-check-label {
        display: flex;
        align-items: center;
        gap: 10px;
        font-size: 0.82rem;
        font-weight: 600;
        color: var(--brand-text-dark);
        cursor: pointer;
        user-select: none;
    }

    .review-check-input {
        width: 18px;
        height: 18px;
        accent-color: #522c88;
        cursor: pointer;
        border-radius: 4px;
    }

    .reason-label {
        display: block;
        font-size: 0.78rem;
        font-weight: 600;
        color: var(--brand-text-dark);
        margin-bottom: 6px;
    }

    .reason-textarea {
        width: 100%;
        height: 92px;
        background-color: #ebe7f2;
        border: 1px solid #cdbde9;
        border-radius: 8px;
        padding: 10px 12px;
        font-family: inherit;
        font-size: 0.84rem;
        color: var(--brand-text-dark);
        resize: vertical;
        outline: none;
        margin-bottom: 14px;
    }

    .reason-textarea:focus {
        border-color: var(--brand-purple);
        background-color: #f6f3fb;
    }

    .reason-textarea:disabled {
        background-color: #e4e4e4;
        border-color: #d0d0d0;
        color: #8c8c8c;
        cursor: not-allowed;
    }

    .reason-error {
        font-size: 0.76rem;
        color: #dc2626;
        margin-top: -8px;
        margin-bottom: 12px;
        display: none;
    }

    /* Document Preview Modal */
    .doc-modal-overlay {
        position: fixed;
        inset: 0;
        background: rgba(20, 12, 34, 0.55);
        display: none;
        align-items: center;
        justify-content: center;
        z-index: 999;
        padding: 20px;
    }

    .doc-modal-overlay.open {
        display: flex;
    }

    .doc-modal-box {
        background: #ffffff;
        border-radius: 16px;
        width: 100%;
        max-width: 640px;
        overflow: hidden;
        box-shadow: 0 20px 50px rgba(20, 12, 34, 0.25);
        border: 1px solid var(--brand-border);
    }

    .doc-modal-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 16px 20px;
        border-bottom: 1px solid var(--brand-border);
    }

    .doc-modal-title {
        font-size: 0.98rem;
        font-weight: 700;
        color: var(--brand-purple-heading);
    }

    .doc-modal-close {
        background: #f2ecfa;
        border: none;
        width: 30px;
        height: 30px;
        border-radius: 8px;
        color: var(--brand-purple-heading);
        font-size: 1.1rem;
        font-weight: 700;
        cursor: pointer;
        display: inline-flex;
        align-items: center;
        justify-content: center;
    }

    .doc-modal-body {
        padding: 24px;
        background-color: #faf7fd;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        min-height: 280px;
        text-align: center;
        gap: 12px;
    }

    .doc-preview-placeholder {
        width: 100%;
        height: 240px;
        border: 2px dashed #c7b3e8;
        border-radius: 12px;
        background-color: #ffffff;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        gap: 8px;
        color: #6a558c;
        font-size: 0.9rem;
        font-weight: 600;
    }

    .review-actions {
        display: flex;
        flex-direction: column;
        gap: 8px;
    }

    .review-btn {
        width: 100%;
        height: 36px;
        border-radius: 6px;
        font-family: inherit;
        font-size: 0.82rem;
        font-weight: 700;
        cursor: not-allowed;
        transition: all 0.2s ease;
        border: 1px solid transparent;
    }

    /* Default disabled (abu-abu) */
    .btn-setuju-disabled {
        background-color: #b4b4b4;
        color: #ffffff;
        border-color: #b4b4b4;
    }

    .btn-tolak-disabled {
        background-color: #e4e4e4;
        color: #9e9e9e;
        border-color: #d6d6d6;
    }

    /* Active states */
    .btn-setuju-active {
        background-color: #522c88;
        color: #ffffff;
        border-color: #522c88;
        cursor: pointer;
    }

    .btn-setuju-active:hover {
        background-color: #41216e;
    }

    .btn-tolak-active {
        background-color: #f2ecfa;
        color: #2d174e;
        border-color: #b9a1de;
        cursor: pointer;
    }

    .btn-tolak-active:hover {
        background-color: #e6dbf6;
    }
</style>
@endpush

@section('content')
@php
    $id = request()->query('id', 1);
    $applicants = [
        1 => [
            'nama' => 'Hendria Ramadhani Putri',
            'hp' => '+6281334356996',
            'nik' => '2009875463819863',
            'alamat' => 'Perumahan Tulip Lavender Blok S no 1, Distrik 1, Batam, Kepulauan Riau.',
        ],
        2 => [
            'nama' => 'Rasya Defiya',
            'hp' => '+62851711662083',
            'nik' => '2171045508990002',
            'alamat' => 'Jl. Sudirman No. 18, Batam Center, Kepulauan Riau.',
        ],
    ];
    $applicant = $applicants[$id] ?? $applicants[1];
@endphp

<div class="detail-grid">
    <div class="left-column">
        <!-- Card Daftar Diri -->
        <div class="info-card">
            <h2 class="card-heading">Daftar Diri</h2>
            <div class="profile-list">
                <div class="profile-row">
                    <span class="profile-label">Nama :</span>
                    <span class="profile-value">{{ $pendaftar->name ?? $applicant['nama'] ?? '-' }}</span>
                </div>
                <div class="profile-row">
                    <span class="profile-label">No Handphone :</span>
                    <span class="profile-value">{{ $pendaftar->phone_number ?? $applicant['hp'] ?? '-' }}</span>
                </div>
                <div class="profile-row">
                    <span class="profile-label">NIK &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;:</span>
                    <span class="profile-value">{{ $pendaftar->nik ?? $applicant['nik'] ?? '-' }}</span>
                </div>
                <div class="profile-row">
                    <span class="profile-label">Alamat Lengkap :</span>
                    <span class="profile-value">{{ $pendaftar->address ?? $applicant['alamat'] ?? '-' }}</span>
                </div>
            </div>
        </div>

        <!-- Card KTP -->
        <div class="info-card">
            <h2 class="card-heading">KTP</h2>
            <div class="doc-list">
                <div class="doc-item">
                    <div class="doc-left">
                        <div class="doc-badge">PNG</div>
                        <div class="doc-meta">
                            <span class="doc-name">KTP_SAYA_HIHU</span>
                            <span class="doc-size">1.3MB</span>
                        </div>
                    </div>
                    <button type="button" class="doc-open-btn" title="Lihat Dokumen" onclick="openDocPreview('KTP_SAYA_HIHU', 'PNG • 1.3MB')">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path>
                            <polyline points="15 3 21 3 21 9"></polyline>
                            <line x1="10" y1="14" x2="21" y2="3"></line>
                        </svg>
                    </button>
                </div>

                <div class="doc-item">
                    <div class="doc-left">
                        <div class="doc-badge">PDF</div>
                        <div class="doc-meta">
                            <span class="doc-name">KK_SAYA</span>
                            <span class="doc-size">1.7MB</span>
                        </div>
                    </div>
                    <button type="button" class="doc-open-btn" title="Lihat Dokumen" onclick="openDocPreview('KK_SAYA', 'PDF • 1.7MB')">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path>
                            <polyline points="15 3 21 3 21 9"></polyline>
                            <line x1="10" y1="14" x2="21" y2="3"></line>
                        </svg>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Card Peninjauan -->
    <div class="review-card">
        <h2 class="card-heading">Peninjauan</h2>

        <div class="review-checkbox-group">
            <label class="review-check-label">
                <input type="checkbox" id="chkSetuju" class="review-check-input">
                <span>Setujui, jadikan operator</span>
            </label>
            <label class="review-check-label">
                <input type="checkbox" id="chkTolak" class="review-check-input">
                <span>Tolak Pendaftaran</span>
            </label>
        </div>

        <label for="alasanPenolakan" class="reason-label">Alasan Penolakan</label>
        <textarea id="alasanPenolakan" class="reason-textarea" placeholder="Tuliskan alasan penolakan..." disabled></textarea>
        <div id="reasonError" class="reason-error">Alasan penolakan wajib diisi.</div>

        <div class="review-actions">
            <form id="setujuOperatorForm" method="POST" action="{{ route('admin.pendaftaran.setujui', ['id' => $pendaftar->user_id ?? 0]) }}" style="margin:0;">
                @csrf
                <button type="submit" id="btnSetuju" class="review-btn btn-setuju-disabled" disabled>Setuju</button>
            </form>
            <form id="tolakOperatorForm" method="POST" action="{{ route('admin.pendaftaran.tolak', ['id' => $pendaftar->user_id ?? 0]) }}" style="margin:0;" onsubmit="const r = document.getElementById('alasanPenolakan').value.trim(); if (!r) { document.getElementById('reasonError').style.display='block'; return false; } document.getElementById('tolakReasonHidden').value = r; return true;">
                @csrf
                <input type="hidden" name="reason" id="tolakReasonHidden">
                <button type="submit" id="btnTolak" class="review-btn btn-tolak-disabled" disabled>Tolak</button>
            </form>
        </div>
    </div>
</div>

<!-- Modal Preview Dokumen -->
<div id="docModalOverlay" class="doc-modal-overlay" onclick="if (event.target === this) closeDocPreview()">
    <div class="doc-modal-box">
        <div class="doc-modal-header">
            <span id="docModalTitle" class="doc-modal-title">Pratinjau Dokumen</span>
            <button type="button" class="doc-modal-close" onclick="closeDocPreview()" aria-label="Tutup">&times;</button>
        </div>
        <div class="doc-modal-body">
            <div class="doc-preview-placeholder">
                <div id="docPreviewName" style="font-size: 1rem; color: #2d174e;"></div>
                <div id="docPreviewMeta" style="font-size: 0.82rem; color: #747783;"></div>
                <div style="font-size: 0.78rem; color: #855cb8; margin-top: 6px;">Pratinjau dokumen ditampilkan langsung di halaman ini</div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
    const chkSetuju = document.getElementById('chkSetuju');
    const chkTolak = document.getElementById('chkTolak');
    const btnSetuju = document.getElementById('btnSetuju');
    const btnTolak = document.getElementById('btnTolak');
    const alasanPenolakan = document.getElementById('alasanPenolakan');
    const reasonError = document.getElementById('reasonError');

    function updateReviewButtons() {
        reasonError.style.display = 'none';

        if (chkSetuju.checked) {
            btnSetuju.disabled = false;
            btnSetuju.className = 'review-btn btn-setuju-active';

            btnTolak.disabled = true;
            btnTolak.className = 'review-btn btn-tolak-disabled';

            alasanPenolakan.disabled = true;
        } else if (chkTolak.checked) {
            btnSetuju.disabled = true;
            btnSetuju.className = 'review-btn btn-setuju-disabled';

            btnTolak.disabled = false;
            btnTolak.className = 'review-btn btn-tolak-active';

            alasanPenolakan.disabled = false;
        } else {
            btnSetuju.disabled = true;
            btnSetuju.className = 'review-btn btn-setuju-disabled';

            btnTolak.disabled = true;
            btnTolak.className = 'review-btn btn-tolak-disabled';

            alasanPenolakan.disabled = true;
        }
    }

    chkSetuju.addEventListener('change', function () {
        if (this.checked) {
            chkTolak.checked = false;
        }
        updateReviewButtons();
    });

    chkTolak.addEventListener('change', function () {
        if (this.checked) {
            chkSetuju.checked = false;
        }
        updateReviewButtons();
    });

    alasanPenolakan.addEventListener('input', function () {
        if (this.value.trim() !== '') {
            reasonError.style.display = 'none';
        }
    });

    btnSetuju.addEventListener('click', function () {
        if (!this.disabled) {
            alert('Pendaftaran operator disetujui.');
            window.location.href = "{{ route('pendaftaran-operator') }}";
        }
    });

    btnTolak.addEventListener('click', function () {
        if (!this.disabled) {
            if (alasanPenolakan.value.trim() === '') {
                reasonError.style.display = 'block';
                alasanPenolakan.focus();
                return;
            }
            alert('Pendaftaran operator ditolak.');
            window.location.href = "{{ route('pendaftaran-operator') }}";
        }
    });

    function openDocPreview(name, meta) {
        document.getElementById('docModalTitle').textContent = name;
        document.getElementById('docPreviewName').textContent = name;
        document.getElementById('docPreviewMeta').textContent = meta;
        document.getElementById('docModalOverlay').classList.add('open');
    }

    function closeDocPreview() {
        document.getElementById('docModalOverlay').classList.remove('open');
    }
</script>
@endpush
