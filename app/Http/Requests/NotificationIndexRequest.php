<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class NotificationIndexRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        $updates = [];

        if ($this->has('category') && is_string($this->category)) {
            $updates['category'] = strtolower(trim($this->category));
        }

        if ($this->has('tab') && is_string($this->tab)) {
            $updates['tab'] = strtolower(trim($this->tab));
        }

        if ($this->has('status') && is_string($this->status)) {
            $updates['status'] = strtolower(trim($this->status));
        }

        if ($this->has('is_read') && is_string($this->is_read)) {
            $normalized = strtolower(trim($this->is_read));
            if ($normalized === 'true') {
                $updates['is_read'] = '1';
            } elseif ($normalized === 'false') {
                $updates['is_read'] = '0';
            }
        }

        if (!empty($updates)) {
            $this->merge($updates);
        }
    }

    public function rules(): array
    {
        return [
            'category' => ['nullable', Rule::in(['semua', 'riwayat', 'kabar', 'status'])],
            'tab' => ['nullable', Rule::in(['semua', 'riwayat', 'kabar', 'status'])],
            'is_read' => ['nullable', 'boolean'],
            'status' => ['nullable', Rule::in(['paid', 'success', 'pending', 'failed', 'expired', 'cancelled', 'refunded'])],
            'search' => ['nullable', 'string', 'max:100'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
            'page' => ['nullable', 'integer', 'min:1'],
        ];
    }

    public function messages(): array
    {
        return [
            'category.in' => 'Kategori notifikasi harus salah satu dari: semua, riwayat, kabar, status.',
            'tab.in' => 'Tab notifikasi harus salah satu dari: semua, riwayat, kabar, status.',
            'is_read.boolean' => 'Filter is_read harus bernilai boolean (true/false/1/0).',
            'status.in' => 'Status tidak valid.',
            'per_page.integer' => 'Jumlah data per halaman harus berupa angka.',
            'per_page.min' => 'Jumlah data per halaman minimal 1.',
            'per_page.max' => 'Jumlah data per halaman maksimal 50.',
        ];
    }
}
