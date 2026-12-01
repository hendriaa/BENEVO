@extends('layouts.app')

@section('title', 'Detail Kampanye')

@push('styles')
<style>
    .dk-card {
        background: #ffffff; border-radius: 20px; padding: 28px 32px; max-width: 540px;
        box-shadow: 0 4px 18px rgba(100, 60, 150, 0.08);
    }
    .dk-title { font-size: 1.5rem; font-weight: 800; color: #2d174e; margin-bottom: 16px; }
    .dk-label { font-size: 0.84rem; font-weight: 700; color: #5b3296; margin: 14px 0 6px; }
    .dk-portfolio-img { width: 100%; height: 190px; object-fit: cover; border-radius: 12px; }
    .dk-judul { font-size: 1.05rem; font-weight: 700; color: #1f1b26; }
    .dk-pill-box {
        display: inline-flex; align-items: center; gap: 10px; background: #dcdcdc;
        padding: 8px 16px; border-radius: 10px; font-size: 0.9rem; font-weight: 600; color: #1f1b26;
    }
    .dk-desc-box {
        background: #dcdcdc; padding: 14px 16px; border-radius: 12px;
        font-size: 0.8rem; line-height: 1.5; color: #1f1b26;
    }
    .dk-date-row { display: flex; gap: 16px; }
    .dk-date-col { flex: 1; }
    .dk-date-sub { font-size: 0.74rem; font-weight: 700; color: #2d174e; margin-bottom: 4px; }
    .dk-date-box {
        background: #dcdcdc; padding: 9px 14px; border-radius: 10px;
        font-size: 0.85rem; font-weight: 600; color: #1f1b26; display: flex; justify-content: space-between; align-items: center;
    }
    .dk-actions { display: flex; flex-direction: column; gap: 10px; margin-top: 22px; }
    .dk-btn-cairkan {
        display: block; text-align: center; text-decoration: none; padding: 12px;
        border-radius: 10px; background: #64409b; color: #ffffff; font-weight: 700; font-size: 0.95rem;
    }
    .dk-btn-cairkan:hover { background: #503180; }
    .dk-btn-tutup {
        display: block; text-align: center; text-decoration: none; padding: 12px;
        border-radius: 10px; background: #d4bff2; color: #ffffff; font-weight: 700; font-size: 0.95rem;
    }
</style>
@endpush

@section('content')
    <div class="dk-card">
        <h1 class="dk-title">Detail Kampanye</h1>

        <div class="dk-label">Portofolio</div>
        <img src="https://images.unsplash.com/photo-1547683905-f686c993aae5?auto=format&fit=crop&w=800&q=80" alt="Portofolio" class="dk-portfolio-img">

        <div class="dk-label">Judul</div>
        <div class="dk-judul">{{ request('kampanye', 'Bantu Korban Banjir Bandang Fontaine') }}</div>

        <div class="dk-label">Kategori</div>
        <div class="dk-pill-box">{{ request('kategori', 'Bencana Alam') }}</div>

        <div class="dk-label">Lokasi</div>
        <div class="dk-pill-box">Fontaine, Teyvat</div>

        <div class="dk-label">Deskripsi</div>
        <div class="dk-desc-box">
            Pada Malam dengan badai gemuruh yang tiada henti, air sungai dan laut meluap, banjir yang cukup besar mengangkat pulau dan menenggelamkan sejumlah kota yang ada di wilayah fontaine. Dengan adanya bantuan ini, diharapkan kita dapat bahu membahu membantu sesama masyarakat melalui tempat yang aman, supply makanan yang cukup, serta pengobatan medis.
        </div>

        <div class="dk-label">Jumlah Target Donasi</div>
        <div class="dk-pill-box">{{ request('target', 'Rp65.000.000') }}</div>

        <div class="dk-label">Tanggal Penggalangan dana</div>
        <div class="dk-date-row">
            <div class="dk-date-col">
                <div class="dk-date-sub">Mulai</div>
                <div class="dk-date-box"><span>01/10/2026</span></div>
            </div>
            <div class="dk-date-col">
                <div class="dk-date-sub">Berakhir</div>
                <div class="dk-date-box"><span>30/10/2026</span></div>
            </div>
        </div>

        <div class="dk-actions">
            <a href="{{ route('operator.pencairan-dana', ['kampanye' => request('kampanye', 'Bantu Korban Banjir Bandang Fontaine'), 'jumlah' => request('target', 'Rp 65.000.000')]) }}" class="dk-btn-cairkan">Cairkan Dana</a>
            <a href="{{ route('operator.manajemen-kampanye') }}" class="dk-btn-tutup">Tutup</a>
        </div>
    </div>
@endsection
