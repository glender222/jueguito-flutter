import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:retro_shooter/components/bullet.dart';
import 'package:retro_shooter/main.dart';

class Player extends SpriteComponent with HasGameRef<RetroShooterGame>, DragCallbacks {
  Player();

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    sprite = await gameRef.loadSprite('player.png');

    position = gameRef.size / 2;
    width = 100;
    height = 100;
    anchor = Anchor.center;

    add(RectangleHitbox());
    add(TimerComponent(
      period: 0.2,
      repeat: true,
      onTick: () {
        gameRef.add(Bullet(position: position + Vector2(0, -50)));
      },
    ));
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
  }
}
