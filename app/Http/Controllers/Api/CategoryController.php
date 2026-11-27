<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;

class CategoryController extends Controller
{
    // GET /api/categories -> daftar kategori untuk beranda dan halaman kategori
    public function index()
    {
        $categories = Category::where('is_active', true)
            ->orderBy('category_id')
            ->get(['category_id', 'category_name', 'description']);

        return response()->json(['data' => $categories]);
    }
}
