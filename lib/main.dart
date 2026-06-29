import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'match3_game.dart';

void main() {
  final game = Match3Game();
  runApp(
    MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: GameWidget(game: game),
      ),
    ),
  );
}
