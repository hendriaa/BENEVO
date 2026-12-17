<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreCampaignUpdateRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    public function rules(): array
    {
        return [
            'update_type' => ['required', Rule::in(['kabar_terbaru', 'pencairan_dana', 'kampanye_dihentikan', 'kampanye_selesai'])],
            'title' => ['required', 'string', 'max:200'],
            'summary' => ['required', 'string', 'max:255'],
            'detail_story' => ['required', 'string', 'max:5000'],
            'disbursed_amount' => ['required_if:update_type,pencairan_dana', 'nullable', 'numeric', 'min:1000'],
            'recipient_name' => ['nullable', 'string', 'max:150'],
            'provider' => ['nullable', 'string', 'max:100'],
        ];
    }

    public function messages(): array
    {
        return [
            'update_type.required' => 'Jenis kabar kampanye wajib dipilih.',
            'update_type.in' => 'Jenis kabar kampanye tidak valid.',
            'title.required' => 'Judul kabar kampanye wajib diisi.',
            'summary.required' => 'Ringkasan kabar wajib diisi.',
            'detail_story.required' => 'Detail cerita kabar wajib diisi.',
            'disbursed_amount.required_if' => 'Nominal pencairan dana wajib diisi untuk jenis pencairan_dana.',
        ];
    }
}
