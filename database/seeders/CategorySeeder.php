<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['category_name' => 'Bencana Alam', 'description' => 'Bantuan tanggap darurat dan pemulihan bencana alam.'],
            ['category_name' => 'Balita & Anak Sakit', 'description' => 'Bantuan biaya pengobatan dan perawatan balita serta anak-anak.'],
            ['category_name' => 'Bantuan & Medis', 'description' => 'Bantuan biaya pengobatan, operasi, dan fasilitas medis.'],
            ['category_name' => 'Bantuan Pendidikan', 'description' => 'Beasiswa, perlengkapan sekolah, dan sarana pendidikan.'],
            ['category_name' => 'Lingkungan', 'description' => 'Pelestarian alam, penghijauan, dan penanggulangan krisis lingkungan.'],
            ['category_name' => 'Kegiatan Sosial', 'description' => 'Program kemanusiaan dan bantuan sosial masyarakat.'],
            ['category_name' => 'Infrastruktur Umum', 'description' => 'Pembangunan dan perbaikan fasilitas umum serta akses air bersih.'],
            ['category_name' => 'Karya Kreatif & Modal Usaha', 'description' => 'Dukungan modal usaha mikro dan pemberdayaan ekonomi.'],
            ['category_name' => 'Panti Asuhan', 'description' => 'Bantuan kebutuhan pokok dan operasional panti asuhan.'],
            ['category_name' => 'Tempat Ibadah', 'description' => 'Pembangunan dan renovasi rumah ibadah.'],
            ['category_name' => 'Menolong Hewan', 'description' => 'Penyelamatan, perawatan, dan perlindungan hewan.'],
            ['category_name' => 'Difabel', 'description' => 'Dukungan alat bantu dan pemberdayaan penyandang disabilitas.'],
        ];

        foreach ($categories as $category) {
            DB::table('categories')->updateOrInsert(
                ['category_name' => $category['category_name']],
                [
                    'description' => $category['description'],
                    'is_active' => 1,
                ]
            );
        }
    }
}
