@extends('layouts.app')

@section('title', 'Ubah Kampanye')

@push('styles')
<style>
    .ek-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .ek-card {
        background: #ffffff; border-radius: 20px; padding: 28px 32px; max-width: 780px;
        box-shadow: 0 4px 18px rgba(100, 60, 150, 0.08);
    }
    .ek-label { display: block; font-size: 0.85rem; font-weight: 700; color: #2d174e; margin: 14px 0 6px; }
    .ek-input, .ek-select, .ek-textarea {
        width: 100%; padding: 11px 14px; border-radius: 10px; border: 1px solid #d8c9f0;
        background: #f8f5fc; font-family: inherit; font-size: 0.88rem; color: #1f1b26; outline: none;
    }
    .ek-textarea { min-height: 130px; resize: vertical; }
    .ek-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
    .ek-actions { display: flex; justify-content: flex-end; gap: 12px; margin-top: 22px; }
    .ek-btn-cancel {
        padding: 10px 24px; border-radius: 10px; border: 1.5px solid #d8c9f0; background: #fff;
        color: #2d174e; font-weight: 700; text-decoration: none; font-size: 0.88rem;
    }
    .ek-btn-submit {
        padding: 10px 24px; border-radius: 10px; border: none; background: #64409b;
        color: #fff; font-weight: 700; font-size: 0.88rem; cursor: pointer; font-family: inherit;
    }
    @media (max-width: 700px) { .ek-row { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <h1 class="ek-title">Ubah Kampanye</h1>

    <div class="ek-card">
        <form action="{{ route('operator.kampanye.update', $campaign->campaign_id) }}" method="POST" enctype="multipart/form-data">
            @csrf
            @method('PUT')

            <label for="title" class="ek-label">Judul Kampanye</label>
            <input type="text" id="title" name="title" value="{{ old('title', $campaign->title) }}" class="ek-input" required>

            <div class="ek-row">
                <div>
                    <label for="category_id" class="ek-label">Kategori Kampanye</label>
                    <select id="category_id" name="category_id" class="ek-select" required>
                        @foreach($categories as $cat)
                            <option value="{{ $cat->category_id }}" {{ (string) old('category_id', $campaign->category_id) === (string) $cat->category_id ? 'selected' : '' }}>
                                {{ $cat->category_name }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div>
                    <label for="target_amount" class="ek-label">Target Dana (Rp)</label>
                    <input type="number" id="target_amount" name="target_amount" value="{{ old('target_amount', (int) $campaign->target_amount) }}" min="10000" step="1000" class="ek-input" required>
                </div>
            </div>

            <div class="ek-row">
                <div>
                    <label for="start_date" class="ek-label">Tanggal Mulai</label>
                    <input type="date" id="start_date" name="start_date" value="{{ old('start_date', $campaign->start_date?->format('Y-m-d')) }}" class="ek-input" required>
                </div>
                <div>
                    <label for="end_date" class="ek-label">Tanggal Berakhir</label>
                    <input type="date" id="end_date" name="end_date" value="{{ old('end_date', $campaign->end_date?->format('Y-m-d')) }}" class="ek-input">
                </div>
            </div>

            <label for="description" class="ek-label">Deskripsi Kampanye</label>
            <textarea id="description" name="description" class="ek-textarea" required>{{ old('description', $campaign->description) }}</textarea>

            <div class="ek-row">
                <div>
                    <label for="cover_image" class="ek-label">Ganti Gambar Cover (Opsional)</label>
                    <input type="file" id="cover_image" name="cover_image" accept=".jpg,.jpeg,.png,.webp" class="ek-input">
                </div>
                <div>
                    <label for="cover_image_url" class="ek-label">URL Gambar Cover</label>
                    <input type="url" id="cover_image_url" name="cover_image_url" value="{{ old('cover_image_url', $campaign->cover_image_url) }}" class="ek-input">
                </div>
            </div>

            <div class="ek-row">
                <div>
                    <label for="status" class="ek-label">Status Kampanye</label>
                    <select id="status" name="status" class="ek-select" required>
                        @foreach($allowedStatuses as $st)
                            <option value="{{ $st }}" {{ old('status', $campaign->status) === $st ? 'selected' : '' }}>
                                {{ ucfirst($st) }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div>
                    <label for="status_reason" class="ek-label">Catatan Perubahan Status (Opsional)</label>
                    <input type="text" id="status_reason" name="status_reason" value="{{ old('status_reason') }}" class="ek-input" placeholder="Alasan perubahan status">
                </div>
            </div>

            <div class="ek-actions">
                <a href="{{ route('operator.detail-kampanye', $campaign->campaign_id) }}" class="ek-btn-cancel">Batal</a>
                <button type="submit" class="ek-btn-submit">Simpan Perubahan</button>
            </div>
        </form>
    </div>
@endsection
