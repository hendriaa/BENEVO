<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Campaign extends Model
{
    protected $table = 'campaigns';

    protected $primaryKey = 'campaign_id';

    protected $fillable = [
        'category_id',
        'operator_id',
        'title',
        'slug',
        'description',
        'target_amount',
        'start_date',
        'end_date',
        'cover_image_url',
        'status',
    ];

    protected $casts = [
        'target_amount' => 'decimal:2',
        'start_date' => 'date',
        'end_date' => 'date',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class, 'category_id', 'category_id');
    }

    public function operator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'operator_id', 'user_id');
    }

    public function donations(): HasMany
    {
        return $this->hasMany(Donation::class, 'campaign_id', 'campaign_id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'related_campaign_id', 'campaign_id')
            ->orderByDesc('created_at');
    }

    public function payoutTransactions(): HasMany
    {
        return $this->hasMany(PayoutTransaction::class, 'campaign_id', 'campaign_id');
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(CampaignStatusLog::class, 'campaign_id', 'campaign_id');
    }

    public function detail(): HasOne
    {
        return $this->hasOne(CampaignDetail::class, 'campaign_id', 'campaign_id');
    }

    public function budgetPlans(): HasMany
    {
        return $this->hasMany(CampaignBudgetPlan::class, 'campaign_id', 'campaign_id');
    }

    public function documents(): HasMany
    {
        return $this->hasMany(CampaignDocument::class, 'campaign_id', 'campaign_id');
    }

    public function getCollectedAmountAttribute(): float
    {
        if (array_key_exists('paid_donations_sum_amount', $this->attributes)) {
            return (float) ($this->attributes['paid_donations_sum_amount'] ?? 0);
        }

        return (float) $this->donations()->where('status', 'paid')->sum('amount');
    }
}
