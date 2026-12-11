import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../theme.dart';

/// GitHub-style activity grid. [cells] is column-major (week × weekday);
/// `null` = future, `-1` = nothing scheduled, otherwise 0..1 completion.
class Heatmap extends StatelessWidget {
  const Heatmap({super.key, required this.cells, required this.weeks});

  final List<double?> cells;
  final int weeks;

  static const _gap = 4.0;
  static const _labelWidth = 18.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final cell = ((box.maxWidth - _labelWidth) - _gap * (weeks - 1)) / weeks;
        final height = cell * 7 + _gap * 6;
        return SizedBox(
          height: height,
          child: Row(
            children: [
              SizedBox(
                width: _labelWidth,
                child: Column(
                  children: [
                    for (var d = 0; d < 7; d++)
                      SizedBox(
                        height: cell + (d < 6 ? _gap : 0),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: d.isEven
                              ? Text(
                                  weekdayLetter[d],
                                  style: TextStyle(fontSize: 10, color: context.mutedText, height: 1),
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _HeatmapPainter(
                      cells: cells,
                      weeks: weeks,
                      cell: cell,
                      full: colors.primary,
                      empty: colors.onSurface.withValues(alpha: context.isDark ? 0.08 : 0.06),
                      rest: colors.onSurface.withValues(alpha: 0.03),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.cells,
    required this.weeks,
    required this.cell,
    required this.full,
    required this.empty,
    required this.rest,
  });

  final List<double?> cells;
  final int weeks;
  final double cell;
  final Color full;
  final Color empty;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final radius = Radius.circular(cell * 0.28);
    for (var i = 0; i < cells.length; i++) {
      final v = cells[i];
      if (v == null) continue;
      paint.color = v < 0
          ? rest
          : v == 0
              ? empty
              : Color.lerp(full.withValues(alpha: 0.25), full, v)!;
      final x = (i ~/ 7) * (cell + Heatmap._gap);
      final y = (i % 7) * (cell + Heatmap._gap);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, cell, cell), radius), paint);
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.cells != cells || old.cell != cell || old.full != full || old.empty != empty;
}
