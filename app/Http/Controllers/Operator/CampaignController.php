<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Campaign;
use App\Models\CampaignStatusLog;
use App\Models\Category;
use App\Models\Donation;
use App\Models\PayoutTransaction;
use App\Services\OperatorFinanceService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class CampaignController extends Controller
{
    public function __construct(
        private readonly OperatorFinanceService $financeService
    ) {
    }

    public function index(Request $request): View
    {
        $operator = $request->user();

        $query = Campaign::query()
            ->where('operator_id', $operator->user_id)
            ->with('category')
            ->withSum([
                'donations as paid_donations_sum_amount' => fn ($q) => $q->where('status', Donation::STATUS_PAID),
            ], 'amount');

        if ($request->filled('category_id')) {
            $query->where('category_id', (int) $request->query('category_id'));
        }

        if ($request->filled('status')) {
            $query->where('status', $request->query('status'));
        }

        if ($request->filled('q')) {
            $search = trim((string) $request->query('q'));
            $query->where('title', 'like', "%{$search}%");
        }

        $campaigns = $query->orderByDesc('created_at')->paginate(10)->withQueryString();
        $categories = Category::orderBy('category_name')->get();

        return view('operator.manajemen-kampanye', [
            'campaigns' => $campaigns,
            'categories' => $categories,
        ]);
    }

    public function create(): View
    {
        $categories = Category::where('is_active', true)->orderBy('category_name')->get();

        return view('operator.kampanye.create', [
            'categories' => $categories,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'title' => ['required', 'string', 'min:5', 'max:200'],
            'category_id' => ['required', 'integer', 'exists:categories,category_id'],
            'description' => ['required', 'string', 'min:20', 'max:10000'],
            'target_amount' => ['required', 'numeric', 'min:10000', 'max:100000000000'],
            'start_date' => ['required', 'date'],
            'end_date' => ['nullable', 'date', 'after_or_equal:start_date'],
            'cover_image' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
            'cover_image_url' => ['nullable', 'url', 'max:500'],
            'status' => ['required', Rule::in([Campaign::STATUS_DRAFT, Campaign::STATUS_PENDING])],
        ]);

        $operator = $request->user();
        $coverUrl = $validated['cover_image_url'] ?? null;

        if ($request->hasFile('cover_image')) {
            $path = $request->file('cover_image')->store('campaigns', 'public');
            $coverUrl = asset('storage/' . $path);
        }

        $campaign = DB::transaction(function () use ($validated, $operator, $coverUrl, $request) {
            $slug = $this->generateUniqueSlug($validated['title']);

            $campaign = Campaign::create([
                'category_id' => (int) $validated['category_id'],
                'operator_id' => $operator->user_id,
                'title' => trim($validated['title']),
                'slug' => $slug,
                'description' => trim($validated['description']),
                'target_amount' => $validated['target_amount'],
                'start_date' => $validated['start_date'],
                'end_date' => $validated['end_date'] ?? null,
                'cover_image_url' => $coverUrl,
                'status' => $validated['status'],
            ]);

            CampaignStatusLog::create([
                'campaign_id' => $campaign->campaign_id,
                'changed_by' => $operator->user_id,
                'old_status' => null,
                'new_status' => $campaign->status,
                'reason' => 'Kampanye dibuat oleh operator',
                'changed_at' => now(),
            ]);

            AuditLog::create([
                'user_id' => $operator->user_id,
                'action' => 'CAMPAIGN_CREATED',
                'entity_type' => 'campaign',
                'entity_id' => $campaign->campaign_id,
                'details' => [
                    'title' => $campaign->title,
                    'status' => $campaign->status,
                    'target_amount' => (float) $campaign->target_amount,
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);

            return $campaign;
        });

        return redirect()
            ->route('operator.detail-kampanye', $campaign->campaign_id)
            ->with('success', 'Kampanye berhasil dibuat.');
    }

    public function show(Request $request, Campaign $campaign): View
    {
        $this->ensureOwned($campaign, (int) $request->user()->user_id);

        $campaign->load([
            'category',
            'statusLogs' => fn ($q) => $q->with('changedBy:user_id,name')->orderByDesc('changed_at'),
            'payoutTransactions' => fn ($q) => $q->orderByDesc('created_at'),
        ]);

        $collectedAmount = (float) $campaign->donations()
            ->where('status', Donation::STATUS_PAID)
            ->sum('amount');

        $donorCount = (int) $campaign->donations()
            ->where('status', Donation::STATUS_PAID)
            ->count();

        $disbursedAmount = (float) $campaign->payoutTransactions()
            ->where('status', PayoutTransaction::STATUS_SUCCESS)
            ->sum('amount');

        $availableBalance = $this->financeService->getCampaignAvailableBalance($campaign->campaign_id);

        return view('operator.detail-kampanye', [
            'campaign' => $campaign,
            'collectedAmount' => $collectedAmount,
            'donorCount' => $donorCount,
            'disbursedAmount' => $disbursedAmount,
            'availableBalance' => $availableBalance,
        ]);
    }

    public function edit(Request $request, Campaign $campaign): View
    {
        $this->ensureOwned($campaign, (int) $request->user()->user_id);

        $categories = Category::query()
            ->where('is_active', true)
            ->orWhere('category_id', $campaign->category_id)
            ->orderBy('category_name')
            ->get();

        return view('operator.kampanye.edit', [
            'campaign' => $campaign,
            'categories' => $categories,
            'allowedStatuses' => $this->allowedNextStatuses($campaign->status),
        ]);
    }

    public function update(Request $request, Campaign $campaign): RedirectResponse
    {
        $this->ensureOwned($campaign, (int) $request->user()->user_id);

        $allowedStatuses = $this->allowedNextStatuses($campaign->status);

        $validated = $request->validate([
            'title' => ['required', 'string', 'min:5', 'max:200'],
            'category_id' => ['required', 'integer', 'exists:categories,category_id'],
            'description' => ['required', 'string', 'min:20', 'max:10000'],
            'target_amount' => ['required', 'numeric', 'min:10000', 'max:100000000000'],
            'start_date' => ['required', 'date'],
            'end_date' => ['nullable', 'date', 'after_or_equal:start_date'],
            'cover_image' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
            'cover_image_url' => ['nullable', 'url', 'max:500'],
            'status' => ['required', Rule::in($allowedStatuses)],
            'status_reason' => ['nullable', 'string', 'max:255'],
        ]);

        $operator = $request->user();
        $coverUrl = $validated['cover_image_url'] ?? $campaign->cover_image_url;

        if ($request->hasFile('cover_image')) {
            $path = $request->file('cover_image')->store('campaigns', 'public');
            $coverUrl = asset('storage/' . $path);
        }

        DB::transaction(function () use ($campaign, $validated, $operator, $coverUrl, $request) {
            $oldStatus = $campaign->status;
            $newTitle = trim($validated['title']);

            $slug = $campaign->slug;
            if ($newTitle !== $campaign->title) {
                $slug = $this->generateUniqueSlug($newTitle, $campaign->campaign_id);
            }

            $campaign->update([
                'category_id' => (int) $validated['category_id'],
                'title' => $newTitle,
                'slug' => $slug,
                'description' => trim($validated['description']),
                'target_amount' => $validated['target_amount'],
                'start_date' => $validated['start_date'],
                'end_date' => $validated['end_date'] ?? null,
                'cover_image_url' => $coverUrl,
                'status' => $validated['status'],
            ]);

            if ($oldStatus !== $validated['status']) {
                CampaignStatusLog::create([
                    'campaign_id' => $campaign->campaign_id,
                    'changed_by' => $operator->user_id,
                    'old_status' => $oldStatus,
                    'new_status' => $validated['status'],
                    'reason' => $validated['status_reason'] ?? 'Perubahan status oleh operator',
                    'changed_at' => now(),
                ]);
            }

            AuditLog::create([
                'user_id' => $operator->user_id,
                'action' => 'CAMPAIGN_UPDATED',
                'entity_type' => 'campaign',
                'entity_id' => $campaign->campaign_id,
                'details' => [
                    'old_status' => $oldStatus,
                    'new_status' => $validated['status'],
                ],
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);
        });

        return redirect()
            ->route('operator.detail-kampanye', $campaign->campaign_id)
            ->with('success', 'Data kampanye berhasil diperbarui.');
    }

    private function ensureOwned(Campaign $campaign, int $operatorId): void
    {
        abort_if((int) $campaign->operator_id !== $operatorId, 403, 'Anda tidak memiliki akses ke kampanye ini.');
    }

    /**
     * @return array<int, string>
     */
    private function allowedNextStatuses(string $currentStatus): array
    {
        return match ($currentStatus) {
            Campaign::STATUS_DRAFT, Campaign::STATUS_REJECTED => [Campaign::STATUS_DRAFT, Campaign::STATUS_PENDING],
            Campaign::STATUS_PENDING => [Campaign::STATUS_PENDING, Campaign::STATUS_DRAFT],
            Campaign::STATUS_ACTIVE => [Campaign::STATUS_ACTIVE, Campaign::STATUS_COMPLETED],
            default => [$currentStatus],
        };
    }

    private function generateUniqueSlug(string $title, ?int $ignoreCampaignId = null): string
    {
        $base = Str::slug($title) ?: 'kampanye';
        $slug = $base;
        $counter = 1;

        while (
            Campaign::query()
                ->where('slug', $slug)
                ->when($ignoreCampaignId, fn ($q) => $q->where('campaign_id', '!=', $ignoreCampaignId))
                ->exists()
        ) {
            $slug = $base . '-' . $counter;
            $counter++;
        }

        return $slug;
    }
}
