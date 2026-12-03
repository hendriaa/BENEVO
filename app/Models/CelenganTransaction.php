<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CelenganTransaction extends Model
{
    protected $table = 'celengan_transactions';

    protected $primaryKey = 'id';

    public const UPDATED_AT = null;

    protected $fillable = [
        'wallet_id',
        'donation_id',
        'type',
        'amount',
        'description',
    ];

    protected $casts = [
        'amount' => 'decimal:2',
        'created_at' => 'datetime',
    ];

    public function wallet(): BelongsTo
    {
        return $this->belongsTo(CelenganWallet::class, 'wallet_id', 'id');
    }

    public function donation(): BelongsTo
    {
        return $this->belongsTo(Donation::class, 'donation_id', 'donation_id');
    }
}
