import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The signature visual element of BillBuddy: a panel shaped like a
/// physical receipt, complete with a torn/perforated bottom edge.
/// Wrap any bill-related content in this so it reads as "a real slip
/// of paper sitting on the table" rather than a generic card.
class ReceiptPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const ReceiptPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 28, 24, 20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipPath(
        clipper: _TornEdgeClipper(),
        child: Container(
          width: double.infinity,
          color: AppColors.paper,
          padding: padding.add(const EdgeInsets.only(bottom: 14)),
          child: child,
        ),
      ),
    );
  }
}

/// Clips a jagged "torn paper" zigzag along the bottom edge.
class _TornEdgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const toothWidth = 14.0;
    const toothHeight = 7.0;
    final path = Path()..moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height - toothHeight);

    final teeth = (size.width / toothWidth).ceil();
    var x = size.width;
    for (var i = 0; i < teeth; i++) {
      x -= toothWidth;
      final y = size.height - (i.isEven ? 0.0 : toothHeight);
      path.lineTo(max(x, 0), y);
    }
    path.lineTo(0, size.height - toothHeight);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// A dashed horizontal rule, like the line above a receipt's total.
class DashedDivider extends StatelessWidget {
  final Color color;
  const DashedDivider({super.key, this.color = AppColors.hairline});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount =
            (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return Padding(
              padding: const EdgeInsets.only(right: dashSpace),
              child: Container(width: dashWidth, height: 1.4, color: color),
            );
          }),
        );
      },
    );
  }
}
