<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Category;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class CategoryController extends Controller
{
    public function index(): View
    {
        $categories = Category::query()
            ->withCount('campaigns')
            ->orderBy('category_name')
            ->get();

        return view('operator.kategori.index', [
            'categories' => $categories,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'category_name' => ['required', 'string', 'min:2', 'max:100', 'unique:categories,category_name'],
            'description' => ['nullable', 'string', 'max:1000'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        DB::transaction(function () use ($validated, $request) {
            $category = Category::create([
                'category_name' => trim($validated['category_name']),
                'description' => isset($validated['description']) && trim($validated['description']) !== ''
                    ? trim($validated['description'])
                    : null,
                'is_active' => $request->boolean('is_active', true),
            ]);

            AuditLog::create([
                'user_id' => $request->user()->user_id,
                'action' => 'CATEGORY_CREATED',
                'entity_type' => 'category',
                'entity_id' => $category->category_id,
                'details' => ['category_name' => $category->category_name],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);
        });

        return redirect()
            ->route('operator.kategori.index')
            ->with('success', 'Kategori kampanye berhasil ditambahkan.');
    }

    public function update(Request $request, Category $category): RedirectResponse
    {
        $validated = $request->validate([
            'category_name' => [
                'required',
                'string',
                'min:2',
                'max:100',
                Rule::unique('categories', 'category_name')->ignore($category->category_id, 'category_id'),
            ],
            'description' => ['nullable', 'string', 'max:1000'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        DB::transaction(function () use ($category, $validated, $request) {
            $category->update([
                'category_name' => trim($validated['category_name']),
                'description' => isset($validated['description']) && trim($validated['description']) !== ''
                    ? trim($validated['description'])
                    : null,
                'is_active' => $request->boolean('is_active', false),
            ]);

            AuditLog::create([
                'user_id' => $request->user()->user_id,
                'action' => 'CATEGORY_UPDATED',
                'entity_type' => 'category',
                'entity_id' => $category->category_id,
                'details' => [
                    'category_name' => $category->category_name,
                    'is_active' => $category->is_active,
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);
        });

        return redirect()
            ->route('operator.kategori.index')
            ->with('success', 'Kategori kampanye berhasil diperbarui.');
    }
}
