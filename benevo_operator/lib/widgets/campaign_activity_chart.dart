import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/operator_dashboard_data.dart';

class CampaignActivityChart extends StatelessWidget {
  final List<DailyCampaignActivity> activities;

  const CampaignActivityChart({
    super.key,
    required this.activities,
  });

  static const List<String> _defaultDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  List<DailyCampaignActivity> get _normalizedActivities {
    if (activities.length == 7) {
      return activities;
    }

    final byDay = {for (final item in activities) item.day: item};
    return _defaultDays
        .map(
          (day) =>
              byDay[day] ??
              DailyCampaignActivity(day: day, terkumpul: 0, tersalurkan: 0),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _normalizedActivities;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Aktivitas Seluruh Kampanye',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryIndigo,
                  ),
                ),
              ),
              _LegendDot(
                color: AppColors.chartYellow,
                label: 'Terkumpul',
              ),
              const SizedBox(width: 10),
              _LegendDot(
                color: AppColors.chartPurple,
                label: 'Tersalurkan',
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 118,
            width: double.infinity,
            child: CustomPaint(
              painter: _ActivityBarChartPainter(items: items),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: items
                .map(
                  (item) => Expanded(
                    child: Text(
                      item.day,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7.5,
          height: 7.5,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ActivityBarChartPainter extends CustomPainter {
  final List<DailyCampaignActivity> items;

  _ActivityBarChartPainter({required this.items});

  @override
  void paint(Canvas canvas, Size size) {
    const int rowCount = 4;
    final int colCount = items.length;
    if (colCount == 0) return;

    final gridPaint = Paint()
      ..color = AppColors.chartGrid
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Horizontal grid lines (5 lines -> 4 rows)
    for (int i = 0; i <= rowCount; i++) {
      final y = (size.height / rowCount) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Vertical grid lines (colCount + 1 lines)
    final colWidth = size.width / colCount;
    for (int i = 0; i <= colCount; i++) {
      final x = colWidth * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    double maxValue = 0;
    for (final item in items) {
      maxValue = math.max(maxValue, math.max(item.terkumpul, item.tersalurkan));
    }

    if (maxValue <= 0) {
      return;
    }

    final purplePaint = Paint()
      ..color = AppColors.chartPurple
      ..style = PaintingStyle.fill;

    final yellowPaint = Paint()
      ..color = AppColors.chartYellow
      ..style = PaintingStyle.fill;

    final maxBarHeight = size.height - 8;

    for (int i = 0; i < colCount; i++) {
      final item = items[i];
      final cellLeft = colWidth * i;
      final barWidth = math.min(13.0, colWidth * 0.34);
      final gap = math.min(3.0, colWidth * 0.06);
      final groupWidth = (barWidth * 2) + gap;
      final groupStart = cellLeft + (colWidth - groupWidth) / 2;

      final purpleHeight = (item.tersalurkan / maxValue) * maxBarHeight;
      final yellowHeight = (item.terkumpul / maxValue) * maxBarHeight;

      if (purpleHeight > 0) {
        final leftRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            groupStart,
            size.height - purpleHeight,
            barWidth,
            purpleHeight,
          ),
          topLeft: const Radius.circular(1.5),
          topRight: const Radius.circular(1.5),
        );
        canvas.drawRRect(leftRect, purplePaint);
      }

      if (yellowHeight > 0) {
        final rightRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            groupStart + barWidth + gap,
            size.height - yellowHeight,
            barWidth,
            yellowHeight,
          ),
          topLeft: const Radius.circular(1.5),
          topRight: const Radius.circular(1.5),
        );
        canvas.drawRRect(rightRect, yellowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityBarChartPainter oldDelegate) {
    return oldDelegate.items != items;
  }
}
