<?php

namespace App\Http\Controllers\Operator;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OperatorNotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = max(1, min((int) $request->query('per_page', 20), 50));

        $notifications = Notification::query()
            ->forUser($user->user_id)
            ->orderByDesc('created_at')
            ->orderByDesc('notification_id')
            ->paginate($perPage);

        $unreadCount = Notification::query()
            ->forUser($user->user_id)
            ->unread()
            ->count();

        $items = collect($notifications->items())->map(fn (Notification $n) => $this->formatNotification($n))->values();

        return response()->json([
            'message' => 'Daftar notifikasi operator berhasil diambil.',
            'unread_count' => $unreadCount,
            'data' => $items,
            'pagination' => [
                'current_page' => $notifications->currentPage(),
                'per_page' => $notifications->perPage(),
                'total' => $notifications->total(),
                'last_page' => $notifications->lastPage(),
            ],
        ]);
    }

    public function markAsRead(Request $request, Notification $notification): JsonResponse
    {
        if ((int) $notification->user_id !== (int) $request->user()->user_id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses ke notifikasi ini.',
            ], 403);
        }

        $notification->markAsRead();
        $unreadCount = Notification::query()
            ->forUser($request->user()->user_id)
            ->unread()
            ->count();

        return response()->json([
            'message' => 'Notifikasi ditandai sudah dibaca.',
            'unread_count' => $unreadCount,
            'data' => $this->formatNotification($notification->fresh()),
        ]);
    }

    public function markAllAsRead(Request $request): JsonResponse
    {
        $user = $request->user();

        $updatedCount = Notification::query()
            ->forUser($user->user_id)
            ->unread()
            ->update([
                'is_read' => true,
                'read_at' => now(),
            ]);

        return response()->json([
            'message' => 'Semua notifikasi ditandai sudah dibaca.',
            'updated_count' => $updatedCount,
            'unread_count' => 0,
        ]);
    }

    private function formatNotification(Notification $n): array
    {
        $targetType = $n->related_payout_id !== null
            ? 'payout'
            : ($n->related_campaign_id !== null ? 'campaign' : 'general');

        $createdAt = $n->created_at?->copy()->timezone('Asia/Jakarta');

        return [
            'notification_id' => $n->notification_id,
            'user_id' => $n->user_id,
            'title' => $n->title,
            'message' => $n->message,
            'notification_type' => $n->notification_type,
            'is_read' => (bool) $n->is_read,
            'read_at' => $n->read_at?->copy()->timezone('Asia/Jakarta')->toIso8601String(),
            'created_at' => $createdAt?->toIso8601String(),
            'time_ago' => $createdAt ? $createdAt->locale('id')->diffForHumans() : '-',
            'related_campaign_id' => $n->related_campaign_id,
            'related_payout_id' => $n->related_payout_id,
            'target_type' => $targetType,
        ];
    }
}
