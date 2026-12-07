@extends('layouts.app')

@section('title', 'Kategori Kampanye')

@push('styles')
<style>
    .kat-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .kat-grid { display: grid; grid-template-columns: 1fr 1.6fr; gap: 22px; align-items: start; }
    .kat-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06);
    }
    .kat-card-title { font-size: 1.08rem; font-weight: 800; color: #2d174e; margin-bottom: 14px; }
    .kat-label { display: block; font-size: 0.84rem; font-weight: 700; color: #2d174e; margin: 12px 0 6px; }
    .kat-input, .kat-textarea {
        width: 100%; padding: 10px 13px; border-radius: 10px; border: 1px solid #d8c9f0;
        background: #f8f5fc; font-family: inherit; font-size: 0.86rem; color: #1f1b26;
    }
    .kat-btn {
        padding: 10px 18px; border-radius: 10px; border: none; background: #64409b;
        color: #ffffff; font-family: inherit; font-size: 0.86rem; font-weight: 700; cursor: pointer;
    }
    .kat-table { width: 100%; border-collapse: collapse; }
    .kat-table th {
        background: #c5a8f0; color: #2d174e; font-size: 0.82rem; font-weight: 800;
        padding: 11px 12px; text-align: left;
    }
    .kat-table td {
        padding: 12px; border-bottom: 1px solid #f0e8fc; font-size: 0.84rem; vertical-align: top;
    }
    .kat-badge { padding: 4px 10px; border-radius: 999px; font-size: 0.74rem; font-weight: 700; display: inline-block; }
    .kat-badge.on { background: #bbf7d0; color: #166534; }
    .kat-badge.off { background: #fecaca; color: #991b1b; }
    @media (max-width: 960px) { .kat-grid { grid-template-columns: 1fr; } }
</style>
@endpush

@section('content')
    <h1 class="kat-title">Kategori Kampanye</h1>

    <div class="kat-grid">
        <div class="kat-card">
            <h2 class="kat-card-title">Tambah Kategori Baru</h2>
            <form action="{{ route('operator.kategori.store') }}" method="POST">
                @csrf
                <label for="category_name" class="kat-label">Nama Kategori</label>
                <input type="text" id="category_name" name="category_name" value="{{ old('category_name') }}" class="kat-input" required placeholder="Contoh: Kesehatan Ibu & Anak">

                <label for="description" class="kat-label">Deskripsi</label>
                <textarea id="description" name="description" rows="3" class="kat-textarea" placeholder="Penjelasan singkat kategori...">{{ old('description') }}</textarea>

                <label style="display:flex; align-items:center; gap:8px; margin:12px 0 16px; font-size:0.84rem; font-weight:600;">
                    <input type="checkbox" name="is_active" value="1" checked>
                    <span>Kategori Aktif (tampil di pilihan kampanye &amp; Mobile)</span>
                </label>

                <button type="submit" class="kat-btn">Tambah Kategori</button>
            </form>
        </div>

        <div class="kat-card" style="overflow-x:auto;">
            <h2 class="kat-card-title">Daftar Kategori ({{ $categories->count() }})</h2>
            <table class="kat-table">
                <thead>
                    <tr>
                        <th>Nama &amp; Deskripsi</th>
                        <th>Kampanye</th>
                        <th>Status</th>
                        <th>Ubah</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach($categories as $cat)
                        <tr>
                            <td>
                                <strong>{{ $cat->category_name }}</strong>
                                <div style="color:#6e727e; font-size:0.78rem; margin-top:2px;">{{ $cat->description ?? '-' }}</div>
                            </td>
                            <td>{{ $cat->campaigns_count }}</td>
                            <td>
                                <span class="kat-badge {{ $cat->is_active ? 'on' : 'off' }}">
                                    {{ $cat->is_active ? 'Aktif' : 'Nonaktif' }}
                                </span>
                            </td>
                            <td>
                                <form action="{{ route('operator.kategori.update', $cat->category_id) }}" method="POST" style="display:flex; flex-direction:column; gap:6px; min-width:210px;">
                                    @csrf
                                    @method('PUT')
                                    <input type="text" name="category_name" value="{{ $cat->category_name }}" class="kat-input" style="padding:6px 10px; font-size:0.8rem;" required>
                                    <input type="text" name="description" value="{{ $cat->description }}" class="kat-input" style="padding:6px 10px; font-size:0.8rem;" placeholder="Deskripsi">
                                    <label style="display:flex; align-items:center; gap:6px; font-size:0.78rem;">
                                        <input type="checkbox" name="is_active" value="1" {{ $cat->is_active ? 'checked' : '' }}>
                                        <span>Aktif</span>
                                    </label>
                                    <button type="submit" class="kat-btn" style="padding:6px 12px; font-size:0.78rem;">Simpan</button>
                                </form>
                            </td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
@endsection
