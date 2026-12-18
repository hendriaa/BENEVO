<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Campaign;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class CampaignController extends Controller
{
        // GET /api/campaigns/{id} -> halaman detail kampanye
    public function show($id)
    {
        $paid = fn ($q) => $q->where('status', 'paid');

        $c = Campaign::with([
                'operator:user_id,name',
                'category:category_id,category_name',
            ])
            ->withSum(['donations as dana_terkumpul' => $paid], 'amount')
            ->withCount(['donations as jumlah_donatur' => $paid])
            ->whereIn('status', ['active', 'completed'])
            ->find($id);

        if (!$c) {
            return response()->json(['message' => 'Kampanye tidak ditemukan'], 404);
        }

        $terkumpul = (int) ($c->dana_terkumpul ?? 0);
        $target    = (int) $c->target_amount;

                // Pencairan yang sudah berhasil dibayarkan
        $jumlahPencairan = DB::table('payout_transactions')
            ->where('campaign_id', $c->campaign_id)
            ->where('status', 'success')
            ->count();

        return response()->json([
            'data' => [
                'campaign_id'      => $c->campaign_id,
                'title'            => $c->title,
                'description'      => $c->description,
                'cover_image_url'  => $c->cover_image_url,
                'status'           => $c->status,
                'category'         => [
                    'category_id'   => $c->category_id,
                    'category_name' => $c->category->category_name ?? null,
                ],
                'penggalang'       => $c->operator->name ?? null,
                'target_amount'    => $target,
                'dana_terkumpul'   => $terkumpul,
                'persentase'       => $target > 0 ? min(100, (int) round($terkumpul / $target * 100)) : 0,
                'jumlah_donatur'   => (int) $c->jumlah_donatur,
                'jumlah_pencairan' => $jumlahPencairan,
                'start_date'       => $c->start_date->format('Y-m-d'),
                'end_date'         => $c->end_date?->format('Y-m-d'),
                'sisa_hari'        => $c->end_date
                    ? max(0, (int) today()->diffInDays($c->end_date, false))
                    : null,
            ],
        ]);
    }
    // GET /api/campaigns?kategori=4&cari=gempa&urutkan=terbaru|terlama|jumlah_donasi|mendesak|sesuai&status=active&kondisi=berjalan&penggalang=benevo,yayasan&limit=10&page=1
    public function index(Request $request)
    {
        // Hanya donasi yang berhasil dibayar yang dihitung
        $paid = fn ($q) => $q->where('status', 'paid');

        $query = Campaign::query()
            ->with([
                'operator:user_id,name,role',
                'category:category_id,category_name',
            ])
            ->withSum(['donations as dana_terkumpul' => $paid], 'amount')
            ->withCount(['donations as jumlah_donatur' => $paid]);

        // Filter berdasarkan status atau kondisi
        $statusParam = strtolower(trim((string) $request->input('status', 'active')));
        $kondisiParam = strtolower(trim((string) $request->input('kondisi', '')));

        if ($statusParam === 'all' || $statusParam === 'semua') {
            $query->whereIn('status', ['active', 'completed', 'cancelled']);
        } elseif ($statusParam === 'selesai' || $statusParam === 'completed') {
            $query->where('status', 'completed');
        } elseif ($statusParam === 'dibatalkan' || $statusParam === 'cancelled') {
            $query->where('status', 'cancelled');
        } elseif (in_array($statusParam, ['active', 'completed', 'cancelled', 'frozen'], true)) {
            $query->where('status', $statusParam);
            if ($statusParam === 'active' && $kondisiParam === '') {
                $query->where(function ($q) {
                    $q->whereNull('end_date')
                      ->orWhere('end_date', '>=', today()->toDateString());
                });
            }
        } else {
            $query->where('status', 'active');
        }

        if ($kondisiParam !== '') {
            switch ($kondisiParam) {
                case 'mendesak':
                case 'urgent':
                    $query->where('status', 'active')
                        ->whereNotNull('end_date')
                        ->where('end_date', '>=', today()->toDateString())
                        ->where('end_date', '<=', today()->addDays(14)->toDateString());
                    break;
                case 'berjalan':
                case 'aktif':
                    $query->where('status', 'active')
                        ->where(function ($q) {
                            $q->whereNull('end_date')
                              ->orWhere('end_date', '>=', today()->toDateString());
                        });
                    break;
                case 'selesai':
                case 'tercapai':
                    $query->where('status', 'completed');
                    break;
            }
        }

        // Filter berdasarkan kategori (ID atau nama kategori)
        if ($request->filled('kategori')) {
            $kategori = trim((string) $request->input('kategori'));
            if (ctype_digit($kategori)) {
                $query->where('category_id', (int) $kategori);
            } else {
                $query->whereHas('category', function ($q) use ($kategori) {
                    $q->where('category_name', 'like', '%' . $kategori . '%');
                });
            }
        }

        // Filter berdasarkan jenis penggalang (benevo/admin, yayasan/operator, publik/donatur)
        if ($request->filled('penggalang')) {
            $roles = [];
            foreach (explode(',', strtolower((string) $request->input('penggalang'))) as $part) {
                $part = trim($part);
                if ($part === 'benevo' || $part === 'admin') {
                    $roles[] = 'admin';
                } elseif ($part === 'yayasan' || $part === 'operator') {
                    $roles[] = 'operator';
                } elseif ($part === 'publik' || $part === 'donatur') {
                    $roles[] = 'donatur';
                }
            }
            $roles = array_values(array_unique($roles));
            if (!empty($roles)) {
                $query->whereHas('operator', function ($q) use ($roles) {
                    $q->whereIn('role', $roles);
                });
            }
        }

        // Pencarian berdasarkan nama kampanye, deskripsi, kategori, atau penggalang
        if ($request->filled('cari')) {
            $keyword = trim((string) $request->input('cari'));
            $query->where(function ($q) use ($keyword) {
                $q->where('title', 'like', '%' . $keyword . '%')
                  ->orWhere('description', 'like', '%' . $keyword . '%')
                  ->orWhereHas('category', function ($cq) use ($keyword) {
                      $cq->where('category_name', 'like', '%' . $keyword . '%');
                  })
                  ->orWhereHas('operator', function ($oq) use ($keyword) {
                      $oq->where('name', 'like', '%' . $keyword . '%');
                  });
            });
        }

        // Pengurutan kampanye
        switch (strtolower(trim((string) $request->input('urutkan', 'terbaru')))) {
            case 'mendesak':   // sisa waktu paling sedikit
                $query->orderByRaw('end_date IS NULL')->orderBy('end_date');
                break;
            case 'sesuai':     // paling banyak donatur
            case 'jumlah_donatur':
                $query->orderByDesc('jumlah_donatur')->orderByDesc('dana_terkumpul');
                break;
            case 'jumlah_donasi':
            case 'donasi_terbanyak':
            case 'terbanyak':
                $query->orderByDesc('dana_terkumpul')->orderByDesc('jumlah_donatur');
                break;
            case 'terlama':
                $query->orderBy('created_at')->orderBy('campaign_id');
                break;
            default:           // terbaru
                $query->orderByDesc('created_at')->orderByDesc('campaign_id');
        }

        $limit = max(1, min((int) $request->input('limit', 10), 50));
        $page  = $query->paginate($limit);

        $data = collect($page->items())->map(function ($c) {
            $terkumpul = (int) ($c->dana_terkumpul ?? 0);
            $target    = (int) $c->target_amount;

            return [
                'campaign_id'     => $c->campaign_id,
                'title'           => $c->title,
                'status'          => $c->status,
                'cover_image_url' => $c->cover_image_url,
                'category_id'     => $c->category_id,
                'category_name'   => $c->category->category_name ?? null,
                'penggalang'      => $c->operator->name ?? null,
                'operator_role'   => $c->operator->role ?? null,
                'target_amount'   => $target,
                'dana_terkumpul'  => $terkumpul,
                'persentase'      => $target > 0 ? min(100, (int) round($terkumpul / $target * 100)) : 0,
                'jumlah_donatur'  => (int) $c->jumlah_donatur,
                'sisa_hari'       => $c->end_date
                    ? max(0, (int) today()->diffInDays($c->end_date, false))
                    : null,
                'created_at'      => $c->created_at?->toIso8601String(),
            ];
        });

        return response()->json([
            'data' => $data,
            'meta' => [
                'page'      => $page->currentPage(),
                'last_page' => $page->lastPage(),
                'total'     => $page->total(),
            ],
        ]);
    }
        // GET /api/campaigns/{id}/penggunaan-dana -> daftar pencairan yang sudah dibayarkan
    public function penggunaanDana($id)
    {
        $exists = Campaign::whereIn('status', ['active', 'completed'])
            ->where('campaign_id', $id)
            ->exists();

        if (!$exists) {
            return response()->json(['message' => 'Kampanye tidak ditemukan'], 404);
        }

        $rows = DB::table('payout_transactions')
            ->where('campaign_id', $id)
            ->where('status', 'success')
            ->orderByDesc('paid_at')
            ->get(['payout_id', 'recipient_name', 'amount', 'description', 'paid_at']);

        $data = $rows->map(fn ($r) => [
            'payout_id'      => $r->payout_id,
            'recipient_name' => $r->recipient_name,
            'amount'         => (int) $r->amount,
            'description'    => $r->description,
            'paid_at'        => $r->paid_at,
        ]);

        return response()->json(['data' => $data]);
    }
}

