import 'dart:math' as math;
import 'package:flutter/widgets.dart';

import '../theme/neo_theme_extension.dart';
import 'neo_icon_key.dart';

/// Custom 2px rounded-stroke NeoBut vector icon (`docs/design.md` §6).
///
/// Drawn 100% via [CustomPainter] on a `24x24` grid with zero external icon
/// font dependency.
class NeoIcon extends StatelessWidget {
  final NeoIconKey icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  const NeoIcon({
    super.key,
    required this.icon,
    this.size = 22.0,
    this.color,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? context.neoTheme.inkPrimary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NeoIconPainter(
          icon: icon,
          color: resolvedColor,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _NeoIconPainter extends CustomPainter {
  final NeoIconKey icon;
  final Color color;
  final double strokeWidth;

  const _NeoIconPainter({
    required this.icon,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    final scale = math.min(scaleX, scaleY);

    canvas.save();
    canvas.scale(scale, scale);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth / scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (icon) {
      case NeoIconKey.makan:
        // Rice bowl + chopsticks
        final bowl = Path()
          ..moveTo(4, 12)
          ..lineTo(20, 12)
          ..arcToPoint(const Offset(4, 12), radius: const Radius.circular(8), clockwise: true);
        canvas.drawPath(bowl, paint);
        canvas.drawLine(const Offset(9, 20), const Offset(15, 20), paint);
        canvas.drawLine(const Offset(7, 8), const Offset(18, 4), paint);
        canvas.drawLine(const Offset(9, 9.5), const Offset(19, 7), paint);

      case NeoIconKey.jajan:
        // Coffee cup + handle + steam
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(5, 9, 11, 10),
            bottomLeft: const Radius.circular(4),
            bottomRight: const Radius.circular(4),
          ),
          paint,
        );
        final handle = Path()
          ..moveTo(16, 11)
          ..arcToPoint(const Offset(16, 16), radius: const Radius.circular(2.5));
        canvas.drawPath(handle, paint);
        canvas.drawLine(const Offset(8, 5), const Offset(8, 6.5), paint);
        canvas.drawLine(const Offset(12, 4), const Offset(12, 6.5), paint);

      case NeoIconKey.bensin:
        // Fuel pump + hose
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(5, 5, 10, 15), const Radius.circular(2)),
          paint,
        );
        canvas.drawRect(const Rect.fromLTWH(7.5, 7.5, 5, 4), paint);
        final hose = Path()
          ..moveTo(15, 10)
          ..lineTo(18, 12)
          ..lineTo(18, 17)
          ..arcToPoint(const Offset(20, 17), radius: const Radius.circular(1), clockwise: false)
          ..lineTo(20, 9)
          ..lineTo(17, 6);
        canvas.drawPath(hose, paint);

      case NeoIconKey.selfReward:
        // Gift box + ribbon bow
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(4, 9, 16, 4), const Radius.circular(1.5)),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(5.5, 13, 13, 7), const Radius.circular(1.5)),
          paint,
        );
        canvas.drawLine(const Offset(12, 9), const Offset(12, 20), paint);
        canvas.drawOval(const Rect.fromLTWH(7.5, 5, 4.5, 4), paint);
        canvas.drawOval(const Rect.fromLTWH(12, 5, 4.5, 4), paint);

