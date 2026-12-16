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
    // GET /api/campaigns?kategori=4&cari=gempa&urutkan=mendesak|sesuai|terbaru&limit=10&page=1
    public function index(Request $request)
    {
        // Hanya donasi yang berhasil dibayar yang dihitung
        $paid = fn ($q) => $q->where('status', 'paid');

        $query = Campaign::query()
            ->with([
                'operator:user_id,name',
                'category:category_id,category_name',
            ])
            ->withSum(['donations as dana_terkumpul' => $paid], 'amount')
            ->withCount(['donations as jumlah_donatur' => $paid])
            ->where('status', 'active')
            ->where(function ($q) {
                $q->whereNull('end_date')
                  ->orWhere('end_date', '>=', today()->toDateString());
            });

        if ($request->filled('kategori')) {
            $query->where('category_id', $request->kategori);
        }

        if ($request->filled('cari')) {
            $query->where('title', 'like', '%' . $request->cari . '%');
        }

        // Urutan dipilih dari daftar tetap, tidak dari teks bebas user
        switch ($request->input('urutkan', 'terbaru')) {
            case 'mendesak':   // sisa waktu paling sedikit
                $query->orderByRaw('end_date IS NULL')->orderBy('end_date');
                break;
            case 'sesuai':     // paling banyak donatur
                $query->orderByDesc('jumlah_donatur');
                break;
            default:           // terbaru
                $query->orderByDesc('created_at');
        }

        $limit = max(1, min((int) $request->input('limit', 10), 50));
        $page  = $query->paginate($limit);

        $data = collect($page->items())->map(function ($c) {
            $terkumpul = (int) ($c->dana_terkumpul ?? 0);
            $target    = (int) $c->target_amount;

            return [
                'campaign_id'     => $c->campaign_id,
                'title'           => $c->title,
                'cover_image_url' => $c->cover_image_url,
                'category_id'     => $c->category_id,
                'category_name'   => $c->category->category_name ?? null,
                'penggalang'      => $c->operator->name ?? null,
                'target_amount'   => $target,
                'dana_terkumpul'  => $terkumpul,
                'persentase'      => $target > 0 ? min(100, (int) round($terkumpul / $target * 100)) : 0,
                'jumlah_donatur'  => (int) $c->jumlah_donatur,
                'sisa_hari'       => $c->end_date
                    ? max(0, (int) today()->diffInDays($c->end_date, false))
                    : null,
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

