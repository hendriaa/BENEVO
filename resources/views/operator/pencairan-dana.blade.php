@extends('layouts.app')

@section('title', 'Pencairan Dana')

@push('styles')
<style>
    .pd-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .pd-card {
        background: #ffffff; border-radius: 20px; padding: 28px 32px; max-width: 780px;
        box-shadow: 0 4px 18px rgba(100, 60, 150, 0.08);
    }
    .pd-card-heading { font-size: 1.05rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .pd-label { display: block; font-size: 0.84rem; font-weight: 700; color: #2d174e; margin-bottom: 6px; margin-top: 14px; }
    .pd-input, .pd-textarea {
        width: 100%; padding: 11px 14px; border-radius: 10px; border: 1px solid #e9e2f5;
        background: #f5f2fa; font-family: inherit; font-size: 0.86rem; color: #1f1b26; outline: none;
    }
    .pd-input[readonly] {
        background: #ecebf0; color: #6e727e; cursor: not-allowed;
    }
    .pd-textarea { min-height: 110px; resize: vertical; }
    .pd-bank-box {
        display: inline-block; padding: 12px 18px; border-radius: 10px;
        background: #ece7f4; min-width: 280px;
    }
    .pd-bank-num { font-size: 0.9rem; font-weight: 800; color: #1f1b26; }
    .pd-bank-name { font-size: 0.8rem; color: #5b4876; margin-top: 2px; }
    .pd-upload-btn {
        display: inline-block; padding: 10px 18px; border-radius: 10px;
        border: 1.5px dashed #cbbbe6; background: #ece7f4; color: #5b4876;
        font-size: 0.82rem; font-weight: 600; cursor: pointer; margin-bottom: 12px;
    }
    .pd-doc-list { display: flex; flex-direction: column; gap: 8px; max-width: 420px; margin-bottom: 14px; }
    .pd-doc-item {
        display: flex; align-items: center; justify-content: space-between;
        padding: 10px 14px; border: 1px solid #d8c9f0; border-radius: 10px; background: #ffffff; font-size: 0.8rem;
    }
    .pd-check-row { display: flex; align-items: center; gap: 10px; margin: 16px 0 22px; font-size: 0.82rem; font-weight: 600; color: #2d174e; cursor: pointer; }
    .pd-check-row input { width: 16px; height: 16px; accent-color: #64409b; }
    .pd-actions { display: flex; justify-content: flex-end; gap: 12px; }
    .pd-btn-batal {
        padding: 10px 26px; border-radius: 10px; border: 1.5px solid #d8c9f0;
        background: #ffffff; color: #2d174e; font-weight: 700; text-decoration: none; font-size: 0.88rem;
    }
    .pd-btn-submit {
        padding: 10px 26px; border-radius: 10px; border: none;
        background: #64409b; color: #ffffff; font-weight: 700; font-size: 0.88rem; cursor: pointer; font-family: inherit;
    }
</style>
@endpush

@section('content')
    <h1 class="pd-title">Pencairan Dana</h1>

    <div class="pd-card">
        <div class="pd-card-heading">Formulir Pencairan Dana</div>

        <label class="pd-label">Kampanye</label>
        <input type="text" class="pd-input" id="pdKampanye" value="{{ request('kampanye', 'Bantu Korban Banjir Bandang Fontaine') }}" readonly>

        <label class="pd-label">Jumlah Pencairan</label>
        <input type="text" class="pd-input" id="pdJumlah" value="{{ request('jumlah', 'Rp 65.000.000') }}" readonly>

        <label class="pd-label">Rekening tujuan</label>
        <div class="pd-bank-box">
            <div class="pd-bank-num">Bank BCA 70********7890</div>
            <div class="pd-bank-name">Rasya Defiya</div>
        </div>

        <label for="pdTujuan" class="pd-label">Tujuan Penggunaan</label>
        <input type="text" id="pdTujuan" class="pd-input" value="" placeholder="Tuliskan tujuan penggunaan dana...">

        <label for="pdKabar" class="pd-label">Perbarui Kabar terbaru kampanye</label>
        <textarea id="pdKabar" class="pd-textarea" placeholder="Tuliskan kabar terbaru kampanye untuk donatur..."></textarea>

        <label class="pd-label">Dokumen pendukung <span style="color:#e04f4f;">*</span></label>
        <label class="pd-upload-btn">
            + Tambah dokumen (PDF/JPG, maks. 5 file - 5 MB per file)
            <input type="file" multiple accept=".pdf,.jpg,.jpeg,.png" style="display:none;" onchange="addUploadedDocs(this)">
        </label>

        <div class="pd-doc-list" id="pdDocList"></div>

        <label class="pd-check-row">
            <input type="checkbox" id="pdAgreeCheck">
            <span>Saya menyatakan dana digunakan sesuai tujuan kampanye dan akan dicatat di Catatan Pengeluaran Donasi.</span>
        </label>

        <div class="pd-actions">
            <a href="{{ route('operator.detail-kampanye', ['kampanye' => request('kampanye', 'Bantu Korban Banjir Bandang Fontaine')]) }}" class="pd-btn-batal">Batal</a>
            <button type="button" class="pd-btn-submit" onclick="submitPencairan()">Ajukan Pencairan</button>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    function addUploadedDocs(input) {
        const list = document.getElementById('pdDocList');
        Array.from(input.files).forEach(file => {
            const div = document.createElement('div');
            div.className = 'pd-doc-item';
            div.innerHTML = `<span><strong>FILE</strong> ${file.name}</span>`;
            list.appendChild(div);
        });
    }
    function submitPencairan() {
        if (!document.getElementById('pdAgreeCheck').checked) {
            alert('Harap centang pernyataan terlebih dahulu.');
            return;
        }
        const params = new URLSearchParams({
            kampanye: document.getElementById('pdKampanye').value,
            jumlah: document.getElementById('pdJumlah').value,
            tujuan: document.getElementById('pdTujuan').value
        });
        window.location.href = "{{ route('operator.status-pencairan') }}?" + params.toString();
    }
</script>
@endpush
