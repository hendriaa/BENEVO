<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreDonationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    public function rules(): array
    {
        return [
            'campaign_id' => ['required', 'integer', 'exists:campaigns,campaign_id'],
            'amount' => ['required', 'numeric', 'min:1000', 'max:1000000000'],
            'payment_method' => ['required', 'string', 'max:50'],
            'provider' => ['nullable', 'string', 'max:100'],
            'donor_message' => ['nullable', 'string', 'max:500'],
            'is_anonymous' => ['nullable', 'boolean'],
        ];
    }

    public function messages(): array
    {
        return [
            'campaign_id.required' => 'Kampanye tujuan wajib dipilih.',
            'campaign_id.exists' => 'Kampanye yang dipilih tidak ditemukan.',
            'amount.required' => 'Nominal donasi wajib diisi.',
            'amount.min' => 'Nominal donasi minimal Rp 1.000.',
            'payment_method.required' => 'Metode pembayaran wajib dipilih.',
        ];
    }
}
