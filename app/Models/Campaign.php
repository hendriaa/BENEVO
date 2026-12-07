<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Campaign extends Model
{
    public const STATUS_DRAFT = 'draft';
    public const STATUS_PENDING = 'pending';
    public const STATUS_ACTIVE = 'active';
    public const STATUS_COMPLETED = 'completed';
    public const STATUS_REJECTED = 'rejected';
    public const STATUS_CANCELLED = 'cancelled';

    public const STATUSES = [
        self::STATUS_DRAFT,
        self::STATUS_PENDING,
        self::STATUS_ACTIVE,
        self::STATUS_COMPLETED,
        self::STATUS_REJECTED,
        self::STATUS_CANCELLED,
    ];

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

    public function payoutTransactions(): HasMany
    {
        return $this->hasMany(PayoutTransaction::class, 'campaign_id', 'campaign_id');
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(CampaignStatusLog::class, 'campaign_id', 'campaign_id');
    }

    /**
     * Only paid donations count toward collected amount (consistent with Mobile API).
     */
    public function getCollectedAmountAttribute(): float
    {
        if (array_key_exists('paid_donations_sum_amount', $this->attributes)) {
            return (float) ($this->attributes['paid_donations_sum_amount'] ?? 0);
        }

        return (float) $this->donations()->where('status', Donation::STATUS_PAID)->sum('amount');
    }

    /**
     * Disbursed/reserved payouts (pending, processing, success) deducted from available balance.
     */
    public function getDisbursedOrReservedAmountAttribute(): float
    {
        if (array_key_exists('reserved_payouts_sum_amount', $this->attributes)) {
            return (float) ($this->attributes['reserved_payouts_sum_amount'] ?? 0);
        }

        return (float) $this->payoutTransactions()
            ->whereIn('status', [
                PayoutTransaction::STATUS_PENDING,
                PayoutTransaction::STATUS_PROCESSING,
                PayoutTransaction::STATUS_SUCCESS,
            ])
            ->sum('amount');
    }

    public function getAvailableBalanceAttribute(): float
    {
        return max(0.0, $this->collected_amount - $this->disbursed_or_reserved_amount);
    }
}
