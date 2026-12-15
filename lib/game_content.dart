import 'dart:math';

enum ContentKind { weapon, passive, enemy }

enum WeaponAttack {
  cane,
  candy,
  noisy,
  radio,
  tea,
  bingo,
  hose,
  trolley,
  birdseed,
  newspaper,
}

class ContentDefinition {
  const ContentDefinition({
    required this.name,
    required this.kind,
    required this.icon,
    required this.label,
  });

  final String name;
  final ContentKind kind;
  final String icon;
  final String label;
}

class WeaponDefinition extends ContentDefinition {
  const WeaponDefinition({
    required super.name,
    required super.icon,
    required super.label,
    required this.attack,
    required this.cooldown,
    this.range = 1.3,
    this.damage = 30,
    this.projectileSpeed = .010,
    this.hitRadius = .035,
  }) : super(kind: ContentKind.weapon);

  final WeaponAttack attack;
  final double cooldown;
  final double range;
  final int damage;
  final double projectileSpeed;
  final double hitRadius;
}

class PassiveDefinition extends ContentDefinition {
  const PassiveDefinition({
    required super.name,
    required super.icon,
    required super.label,
  }) : super(kind: ContentKind.passive);
}

class GameContent {
  static const maxWeaponSlots = 5;
  static const maxPassiveSlots = 3;
  static const upgradeChoicesPerLevel = 3;
  static const weaponDamagePerRank = .08;
  static const bossHealthMultiplier = 20;
  static const bossRifleShotInterval = .4;
  static const bossRifleDamage = 15;
  static const bossAirstrikeInterval = 8.0;
  static const bossNukeFlightDuration = 1.1;
  static const bossNukeDamageFraction = .1;
  static const elderRescueCount = 50;

  static int elderRescueDamage(double bossMaxHp) =>
      (bossMaxHp / elderRescueCount).ceil();

  static const definitions = <ContentDefinition>[
    WeaponDefinition(
      name: 'Cane of Consequences',
      icon: '⌁',
      label: 'CANE',
      attack: WeaponAttack.cane,
      cooldown: 2.5,
      range: .15,
      damage: 25,
    ),
    WeaponDefinition(
      name: 'Upgraded Cane',
      icon: '⌁',
      label: 'CANE +',
      attack: WeaponAttack.cane,
      cooldown: 2.5,
      range: .18,
      damage: 30,
    ),
    WeaponDefinition(
      name: 'Werthers Originals',
      icon: '●',
      label: 'CANDY',
      attack: WeaponAttack.candy,
      cooldown: 2,
    ),
    WeaponDefinition(
      name: 'Noisy Grandkid',
      icon: '↻',
      label: 'BABY',
      attack: WeaponAttack.noisy,
      cooldown: 5,
      damage: 40,
      projectileSpeed: .006,
    ),
    WeaponDefinition(
      name: 'Canvas Trolleys',
      icon: '▣',
      label: 'CARTS',
      attack: WeaponAttack.trolley,
      cooldown: 12,
      range: 1.9,
      damage: 25,
    ),
    WeaponDefinition(
      name: 'Thermos Tea',
      icon: '☕',
      label: 'TEA',
      attack: WeaponAttack.tea,
      cooldown: 10,
      damage: 35,
    ),
    WeaponDefinition(
      name: 'Pocket Radio',
      icon: '♫',
      label: 'RADIO',
      attack: WeaponAttack.radio,
      cooldown: 12,
      range: 1.7,
      damage: 10,
      hitRadius: .06,
    ),
    WeaponDefinition(
      name: 'Bingo Blaster',
      icon: '✦',
      label: 'BINGO',
      attack: WeaponAttack.bingo,
      cooldown: 3.5,
      range: 2,
      damage: 22,
    ),
    WeaponDefinition(
      name: 'Garden Hose',
      icon: '≈',
      label: 'HOSE',
      attack: WeaponAttack.hose,
      cooldown: 4.5,
      damage: 24,
      hitRadius: .05,
    ),
    WeaponDefinition(
      name: 'Birdseed Satchel',
      icon: '❋',
      label: 'SEEDS',
      attack: WeaponAttack.birdseed,
      cooldown: 2.8,
      damage: 22,
      projectileSpeed: .011,
    ),
    WeaponDefinition(
      name: 'Newspaper Whirl',
      icon: '▤',
      label: 'NEWS',
      attack: WeaponAttack.newspaper,
      cooldown: 6,
      damage: 18,
      projectileSpeed: .008,
      hitRadius: .045,
    ),
    PassiveDefinition(name: 'Comfy Slippers', icon: '靴', label: 'SPEED'),
    PassiveDefinition(name: 'Reading Glasses', icon: '⌕', label: 'FOCUS'),
    PassiveDefinition(name: 'Helping Hand', icon: '☝', label: 'MAGNET'),
    PassiveDefinition(name: 'Lucky Sweater', icon: '♥', label: 'SWEATER'),
    PassiveDefinition(name: 'Silver Watch', icon: '◷', label: 'WATCH'),
    PassiveDefinition(name: 'First Aid Tin', icon: '✚', label: 'HEAL'),
    PassiveDefinition(name: 'Polished Cane', icon: '⌁', label: 'POWER'),
  ];

