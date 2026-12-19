<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CampaignStatusLog extends Model
{
    protected $table = 'campaign_status_logs';

    protected $primaryKey = 'log_id';

    public const CREATED_AT = 'changed_at';
    public const UPDATED_AT = null;

    protected $fillable = [
        'campaign_id',
        'changed_by',
        'old_status',
        'new_status',
        'reason',
        'changed_at',
    ];

    protected $casts = [
        'changed_at' => 'datetime',
    ];

    public function campaign(): BelongsTo
    {
        return $this->belongsTo(Campaign::class, 'campaign_id', 'campaign_id');
    }

    public function changedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'changed_by', 'user_id');
    }
}
