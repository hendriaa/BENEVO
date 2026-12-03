<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CampaignReport extends Model
{
    protected $table = 'campaign_reports';
    protected $primaryKey = 'id';

    public const UPDATED_AT = null;

    protected $fillable = [
        'user_id',
        'campaign_id',
        'checked_by',
        'reason',
        'description',
        'status',
    ];

    protected $casts = [
        'created_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }

    public function campaign()
    {
        return $this->belongsTo(Campaign::class, 'campaign_id', 'campaign_id');
    }

    public function checker()
    {
        return $this->belongsTo(User::class, 'checked_by', 'user_id');
    }
}
