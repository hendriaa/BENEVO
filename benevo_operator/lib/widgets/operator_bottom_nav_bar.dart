import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class OperatorBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const OperatorBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<OperatorBottomNavBar> createState() => _OperatorBottomNavBarState();
}

class _OperatorBottomNavBarState extends State<OperatorBottomNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animPosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _animPosition = Tween<double>(
      begin: widget.currentIndex.toDouble(),
      end: widget.currentIndex.toDouble(),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void didUpdateWidget(covariant OperatorBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final from = _animPosition.value;
      final to = widget.currentIndex.toDouble();
      _controller.reset();
      _animPosition = Tween<double>(begin: from, end: to).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
      );
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    const double barHeight = 56.0;
    const double barTop = 18.0;
    const double totalHeight = barHeight + barTop;
    const double activeCircleSize = 48.0;
    const double activeBorderWidth = 4.5;
    const double activeCenterY = 28.5;

    return Container(
      color: Colors.transparent,
      height: totalHeight + bottomPadding,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _animPosition,
            builder: (context, _) {
              return CustomPaint(
                size: Size(
                  MediaQuery.of(context).size.width,
                  totalHeight + bottomPadding,
                ),
                painter: _OperatorNavBarPainter(
                  itemCount: 4,
                  currentPosition: _animPosition.value,
                  barTop: barTop,
                  domeHalfWidth: 34.0,
                  shadowColor: const Color(0x224A359F),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _animPosition,
            builder: (context, _) {
              final screenWidth = MediaQuery.of(context).size.width;
              final itemWidth = screenWidth / 4;
              final activeCenterX =
                  (itemWidth * _animPosition.value) + (itemWidth / 2);

              return Positioned(
                left: activeCenterX - (activeCircleSize / 2),
                top: activeCenterY - (activeCircleSize / 2),
                child: IgnorePointer(
                  child: Container(
                    width: activeCircleSize,
                    height: activeCircleSize,
                    decoration: BoxDecoration(
                      color: AppColors.navActiveCircle,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: activeBorderWidth,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryIndigo.withValues(alpha: 0.18),
                          blurRadius: 10.0,
                          offset: const Offset(0, 2.0),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: totalHeight,
            child: Row(
              children: [
                _buildTabItem(
                  index: 0,
                  icon: const _OperatorHomeIcon(color: AppColors.primary),
                ),
                _buildTabItem(
                  index: 1,
                  icon: const _OperatorBoardIcon(color: AppColors.primary),
                ),
                _buildTabItem(
                  index: 2,
                  icon: const _OperatorBagIcon(color: AppColors.primary),
                ),
                _buildTabItem(
                  index: 3,
                  icon: const _OperatorExpenseDocIcon(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required Widget icon,
  }) {
    final isSelected = widget.currentIndex == index;
    // Active icon centered at y=28.5 (24px icon -> top=16.5)
    // Inactive icon centered in white bar y=46 (24px icon -> top=34.0)
    final double iconTop = isSelected ? 16.5 : 34.0;

    return Expanded(
      child: GestureDetector(
        key: ValueKey('operator_nav_tab_$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(top: iconTop),
          alignment: Alignment.topCenter,
          child: icon,
        ),
      ),
    );
  }
}

class _OperatorNavBarPainter extends CustomPainter {
  final int itemCount;
  final double currentPosition;
  final double barTop;
  final double domeHalfWidth;
  final Color shadowColor;

  _OperatorNavBarPainter({
    required this.itemCount,
    required this.currentPosition,
    required this.barTop,
    required this.domeHalfWidth,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final itemWidth = size.width / itemCount;
    final activeX = (itemWidth * currentPosition) + (itemWidth / 2);

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, barTop);

    final leftDome = (activeX - domeHalfWidth).clamp(0.0, size.width);
    final rightDome = (activeX + domeHalfWidth).clamp(0.0, size.width);
    const double peakY = 0.0;

    path.lineTo(leftDome, barTop);
    path.cubicTo(
      activeX - (domeHalfWidth * 0.56),
      barTop,
      activeX - (domeHalfWidth * 0.45),
      peakY,
      activeX,
      peakY,
    );
    path.cubicTo(
      activeX + (domeHalfWidth * 0.45),
      peakY,
      activeX + (domeHalfWidth * 0.56),
      barTop,
      rightDome,
      barTop,
    );
    path.lineTo(size.width, barTop);
    path.lineTo(size.width, size.height);
    path.close();

    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);
    canvas.drawPath(path.shift(const Offset(0, -2.5)), shadowPaint);

    final fillPaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _OperatorNavBarPainter oldDelegate) {
    return oldDelegate.currentPosition != currentPosition ||
        oldDelegate.shadowColor != shadowColor;
  }
}

class _OperatorHomeIcon extends StatelessWidget {
  final Color color;

  const _OperatorHomeIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(24, 24),
      painter: _OperatorHomePainter(color: color),
    );
  }
}

class _OperatorHomePainter extends CustomPainter {
  final Color color;

  _OperatorHomePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final roofPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final roofPath = Path()
      ..moveTo(w * 0.09, h * 0.46)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.91, h * 0.46);
    canvas.drawPath(roofPath, roofPaint);

    final chimneyPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.69, h * 0.14, w * 0.10, h * 0.19),
          const Radius.circular(1.2),
        ),
      );
    canvas.drawPath(chimneyPath, fillPaint);

    final bodyPath = Path()
      ..moveTo(w * 0.50, h * 0.25)
      ..lineTo(w * 0.80, h * 0.47)
      ..lineTo(w * 0.80, h * 0.85)
      ..lineTo(w * 0.20, h * 0.85)
      ..lineTo(w * 0.20, h * 0.47)
      ..close();

    final heartPath = Path();
    final cx = w * 0.50;
    final cy = h * 0.64;
    final hw = w * 0.33;
    final hh = h * 0.30;
    final top = cy - (hh / 2);
    final bottom = cy + (hh / 2);

    heartPath.moveTo(cx, top + hh * 0.26);
    heartPath.cubicTo(
      cx - hw * 0.08,
      top,
      cx - hw * 0.52,
      top,
      cx - hw * 0.52,
      top + hh * 0.38,
    );
    heartPath.cubicTo(
      cx - hw * 0.52,
      top + hh * 0.66,
      cx - hw * 0.16,
      top + hh * 0.80,
      cx,
      bottom,
    );
    heartPath.cubicTo(
      cx + hw * 0.16,
      top + hh * 0.80,
      cx + hw * 0.52,
      top + hh * 0.66,
      cx + hw * 0.52,
      top + hh * 0.38,
    );
    heartPath.cubicTo(
      cx + hw * 0.52,
      top,
      cx + hw * 0.08,
      top,
      cx,
      top + hh * 0.26,
    );
    heartPath.close();

    final combined = Path.combine(PathOperation.difference, bodyPath, heartPath);
    canvas.drawPath(combined, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _OperatorHomePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _OperatorBoardIcon extends StatelessWidget {
  final Color color;

  const _OperatorBoardIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(24, 24),
      painter: _OperatorBoardPainter(color: color),
    );
  }
}

class _OperatorBoardPainter extends CustomPainter {
  final Color color;

  _OperatorBoardPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outer = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.12, h * 0.12, w * 0.76, h * 0.76),
          Radius.circular(w * 0.22),
        ),
      );

    final leftColumn = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.27, h * 0.27, w * 0.18, h * 0.46),
          Radius.circular(w * 0.06),
        ),
      );

    final rightColumn = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.55, h * 0.27, w * 0.18, h * 0.28),
          Radius.circular(w * 0.06),
        ),
      );

    var result = Path.combine(PathOperation.difference, outer, leftColumn);
    result = Path.combine(PathOperation.difference, result, rightColumn);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(result, paint);
  }

  @override
  bool shouldRepaint(covariant _OperatorBoardPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _OperatorBagIcon extends StatelessWidget {
  final Color color;

  const _OperatorBagIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(24, 24),
      painter: _OperatorBagPainter(color: color),
    );
  }
}

