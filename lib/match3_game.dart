import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'models/stone.dart';
import 'models/mahjong_layout.dart';
import 'components/stone_component.dart';
import 'components/shelf_component.dart';

class Match3Game extends FlameGame with TapCallbacks {
  late List<StoneModel> allStones;
  late Map<StoneModel, StoneComponent> stoneComponents;
  late ShelfComponent shelf;
  late TextComponent scoreDisplay;
  late TextComponent instructionDisplay;
  int score = 0;
  bool gameOver = false;

  static const double boardStartX = 50;
  static const double boardStartY = 120;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    camera.viewport = FixedResolutionViewport(Vector2(800, 900));

    // Initialize board with Mahjong layout
    allStones = MahjongLayout.generateLayout();
    stoneComponents = {};

    // Create stone components
    for (final stone in allStones) {
      final position = StoneComponent.calculateVisualPosition(
        stone.x,
        stone.y,
        stone.z,
        startX: boardStartX,
        startY: boardStartY,
      );
      final component = StoneComponent(
        stone: stone,
        position: position,
      );
      stoneComponents[stone] = component;
      add(component);
    }

    // Create shelf
    shelf = ShelfComponent(onStoneRemoved: _checkMatches);
    add(shelf);

    // Create score display
    scoreDisplay = TextComponent(
      text: 'Score: 0',
      position: Vector2(20, 10),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(scoreDisplay);

    // Instructions
    instructionDisplay = TextComponent(
      text: 'Click accessible stones (no stone on top, at least one free side)',
      position: Vector2(20, 50),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
      ),
    );
    add(instructionDisplay);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameOver) return;

    // Find clicked stone
    StoneModel? clickedStone;
    for (final stone in allStones) {
      if (stone.isRemoved) continue;

      final component = stoneComponents[stone]!;
      final rect = component.toRect();
      if (rect.contains(event.localPosition.toOffset())) {
        // Check if this stone is accessible
        if (MahjongLayout.isStoneAccessible(stone, allStones)) {
          clickedStone = stone;
          break; // Take the topmost stone (last one in rendering order)
        }
      }
    }

    if (clickedStone != null) {
      _selectStone(clickedStone);
    }
  }

  void _selectStone(StoneModel stone) {
    if (shelf.isFull()) {
      // Game over
      gameOver = true;
      add(
        TextComponent(
          text: 'GAME OVER!\nScore: $score',
          position: size / 2,
          textRenderer: TextPaint(
            style: const TextStyle(
              color: Colors.red,
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
            anchor: Anchor.center,
          ),
        ),
      );
      return;
    }

    // Add to shelf
    shelf.addStone(stone);

    // Mark stone as removed and hide it
    stone.isRemoved = true;
    stoneComponents[stone]!.removeFromParent();

    // Highlight accessible stones
    _updateAccessibleStones();

    _checkMatches();
  }

  void _updateAccessibleStones() {
    for (final stone in allStones) {
      if (!stone.isRemoved) {
        final isAccessible = MahjongLayout.isStoneAccessible(stone, allStones);
        if (stoneComponents.containsKey(stone)) {
          stoneComponents[stone]!.isHighlighted = isAccessible;
        }
      }
    }
  }

  void _checkMatches() {
    final matches = shelf.findMatches();
    if (matches.isNotEmpty) {
      score += matches.length;
      scoreDisplay.text = 'Score: $score';
    }
  }

  void resetGame() {
    score = 0;
    gameOver = false;
    scoreDisplay.text = 'Score: 0';
    removeWhere((component) => component is StoneComponent);
    shelf.clear();
    allStones.clear();
    stoneComponents.clear();

    onLoad();
  }
}
