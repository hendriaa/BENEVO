<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CampaignBudgetPlan extends Model
{
    protected $table = 'campaign_budget_plans';

    protected $primaryKey = 'plan_id';

    public const UPDATED_AT = null;

    protected $fillable = [
        'campaign_id',
        'item_title',
        'amount',
    ];

    protected $casts = [
        'amount' => 'decimal:2',
        'created_at' => 'datetime',
    ];

    public function campaign(): BelongsTo
    {
        return $this->belongsTo(Campaign::class, 'campaign_id', 'campaign_id');
    }
}