class _OperatorBagPainter extends CustomPainter {
  final Color color;

  _OperatorBagPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Bag front body
    final bagBody = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(w * 0.20, h * 0.18, w * 0.52, h * 0.68),
          topLeft: Radius.circular(w * 0.08),
          topRight: Radius.circular(w * 0.08),
          bottomLeft: Radius.circular(w * 0.08),
          bottomRight: Radius.circular(w * 0.04),
        ),
      );

    // Top small notches (two tiny ears at top of bag)
    final leftEar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.30, h * 0.12, w * 0.09, h * 0.09),
          Radius.circular(w * 0.04),
        ),
      );
    final rightEar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.53, h * 0.12, w * 0.09, h * 0.09),
          Radius.circular(w * 0.04),
        ),
      );

    // Subtle right side fold gusset
    final gusset = Path()
      ..moveTo(w * 0.72, h * 0.26)
      ..lineTo(w * 0.81, h * 0.84)
      ..lineTo(w * 0.72, h * 0.86)
      ..close();

    var combined = Path.combine(PathOperation.union, bagBody, leftEar);
    combined = Path.combine(PathOperation.union, combined, rightEar);

    // White smile/handle cutout near top center
    canvas.saveLayer(Rect.fromLTWH(0, 0, w, h), Paint());
    canvas.drawPath(combined, fillPaint);

    final gussetPaint = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(gusset, gussetPaint);

    final cutoutPaint = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final handleArc = Path()
      ..moveTo(w * 0.36, h * 0.30)
      ..quadraticBezierTo(w * 0.46, h * 0.40, w * 0.56, h * 0.30);
    canvas.drawPath(handleArc, cutoutPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OperatorBagPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _OperatorExpenseDocIcon extends StatelessWidget {
  final Color color;

  const _OperatorExpenseDocIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(24, 24),
      painter: _OperatorExpenseDocPainter(color: color),
    );
  }
}

