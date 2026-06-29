import 'stone.dart';
import 'dart:math';

class MahjongLayout {
  /// Generates classic Mahjong layout
  /// Returns list of stones with x, y, z coordinates
  static List<StoneModel> generateLayout() {
    final stones = <StoneModel>[];
    int stoneIndex = 0;

    // Classic Mahjong pyramid layout
    // Layer 0 (bottom): 4x8 grid
    // Layer 1: 3x7 grid (offset)
    // Layer 2: 2x6 grid (offset)
    // Layer 3 (top): 1x5 grid (offset)

    final random = Random();

    // Layer 0 - bottom (4 rows, 8 cols)
    for (int y = 0; y < 4; y++) {
      for (int x = 0; x < 8; x++) {
        stones.add(
          StoneModel(
            x: x,
            y: y,
            z: 0,
            type: StoneType.values[random.nextInt(StoneType.values.length)],
          ),
        );
      }
    }

    // Layer 1 (3 rows, 7 cols, offset by 0.5 on x and y)
    for (int y = 0; y < 3; y++) {
      for (int x = 0; x < 7; x++) {
        stones.add(
          StoneModel(
            x: x,
            y: y,
            z: 1,
            type: StoneType.values[random.nextInt(StoneType.values.length)],
          ),
        );
      }
    }

    // Layer 2 (2 rows, 6 cols)
    for (int y = 0; y < 2; y++) {
      for (int x = 0; x < 6; x++) {
        stones.add(
          StoneModel(
            x: x,
            y: y,
            z: 2,
            type: StoneType.values[random.nextInt(StoneType.values.length)],
          ),
        );
      }
    }

    // Layer 3 (top - 1 row, 5 cols)
    for (int x = 0; x < 5; x++) {
      stones.add(
        StoneModel(
          x: x,
          y: 0,
          z: 3,
          type: StoneType.values[random.nextInt(StoneType.values.length)],
        ),
      );
    }

    return stones;
  }

  /// Check if stone is accessible (not covered by other stones)
  static bool isStoneAccessible(
    StoneModel stone,
    List<StoneModel> allStones,
  ) {
    if (stone.isRemoved) return false;

    // Check if there's a stone above this one
    final stonesAbove = allStones.where(
      (s) =>
          !s.isRemoved &&
          s.z == stone.z + 1 &&
          _isDirectlyAbove(s, stone),
    );

    if (stonesAbove.isNotEmpty) return false;

    // Check if stone has at least one free side (left or right)
    final leftStone = allStones.firstWhere(
      (s) =>
          !s.isRemoved &&
          s.x == stone.x - 1 &&
          s.y == stone.y &&
          s.z == stone.z,
      orElse: () => null as dynamic,
    );

    final rightStone = allStones.firstWhere(
      (s) =>
          !s.isRemoved &&
          s.x == stone.x + 1 &&
          s.y == stone.y &&
          s.z == stone.z,
      orElse: () => null as dynamic,
    );

    // Stone is accessible if at least one side is free
    final hasFreeSide = leftStone == null || rightStone == null;

    return hasFreeSide;
  }

  static bool _isDirectlyAbove(StoneModel upper, StoneModel lower) {
    // In mahjong, a stone is directly above if it overlaps
    // For simplicity: same x, y coordinates but higher z
    return upper.x == lower.x && upper.y == lower.y;
  }
}