  static List<String> availableUpgrades(Iterable<String> ownedNames) {
    final owned = ownedNames.toSet();
    final upgrades = definitions
        .where(
          (definition) =>
              definition.name != 'Cane of Consequences' &&
              definition.name != 'Upgraded Cane',
        )
        .where((definition) => canChooseUpgrade(owned, definition.name))
        .map((definition) => definition.name)
        .toList();
    if (owned.contains('Cane of Consequences') &&
        !owned.contains('Upgraded Cane')) {
      upgrades.add('Upgraded Cane');
    }
    return upgrades;
  }

  static bool canChooseUpgrade(Iterable<String> ownedNames, String name) {
    final owned = ownedNames.toSet();
    if (owned.contains(name)) return true;
    if (isPassive(name)) {
      final passiveCount = owned.where(isPassive).length;
      return passiveCount < maxPassiveSlots;
    }
    if (name == 'Upgraded Cane' && owned.contains('Cane of Consequences')) {
      return true;
    }
    if (find(name) is! WeaponDefinition) return false;
    final weaponCount = owned
        .where((ownedName) => find(ownedName) is WeaponDefinition)
        .length;
    return weaponCount < maxWeaponSlots;
  }

  static List<String> rollUpgradeChoices(
    Iterable<String> upgrades,
    Iterable<String> currentChoices,
    Random random,
  ) {
    final available = upgrades.toSet().toList();
    final current = currentChoices.toSet();
    final choices = available.where((name) => !current.contains(name)).toList()
      ..shuffle(random);
    if (choices.length < upgradeChoicesPerLevel) {
      final fallback =
          available.where((name) => !choices.contains(name)).toList()
            ..shuffle(random);
      choices.addAll(fallback);
    }
    return choices.take(upgradeChoicesPerLevel).toList();
  }

  static ContentDefinition? find(String name) {
    for (final definition in definitions) {
      if (definition.name == name) return definition;
    }
    return null;
  }

  static WeaponDefinition weapon(String name) => find(name) as WeaponDefinition;

  static bool isPassive(String name) => find(name)?.kind == ContentKind.passive;

  static String description(String name) => switch (name) {
    'Cane of Consequences' =>
      'A short-range swing that strikes nearby visitors.',
    'Upgraded Cane' => 'Replaces the cane with a longer, wider melee swing.',
    'Werthers Originals' => 'Fires a candy projectile at a nearby enemy.',
    'Noisy Grandkid' => 'Launches a slow, loud projectile at a nearby enemy.',
    'Canvas Trolleys' =>
      'Five carts orbit grandpa and damage enemies on contact.',
    'Thermos Tea' =>
      'Targets an enemy and splashes nearby visitors with hot tea.',
    'Pocket Radio' => 'Damages and stuns every enemy around grandpa.',
    'Bingo Blaster' => 'Fires five bingo balls in random directions.',
    'Garden Hose' => 'Fires eight water shots clockwise in all directions.',
    'Birdseed Satchel' =>
      'Tosses a homing pouch of birdseed at a nearby visitor.',
    'Newspaper Whirl' =>
      'Sends a spinning ring of folded papers out from grandpa.',
    'Comfy Slippers' => 'Increases grandpa’s movement speed.',
    'Reading Glasses' => 'Currently has no additional combat effect.',
    'Helping Hand' => 'Increases the pickup radius for XP and rations.',
    'Lucky Sweater' =>
      'Increases maximum health and reduces enemy contact damage.',
    'Silver Watch' => 'Reduces weapon cooldowns by 10% per rank.',
    'First Aid Tin' =>
      'Restores 1 health every 30 seconds; ranks improve recovery frequency.',
    'Polished Cane' => 'Improves damage from all of grandpa’s weapons.',
    _ => 'A park-survival power-up.',
  };

  static int rankedDamage(int baseDamage, int rank) =>
      (baseDamage * (1 + (rank - 1).clamp(0, 4) * weaponDamagePerRank)).round();

  static int trolleyDamage(int rank) => 20 + rank.clamp(1, 5).toInt() * 5;

  static double enemyHitRadius(double baseRadius, {required bool isBoss}) =>
      isBoss ? baseRadius + .05 : baseRadius;

  static int maxEnemyCount(int difficultyLevel, int pressureStage) =>
      36 + min(difficultyLevel, 12) * 2 + pressureStage * 5;

  static int enemySpawnBatchSize(int difficultyLevel, int pressureStage) =>
      1 + min(difficultyLevel, 18) ~/ 6 + pressureStage;

  static double enemySpawnInterval(
    double elapsed,
    int difficultyLevel,
    int pressureStage,
  ) => max(
    .55,
    1.25 -
        elapsed / 500 -
        min(difficultyLevel, 18) * .018 -
        pressureStage * .04,
  );
}
