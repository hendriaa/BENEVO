@extends('layouts.app')

@section('title', 'Manajemen Kampanye Operator')

@push('styles')
<style>
    .op-mk-title { font-size: 1.75rem; font-weight: 800; color: #2d174e; margin-bottom: 18px; }
    .op-top-actions { display: flex; gap: 12px; flex-wrap: wrap; margin-bottom: 18px; }
    .op-btn-buat {
        display: inline-flex; align-items: center; gap: 10px;
        background: #8b5cf6; color: #ffffff; text-decoration: none;
        padding: 12px 24px; border-radius: 12px; font-size: 0.94rem; font-weight: 700;
        box-shadow: 0 4px 14px rgba(139, 92, 246, 0.28); transition: background 0.2s;
    }
    .op-btn-buat:hover { background: #7c3aed; }
    .op-btn-secondary {
        display: inline-flex; align-items: center; gap: 8px;
        background: #ffffff; color: #2d174e; text-decoration: none; border: 1.5px solid #d8c9f0;
        padding: 11px 20px; border-radius: 12px; font-size: 0.9rem; font-weight: 700;
    }
    .op-filter-row { display: flex; gap: 10px; margin-bottom: 20px; flex-wrap: wrap; align-items: center; }
    .op-filter-select, .op-filter-input {
        padding: 8px 16px; border-radius: 999px; border: 1px solid #d8c9f0;
        background: #ffffff; color: #2d174e; font-family: inherit; font-size: 0.85rem; font-weight: 600;
        outline: none;
    }
    .op-filter-btn {
        padding: 8px 18px; border-radius: 999px; border: none; background: #64409b;
        color: #ffffff; font-family: inherit; font-size: 0.84rem; font-weight: 700; cursor: pointer;
    }
    .op-table-card {
        background: #ffffff; border-radius: 18px; padding: 24px;
        box-shadow: 0 2px 14px rgba(100, 60, 150, 0.06); overflow-x: auto;
    }
    .op-table { width: 100%; border-collapse: collapse; border-radius: 12px; overflow: hidden; }
    .op-table thead th {
        background: #c5a8f0; color: #2d174e; font-size: 0.84rem; font-weight: 800;
        padding: 13px 16px; text-align: left; border-right: 1px solid rgba(255,255,255,0.4);
    }
    .op-table thead th:last-child { border-right: none; }
    .op-table tbody td {
        padding: 14px 16px; border-bottom: 1px solid #f0e8fc; font-size: 0.85rem; color: #1f1b26; vertical-align: middle;
    }
    .op-camp-cell { display: flex; align-items: center; gap: 12px; }
    .op-camp-thumb { width: 42px; height: 42px; border-radius: 8px; object-fit: cover; background: #ede5fa; flex-shrink: 0; }
    .op-camp-name { font-weight: 700; color: #2d174e; text-decoration: underline; }
    .op-dana-raised { font-weight: 800; color: #5b3296; }
    .op-dana-target { font-size: 0.78rem; color: #6e727e; }
    .op-badge { display: inline-flex; align-items: center; justify-content: center; padding: 5px 14px; border-radius: 999px; font-size: 0.76rem; font-weight: 700; min-width: 84px; }
    .op-badge.active { background: #a7f3d0; color: #065f46; }
    .op-badge.pending, .op-badge.draft { background: #fed7aa; color: #9a3412; }
    .op-badge.completed { background: #fef08a; color: #854d0e; }
    .op-badge.rejected, .op-badge.cancelled { background: #fecaca; color: #991b1b; }
    .op-action-link { color: #5b3296; font-weight: 700; text-decoration: underline; margin-right: 10px; }
</style>
@endpush

@section('content')
    <h1 class="op-mk-title">Manajemen Kampanye</h1>

    <div class="op-top-actions">
        <a href="{{ route('operator.buat-kampanye') }}" class="op-btn-buat">
            <span>+</span>
            <span>Buat Kampanye</span>
        </a>
        <a href="{{ route('operator.kategori.index') }}" class="op-btn-secondary">
            <span>Kelola Kategori Kampanye</span>
        </a>
    </div>

    <form method="GET" action="{{ route('operator.manajemen-kampanye') }}" class="op-filter-row">
        <select class="op-filter-select" name="category_id">
            <option value="">Semua Kategori</option>
            @foreach($categories as $cat)
                <option value="{{ $cat->category_id }}" {{ (string) request('category_id') === (string) $cat->category_id ? 'selected' : '' }}>
                    {{ $cat->category_name }}
                </option>
            @endforeach
        </select>
        <select class="op-filter-select" name="status">
            <option value="">Semua Status</option>
            <option value="draft" {{ request('status') === 'draft' ? 'selected' : '' }}>Draft</option>
            <option value="pending" {{ request('status') === 'pending' ? 'selected' : '' }}>Menunggu (Pending)</option>
            <option value="active" {{ request('status') === 'active' ? 'selected' : '' }}>Aktif</option>
            <option value="completed" {{ request('status') === 'completed' ? 'selected' : '' }}>Selesai</option>
            <option value="rejected" {{ request('status') === 'rejected' ? 'selected' : '' }}>Ditolak</option>
            <option value="cancelled" {{ request('status') === 'cancelled' ? 'selected' : '' }}>Dibatalkan</option>
        </select>
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Cari judul kampanye..." class="op-filter-input">
        <button type="submit" class="op-filter-btn">Filter</button>
    </form>

    <div class="op-table-card">
        <table class="op-table" id="opCampaignTable">
            <thead>
                <tr>
                    <th>Kampanye</th>
                    <th>Dana Terkumpul</th>
                    <th>Kategori</th>
                    <th>Sisa Waktu</th>
                    <th>Status</th>
                    <th>Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($campaigns as $camp)
                    @php
                        $collected = (float) ($camp->paid_donations_sum_amount ?? 0);
                        $daysLeft = $camp->end_date ? max(0, (int) now()->startOfDay()->diffInDays($camp->end_date, false)) : null;
                    @endphp
                    <tr>
                        <td>
                            <div class="op-camp-cell">
                                @if($camp->cover_image_url)
                                    <img src="{{ $camp->cover_image_url }}" alt="{{ $camp->title }}" class="op-camp-thumb">
                                @else
                                    <div class="op-camp-thumb" style="display:flex;align-items:center;justify-content:center;color:#5b3296;font-weight:800;">B</div>
                                @endif
                                <a href="{{ route('operator.detail-kampanye', $camp->campaign_id) }}" class="op-camp-name">{{ $camp->title }}</a>
                            </div>
                        </td>
                        <td>
                            <div class="op-dana-raised">Rp {{ number_format($collected, 0, ',', '.') }}</div>
                            <div class="op-dana-target">/ Rp {{ number_format((float) $camp->target_amount, 0, ',', '.') }}</div>
                        </td>
                        <td>{{ $camp->category?->category_name ?? '-' }}</td>
                        <td>{{ $daysLeft !== null ? $daysLeft . ' hari' : 'Tanpa batas' }}</td>
                        <td><span class="op-badge {{ $camp->status }}">{{ ucfirst($camp->status) }}</span></td>
                        <td>
                            <a href="{{ route('operator.detail-kampanye', $camp->campaign_id) }}" class="op-action-link">Detail</a>
                            <a href="{{ route('operator.kampanye.edit', $camp->campaign_id) }}" class="op-action-link">Ubah</a>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" style="text-align:center; color:#6e727e; padding: 24px;">
                            Belum ada kampanye. Silakan buat kampanye pertama Anda.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>

        <div style="margin-top: 16px;">
            {{ $campaigns->links() }}
        </div>
    </div>
@endsection
