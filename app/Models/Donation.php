<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Donation extends Model
{
    protected $table = 'donations';

    protected $primaryKey = 'donation_id';

    public const STATUS_PENDING = 'pending';
    public const STATUS_PAID = 'paid';
    public const STATUS_FAILED = 'failed';
    public const STATUS_CANCELLED = 'cancelled';
    public const STATUS_REFUNDED = 'refunded';

    protected $fillable = [
        'campaign_id',
        'donor_id',
        'donor_name',
        'donor_email',
        'amount',
        'donor_message',
        'is_anonymous',
        'status',
    ];

    protected $casts = [
        'amount' => 'decimal:2',
        'is_anonymous' => 'boolean',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    public function campaign(): BelongsTo
    {
        return $this->belongsTo(Campaign::class, 'campaign_id', 'campaign_id');
    }

    public function donor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'donor_id', 'user_id');
    }

    public function paymentTransactions(): HasMany
    {
        return $this->hasMany(PaymentTransaction::class, 'donation_id', 'donation_id');
    }

    public function latestPaymentTransaction(): HasOne
    {
        return $this->hasOne(PaymentTransaction::class, 'donation_id', 'donation_id')
            ->latestOfMany('payment_id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'related_donation_id', 'donation_id');
    }

    public function getTransactionCodeAttribute(): string
    {
        $payment = $this->relationLoaded('latestPaymentTransaction')
            ? $this->latestPaymentTransaction
            : $this->latestPaymentTransaction()->first();

        if ($payment && $payment->provider_transaction_id) {
            return $payment->provider_transaction_id;
        }

        $datePart = $this->created_at ? $this->created_at->format('Ymd') : now()->format('Ymd');

        return sprintf('#BNV-%s-%06d', $datePart, $this->donation_id);
    }
}
