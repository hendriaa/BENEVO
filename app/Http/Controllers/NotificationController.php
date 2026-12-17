<?php

namespace App\Http\Controllers;

use App\Http\Requests\MarkAllNotificationsReadRequest;
use App\Http\Requests\NotificationIndexRequest;
use App\Http\Resources\NotificationResource;
use App\Models\Notification;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function __construct(
        private readonly NotificationService $notificationService
    ) {
    }

    public function index(NotificationIndexRequest $request): JsonResponse
    {
        $this->authorize('viewAny', Notification::class);

        $validated = $request->validated();
        $activeCategory = $validated['category'] ?? ($validated['tab'] ?? 'semua');

        $paginator = $this->notificationService->getUserNotifications($request->user(), $validated);
        $unreadSummary = $this->notificationService->getUnreadSummary($request->user());

        return response()->json([
            'message' => 'Daftar notifikasi berhasil diambil.',
            'active_category' => $activeCategory,
            'unread_count' => $unreadSummary['total'],
            'unread_by_category' => $unreadSummary['by_category'],
            'data' => NotificationResource::collection($paginator->items())->resolve($request),
            'pagination' => [
                'current_page' => $paginator->currentPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
                'last_page' => $paginator->lastPage(),
                'from' => $paginator->firstItem(),
                'to' => $paginator->lastItem(),
                'has_more_pages' => $paginator->hasMorePages(),
                'next_page_url' => $paginator->nextPageUrl(),
                'prev_page_url' => $paginator->previousPageUrl(),
            ],
        ]);
    }

    public function unreadCount(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Notification::class);

        $summary = $this->notificationService->getUnreadSummary($request->user());

        return response()->json([
            'message' => 'Jumlah notifikasi belum dibaca berhasil diambil.',
            'unread_count' => $summary['total'],
            'unread_by_category' => $summary['by_category'],
        ]);
    }

    public function show(Request $request, Notification $notification): JsonResponse
    {
        $this->authorize('view', $notification);

        if ($request->boolean('auto_read')) {
            $notification = $this->notificationService->markAsRead($notification);
        } else {
            $notification = $this->notificationService->loadNotificationRelations($notification);
        }

        $summary = $this->notificationService->getUnreadSummary($request->user());

        return response()->json([
            'message' => 'Detail notifikasi berhasil diambil.',
            'unread_count' => $summary['total'],
            'unread_by_category' => $summary['by_category'],
            'data' => (new NotificationResource($notification))->resolve($request),
        ]);
    }

    public function markAsRead(Request $request, Notification $notification): JsonResponse
    {
        $this->authorize('update', $notification);

        $notification = $this->notificationService->markAsRead($notification);
        $summary = $this->notificationService->getUnreadSummary($request->user());

        return response()->json([
            'message' => 'Notifikasi ditandai sudah dibaca.',
            'unread_count' => $summary['total'],
            'unread_by_category' => $summary['by_category'],
            'data' => (new NotificationResource($notification))->resolve($request),
        ]);
    }

    public function markAsUnread(Request $request, Notification $notification): JsonResponse
    {
        $this->authorize('update', $notification);

        $notification = $this->notificationService->markAsUnread($notification);
        $summary = $this->notificationService->getUnreadSummary($request->user());

        return response()->json([
            'message' => 'Notifikasi ditandai belum dibaca.',
            'unread_count' => $summary['total'],
            'unread_by_category' => $summary['by_category'],
            'data' => (new NotificationResource($notification))->resolve($request),
        ]);
    }

    public function markAllAsRead(MarkAllNotificationsReadRequest $request): JsonResponse
    {
        $this->authorize('viewAny', Notification::class);

        $category = $request->validated('category') ?? 'semua';
        $updatedCount = $this->notificationService->markAllAsRead($request->user(), $category);
        $summary = $this->notificationService->getUnreadSummary($request->user());

        return response()->json([
            'message' => 'Notifikasi berhasil ditandai sudah dibaca.',
            'category' => $category,
            'updated_count' => $updatedCount,
            'unread_count' => $summary['total'],
            'unread_by_category' => $summary['by_category'],
        ]);
    }
}
