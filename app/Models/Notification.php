<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Notification extends Model
{
    protected $table = 'notifications';

    protected $primaryKey = 'notification_id';

    public const UPDATED_AT = null;

    public const CATEGORY_RIWAYAT = 'riwayat';
    public const CATEGORY_KABAR = 'kabar';
    public const CATEGORY_STATUS = 'status';

    public const CATEGORIES = [
        self::CATEGORY_RIWAYAT,
        self::CATEGORY_KABAR,
        self::CATEGORY_STATUS,
    ];

    public const TABS = [
        'semua',
        self::CATEGORY_RIWAYAT,
        self::CATEGORY_KABAR,
        self::CATEGORY_STATUS,
    ];

    public const TYPE_DONATION_HISTORY = 'donation_history';
    public const TYPE_DONATION_REFUND = 'donation_refund';
    public const TYPE_CAMPAIGN_UPDATE = 'campaign_update';
    public const TYPE_CAMPAIGN_DISBURSEMENT = 'campaign_disbursement';
    public const TYPE_CAMPAIGN_STOPPED = 'campaign_stopped';
    public const TYPE_CAMPAIGN_COMPLETED = 'campaign_completed';
    public const TYPE_PAYMENT_SUCCESS = 'payment_success';
    public const TYPE_PAYMENT_PENDING = 'payment_pending';
    public const TYPE_PAYMENT_FAILED = 'payment_failed';
    public const TYPE_PAYMENT_EXPIRED = 'payment_expired';
    public const TYPE_PAYMENT_CANCELLED = 'payment_cancelled';
    public const TYPE_PAYMENT_REFUNDED = 'payment_refunded';

    public const TYPE_OPERATOR_CAMPAIGN_FROZEN = 'operator_campaign_frozen';
    public const TYPE_OPERATOR_CAMPAIGN_REPORTED = 'operator_campaign_reported';
    public const TYPE_OPERATOR_CAMPAIGN_APPROVED = 'operator_campaign_approved';
    public const TYPE_OPERATOR_CAMPAIGN_REJECTED = 'operator_campaign_rejected';
    public const TYPE_OPERATOR_PAYOUT_APPROVED = 'operator_payout_approved';
    public const TYPE_OPERATOR_PAYOUT_REJECTED = 'operator_payout_rejected';
    public const TYPE_OPERATOR_PAYOUT_PENDING = 'operator_payout_pending';

    public const RIWAYAT_TYPES = [
        self::TYPE_DONATION_HISTORY,
        self::TYPE_DONATION_REFUND,
        'riwayat',
    ];

    public const KABAR_TYPES = [
        self::TYPE_CAMPAIGN_UPDATE,
        self::TYPE_CAMPAIGN_DISBURSEMENT,
        self::TYPE_CAMPAIGN_STOPPED,
        self::TYPE_CAMPAIGN_COMPLETED,
        'kabar',
    ];

    public const STATUS_TYPES = [
        self::TYPE_PAYMENT_SUCCESS,
        self::TYPE_PAYMENT_PENDING,
        self::TYPE_PAYMENT_FAILED,
        self::TYPE_PAYMENT_EXPIRED,
        self::TYPE_PAYMENT_CANCELLED,
        self::TYPE_PAYMENT_REFUNDED,
        'status',
    ];

    protected $fillable = [
        'user_id',
        'related_campaign_id',
        'related_donation_id',
        'related_payout_id',
        'title',
        'message',
        'notification_type',
        'is_read',
        'created_at',
        'read_at',
    ];

    protected $casts = [
        'is_read' => 'boolean',
        'created_at' => 'datetime',
        'read_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }

    public function campaign(): BelongsTo
    {
        return $this->belongsTo(Campaign::class, 'related_campaign_id', 'campaign_id');
    }

    public function donation(): BelongsTo
    {
        return $this->belongsTo(Donation::class, 'related_donation_id', 'donation_id');
    }

    public function payout(): BelongsTo
    {
        return $this->belongsTo(PayoutTransaction::class, 'related_payout_id', 'payout_id');
    }

    public static function resolveCategoryFromType(?string $type): string
    {
        if (in_array($type, self::KABAR_TYPES, true)) {
            return self::CATEGORY_KABAR;
        }

        if (in_array($type, self::STATUS_TYPES, true)) {
            return self::CATEGORY_STATUS;
        }

        return self::CATEGORY_RIWAYAT;
    }

    public static function typesForCategory(string $category): array
    {
        return match ($category) {
            self::CATEGORY_RIWAYAT => self::RIWAYAT_TYPES,
            self::CATEGORY_KABAR => self::KABAR_TYPES,
            self::CATEGORY_STATUS => self::STATUS_TYPES,
            default => [],
        };
    }

    public function getCategoryAttribute(): string
    {
        return self::resolveCategoryFromType($this->notification_type);
    }

    public function scopeForUser(Builder $query, int $userId): Builder
    {
        return $query->where('user_id', $userId);
    }

    public function scopeByCategory(Builder $query, ?string $category): Builder
    {
        if (!$category || $category === 'semua') {
            return $query;
        }

        $types = self::typesForCategory($category);
        if (empty($types)) {
            return $query;
        }

        return $query->whereIn('notification_type', $types);
    }

    public function scopeUnread(Builder $query): Builder
    {
        return $query->where('is_read', false);
    }

    public function scopeRead(Builder $query): Builder
    {
        return $query->where('is_read', true);
    }

    public function markAsRead(): bool
    {
        if ($this->is_read && $this->read_at !== null) {
            return true;
        }

        $this->is_read = true;
        $this->read_at = $this->read_at ?? now();

        return $this->save();
    }

    public function markAsUnread(): bool
    {
        $this->is_read = false;
        $this->read_at = null;

        return $this->save();
    }
}
