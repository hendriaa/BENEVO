@extends('layouts.app')

@section('title', 'Buat Kampanye')

@push('styles')
<style>
    .bk-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .bk-card {
        background: #ffffff; border-radius: 20px; padding: 28px 32px; max-width: 780px;
        box-shadow: 0 4px 18px rgba(100, 60, 150, 0.08);
    }
    .bk-label { display: block; font-size: 0.85rem; font-weight: 700; color: #2d174e; margin: 14px 0 6px; }
    .bk-input, .bk-select, .bk-textarea {
        width: 100%; padding: 11px 14px; border-radius: 10px; border: 1px solid #d8c9f0;
        background: #f8f5fc; font-family: inherit; font-size: 0.88rem; color: #1f1b26; outline: none;
    }
    .bk-textarea { min-height: 130px; resize: vertical; }
    .bk-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
    .bk-actions { display: flex; justify-content: flex-end; gap: 12px; margin-top: 22px; }
    .bk-btn-cancel {
        padding: 10px 24px; border-radius: 10px; border: 1.5px solid #d8c9f0; background: #fff;
        color: #2d174e; font-weight: 700; text-decoration: none; font-size: 0.88rem;
    }
    .bk-btn-submit {
        padding: 10px 24px; border-radius: 10px; border: none; background: #64409b;
        color: #fff; font-weight: 700; font-size: 0.88rem; cursor: pointer; font-family: inherit;
    }
    @media (max-width: 700px) { .bk-row { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <h1 class="bk-title">Buat Kampanye Baru</h1>

    <div class="bk-card">
        <form action="{{ route('operator.kampanye.store') }}" method="POST" enctype="multipart/form-data">
            @csrf

            <label for="title" class="bk-label">Judul Kampanye</label>
            <input type="text" id="title" name="title" value="{{ old('title') }}" class="bk-input" required placeholder="Minimal 5 karakter...">

            <div class="bk-row">
                <div>
                    <label for="category_id" class="bk-label">Kategori Kampanye</label>
                    <select id="category_id" name="category_id" class="bk-select" required>
                        <option value="">-- Pilih Kategori --</option>
                        @foreach($categories as $cat)
                            <option value="{{ $cat->category_id }}" {{ (string) old('category_id') === (string) $cat->category_id ? 'selected' : '' }}>
                                {{ $cat->category_name }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div>
                    <label for="target_amount" class="bk-label">Target Dana (Rp)</label>
                    <input type="number" id="target_amount" name="target_amount" value="{{ old('target_amount') }}" min="10000" step="1000" class="bk-input" required placeholder="Contoh: 50000000">
                </div>
            </div>

            <div class="bk-row">
                <div>
                    <label for="start_date" class="bk-label">Tanggal Mulai</label>
                    <input type="date" id="start_date" name="start_date" value="{{ old('start_date', now()->toDateString()) }}" class="bk-input" required>
                </div>
                <div>
                    <label for="end_date" class="bk-label">Tanggal Berakhir (Opsional)</label>
                    <input type="date" id="end_date" name="end_date" value="{{ old('end_date') }}" class="bk-input">
                </div>
            </div>

            <label for="description" class="bk-label">Deskripsi / Cerita Kampanye</label>
            <textarea id="description" name="description" class="bk-textarea" required placeholder="Jelaskan tujuan, latar belakang, dan rencana penyaluran dana (min. 20 karakter)...">{{ old('description') }}</textarea>

            <div class="bk-row">
                <div>
                    <label for="cover_image" class="bk-label">Unggah Gambar Cover (Opsional)</label>
                    <input type="file" id="cover_image" name="cover_image" accept=".jpg,.jpeg,.png,.webp" class="bk-input">
                </div>
                <div>
                    <label for="cover_image_url" class="bk-label">Atau URL Gambar Cover (Opsional)</label>
                    <input type="url" id="cover_image_url" name="cover_image_url" value="{{ old('cover_image_url') }}" class="bk-input" placeholder="https://...">
                </div>
            </div>

            <label for="status" class="bk-label">Status Pengajuan</label>
            <select id="status" name="status" class="bk-select" required>
                <option value="pending" {{ old('status', 'pending') === 'pending' ? 'selected' : '' }}>Ajukan Verifikasi Admin (Pending)</option>
                <option value="draft" {{ old('status') === 'draft' ? 'selected' : '' }}>Simpan sebagai Draft</option>
            </select>

            <div class="bk-actions">
                <a href="{{ route('operator.manajemen-kampanye') }}" class="bk-btn-cancel">Batal</a>
                <button type="submit" class="bk-btn-submit">Simpan Kampanye</button>
            </div>
        </form>
    </div>
@endsection
