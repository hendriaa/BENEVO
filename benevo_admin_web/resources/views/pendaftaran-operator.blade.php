@extends('layouts.app')

@section('title', 'Pendaftaran Operator')

@push('styles')
<style>
    :root {
        --bg-page: #f2ecfa;
        --bg-card: #ffffff;
        --brand-purple: #855cb8;
        --brand-purple-heading: #2d174e;
        --brand-text-dark: #1f1b26;
        --brand-text-muted: #6e727e;
        --brand-border: #e9e2f5;
        --table-header-bg: #c7b3e8;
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

    .table-container {
        background-color: var(--bg-card);
        border-radius: 16px;
        padding: 20px 24px;
        box-shadow: 0 4px 20px rgba(45, 23, 78, 0.05);
        border: 1px solid var(--brand-border);
        overflow-x: auto;
    }

    .data-table {
        width: 100%;
        border-collapse: collapse;
        text-align: left;
    }

    .data-table thead tr {
        background-color: var(--table-header-bg);
    }

    .data-table th {
        padding: 14px 18px;
        font-size: 0.9rem;
        font-weight: 700;
        color: #1f1b26;
        white-space: nowrap;
    }

    .data-table th:first-child {
        border-top-left-radius: 10px;
        border-bottom-left-radius: 10px;
        width: 70px;
        text-align: center;
    }

    .data-table th:last-child {
        border-top-right-radius: 10px;
        border-bottom-right-radius: 10px;
        text-align: center;
        width: 140px;
    }

    .data-table tbody tr {
        border-bottom: 1px solid #f0eaf8;
        transition: background-color 0.15s ease;
    }

    .data-table tbody tr:last-child {
        border-bottom: none;
    }

    .data-table tbody tr:hover {
        background-color: #faf7fd;
    }

    .data-table td {
        padding: 16px 18px;
        font-size: 0.9rem;
        color: var(--brand-text-dark);
        vertical-align: middle;
    }

    .data-table td:first-child {
        text-align: center;
        font-weight: 600;
    }

    .data-table td:last-child {
        text-align: center;
    }

    .btn-tinjau {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        padding: 6px 22px;
        border-radius: 8px;
        border: 1.5px solid #9b7cc9;
        background-color: #ffffff;
        color: #2d174e;
        font-size: 0.84rem;
        font-weight: 600;
        text-decoration: none;
        transition: all 0.2s ease;
        cursor: pointer;
    }

    .btn-tinjau:hover {
        background-color: #855cb8;
        border-color: #855cb8;
        color: #ffffff;
    }
</style>
@endpush

@section('content')
<div class="page-header">
    <h1 class="page-title">Pendaftaran Operator</h1>
</div>

<div class="table-container">
    <table class="data-table">
        <thead>
            <tr>
                <th>No</th>
                <th>Nama Pendaftar</th>
                <th>No Handphone</th>
                <th>Tanggal Daftar</th>
                <th>Detail</th>
            </tr>
        </thead>
        <tbody>
            @forelse(($pendaftar ?? []) as $index => $row)
            <tr>
                <td>{{ $index + 1 }}</td>
                <td>{{ $row->name }}</td>
                <td>{{ $row->phone ?? '-' }}</td>
                <td>{{ $row->created_at ? \Carbon\Carbon::parse($row->created_at)->format('d/m/Y') : '-' }}</td>
                <td>
                    <a href="{{ route('detail-pendaftaran-operator', ['id' => $row->user_id]) }}" class="btn-tinjau">Tinjau</a>
                </td>
            </tr>
            @empty
            <tr>
                <td colspan="5" style="text-align:center; padding: 24px; color: #757180;">Belum ada pendaftaran operator yang menunggu tinjauan.</td>
            </tr>
            @endforelse
        </tbody>
    </table>
</div>
@endsection
