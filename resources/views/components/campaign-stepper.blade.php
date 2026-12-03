@props(['currentStep' => 1])

@php
    $steps = [
        1 => 'Pilih Kategori',
        2 => 'Detail & Dana',
        3 => 'Dokumen Legalitas',
        4 => 'Review dan Publikasi',
    ];
@endphp

<div class="wizard-stepper">
    @foreach($steps as $num => $label)
        @php
            $status = $num < $currentStep ? 'completed' : ($num === $currentStep ? 'active' : 'pending');
        @endphp
        <div class="stepper-item {{ $status }}">
            <span class="stepper-circle">
                @if($status === 'completed')
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" style="width:14px;height:14px;"><polyline points="20 6 9 17 4 12"/></svg>
                @else
                    {{ $num }}
                @endif
            </span>
            <span class="stepper-label">{{ $label }}</span>
        </div>
        @if(!$loop->last)
            <span class="stepper-arrow">&rsaquo;</span>
        @endif
    @endforeach
</div>
