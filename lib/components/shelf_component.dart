import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../models/stone.dart';

class ShelfComponent extends PositionComponent {
  static const int maxSlots = 12;
  static const double slotSize = 50;
  static const double slotGap = 8;
  static const double shelfStartX = 20;
  static const double shelfStartY = 20;

  final List<StoneModel?> slots = List.filled(maxSlots, null);
  final Function() onStoneRemoved;
  late Paint slotPaint;
  late Paint borderPaint;

  ShelfComponent({required this.onStoneRemoved})
      : super(
          position: Vector2(shelfStartX, shelfStartY),
          size: Vector2(
            shelfStartX + (slotSize + slotGap) * maxSlots,
            slotSize + 20,
          ),
        );

  @override
  void onLoad() {
    slotPaint = Paint()
      ..color = Colors.grey.shade800
      ..style = PaintingStyle.fill;

    borderPaint = Paint()
      ..color = Colors.grey.shade600
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
  }

  @override
  void render(Canvas canvas) {
    // Draw shelf background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = Colors.grey.shade900,
    );

    // Draw slots
    for (int i = 0; i < maxSlots; i++) {
      final x = i * (slotSize + slotGap);
      final slotRect = Rect.fromLTWH(x, 10, slotSize, slotSize);

      canvas.drawRRect(
        RRect.fromRectAndRadius(slotRect, const Radius.circular(8)),
        slotPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(slotRect, const Radius.circular(8)),
        borderPaint,
      );

      // Draw stone if present
      if (slots[i] != null) {
        final stone = slots[i]!;
        final stonePaint = Paint()..color = stone.color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(slotRect, const Radius.circular(6)),
          stonePaint,
        );

        // Draw emoji
        final textPainter = TextPainter(
          text: TextSpan(
            text: stone.emoji,
            style: const TextStyle(fontSize: 26),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            x + slotSize / 2 - textPainter.width / 2,
            10 + slotSize / 2 - textPainter.height / 2,
          ),
        );
      }
    }
  }

  bool isFull() => slots.every((slot) => slot != null);

  void addStone(StoneModel stone) {
    final emptyIndex = slots.indexWhere((slot) => slot == null);
    if (emptyIndex != -1) {
      slots[emptyIndex] = stone;
    }
  }

  List<int> findMatches() {
    final matchedIndices = <int>[];

    // Check for 3 consecutive same types
    for (int i = 0; i <= maxSlots - 3; i++) {
      if (slots[i] != null &&
          slots[i + 1] != null &&
          slots[i + 2] != null &&
          slots[i].type == slots[i + 1].type &&
          slots[i + 1].type == slots[i + 2].type) {
        matchedIndices.addAll([i, i + 1, i + 2]);
      }
    }

    // Remove matched stones
    if (matchedIndices.isNotEmpty) {
      final uniqueIndices = matchedIndices.toSet().toList();
      uniqueIndices.sort((a, b) => b.compareTo(a));
      for (final index in uniqueIndices) {
        slots.removeAt(index);
        slots.add(null);
      }
      onStoneRemoved();
    }

    return matchedIndices;
  }

  void clear() {
    slots.fillRange(0, maxSlots, null);
  }
}
