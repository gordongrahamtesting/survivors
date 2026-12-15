import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'enemy_types.dart';

class Enemy {
  Enemy(
    this.x,
    this.y,
    this.type,
    this.maxHp, {
    this.vx = 0,
    this.vy = 0,
    this.trajectoryOnly = false,
    this.isElite = false,
    this.isBoss = false,
  });
  double x;
  double y;
  final EnemyType type;
  final double maxHp;
  double vx;
  double vy;
  bool trajectoryOnly;
  final bool isElite;
  final bool isBoss;
  bool defeatProcessed = false;
  bool facingRight = true;
  late double hp = maxHp;
  double stunned = 0;
  double teaDamageCooldown = 0;
  double contactCooldown = 0;
  double emoteTimer = 0;
  double bossShotCooldown = 1.8;
  double bossCircleCooldown = 4.2;
  double bossBikeCooldown = 5.5;
  double bossPressureCooldown = 1.5;
}

class ParkBench {
  const ParkBench(this.x, this.y, this.width, this.height);
  final double x;
  final double y;
  final double width;
  final double height;
}

class ParkPath {
  const ParkPath(this.x, this.y, this.width, this.height);
  final double x;
  final double y;
  final double width;
  final double height;
}

class PicnicTable {
  const PicnicTable(this.x, this.y, this.rotation);
  final double x;
  final double y;
  final double rotation;
}

class ParkTree {
  const ParkTree(this.x, this.y, this.size);
  final double x;
  final double y;
  final double size;
}

class ParkHedge {
  const ParkHedge(this.x, this.y, this.width, this.height);
  final double x;
  final double y;
  final double width;
  final double height;
}

class LampPost {
  const LampPost(this.x, this.y);
  final double x;
  final double y;
}

class Pigeon {
  Pigeon(this.x, this.y);
  double x;
  double y;
  double vx = 0;
  double vy = 0;
  double startled = 0;
}

class Orb {
  static const pickupDelay = .45;

  Orb(this.x, this.y, this.type);
  double x;
  double y;
  final int type; // 0 XP, 1 ration, 2 XP magnet, 3 Old Spice, 4 elite gem
  bool pulledToPlayer = false;
  double age = 0;

  int get xpValue => switch (type) {
    0 => 3,
    4 => 18,
    _ => 0,
  };

  bool get isPickupReady => age >= pickupDelay;
}

class Shot {
  Shot(this.x, this.y, this.dx, this.dy, this.weapon, {this.target});
  double x;
  double y;
  final double dx;
  final double dy;
  final String weapon;
  final Enemy? target;
  double life = 1;
}

enum BossProjectileKind { shot, bike }

class BossProjectile {
  BossProjectile(
    this.x,
    this.y,
    this.dx,
    this.dy, {
    required this.kind,
    required this.damage,
  });

  double x;
  double y;
  final double dx;
  final double dy;
  final BossProjectileKind kind;
  final int damage;
  double life = 4.5;
}

class BossMagicCircle {
  BossMagicCircle(this.x, this.y);

  static const warningDuration = .9;
  static const activeDuration = .25;
  static const radius = .2;

  final double x;
  final double y;
  double warningRemaining = warningDuration;
  double activeRemaining = activeDuration;
  bool damageApplied = false;
}

class BossRifleBullet {
  BossRifleBullet(this.x, this.y, this.target);

  static const speedPerTick = .055;
  static const hitRadius = .09;

  double x;
  double y;
  final Enemy target;
  double life = 2;

  void advance() {
    life -= .032;
    final dx = target.x - x;
    final dy = target.y - y;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance == 0) return;
    final travel = math.min(speedPerTick, distance);
    x += dx / distance * travel;
    y += dy / distance * travel;
  }
}

class BossNukeStrike {
  BossNukeStrike(this.target);

  final Enemy target;
  double age = 0;
  double explosionRemaining = .8;
  bool detonated = false;
}

class ElderRescuer {
  ElderRescuer(this.x, this.y, this.index);

  static const speedPerTick = .012;
  static const hitRadius = .055;

  double x;
  double y;
  final int index;

  bool advance(double targetX, double targetY) {
    final dx = targetX - x;
    final dy = targetY - y;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance <= speedPerTick + hitRadius) return true;
    x += dx / distance * speedPerTick;
    y += dy / distance * speedPerTick;
    return false;
  }
}

class Shockwave {
  Shockwave(this.x, this.y);
  final double x;
  final double y;
  double life = 2.4;
}

class DamageNumber {
  DamageNumber(this.x, this.y, this.amount, this.color);
  double x;
  double y;
  final int amount;
  final Color color;
  double life = 1;
}
