import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../models/stone.dart';

class StoneComponent extends PositionComponent {
  final StoneModel stone;
  late Paint stonePaint;
  late Paint borderPaint;
  late Paint shadowPaint;
  bool isHighlighted = false;

  // Rendering constants
  static const double baseStoneSize = 60;
  static const double layerOffset = 8; // Offset for each layer
  static const double shadowOffset = 4;

  StoneComponent({
    required this.stone,
    required Vector2 position,
  }) : super(
    position: position,
    size: Vector2(baseStoneSize, baseStoneSize),
  );

  @override
  void onLoad() {
    stonePaint = Paint()
      ..color = stone.color
      ..style = PaintingStyle.fill;

    borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..style = PaintingStyle.fill;
  }

  @override
  void render(Canvas canvas) {
    // Draw shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          shadowOffset,
          shadowOffset,
          size.x,
          size.y,
        ),
        const Radius.circular(6),
      ),
      shadowPaint,
    );

    // Draw main stone
    final stoneBorder = isHighlighted
        ? (Paint()
          ..color = Colors.yellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4)
        : borderPaint;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      stonePaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      stoneBorder,
    );

    // Draw emoji
    final textPainter = TextPainter(
      text: TextSpan(
        text: stone.emoji,
        style: const TextStyle(fontSize: 32),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        size.x / 2 - textPainter.width / 2,
        size.y / 2 - textPainter.height / 2,
      ),
    );

    // Draw z-index indicator (layer number)
    final layerText = TextPainter(
      text: TextSpan(
        text: '${stone.z}',
        style: const TextStyle(
          fontSize: 10,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    layerText.layout();
    layerText.paint(
      canvas,
      Offset(
        size.x - layerText.width - 4,
        4,
      ),
    );
  }

  /// Calculate visual position based on grid coordinates
  static Vector2 calculateVisualPosition(
    int x,
    int y,
    int z, {
    double startX = 50,
    double startY = 120,
    double stoneSize = baseStoneSize,
    double gap = 8,
    double layerOffset = layerOffset,
  }) {
    // Base position
    double posX = startX + x * (stoneSize + gap);
    double posY = startY + y * (stoneSize + gap);

    // Offset for each layer (pyramid effect)
    // Higher layers are offset to the right and down
    posX += z * layerOffset;
    posY += z * layerOffset;

    return Vector2(posX, posY);
  }
}
