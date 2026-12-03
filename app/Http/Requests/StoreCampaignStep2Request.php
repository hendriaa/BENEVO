<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreCampaignStep2Request extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'judul' => ['required', 'string', 'min:15', 'max:200'],
            'nama_penggalang' => ['required', 'string', 'min:5', 'max:120'],
            'target_donasi' => ['required', 'string'],
            'tanggal_mulai' => ['required', 'date'],
            'tanggal_selesai' => ['required', 'date', 'after_or_equal:tanggal_mulai'],
            'lokasi' => ['required', 'string', 'min:3'],
            'nama_penerima' => ['nullable', 'string', 'min:2'],
            'nama_pasien' => ['nullable', 'string', 'min:2'],
            'hubungan_penggalang' => ['nullable', 'string', 'min:2'],
            'rumah_sakit' => ['nullable', 'string', 'min:3'],
            'diagnosis' => ['nullable', 'string', 'max:500'],
            'narasi' => ['required', 'string', 'max:1000'],
            'metode_pencairan' => ['required', 'string'],
            'nomor_rekening' => ['required', 'string'],
            'nama_pemilik_rekening' => ['required', 'string'],
            'rab_deskripsi.*' => ['required', 'string'],
            'rab_nominal.*' => ['required'],
        ];
    }

    public function messages(): array
    {
        return [
            'judul.required' => 'Judul kampanye wajib diisi.',
            'judul.min' => 'Judul kampanye minimal 15 karakter.',
            'nama_penggalang.required' => 'Nama penggalang dana wajib diisi.',
            'nama_penggalang.min' => 'Nama penggalang dana minimal 5 karakter.',
            'target_donasi.required' => 'Target kebutuhan donasi wajib diisi.',
            'tanggal_mulai.required' => 'Tanggal mulai wajib diisi.',
            'tanggal_selesai.required' => 'Tanggal selesai wajib diisi.',
            'tanggal_selesai.after_or_equal' => 'Tanggal selesai tidak boleh sebelum tanggal mulai.',
            'lokasi.required' => 'Lokasi pelaksanaan wajib diisi.',
            'nama_pasien.required' => 'Nama lengkap pasien wajib diisi.',
            'hubungan_penggalang.required' => 'Hubungan dengan penggalang dana wajib diisi.',
            'rumah_sakit.required' => 'Nama rumah sakit / faskes rujukan wajib diisi.',
            'narasi.required' => 'Narasi penggalangan donasi wajib diisi.',
            'narasi.max' => 'Narasi maksimal 1000 karakter.',
            'metode_pencairan.required' => 'Metode pencairan dana wajib dipilih.',
            'nomor_rekening.required' => 'Nomor rekening / e-wallet wajib diisi.',
            'nama_pemilik_rekening.required' => 'Nama pemilik rekening wajib diisi.',
        ];
    }
}
