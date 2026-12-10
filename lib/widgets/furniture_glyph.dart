import 'package:material_ui/material_ui.dart';

import '../game/model.dart';
import '../theme/app_theme.dart';

/// Hand-drawn furniture in natural colors, seen from the front like a sign
/// (table on its legs, chair in profile, bookcase with books, potted plant);
/// the rug lies on the floor, so it stays seen from above. Every piece has a
/// dark outline (`GameColors.blockedIcon`, or `seat` for chairs and rugs)
/// that keeps 3:1 on every floor. Obstacles are told apart by the hatched
/// square under them (board_view.dart), not by color.
class FurnitureGlyph extends StatelessWidget {
  const FurnitureGlyph(this.furniture, {super.key, required this.size});

  final Furniture furniture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final game = context.game;
    final ink = furniture.isSeat ? game.seat : game.blockedIcon;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: FurniturePainter(furniture, ink: ink),
      ),
    );
  }
}

class FurniturePainter extends CustomPainter {
  FurniturePainter(this.furniture, {required this.ink});

  final Furniture furniture;

  /// Outline color.
  final Color ink;

  /// Same outline width for every piece and every size.
  static const stroke = 2.0;

  // Natural fills, the same in both themes (the outline gives the contrast).
  static const wood = Color(0xFFB07A4A);
  static const lightWood = Color(0xFFC89A6A);
  static const seatWood = Color(0xFFE0A070);
  static const leaf = Color(0xFF5F9E4F);
  static const pot = Color(0xFFC0643A);
  static const rugFill = Color(0xFFD9774A);
  static const rugCentre = Color(0xFFF1C27A);
  static const books = [
    Color(0xFFC0392B),
    Color(0xFF2E6DA4),
    Color(0xFFE6B422),
    Color(0xFF3B7D3B),
    Color(0xFF6B4C9A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    // Drawn on a 64-unit grid.
    final u = s / 64;
    Offset p(double x, double y) => Offset(x * u, y * u);
    RRect box(double x, double y, double w, double h, [double r = 2]) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * u, y * u, w * u, h * u),
          Radius.circular(r * u),
        );

    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final thin = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.6
      ..strokeJoin = StrokeJoin.round;

    void filled(RRect r, Color color, [Paint? outline]) {
      canvas.drawRRect(r, Paint()..color = color);
      canvas.drawRRect(r, outline ?? line);
    }

    void path(Path path, Color color) {
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(path, line);
    }

    void stroke2(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(p(x1, y1), p(x2, y2), line);

    switch (furniture) {
      case Furniture.table:
        // Back legs, front legs, a rail, then the top.
        stroke2(18, 27, 18, 45);
        stroke2(46, 27, 46, 45);
        stroke2(12, 27, 12, 54);
        stroke2(52, 27, 52, 54);
        stroke2(12, 34, 52, 34);
        filled(box(6, 20, 52, 7), wood);
      case Furniture.chair:
        // In profile: backrest, seat, two legs.
        stroke2(21, 40, 21, 56);
        stroke2(43, 40, 43, 56);
        filled(box(18, 8, 7, 30), seatWood);
        filled(box(18, 33, 28, 7), seatWood);
      case Furniture.shelf:
        // Bookcase with three shelves of books.
        filled(box(10, 5, 44, 55), lightWood);
        const rows = [
          [
            (15.0, 10.0, 5.0, 13.0),
            (21.0, 12.0, 5.0, 11.0),
            (27.0, 9.0, 5.0, 14.0),
            (40.0, 12.0, 5.0, 11.0),
          ],
          [
            (15.0, 28.0, 5.0, 13.0),
            (21.0, 30.0, 5.0, 11.0),
            (34.0, 27.0, 5.0, 14.0),
            (40.0, 29.0, 5.0, 12.0),
          ],
          [
            (15.0, 47.0, 5.0, 13.0),
            (21.0, 49.0, 5.0, 11.0),
            (27.0, 46.0, 5.0, 14.0),
            (40.0, 51.0, 9.0, 9.0),
          ],
        ];
        var k = 0;
        for (final row in rows) {
          for (final (x, y, w, h) in row) {
            filled(box(x, y, w, h, 0.5), books[k++ % books.length], thin);
          }
        }
        stroke2(10, 23, 54, 23);
        stroke2(10, 41, 54, 41);
        canvas.drawRRect(box(10, 5, 44, 55), line);
      case Furniture.plant:
        // Three leaves out of a terracotta pot.
        path(
          Path()
            ..moveTo(32 * u, 40 * u)
            ..cubicTo(30 * u, 30 * u, 24 * u, 22 * u, 14 * u, 18 * u)
            ..cubicTo(16 * u, 28 * u, 22 * u, 36 * u, 32 * u, 40 * u)
            ..close(),
          leaf,
        );
        path(
          Path()
            ..moveTo(32 * u, 40 * u)
            ..cubicTo(34 * u, 30 * u, 40 * u, 22 * u, 50 * u, 18 * u)
            ..cubicTo(48 * u, 28 * u, 42 * u, 36 * u, 32 * u, 40 * u)
            ..close(),
          leaf,
        );
        path(
          Path()
            ..moveTo(32 * u, 40 * u)
            ..cubicTo(29 * u, 30 * u, 30 * u, 18 * u, 32 * u, 8 * u)
            ..cubicTo(34 * u, 18 * u, 35 * u, 30 * u, 32 * u, 40 * u)
            ..close(),
          leaf,
        );
        path(
          Path()
            ..moveTo(21 * u, 40 * u)
            ..lineTo(43 * u, 40 * u)
            ..lineTo(40 * u, 58 * u)
            ..lineTo(24 * u, 58 * u)
            ..close(),
          pot,
        );
      case Furniture.rug:
        // Lies on the floor: from above, with a diamond and fringes.
        filled(box(10, 8, 44, 48, 3), rugFill);
        path(
          Path()
            ..moveTo(32 * u, 18 * u)
            ..lineTo(44 * u, 32 * u)
            ..lineTo(32 * u, 46 * u)
            ..lineTo(20 * u, 32 * u)
            ..close(),
          rugCentre,
        );
        for (final x in [19.0, 27.0, 37.0, 45.0]) {
          stroke2(x, 3, x, 8);
          stroke2(x, 56, x, 61);
        }
      case Furniture.none:
        break;
    }
  }

  @override
  bool shouldRepaint(FurniturePainter old) =>
      old.furniture != furniture || old.ink != ink;
}
