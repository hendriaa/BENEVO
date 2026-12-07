<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class MarkAllNotificationsReadRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('category') && is_string($this->category)) {
            $this->merge([
                'category' => strtolower(trim($this->category)),
            ]);
        }
    }

    public function rules(): array
    {
        return [
            'category' => ['nullable', Rule::in(['semua', 'riwayat', 'kabar', 'status'])],
        ];
    }

    public function messages(): array
    {
        return [
            'category.in' => 'Kategori harus salah satu dari: semua, riwayat, kabar, status.',
        ];
    }
}
