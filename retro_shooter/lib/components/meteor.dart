import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:retro_shooter/components/player.dart';
import 'package:retro_shooter/main.dart';
import 'dart:math';

class Meteor extends SpriteComponent
    with HasGameRef<RetroShooterGame>, CollisionCallbacks {
  final _random = Random();
  double speed;

  Meteor({required this.speed}) {
    final x = _random.nextDouble() * 1000;
    position = Vector2(x, -100);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    sprite = await gameRef.loadSprite('meteor.png');
    width = 80;
    height = 80;
    anchor = Anchor.center;

    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += dt * speed;
    if (position.y > gameRef.size.y) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Player) {
      removeFromParent();
      gameRef.pauseEngine();
      gameRef.overlays.add('gameOver');
    }
  }
}
