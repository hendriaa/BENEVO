<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    // Nama tabel dan primary key kita tidak mengikuti kebiasaan Laravel
    protected $table = 'categories';
    protected $primaryKey = 'category_id';

    // Tabel categories tidak punya kolom updated_at
    public $timestamps = false;
}
