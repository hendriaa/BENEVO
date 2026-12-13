<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CampaignDetail extends Model
{
    protected $table = 'campaign_details';

    protected $primaryKey = 'detail_id';

    protected $fillable = [
        'campaign_id',
        'is_medical',
        'location',
        'beneficiary_name',
        'bank_name',
        'account_number',
        'account_holder_name',
        'patient_name',
        'patient_type',
        'hospital_name',
        'diagnosis',
    ];

    protected $casts = [
        'is_medical' => 'boolean',
    ];

    public function campaign(): BelongsTo
    {
        return $this->belongsTo(Campaign::class, 'campaign_id', 'campaign_id');
    }
}
