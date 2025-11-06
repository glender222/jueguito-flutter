import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:retro_shooter/components/bullet.dart';
import 'package:retro_shooter/components/meteor.dart';
import 'package:retro_shooter/components/player.dart';
import 'package:retro_shooter/widgets/game_over_menu.dart';

void main() {
  final game = RetroShooterGame();
  runApp(
    GameWidget(
      game: game,
      overlayBuilderMap: {
        'gameOver': (context, game) {
          return GameOverMenu(game: game as RetroShooterGame);
        },
      },
    ),
  );
}

class RetroShooterGame extends FlameGame with HasCollisionDetection {
  int score = 0;
  double difficulty = 1.0;
  late TextComponent _scoreText;
  late TimerComponent _meteorSpawner;

  void restart() {
    children.whereType<Meteor>().forEach((meteor) => meteor.removeFromParent());
    children.whereType<Bullet>().forEach((bullet) => bullet.removeFromParent());
    children.whereType<Player>().first.position = size / 2;
    score = 0;
    difficulty = 1.0;
    _scoreText.text = 'Score: $score';
    _meteorSpawner.timer.limit = 1.0;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _scoreText = TextComponent(text: 'Score: $score', position: Vector2(10, 10));
    add(_scoreText);
    add(Player());
    _meteorSpawner = TimerComponent(
      period: 1,
      repeat: true,
      onTick: () {
        add(Meteor(speed: 250 * difficulty));
        difficulty += 0.1;
        _meteorSpawner.timer.limit = 1 / difficulty;
      },
    );
    add(_meteorSpawner);
  }
}
