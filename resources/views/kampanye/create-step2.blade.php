<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Benevo CMS Platform - Buat Kampanye (Detail &amp; Dana)</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #f4effc; color: #1f1b26; min-height: 100vh; }
        .wizard-topbar { background: #fff; border-bottom: 1px solid #e9e2f5; padding: 14px 32px; display: flex; align-items: center; justify-content: space-between; position: sticky; top: 0; z-index: 50; }
        .wizard-topbar-left { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; }
        .wizard-brand { display: flex; align-items: center; gap: 10px; text-decoration: none; }
        .wizard-brand-img { width: 36px; height: 36px; object-fit: contain; }
        .wizard-brand-title { font-size: 1.25rem; font-weight: 800; color: #4b2d7a; line-height: 1; }
        .wizard-brand-sub { font-size: 0.62rem; font-weight: 700; color: #6e727e; letter-spacing: 0.08em; }
        .wizard-breadcrumb { display: flex; align-items: center; gap: 10px; font-size: 0.88rem; font-weight: 600; color: #6e727e; }
        .wizard-breadcrumb a { color: #6e727e; text-decoration: none; }
        .wizard-breadcrumb .current { color: #2d174e; font-weight: 700; }
        .wizard-avatar { width: 38px; height: 38px; border-radius: 50%; background: #e9e2f5; color: #2d174e; font-weight: 800; display: flex; align-items: center; justify-content: center; }

        .wizard-stepper { display: flex; align-items: center; justify-content: center; gap: 14px; padding: 24px 16px 12px; overflow-x: auto; }
        .stepper-item { display: flex; align-items: center; gap: 8px; white-space: nowrap; font-size: 0.88rem; font-weight: 700; color: #a79ec0; }
        .stepper-circle { width: 28px; height: 28px; border-radius: 50%; background: #e5dcf5; color: #7c6f97; display: inline-flex; align-items: center; justify-content: center; font-size: 0.82rem; font-weight: 800; }
        .stepper-item.active, .stepper-item.completed { color: #2d174e; }
        .stepper-item.active .stepper-circle, .stepper-item.completed .stepper-circle { background: #5b3296; color: #fff; }
        .stepper-arrow { color: #b7aed1; font-weight: 700; }

        .wiz-container { max-width: 820px; margin: 12px auto 48px; padding: 0 20px; }
        .cat-banner { background: #dfd4f4; color: #2d174e; border-radius: 12px; padding: 12px 18px; font-size: 0.86rem; font-weight: 600; margin-bottom: 20px; }
        .cat-banner a { color: #5b3296; font-weight: 800; margin-left: 4px; }

        .wiz-card { background: #fff; border-radius: 18px; padding: 24px 28px; box-shadow: 0 4px 18px rgba(100,60,150,0.06); margin-bottom: 20px; }
        .wiz-sec-head { display: flex; align-items: flex-start; gap: 12px; margin-bottom: 18px; }
        .wiz-sec-num { width: 28px; height: 28px; border-radius: 8px; background: #dfd4f4; color: #2d174e; font-weight: 800; font-size: 0.86rem; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
        .wiz-sec-title { font-size: 1rem; font-weight: 800; color: #2d174e; }
        .wiz-sec-sub { font-size: 0.76rem; color: #6e727e; margin-top: 2px; }

        .wiz-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .wiz-field { margin-bottom: 14px; }
        .wiz-label { display: block; font-size: 0.82rem; font-weight: 700; color: #2d174e; margin-bottom: 6px; }
        .req { color: #e04f4f; }
        .wiz-input, .wiz-select, .wiz-textarea {
            width: 100%; padding: 10px 14px; border-radius: 10px; border: 1px solid #e5dcf5;
            background: #ece7f4; font-family: inherit; font-size: 0.85rem; color: #1f1b26; outline: none;
        }
        .wiz-input:focus, .wiz-textarea:focus { border-color: #5b3296; background: #f8f5fc; }
        .wiz-textarea { min-height: 120px; resize: vertical; }
        .wiz-helper { font-size: 0.72rem; color: #8c8598; margin-top: 4px; }
        .wiz-err { font-size: 0.76rem; color: #d92d20; font-weight: 600; margin-top: 4px; }

        /* Photo Uploader (Empty-first 5-slot grid) */
        .photo-grid { display: grid; grid-template-columns: 1.4fr 1fr; gap: 12px; margin-top: 6px; }
        .photo-main-slot {
            height: 196px; border-radius: 12px; border: 2px dashed #cbbbe6; background: #f3ecfc;
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            cursor: pointer; position: relative; overflow: hidden; text-align: center; padding: 12px;
        }
        .photo-thumbs-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
        .photo-thumb-slot {
            height: 93px; border-radius: 10px; border: 2px dashed #dcd2f0; background: #faf8fd;
            display: flex; align-items: center; justify-content: center; cursor: pointer; position: relative; overflow: hidden;
        }
        .photo-main-slot.has-image, .photo-thumb-slot.has-image { border-style: solid; border-color: #d8c9f0; padding: 0; }
        .photo-main-slot img, .photo-thumb-slot img { width: 100%; height: 100%; object-fit: cover; }
        .photo-empty-icon { font-size: 1.5rem; font-weight: 700; color: #855cb8; }
        .photo-empty-title { font-size: 0.82rem; font-weight: 700; color: #5b3296; margin-top: 4px; }
        .photo-empty-sub { font-size: 0.72rem; color: #8c8598; }
        .photo-remove-btn {
            position: absolute; top: 6px; right: 6px; width: 22px; height: 22px; border-radius: 50%;
            border: none; background: rgba(31,27,38,0.7); color: #fff; font-weight: 800; cursor: pointer; display: none;
        }
        .photo-main-slot:hover .photo-remove-btn, .photo-thumb-slot:hover .photo-remove-btn { display: block; }

        /* Narasi Toolbar */
        .narasi-toolbar {
            display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px;
            padding: 8px 12px; background: #f8f5fc; border: 1px solid #e5dcf5; border-radius: 10px 10px 0 0;
        }
        .narasi-tools { display: flex; align-items: center; gap: 10px; font-size: 0.82rem; font-weight: 700; color: #5b4876; }
        .narasi-hint { font-size: 0.74rem; color: #8c8598; }
        .narasi-counter { text-align: right; font-size: 0.74rem; font-weight: 700; color: #6e727e; margin-top: 4px; }

        /* RAB */
        .rab-head-row { display: flex; justify-content: space-between; align-items: flex-start; }
        .rab-add-btn { width: 30px; height: 30px; border-radius: 8px; border: none; background: #5b3296; color: #fff; font-size: 1.1rem; font-weight: 800; cursor: pointer; }
        .rab-row { display: grid; grid-template-columns: 1.6fr 1fr auto; gap: 12px; align-items: end; margin-bottom: 12px; }
        .rab-row-label { display: block; font-size: 0.72rem; font-weight: 700; color: #6e727e; margin-bottom: 4px; }
        .rab-nom-wrap { display: flex; align-items: center; gap: 6px; }
        .rab-rp { font-size: 0.84rem; font-weight: 700; color: #5b4876; }
        .rab-delete-btn { width: 34px; height: 38px; border-radius: 8px; border: 1px solid #e5dcf5; background: #fff; color: #e04f4f; font-size: 1.1rem; cursor: pointer; }
        .rab-total-box { background: #ece7f4; border-radius: 10px; padding: 12px 16px; margin-top: 14px; }
        .rab-total-lbl { font-size: 0.74rem; font-weight: 700; color: #5b4876; }
        .rab-total-val { font-size: 1rem; font-weight: 800; color: #2d174e; margin-top: 2px; }

        .wiz-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 24px; gap: 12px; flex-wrap: wrap; }
        .btn-wiz-back { padding: 11px 22px; border-radius: 999px; background: #e5dcf5; color: #2d174e; font-weight: 700; text-decoration: none; font-size: 0.88rem; }
        .btn-wiz-next { padding: 11px 26px; border-radius: 999px; border: none; background: #5b3296; color: #fff; font-weight: 700; font-size: 0.88rem; cursor: pointer; font-family: inherit; }

        @media (max-width: 720px) {
            .wiz-grid-2, .photo-grid, .rab-row { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    @include('partials.wizard-header')
    <x-campaign-stepper :currentStep="2" />

    <div class="wiz-container">
        @php
            $isMedical = in_array($kategori, ['Bantuan Medis', 'Balita dan Anak Sakit']);
        @endphp
        <div class="cat-banner">
            Kategori Terpilih: <strong>{{ $kategori }}</strong> -
            <a href="{{ route('operator.buat-kampanye') }}">Ubah Kategori</a>
        </div>

        <form action="{{ route('operator.kampanye.store.step2') }}" method="POST" enctype="multipart/form-data" id="step2Form">
            @csrf

            <!-- Section 1 -->
            <div class="wiz-card">
                <div class="wiz-sec-head">
                    <span class="wiz-sec-num">1</span>
                    <div>
                        <div class="wiz-sec-title">Informasi Dasar Kampanye</div>
                        <div class="wiz-sec-sub">Tentukan identitas utama, durasi, target pelanggan, dan media visual representatif.</div>
                    </div>
                </div>

                <div class="wiz-grid-2">
                    <div class="wiz-field">
                        <label class="wiz-label">Judul Kampanye <span class="req">*</span></label>
                        <input type="text" name="judul" class="wiz-input" value="{{ old('judul', $draft['judul'] ?? '') }}" placeholder="Minimal 15 Karakter" required minlength="15">
                        @error('judul') <div class="wiz-err">{{ $message }}</div> @enderror
                    </div>
                    <div class="wiz-field">
                        <label class="wiz-label">Nama Penggalang Dana <span class="req">*</span></label>
                        <input type="text" name="nama_penggalang" class="wiz-input" value="{{ old('nama_penggalang', $draft['nama_penggalang'] ?? '') }}" placeholder="Minimal 5 Karakter" required minlength="5">
                        @error('nama_penggalang') <div class="wiz-err">{{ $message }}</div> @enderror
                    </div>
                </div>

                <div class="wiz-grid-2">
                    <div class="wiz-field">
                        <label class="wiz-label">Target Kebutuhan Donasi <span class="req">*</span></label>
                        <input type="text" name="target_donasi" class="wiz-input js-rupiah" value="{{ old('target_donasi', $draft['target_donasi'] ?? '') }}" placeholder="Masukkan Nominal" required>
                        @error('target_donasi') <div class="wiz-err">{{ $message }}</div> @enderror
                    </div>
                    <div class="wiz-field">
                        <label class="wiz-label">Tanggal Penggalangan Dana <span class="req">*</span></label>
                        <div style="display:flex; gap:10px;">
                            <input type="date" name="tanggal_mulai" class="wiz-input" value="{{ old('tanggal_mulai', $draft['tanggal_mulai'] ?? '') }}" required>
                            <input type="date" name="tanggal_selesai" class="wiz-input" value="{{ old('tanggal_selesai', $draft['tanggal_selesai'] ?? '') }}" required>
                        </div>
                        @error('tanggal_selesai') <div class="wiz-err">{{ $message }}</div> @enderror
                    </div>
                </div>

                <div class="wiz-field">
                    <label class="wiz-label">{{ $isMedical ? 'Lokasi Pelaksanaan / Domisili Medis' : 'Lokasi Kejadian' }} <span class="req">*</span></label>
                    <input type="text" name="lokasi" class="wiz-input" value="{{ old('lokasi', $draft['lokasi'] ?? '') }}" placeholder="Pilih Lokasi" required>
                    <div class="wiz-helper">isi dengan nama provinsi - Kabupaten/ Kota</div>
                    @error('lokasi') <div class="wiz-err">{{ $message }}</div> @enderror
                </div>

                <div class="wiz-field">
                    <label class="wiz-label">{{ $isMedical ? 'Foto Utama dan Kondisi Medis' : 'Gambar Pendukung' }} <span class="req">*</span></label>
                    <input type="file" id="campaignPhotosInput" name="fotos[]" accept=".jpg,.jpeg,.png" multiple style="display:none;">
                    <div class="photo-grid">
                        <div class="photo-main-slot" id="mainPhotoSlot"></div>
                        <div class="photo-thumbs-grid">
                            <div class="photo-thumb-slot"></div>
                            <div class="photo-thumb-slot"></div>
                            <div class="photo-thumb-slot"></div>
                            <div class="photo-thumb-slot"></div>
                        </div>
                    </div>
                    <div id="photoUploadError" class="wiz-err"></div>
                </div>
            </div>

            <!-- Section 2 -->
            <div class="wiz-card">
                @if($isMedical)
                    <div class="wiz-sec-head">
                        <span class="wiz-sec-num">2</span>
                        <div>
                            <div class="wiz-sec-title">Data Penerima Dana</div>
                            <div class="wiz-sec-sub">Informasi identitas klinis pasien untuk keperluan verifikasi berkas medis RS.</div>
                        </div>
                    </div>

                    <div class="wiz-grid-2">
                        <div class="wiz-field">
                            <label class="wiz-label">Nama lengkap Pasien <span class="req">*</span></label>
                            <input type="text" name="nama_pasien" class="wiz-input" value="{{ old('nama_pasien', $draft['nama_pasien'] ?? '') }}" placeholder="Nama Lengkap" required>
                            @error('nama_pasien') <div class="wiz-err">{{ $message }}</div> @enderror
                        </div>
                        <div class="wiz-field">
                            <label class="wiz-label">Hubungan dengan Penggalang Dana <span class="req">*</span></label>
                            <input type="text" name="hubungan_penggalang" class="wiz-input" value="{{ old('hubungan_penggalang', $draft['hubungan_penggalang'] ?? '') }}" placeholder="Anda sebagai siapa" required>
                            @error('hubungan_penggalang') <div class="wiz-err">{{ $message }}</div> @enderror
                        </div>
                    </div>

                    <div class="wiz-field">
                        <label class="wiz-label">Rumah Sakit / Faskes Rujukan Perawatan <span class="req">*</span></label>
                        <input type="text" name="rumah_sakit" class="wiz-input" value="{{ old('rumah_sakit', $draft['rumah_sakit'] ?? '') }}" placeholder="Masukkan Nama Rumah Sakit" required>
                        @error('rumah_sakit') <div class="wiz-err">{{ $message }}</div> @enderror
                    </div>

                    <div class="wiz-field">
                        <label class="wiz-label">Diagnosis Medis Singkat</label>
                        <textarea name="diagnosis" class="wiz-textarea" style="min-height:80px;" placeholder="Penjelasan medis Ringkas">{{ old('diagnosis', $draft['diagnosis'] ?? '') }}</textarea>
                    </div>
                @else
                    <div class="wiz-sec-head">
                        <span class="wiz-sec-num">2</span>
                        <div>
                            <div class="wiz-sec-title">Data Penerima Galangan Dana</div>
                            <div class="wiz-sec-sub">Informasi penerima donasi agar disalurkan dengan tepat.</div>
                        </div>
                    </div>

                    <div class="wiz-field">
                        <label class="wiz-label">Nama Penerima <span class="req">*</span></label>
                        <input type="text" name="nama_penerima" class="wiz-input" value="{{ old('nama_penerima', $draft['nama_penerima'] ?? '') }}" placeholder="Nama individu, kelompok, atau lembaga penerima" required>
                        @error('nama_penerima') <div class="wiz-err">{{ $message }}</div> @enderror
                    </div>
                @endif
            </div>

            <!-- Section 3 -->
            <div class="wiz-card">
                <div class="wiz-sec-head">
                    <span class="wiz-sec-num">3</span>
                    <div>
                        <div class="wiz-sec-title">Narasi Penggalangan Donasi</div>
                        <div class="wiz-sec-sub">Sampaikan kondisi pasien secara jujur, menyentuh hati, dan transparan bagi para donatur.</div>
                    </div>
                </div>

                <div class="narasi-toolbar">
                    <div class="narasi-tools">
                        <span>B</span><span>I</span><span>U</span><span>&bull;</span><span>&rdquo;</span><span>&#128279;</span>
                        <span class="narasi-hint">Tulis Minimal 200 kata untuk peluang verifikasi lebih cepat.</span>
                    </div>
                    <button type="button" style="padding:4px 12px; border-radius:6px; border:1px solid #d8c9f0; background:#fff; font-size:0.76rem; font-weight:700; cursor:pointer;" onclick="alert('Draft narasi tersimpan sementara.')">Simpan</button>
                </div>
                <textarea name="narasi" id="narasiInput" class="wiz-textarea" style="border-radius:0 0 10px 10px;" placeholder="Sampaikan Narasi untuk Penggalangan Dana" required>{{ old('narasi', $draft['narasi'] ?? '') }}</textarea>
                <div class="narasi-counter" id="narasiCounter">0/1000</div>
                @error('narasi') <div class="wiz-err">{{ $message }}</div> @enderror
            </div>

            <!-- Section 4 -->
            <div class="wiz-card">
                <div class="rab-head-row">
                    <div class="wiz-sec-head">
                        <span class="wiz-sec-num">4</span>
                        <div>
                            <div class="wiz-sec-title">Rencana Anggaran Biaya</div>
                            <div class="wiz-sec-sub">Sampaikan kondisi pasien secara jujur, menyentuh hati, dan transparan bagi para donatur.</div>
                        </div>
                    </div>
                    <button type="button" class="rab-add-btn" id="addRabRowBtn" title="Tambah Pengeluaran">+</button>
                </div>

                <div id="rabRowsContainer">
                    <div class="rab-row">
                        <div class="rab-desc-wrap">
                            <span class="rab-row-label">Pengeluaran #1</span>
                            <input type="text" name="rab_deskripsi[]" class="wiz-input" placeholder="Deskripsi pengeluaran..." required>
                        </div>
                        <div class="rab-nom-wrap">
                            <span class="rab-rp">Rp</span>
                            <input type="text" name="rab_nominal[]" class="wiz-input js-rupiah js-rab-nominal" placeholder="0" required>
                        </div>
                        <button type="button" class="rab-delete-btn" title="Hapus baris">&times;</button>
                    </div>
                </div>

                <div class="wiz-grid-2" style="margin-top:12px;">
                    <div class="wiz-field">
                        <label class="wiz-label">Metode Pencairan Dana <span class="req">*</span></label>
                        <select name="metode_pencairan" class="wiz-select" required>
                            <option value="">Pilih</option>
                            <option value="Transfer Bank">Transfer Bank</option>
                            <option value="E-Wallet">E-Wallet</option>
                            <option value="Virtual Account">Virtual Account</option>
                        </select>
                    </div>
                    <div class="wiz-field" style="display:grid; grid-template-columns:1fr 1fr; gap:10px; align-items:end;">
                        <input type="text" name="nomor_rekening" class="wiz-input" placeholder="Nomor e-wallet, Virtual Account" required>
                        <input type="text" name="nama_pemilik_rekening" class="wiz-input" placeholder="Nama" required>
                    </div>
                </div>

                <div class="rab-total-box">
                    <div class="rab-total-lbl">Total Akumulasi Rencana Anggaran Biaya</div>
                    <div class="rab-total-val" id="rabTotalDisplay">-</div>
                </div>
            </div>

            <div class="wiz-footer">
                <a href="{{ route('operator.manajemen-kampanye') }}" class="btn-wiz-back">&larr; Kembali Ke Manajemen Kampanye</a>
                <button type="submit" class="btn-wiz-next">Lanjut ke Dokumen Legalitas &rarr;</button>
            </div>
        </form>
    </div>

    <script src="{{ asset('js/campaign-wizard.js') }}"></script>
</body>
</html>
