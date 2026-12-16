<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens;

    protected $table = 'users';

    protected $primaryKey = 'user_id';

    public $incrementing = true;

    protected $keyType = 'int';

    protected $fillable = [
        'name',
        'email',
        'phone',
        'nik',
        'gender',
        'birth_place',
        'birth_date',
        'avatar',
        'password_hash',
        'role',
        'is_active',
    ];

    protected $hidden = [
        'password_hash',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function getAuthPassword()
    {
        return $this->password_hash;
    }

    public function getRememberTokenName()
    {
        return '';
    }

    public function notifications()
    {
        return $this->hasMany(Notification::class, 'user_id', 'user_id');
    }

    public function donations()
    {
        return $this->hasMany(Donation::class, 'donor_id', 'user_id');
    }

    public function campaigns()
    {
        return $this->hasMany(Campaign::class, 'operator_id', 'user_id');
    }

    public function celenganWallet()
    {
        return $this->hasOne(CelenganWallet::class, 'user_id', 'user_id');
    }
}