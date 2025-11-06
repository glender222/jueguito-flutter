import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:retro_shooter/components/meteor.dart';
import 'package:retro_shooter/main.dart';

class Bullet extends SpriteComponent
    with HasGameRef<RetroShooterGame>, CollisionCallbacks {
  Bullet({required super.position});

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    sprite = await gameRef.loadSprite('bullet.png');
    width = 20;
    height = 50;
    anchor = Anchor.center;

    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= dt * 500;
    if (position.y < 0) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Meteor) {
      removeFromParent();
      other.removeFromParent();
      gameRef.score += 10;
      gameRef.children.whereType<TextComponent>().first.text =
          'Score: ${gameRef.score}';
    }
  }
}
