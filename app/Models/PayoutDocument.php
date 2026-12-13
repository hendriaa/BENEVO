<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PayoutDocument extends Model
{
    protected $table = 'payout_documents';

    protected $primaryKey = 'document_id';

    public const UPDATED_AT = null;

    protected $fillable = [
        'payout_id',
        'file_name',
        'file_path',
        'file_type',
        'file_size_bytes',
    ];

    protected $casts = [
        'file_size_bytes' => 'integer',
        'created_at' => 'datetime',
    ];

    public function payout(): BelongsTo
    {
        return $this->belongsTo(PayoutTransaction::class, 'payout_id', 'payout_id');
    }
}
