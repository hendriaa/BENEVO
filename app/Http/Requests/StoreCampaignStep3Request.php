<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreCampaignStep3Request extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'surat_diagnosis.*' => ['file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
            'estimasi_biaya.*' => ['file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
            'ktp_kk.*' => ['file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
            'dokumen_tambahan.*' => ['file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
        ];
    }

    public function messages(): array
    {
        return [
            '*.mimes' => 'Format file harus PDF, JPG, atau PNG.',
            '*.max' => 'Ukuran setiap file maksimal 2 MB.',
        ];
    }
}
