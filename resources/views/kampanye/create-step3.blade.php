<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Benevo CMS Platform - Buat Kampanye (Dokumen Legalitas)</title>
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
        .secret-banner {
            background: #dfd4f4; color: #2d174e; border-radius: 12px; padding: 12px 18px;
            font-size: 0.84rem; font-weight: 600; margin-bottom: 22px; display: flex; align-items: center; gap: 10px;
        }
        .doc-progress-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; }
        .doc-progress-title { font-size: 1rem; font-weight: 800; color: #2d174e; }
        .doc-progress-count { font-size: 0.84rem; font-weight: 700; color: #5b4876; }
        .doc-progress-track { width: 100%; height: 6px; background: #dfd4f4; border-radius: 999px; overflow: hidden; margin-bottom: 20px; }
        .doc-progress-fill { height: 100%; width: 0%; background: #5b3296; transition: width 0.25s; }

        .doc-upload-card { background: #d6c5f0; border-radius: 16px; padding: 18px 22px; margin-bottom: 16px; }
        .doc-card-title { font-size: 0.96rem; font-weight: 800; color: #2d174e; }
        .req { color: #e04f4f; }
        .doc-card-desc { font-size: 0.76rem; color: #4b3b66; margin: 4px 0 12px; }
        .doc-dropzone {
            border: 1.5px dashed #855cb8; border-radius: 12px; padding: 24px 16px;
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            text-align: center; cursor: pointer; background: rgba(255,255,255,0.35); transition: background 0.2s;
        }
        .doc-dropzone:hover, .doc-dropzone.dragover { background: rgba(255,255,255,0.65); }
        .doc-dropzone-text { font-size: 0.8rem; color: #4b3b66; margin-top: 6px; }

        .doc-thumbs-row { display: none; flex-wrap: wrap; gap: 12px; align-items: center; }
        .doc-thumb-box {
            width: 74px; height: 84px; background: #f8f5fc; border: 1px solid #cbbbe6; border-radius: 10px;
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            padding: 8px; position: relative; text-align: center;
        }
        .doc-thumb-remove {
            position: absolute; top: -6px; right: -6px; width: 20px; height: 20px; border-radius: 50%;
            border: none; background: #6e727e; color: #fff; font-size: 0.75rem; font-weight: 800; cursor: pointer;
        }
        .doc-thumb-icon { font-size: 0.75rem; font-weight: 800; color: #5b3296; margin-bottom: 4px; }
        .doc-thumb-name { font-size: 0.68rem; color: #2d174e; word-break: break-all; }
        .doc-thumb-add {
            width: 64px; height: 84px; border-radius: 10px; border: 1.5px dashed #855cb8;
            background: rgba(255,255,255,0.45); color: #5b3296; font-size: 1.4rem; font-weight: 700; cursor: pointer;
        }
        .doc-error-msg { font-size: 0.76rem; color: #b42318; font-weight: 700; margin-top: 8px; }

        .wiz-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 24px; gap: 12px; flex-wrap: wrap; }
        .btn-wiz-back { padding: 11px 22px; border-radius: 999px; background: #e5dcf5; color: #2d174e; font-weight: 700; text-decoration: none; font-size: 0.88rem; }
        .btn-wiz-next { padding: 11px 26px; border-radius: 999px; border: none; background: #5b3296; color: #fff; font-weight: 700; font-size: 0.88rem; cursor: pointer; font-family: inherit; }
    </style>
</head>
<body>
    @include('partials.wizard-header')
    <x-campaign-stepper :currentStep="3" />

    <div class="wiz-container">
        <div class="secret-banner">
            <span>&#128274;</span>
            <span>Dokumen di langkah ini bersifat rahasia. Hanya Admin dan Anda yang bisa melihatnya, dan tidak tampil di halaman publik.</span>
        </div>

        <div class="doc-progress-head">
            <span class="doc-progress-title">Dokumen wajib</span>
            <span class="doc-progress-count" id="docProgressText">0 dari 4 terunggah</span>
        </div>
        <div class="doc-progress-track">
            <div class="doc-progress-fill" id="docProgressFill"></div>
        </div>

        <form action="{{ route('operator.kampanye.store.step3') }}" method="POST" enctype="multipart/form-data">
            @csrf

            @php
                $isMedical = in_array($draft['kategori'] ?? '', ['Bantuan Medis', 'Balita dan Anak Sakit']);
                $docCards = $isMedical ? [
                    ['name' => 'surat_diagnosis', 'title' => 'Surat diagnosis atau rekam medis', 'desc' => 'Dari dokter atau rumah sakit. PDF, JPG, atau PNG, maksimal 2 MB.', 'multiple' => true],
                    ['name' => 'estimasi_biaya', 'title' => 'Rincian estimasi biaya rumah sakit', 'desc' => 'Rincian biaya operasi, rawat inap, dan obat. Total harus sesuai RAB.', 'multiple' => true],
                    ['name' => 'ktp_kk', 'title' => 'KTP dan KK Penanggung Jawab', 'desc' => 'Foto jelas, tidak buram, semua data terbaca.', 'multiple' => false],
                    ['name' => 'dokumen_tambahan', 'title' => 'Dokumen Tambahan (Surat rujukan, Kartu BPJS)', 'desc' => 'Foto jelas, tidak buram, semua data terbaca.', 'multiple' => true],
                ] : [
                    ['name' => 'dokumentasi_bukti', 'title' => 'Dokumentasi Gambar Bukti', 'desc' => 'Pastikan Gambar yang dicantumkan memiliki TimeStamp Keseluruhan.', 'multiple' => true],
                    ['name' => 'ktp_kk', 'title' => 'KTP dan KK Penanggung Jawab', 'desc' => 'Foto jelas, tidak buram, semua data terbaca.', 'multiple' => false],
                ];
            @endphp

            @foreach($docCards as $card)
                <div class="doc-upload-card">
                    <div class="doc-card-title">{{ $card['title'] }} <span class="req">*</span></div>
                    <div class="doc-card-desc">{{ $card['desc'] }}</div>
                    <input type="file" name="{{ $card['name'] }}[]" class="doc-file-input" accept=".pdf,.jpg,.jpeg,.png" {{ $card['multiple'] ? 'multiple' : '' }} style="display:none;">
                    <div class="doc-dropzone">
                        <span style="font-size:1.3rem; color:#5b3296;">&#8682;</span>
                        <div class="doc-dropzone-text">Tarik file ke sini atau <strong>pilih file</strong></div>
                    </div>
                    <div class="doc-thumbs-row"></div>
                    <div class="doc-error-msg"></div>
                </div>
            @endforeach

            <div class="wiz-footer">
                <a href="{{ route('operator.kampanye.create.step2') }}" class="btn-wiz-back">&larr; Kembali Ke Detail &amp; Dana</a>
                <button type="submit" class="btn-wiz-next">Lanjut ke Review dan Publikasi &rarr;</button>
            </div>
        </form>
    </div>

    <script src="{{ asset('js/campaign-wizard.js') }}"></script>
</body>
</html>
