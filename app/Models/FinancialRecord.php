<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FinancialRecord extends Model
{
    public const TYPE_INCOME = 'income';
    public const TYPE_EXPENSE = 'expense';

    protected $table = 'financial_records';

    protected $primaryKey = 'record_id';

    public const UPDATED_AT = null;

    protected $fillable = [
        'payment_id',
        'payout_id',
        'transaction_type',
        'amount',
        'description',
        'transaction_date',
    ];

    protected $casts = [
        'amount' => 'decimal:2',
        'transaction_date' => 'datetime',
        'created_at' => 'datetime',
    ];

    public function paymentTransaction(): BelongsTo
    {
        return $this->belongsTo(PaymentTransaction::class, 'payment_id', 'payment_id');
    }

    public function payoutTransaction(): BelongsTo
    {
        return $this->belongsTo(PayoutTransaction::class, 'payout_id', 'payout_id');
    }
}
