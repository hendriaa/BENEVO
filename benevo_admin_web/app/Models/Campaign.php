<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Campaign extends Model
{
    protected $table = 'campaigns';
    protected $primaryKey = 'campaign_id';

    protected $casts = [
        'start_date' => 'date',
        'end_date'   => 'date',
    ];

    // Penggalang = operator pemilik kampanye
    public function operator()
    {
        return $this->belongsTo(User::class, 'operator_id', 'user_id');
    }

    public function category()
    {
        return $this->belongsTo(Category::class, 'category_id', 'category_id');
    }

    public function donations()
    {
        return $this->hasMany(Donation::class, 'campaign_id', 'campaign_id');
    }
}
