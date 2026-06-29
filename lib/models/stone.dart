import 'package:flutter/material.dart';

enum StoneType {
  water,      // 💧
  wood,       // 🌲
  sun,        // ☀️
  fire,       // 🔥
  earth,      // 🌍
}

class StoneModel {
  final int x;  // Column
  final int y;  // Row
  final int z;  // Layer (height)
  final StoneType type;
  bool isRemoved = false;

  StoneModel({
    required this.x,
    required this.y,
    required this.z,
    required this.type,
  });

  String get emoji {
    switch (type) {
      case StoneType.water:
        return '💧';
      case StoneType.wood:
        return '🌲';
      case StoneType.sun:
        return '☀️';
      case StoneType.fire:
        return '🔥';
      case StoneType.earth:
        return '🌍';
    }
  }

  Color get color {
    switch (type) {
      case StoneType.water:
        return const Color(0xFF2196F3);
      case StoneType.wood:
        return const Color(0xFF4CAF50);
      case StoneType.sun:
        return const Color(0xFFFFD700);
      case StoneType.fire:
        return const Color(0xFFFF5722);
      case StoneType.earth:
        return const Color(0xFF8D6E63);
    }
  }

  @override
  String toString() => 'Stone($x, $y, $z, $type)';
}