      case NeoIconKey.tabungan:
        // Coin / safe box with slot
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(4, 6, 16, 13), const Radius.circular(3)),
          paint,
        );
        canvas.drawCircle(const Offset(12, 12.5), 3, paint);
        canvas.drawLine(const Offset(9, 3.5), const Offset(15, 3.5), paint);

      case NeoIconKey.tagihan:
        // Bill sheet + small bolt
        final doc = Path()
          ..moveTo(6, 4)
          ..lineTo(18, 4)
          ..lineTo(18, 20)
          ..lineTo(15, 18)
          ..lineTo(12, 20)
          ..lineTo(9, 18)
          ..lineTo(6, 20)
          ..close();
        canvas.drawPath(doc, paint);
        final miniBolt = Path()
          ..moveTo(13, 8)
          ..lineTo(10, 12)
          ..lineTo(13.5, 12)
          ..lineTo(11, 16);
        canvas.drawPath(miniBolt, paint);

      case NeoIconKey.scanReceipt:
        // Viewfinder corners + center receipt lines
        final corners = Path()
          ..moveTo(4, 8)
          ..lineTo(4, 5)
          ..lineTo(7, 5)
          ..moveTo(17, 5)
          ..lineTo(20, 5)
          ..lineTo(20, 8)
          ..moveTo(20, 16)
          ..lineTo(20, 19)
          ..lineTo(17, 19)
          ..moveTo(7, 19)
          ..lineTo(4, 19)
          ..lineTo(4, 16);
        canvas.drawPath(corners, paint);
        canvas.drawLine(const Offset(8, 10), const Offset(16, 10), paint);
        canvas.drawLine(const Offset(8, 14), const Offset(14, 14), paint);

      case NeoIconKey.qrisImport:
        // QR finder squares
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(4, 4, 6, 6), const Radius.circular(1)),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(14, 4, 6, 6), const Radius.circular(1)),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(4, 14, 6, 6), const Radius.circular(1)),
          paint,
        );
        canvas.drawLine(const Offset(14, 14), const Offset(20, 14), paint);
        canvas.drawLine(const Offset(14, 18), const Offset(17, 18), paint);
        canvas.drawLine(const Offset(20, 17), const Offset(20, 20), paint);

      case NeoIconKey.splitBill:
        // Diverging fork arrows
        final fork = Path()
          ..moveTo(12, 20)
          ..lineTo(12, 13)
          ..lineTo(6, 7)
          ..moveTo(12, 13)
          ..lineTo(18, 7)
          ..moveTo(6, 11)
          ..lineTo(6, 7)
          ..lineTo(10, 7)
          ..moveTo(14, 7)
          ..lineTo(18, 7)
          ..lineTo(18, 11);
        canvas.drawPath(fork, paint);

      case NeoIconKey.aiSparkle:
        // 4-point geometric star
        final star = Path()
          ..moveTo(12, 3)
          ..quadraticBezierTo(12.5, 11.5, 21, 12)
          ..quadraticBezierTo(12.5, 12.5, 12, 21)
          ..quadraticBezierTo(11.5, 12.5, 3, 12)
          ..quadraticBezierTo(11.5, 11.5, 12, 3)
          ..close();
        canvas.drawPath(star, paint);

      case NeoIconKey.streakFlame:
        // Tactile flame
        final flame = Path()
          ..moveTo(12, 3)
          ..cubicTo(16, 7, 19, 10.5, 19, 14.5)
          ..arcToPoint(const Offset(5, 14.5), radius: const Radius.circular(7), clockwise: true)
          ..cubicTo(5, 11, 7.5, 8.5, 9.5, 7)
          ..cubicTo(9.5, 9.5, 11, 10, 12, 3)
          ..close();
        canvas.drawPath(flame, paint);

      case NeoIconKey.transferEnvelope:
        // Bidirectional swap arrows
        final swap = Path()
          ..moveTo(5, 9)
          ..lineTo(19, 9)
          ..lineTo(15.5, 5.5)
          ..moveTo(19, 15)
          ..lineTo(5, 15)
          ..lineTo(8.5, 18.5);
        canvas.drawPath(swap, paint);

      case NeoIconKey.home:
        final house = Path()
          ..moveTo(4, 11)
          ..lineTo(12, 4)
          ..lineTo(20, 11)
          ..moveTo(6.5, 9.5)
          ..lineTo(6.5, 19.5)
          ..lineTo(17.5, 19.5)
          ..lineTo(17.5, 9.5);
        canvas.drawPath(house, paint);

      case NeoIconKey.rekap:
        canvas.drawLine(const Offset(6, 19), const Offset(6, 13), paint);
        canvas.drawLine(const Offset(12, 19), const Offset(12, 6), paint);
        canvas.drawLine(const Offset(18, 19), const Offset(18, 10), paint);
        canvas.drawLine(const Offset(4, 19.5), const Offset(20, 19.5), paint);

      case NeoIconKey.settings:
        canvas.drawLine(const Offset(4, 7), const Offset(20, 7), paint);
        canvas.drawLine(const Offset(4, 17), const Offset(20, 17), paint);
        canvas.drawCircle(const Offset(9, 7), 2.2, paint..style = PaintingStyle.stroke);
        canvas.drawCircle(const Offset(15, 17), 2.2, paint);

      case NeoIconKey.plus:
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);

      case NeoIconKey.bolt:
        final bolt = Path()
          ..moveTo(13, 3)
          ..lineTo(6, 13)
          ..lineTo(12, 13)
          ..lineTo(11, 21)
          ..lineTo(18, 11)
          ..lineTo(12, 11)
          ..close();
        canvas.drawPath(bolt, paint);

      case NeoIconKey.bell:
        final bell = Path()
          ..moveTo(6, 16)
          ..lineTo(18, 16)
          ..lineTo(16.5, 13)
          ..lineTo(16.5, 10)
          ..arcToPoint(const Offset(7.5, 10), radius: const Radius.circular(4.5), clockwise: false)
          ..lineTo(7.5, 13)
          ..close();
        canvas.drawPath(bell, paint);
        canvas.drawLine(const Offset(10.5, 19), const Offset(13.5, 19), paint);

      case NeoIconKey.close:
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), paint);
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), paint);

      case NeoIconKey.back:
        final arrow = Path()
          ..moveTo(19, 12)
          ..lineTo(5, 12)
          ..moveTo(11, 6)
          ..lineTo(5, 12)
          ..lineTo(11, 18);
        canvas.drawPath(arrow, paint);

      case NeoIconKey.backspace:
        final tag = Path()
          ..moveTo(9, 6)
          ..lineTo(20, 6)
          ..lineTo(20, 18)
          ..lineTo(9, 18)
          ..lineTo(4, 12)
          ..close();
        canvas.drawPath(tag, paint);
        canvas.drawLine(const Offset(12, 9.5), const Offset(16.5, 14.5), paint);
        canvas.drawLine(const Offset(16.5, 9.5), const Offset(12, 14.5), paint);

      case NeoIconKey.check:
        final check = Path()
          ..moveTo(5, 12.5)
          ..lineTo(10, 17.5)
          ..lineTo(19, 6.5);
        canvas.drawPath(check, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NeoIconPainter oldDelegate) {
    return oldDelegate.icon != icon ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