class _OperatorExpenseDocPainter extends CustomPainter {
  final Color color;

  _OperatorExpenseDocPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Document silhouette with folded corner top-right
    final docPath = Path()
      ..moveTo(w * 0.16, h * 0.14)
      ..lineTo(w * 0.52, h * 0.14)
      ..lineTo(w * 0.69, h * 0.31)
      ..lineTo(w * 0.69, h * 0.84)
      ..lineTo(w * 0.16, h * 0.84)
      ..close();

    canvas.saveLayer(Rect.fromLTWH(0, 0, w, h), Paint());
    canvas.drawPath(docPath, fillPaint);

    final clearStroke = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Folded corner inner crease
    final foldCrease = Path()
      ..moveTo(w * 0.51, h * 0.14)
      ..lineTo(w * 0.51, h * 0.32)
      ..lineTo(w * 0.69, h * 0.32);
    canvas.drawPath(foldCrease, clearStroke);

    // Three horizontal text lines on document
    final lines = Path()
      ..moveTo(w * 0.27, h * 0.44)
      ..lineTo(w * 0.57, h * 0.44)
      ..moveTo(w * 0.27, h * 0.57)
      ..lineTo(w * 0.50, h * 0.57)
      ..moveTo(w * 0.27, h * 0.70)
      ..lineTo(w * 0.44, h * 0.70);
    canvas.drawPath(lines, clearStroke);

    // Clear diagonal gap where pencil overlaps bottom-right of document
    final pencilGap = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.22
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawLine(
      Offset(w * 0.52, h * 0.84),
      Offset(w * 0.84, h * 0.52),
      pencilGap,
    );

    canvas.restore();

    // Diagonal pencil in bottom-right
    final pencilBody = Path()
      ..moveTo(w * 0.56, h * 0.74)
      ..lineTo(w * 0.77, h * 0.53)
      ..lineTo(w * 0.86, h * 0.62)
      ..lineTo(w * 0.65, h * 0.83)
      ..close();
    canvas.drawPath(pencilBody, fillPaint);

    final pencilTip = Path()
      ..moveTo(w * 0.55, h * 0.75)
      ..lineTo(w * 0.64, h * 0.84)
      ..lineTo(w * 0.50, h * 0.88)
      ..close();
    canvas.drawPath(pencilTip, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _OperatorExpenseDocPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
