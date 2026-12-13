<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use App\Models\CampaignBudgetPlan;
use App\Models\CampaignDetail;
use App\Models\CampaignDocument;
use App\Models\CampaignStatusLog;
use App\Models\Category;
use App\Models\Donation;
use App\Services\OperatorCampaignService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class OperatorCampaignController extends Controller
{
    public function __construct(
        private readonly OperatorCampaignService $campaignService
    ) {
    }

    public function categories(): JsonResponse
    {
        $categories = Category::query()
            ->where('is_active', true)
            ->orderBy('category_id')
            ->get(['category_id', 'category_name', 'description']);

        return response()->json([
            'message' => 'Daftar kategori berhasil diambil.',
            'data' => $categories,
        ]);
    }

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = max(1, min((int) $request->query('per_page', 50), 100));

        $query = Campaign::query()
            ->where('operator_id', $user->user_id)
            ->with(['category', 'detail', 'payoutTransactions'])
            ->withSum([
                'donations as paid_donations_sum_amount' => function ($q) {
                    $q->where('status', Donation::STATUS_PAID);
                },
            ], 'amount');

        if ($request->filled('category_id')) {
            $query->where('category_id', (int) $request->query('category_id'));
        } elseif ($request->filled('category')) {
            $catFilter = strtolower(trim((string) $request->query('category')));
            $normalized = str_replace([' & ', ' dan '], ' ', $catFilter);
            $query->whereHas('category', function ($q) use ($catFilter, $normalized) {
                $q->whereRaw('LOWER(category_name) = ?', [$catFilter])
                    ->orWhereRaw("REPLACE(REPLACE(LOWER(category_name), ' & ', ' '), ' dan ', ' ') = ?", [$normalized]);
            });
        }

        if ($request->filled('status')) {
            $dbStatuses = $this->campaignService->resolveDbStatusesFromFilter((string) $request->query('status'));
            if (!empty($dbStatuses)) {
                $query->whereIn('status', $dbStatuses);
            }
        }

        $campaigns = $query->orderByDesc('created_at')->paginate($perPage);

        $items = collect($campaigns->items())->map(function (Campaign $campaign) {
            return $this->campaignService->formatCampaignSummary($campaign);
        })->values();

        return response()->json([
            'message' => 'Daftar kampanye operator berhasil diambil.',
            'data' => $items,
            'pagination' => [
                'current_page' => $campaigns->currentPage(),
                'per_page' => $campaigns->perPage(),
                'total' => $campaigns->total(),
                'last_page' => $campaigns->lastPage(),
            ],
        ]);
    }

    public function show(Request $request, Campaign $campaign): JsonResponse
    {
        if ((int) $campaign->operator_id !== (int) $request->user()->user_id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses ke kampanye ini.',
            ], 403);
        }

        $campaign->load([
            'category',
            'detail',
            'budgetPlans',
            'documents',
            'payoutTransactions' => fn ($q) => $q->orderByDesc('created_at'),
            'statusLogs' => fn ($q) => $q->orderByDesc('changed_at'),
        ]);
        $campaign->loadSum([
            'donations as paid_donations_sum_amount' => function ($q) {
                $q->where('status', Donation::STATUS_PAID);
            },
        ], 'amount');

        $summary = $this->campaignService->formatCampaignSummary($campaign);
        $summary['detail'] = $campaign->detail;
        $summary['budget_plans'] = $campaign->budgetPlans;
        $summary['documents'] = $campaign->documents;
        $summary['status_logs'] = $campaign->statusLogs;

        return response()->json([
            'message' => 'Detail kampanye operator berhasil diambil.',
            'data' => $summary,
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'category_id' => ['nullable', 'integer', 'exists:categories,category_id'],
            'category_name' => ['nullable', 'string', 'max:100'],
            'title' => ['required', 'string', 'min:10', 'max:200'],
            'description' => ['required', 'string', 'max:5000'],
            'target_amount' => ['required', 'numeric', 'min:1000', 'max:10000000000'],
            'start_date' => ['required', 'date'],
            'end_date' => ['required', 'date', 'after_or_equal:start_date'],
            'location' => ['required', 'string', 'max:255'],
            'beneficiary_name' => ['nullable', 'string', 'max:200'],
            'is_medical' => ['nullable', 'boolean'],
            'patient_name' => ['nullable', 'string', 'max:150'],
            'patient_type' => ['nullable', 'string', 'max:60'],
            'hospital_name' => ['nullable', 'string', 'max:200'],
            'diagnosis' => ['nullable', 'string', 'max:2000'],
            'bank_name' => ['nullable', 'string', 'max:100'],
            'account_number' => ['nullable', 'string', 'max:100'],
            'account_holder_name' => ['nullable', 'string', 'max:150'],
            'expense_plans' => ['nullable'],
            'thumbnail' => ['nullable', 'file', 'mimes:jpg,jpeg,png', 'max:2048'],
            'documents' => ['nullable', 'array', 'max:5'],
            'documents.*' => ['file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
            'patient_photos' => ['nullable', 'array', 'max:4'],
            'patient_photos.*' => ['file', 'mimes:jpg,jpeg,png', 'max:2048'],
        ]);

        $categoryId = $validated['category_id'] ?? null;
        if (!$categoryId && !empty($validated['category_name'])) {
            $rawName = strtolower(trim($validated['category_name']));
            $normalized = str_replace([' & ', ' dan '], ' ', $rawName);
            $category = Category::query()
                ->whereRaw('LOWER(category_name) = ?', [$rawName])
                ->orWhereRaw("REPLACE(REPLACE(LOWER(category_name), ' & ', ' '), ' dan ', ' ') = ?", [$normalized])
                ->first();
            $categoryId = $category?->category_id;
        }

        if (!$categoryId) {
            $fallbackCategory = Category::query()->where('is_active', true)->orderBy('category_id')->first();
            if (!$fallbackCategory) {
                return response()->json([
                    'message' => 'Kategori kampanye tidak ditemukan.',
                ], 422);
            }
            $categoryId = $fallbackCategory->category_id;
        }

        $expensePlans = $this->parseExpensePlans($request->input('expense_plans'));

        $campaign = DB::transaction(function () use ($request, $validated, $user, $categoryId, $expensePlans) {
            $baseSlug = Str::slug($validated['title']);
            $slug = $baseSlug . '-' . Str::lower(Str::random(6));

            $coverImageUrl = null;
            if ($request->hasFile('thumbnail')) {
                $thumbFile = $request->file('thumbnail');
                $storedPath = $thumbFile->store('campaigns/thumbnails', 'public');
                $coverImageUrl = '/storage/' . $storedPath;
            }

            $campaign = Campaign::create([
                'category_id' => $categoryId,
                'operator_id' => $user->user_id,
                'title' => trim($validated['title']),
                'slug' => $slug,
                'description' => trim($validated['description']),
                'target_amount' => $validated['target_amount'],
                'start_date' => $validated['start_date'],
                'end_date' => $validated['end_date'],
                'cover_image_url' => $coverImageUrl,
                'status' => 'pending',
            ]);

            CampaignDetail::create([
                'campaign_id' => $campaign->campaign_id,
                'is_medical' => filter_var($validated['is_medical'] ?? false, FILTER_VALIDATE_BOOLEAN),
                'location' => trim($validated['location']),
                'beneficiary_name' => $validated['beneficiary_name'] ?? $validated['patient_name'] ?? null,
                'bank_name' => $validated['bank_name'] ?? null,
                'account_number' => $validated['account_number'] ?? null,
                'account_holder_name' => $validated['account_holder_name'] ?? null,
                'patient_name' => $validated['patient_name'] ?? null,
                'patient_type' => $validated['patient_type'] ?? null,
                'hospital_name' => $validated['hospital_name'] ?? null,
                'diagnosis' => $validated['diagnosis'] ?? null,
            ]);

            foreach ($expensePlans as $plan) {
                CampaignBudgetPlan::create([
                    'campaign_id' => $campaign->campaign_id,
                    'item_title' => $plan['title'],
                    'amount' => $plan['amount'],
                ]);
            }

            if ($request->hasFile('thumbnail')) {
                $thumbFile = $request->file('thumbnail');
                CampaignDocument::create([
                    'campaign_id' => $campaign->campaign_id,
                    'document_role' => 'thumbnail',
                    'file_name' => $thumbFile->getClientOriginalName(),
                    'file_path' => $coverImageUrl ?? '',
                    'file_type' => strtoupper($thumbFile->getClientOriginalExtension() ?: 'JPG'),
                    'file_size_bytes' => $thumbFile->getSize() ?: 0,
                ]);
            }

            if ($request->hasFile('documents')) {
                foreach ($request->file('documents') as $docFile) {
                    $path = $docFile->store('campaigns/documents', 'public');
                    CampaignDocument::create([
                        'campaign_id' => $campaign->campaign_id,
                        'document_role' => 'supporting',
                        'file_name' => $docFile->getClientOriginalName(),
                        'file_path' => '/storage/' . $path,
                        'file_type' => strtoupper($docFile->getClientOriginalExtension() ?: 'PDF'),
                        'file_size_bytes' => $docFile->getSize() ?: 0,
                    ]);
                }
            }

            if ($request->hasFile('patient_photos')) {
                foreach ($request->file('patient_photos') as $photoFile) {
                    $path = $photoFile->store('campaigns/patient_photos', 'public');
                    CampaignDocument::create([
                        'campaign_id' => $campaign->campaign_id,
                        'document_role' => 'patient_photo',
                        'file_name' => $photoFile->getClientOriginalName(),
                        'file_path' => '/storage/' . $path,
                        'file_type' => strtoupper($photoFile->getClientOriginalExtension() ?: 'JPG'),
                        'file_size_bytes' => $photoFile->getSize() ?: 0,
                    ]);
                }
            }

            CampaignStatusLog::create([
                'campaign_id' => $campaign->campaign_id,
                'changed_by' => $user->user_id,
                'old_status' => null,
                'new_status' => 'pending',
                'reason' => 'Pengajuan kampanye baru dikirim oleh operator.',
                'changed_at' => now(),
            ]);

            return $campaign;
        });

        $campaign->load(['category', 'detail', 'budgetPlans', 'documents']);

        $summary = $this->campaignService->formatCampaignSummary($campaign);
        $summary['detail'] = $campaign->detail;
        $summary['budget_plans'] = $campaign->budgetPlans;
        $summary['documents'] = $campaign->documents;

        return response()->json([
            'message' => 'Pengajuan kampanye berhasil dikirim dan menunggu kurasi admin.',
            'data' => $summary,
        ], 201);
    }

    public function update(Request $request, Campaign $campaign): JsonResponse
    {
        if ((int) $campaign->operator_id !== (int) $request->user()->user_id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses untuk mengubah kampanye ini.',
            ], 403);
        }

        $validated = $request->validate([
            'description' => ['sometimes', 'required', 'string', 'max:5000'],
            'start_date' => ['sometimes', 'required', 'date'],
            'end_date' => ['sometimes', 'required', 'date'],
        ]);

        $newStart = $validated['start_date'] ?? $campaign->start_date?->toDateString();
        $newEnd = $validated['end_date'] ?? $campaign->end_date?->toDateString();
        if ($newStart && $newEnd && $newEnd < $newStart) {
            return response()->json([
                'message' => 'Tanggal berakhir harus sama dengan atau setelah tanggal mulai.',
            ], 422);
        }

        $campaign->update($validated);
        $campaign->load(['category', 'detail', 'payoutTransactions']);
        $campaign->loadSum([
            'donations as paid_donations_sum_amount' => function ($q) {
                $q->where('status', Donation::STATUS_PAID);
            },
        ], 'amount');

        return response()->json([
            'message' => 'Detail kampanye berhasil diperbarui.',
            'data' => $this->campaignService->formatCampaignSummary($campaign),
        ]);
    }

    private function parseExpensePlans(mixed $raw): array
    {
        if (is_string($raw)) {
            $decoded = json_decode($raw, true);
            $raw = is_array($decoded) ? $decoded : [];
        }

        if (!is_array($raw)) {
            return [];
        }

        $plans = [];
        foreach ($raw as $item) {
            if (!is_array($item)) {
                continue;
            }
            $title = trim((string) ($item['title'] ?? $item['item_title'] ?? ''));
            $amount = (float) ($item['amount'] ?? 0);
            if ($title !== '' && $amount > 0) {
                $plans[] = [
                    'title' => $title,
                    'amount' => $amount,
                ];
            }
        }

        return $plans;
    }
}
