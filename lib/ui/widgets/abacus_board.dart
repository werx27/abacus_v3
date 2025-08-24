import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../logic/cubit/abacus/abacus_cubit.dart';

const double kBarRatio = 0.3;
const kBeadByRod = 0.33; // bead vs horizontal rod gap
const kBeadByFrame = 0.06; // bead vs overall board height

class AbacusBoard extends StatelessWidget {
  const AbacusBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AbacusCubit, AbacusState>(
      builder: (context, s) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _handleTap(context, d.localPosition, s),
          child: CustomPaint(
            painter: _AbacusPainter(state: s, labels: true, theme: 'default'),
            size: Size.infinite,
          ),
        );
      },
    );
  }

  void _handleTap(BuildContext context, Offset pos, AbacusState s) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final size = box.size;

    // Geometry mirrors _AbacusPainter so hit-testing matches visuals.
    const padding = 16.0;

    final frame = Rect.fromLTWH(
      padding,
      padding,
      size.width - padding * 2,
      size.height - padding * 2,
    );

    final rodGap = frame.width / s.rods;
    int rod = ((pos.dx - frame.left) / rodGap).floor().clamp(0, s.rods - 1);
    if (s.flip) {
      rod = s.rods - 1 - rod;
    }
    // Drawing index (for x) is inverse of the flip above.
    final drawIndex = s.flip ? (s.rods - 1 - rod) : rod;
    final x = frame.left + rodGap * (drawIndex + 0.5);

    final barY = frame.top + frame.height * kBarRatio;
    // Use same margins as painter
    final heavenTop = frame.top + 8;
    // final heavenBottom = barY - 16;
    final earthTop = barY + 16;
    final earthBottom = frame.bottom - 8;

    // final heavenArea = heavenBottom - heavenTop;
    // final earthArea = earthBottom - earthTop;
    final beadRadius = min(rodGap * kBeadByRod, frame.height * kBeadByFrame);
    final hitR = beadRadius * 1.2; // small tolerance

    // --- Heaven bead: tap-on-bead only
    final hActive = s.heaven[rod];
    final hY = hActive ? (barY - 16 - beadRadius) : (heavenTop + beadRadius);
    final hCenter = Offset(x, hY);
    if ((pos - hCenter).distance <= hitR) {
      context.read<AbacusCubit>().toggleHeaven(rod);
      return;
    }

    // --- Earth beads (4): tap bead i to set count
    final current = s.earth[rod].clamp(0, 4);
    int? tappedSlot; // 0 = bottom ... 3 = top

    for (int slot = 0; slot < 4; slot++) {
      final yRest = earthBottom - beadRadius - slot * (beadRadius * 2.2);
      final yActive = earthTop + beadRadius + (3 - slot) * (beadRadius * 2.2);
      final isActive = (3 - slot) < current;
      final y = isActive ? yActive : yRest;
      final center = Offset(x, y);
      if ((pos - center).distance <= hitR) {
        tappedSlot = slot;
        break;
      }
    }

    if (tappedSlot != null) {
      // Convert slot (0 bottom..3 top) to i-from-top (1..4).
      final iFromTop = 4 - tappedSlot;
      final next = (current >= iFromTop) ? (iFromTop - 1) : iFromTop;
      context.read<AbacusCubit>().setEarthCount(rod, next.clamp(0, 4));
      return;
    }

    // Taps outside bead circles: no action.
  }
}

class _AbacusPainter extends CustomPainter {
  final AbacusState state;
  final bool labels;
  final String theme;
  _AbacusPainter({
    required this.state,
    required this.labels,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 16.0;
    final frame = Rect.fromLTWH(
      padding,
      padding,
      size.width - padding * 2,
      size.height - padding * 2,
    );

    final bg = Paint()..color = _themeBg();
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(24)),
      bg,
    );

    final rodGap = frame.width / state.rods;
    final rodPaint = Paint()..color = _themeRod();
    final barY = frame.top + frame.height * kBarRatio;

    // Middle bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(frame.left, barY - 6, frame.width, 12),
        const Radius.circular(6),
      ),
      Paint()..color = _themeBar(),
    );

    // Rods
    for (int i = 0; i < state.rods; i++) {
      final x = frame.left + rodGap * (i + 0.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 3, frame.top + 12, 6, frame.height - 24),
          const Radius.circular(3),
        ),
        rodPaint,
      );
    }

    // Beads
    final heavenTop = frame.top + 8;
    // final heavenBottom = barY - 16;
    final earthTop = barY + 16;
    final earthBottom = frame.bottom - 8;

    // final heavenArea = heavenBottom - heavenTop;
    // final earthArea = earthBottom - earthTop;

    final beadRadius = min(rodGap * kBeadByRod, frame.height * kBeadByFrame);

    for (int i = 0; i < state.rods; i++) {
      final idx = state.flip ? (state.rods - 1 - i) : i;
      final x = frame.left + rodGap * (i + 0.5);

      // Heaven bead (one)
      final hActive = state.heaven[idx];
      final hY = hActive ? (barY - 16 - beadRadius) : (heavenTop + beadRadius);
      _drawBead(canvas, Offset(x, hY), beadRadius, active: hActive);

      // Earth beads (four)
      final count = state.earth[idx];
      for (int j = 0; j < 4; j++) {
        final slot = j;
        final yRest = earthBottom - beadRadius - slot * (beadRadius * 2.2);
        final activeSlots = count;
        final yActive = earthTop + beadRadius + (3 - slot) * (beadRadius * 2.2);
        final isActive = (3 - slot) < activeSlots;
        final y = isActive ? yActive : yRest;
        _drawBead(canvas, Offset(x, y), beadRadius, active: isActive);
      }

      if (labels) {
        final d = state.getDigit(idx);
        final tp = TextPainter(
          text: TextSpan(
            text: '$d',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: rodGap);
        tp.paint(canvas, Offset(x - tp.width / 2, frame.bottom + 4));
      }
    }
  }

  void _drawBead(Canvas canvas, Offset c, double r, {required bool active}) {
    final beadPaint = Paint()
      ..shader = RadialGradient(
        colors: active
            ? [_themeAccent().withAlpha(200), _themeAccent().withAlpha(100)]
            : [Colors.white24, Colors.white10],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, beadPaint);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.black26;
    canvas.drawCircle(c, r, stroke);
  }

  Color _themeBg() {
    switch (theme) {
      case 'ocean':
        return const Color(0xFF0E2333);
      case 'sunset':
        return const Color(0xFF2B132A);
      default:
        return const Color(0xFF141826);
    }
  }

  Color _themeRod() {
    switch (theme) {
      case 'ocean':
        return const Color(0xFF2A4D69);
      case 'sunset':
        return const Color(0xFF7B1E3B);
      default:
        return const Color(0xFF2C2F3F);
    }
  }

  Color _themeBar() {
    switch (theme) {
      case 'ocean':
        return const Color(0xFF356E93);
      case 'sunset':
        return const Color(0xFF9E2A50);
      default:
        return const Color(0xFF3A3E56);
    }
  }

  Color _themeAccent() {
    switch (theme) {
      case 'ocean':
        return const Color(0xFF69D2E7);
      case 'sunset':
        return const Color(0xFFFF7EB3);
      default:
        return const Color(0xFF7CF7FF);
    }
  }

  @override
  bool shouldRepaint(covariant _AbacusPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.labels != labels ||
        oldDelegate.theme != theme;
  }
}
