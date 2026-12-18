<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CampaignShareLink extends Model
{
    protected $table = 'campaign_share_links';

    protected $primaryKey = 'id';

    protected $fillable = [
        'campaign_id',
        'share_code',
        'click_count',
        'created_by',
    ];

    protected $casts = [
        'campaign_id' => 'integer',
        'click_count' => 'integer',
        'created_by' => 'integer',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    public function campaign(): BelongsTo
    {
        return $this->belongsTo(Campaign::class, 'campaign_id', 'campaign_id');
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by', 'user_id');
    }
}
