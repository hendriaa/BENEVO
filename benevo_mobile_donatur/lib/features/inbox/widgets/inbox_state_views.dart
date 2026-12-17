import 'package:flutter/material.dart';

class InboxTabStateWrapper extends StatelessWidget {
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMorePages;
  final String? errorMessage;
  final bool isEmpty;
  final String emptyMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;
  final Future<void> Function()? onRefresh;
  final Widget child;

  const InboxTabStateWrapper({
    super.key,
    required this.isLoading,
    this.isLoadingMore = false,
    this.hasMorePages = false,
    this.errorMessage,
    required this.isEmpty,
    this.emptyMessage = 'Belum ada notifikasi pada kategori ini.',
    this.onRetry,
    this.onLoadMore,
    this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF53388A),
          strokeWidth: 2.8,
        ),
      );
    }

    if (errorMessage != null && isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 44,
                color: Color(0xFF9C94AD),
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF5B5569),
                  height: 1.4,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF53388A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (isEmpty) {
      final content = ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          const SizedBox(height: 120),
          const Icon(
            Icons.notifications_none_rounded,
            size: 48,
            color: Color(0xFFB4ABC7),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF7A738C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );

      return onRefresh != null
          ? RefreshIndicator(
              color: const Color(0xFF53388A),
              onRefresh: onRefresh!,
              child: content,
            )
          : content;
    }

    return onRefresh != null
        ? RefreshIndicator(
            color: const Color(0xFF53388A),
            onRefresh: onRefresh!,
            child: child,
          )
        : child;
  }
}

class InboxLoadMoreFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasMorePages;
  final VoidCallback? onLoadMore;

  const InboxLoadMoreFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMorePages,
    this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasMorePages && !isLoadingMore) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Center(
        child: isLoadingMore
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFF53388A),
                ),
              )
            : OutlinedButton(
                onPressed: onLoadMore,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF53388A),
                  side: const BorderSide(color: Color(0xFFD9CEE8)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Muat lebih banyak',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
      ),
    );
  }
}
