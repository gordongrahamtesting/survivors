import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandpa_survivors/game_content.dart';
import 'package:grandpa_survivors/game_entities.dart';
import 'package:grandpa_survivors/enemy_types.dart';
import 'package:grandpa_survivors/game_ui.dart';

void main() {
  test('new weapons have attacks and visible icons', () {
    final birdseed = GameContent.find('Birdseed Satchel')!;
    final newspaper = GameContent.find('Newspaper Whirl')!;

    expect(birdseed, isA<WeaponDefinition>());
    expect((birdseed as WeaponDefinition).attack, WeaponAttack.birdseed);
    expect(birdseed.icon, isNotEmpty);
    expect(newspaper, isA<WeaponDefinition>());
    expect((newspaper as WeaponDefinition).attack, WeaponAttack.newspaper);
    expect(newspaper.icon, isNotEmpty);
  });

  test('new passives are available in the upgrade pool', () {
    for (final name in ['First Aid Tin', 'Polished Cane']) {
      expect(GameContent.isPassive(name), isTrue);
      expect(GameContent.find(name)?.icon, isNotEmpty);
      expect(
        GameContent.availableUpgrades(['Cane of Consequences']),
        contains(name),
      );
    }
  });

  test('weapon choices respect the five-slot run limit', () {
    const owned = [
      'Cane of Consequences',
      'Werthers Originals',
      'Noisy Grandkid',
      'Canvas Trolleys',
      'Thermos Tea',
    ];

    expect(GameContent.maxWeaponSlots, 5);
    expect(GameContent.canChooseUpgrade(owned, 'Bingo Blaster'), isFalse);
    expect(GameContent.canChooseUpgrade(owned, 'Thermos Tea'), isTrue);
    expect(GameContent.canChooseUpgrade(owned, 'First Aid Tin'), isTrue);
    expect(GameContent.canChooseUpgrade(owned, 'Upgraded Cane'), isTrue);
    expect(
      GameContent.availableUpgrades(owned),
      isNot(contains('Bingo Blaster')),
    );
    expect(GameContent.availableUpgrades(owned), contains('Upgraded Cane'));
  });

  test('passive choices respect the three-slot run limit', () {
    const owned = [
      'Cane of Consequences',
      'Comfy Slippers',
      'Lucky Sweater',
      'Silver Watch',
    ];

    expect(GameContent.maxPassiveSlots, 3);
    expect(GameContent.canChooseUpgrade(owned, 'Helping Hand'), isFalse);
    expect(GameContent.canChooseUpgrade(owned, 'Lucky Sweater'), isTrue);
    expect(
      GameContent.availableUpgrades(owned),
      isNot(contains('Helping Hand')),
    );
    expect(GameContent.availableUpgrades(owned), contains('Lucky Sweater'));
  });

  test('rerolls prefer new choices and fall back when the pool is small', () {
    const upgrades = [
      'Werthers Originals',
      'Noisy Grandkid',
      'Canvas Trolleys',
      'Thermos Tea',
      'Pocket Radio',
      'Bingo Blaster',
      'Garden Hose',
    ];
    final firstChoices = GameContent.rollUpgradeChoices(
      upgrades,
      const [],
      Random(1),
    );
    final rerolledChoices = GameContent.rollUpgradeChoices(
      upgrades,
      firstChoices,
      Random(2),
    );

    expect(firstChoices, hasLength(3));
    expect(rerolledChoices, hasLength(3));
    expect(rerolledChoices.toSet().intersection(firstChoices.toSet()), isEmpty);

    final smallPool = GameContent.rollUpgradeChoices(
      const ['Silver Watch', 'Lucky Sweater'],
      const ['Silver Watch', 'Lucky Sweater'],
      Random(3),
    );
    expect(smallPool, hasLength(2));
    expect(smallPool.toSet(), {'Silver Watch', 'Lucky Sweater'});
  });

  test('weapon damage increases gently from rank 1 to rank 5', () {
    final damageByRank = [
      for (var rank = 1; rank <= 5; rank++) GameContent.rankedDamage(25, rank),
    ];

    expect(damageByRank, [25, 27, 29, 31, 33]);
    expect(GameContent.rankedDamage(25, 6), 33);
  });

  test('trolley damage preserves its existing rank scaling', () {
    final damageByRank = [
      for (var rank = 1; rank <= 5; rank++) GameContent.trolleyDamage(rank),
    ];

    expect(damageByRank, [25, 30, 35, 40, 45]);
    expect(GameContent.trolleyDamage(6), 45);
  });

  test('late-game enemy pressure reaches the intended cap and spawn pace', () {
    const lateDifficultyLevel = 19;
    const latePressureStage = 3;

    expect(
      GameContent.maxEnemyCount(lateDifficultyLevel, latePressureStage),
      75,
    );
    expect(
      GameContent.enemySpawnBatchSize(lateDifficultyLevel, latePressureStage),
      7,
    );
    expect(
      GameContent.enemySpawnInterval(
        15 * 60,
        lateDifficultyLevel,
        latePressureStage,
      ),
      .55,
    );
    expect(GameContent.enemyHitRadius(.035, isBoss: false), .035);
    expect(GameContent.enemyHitRadius(.035, isBoss: true), .085);
    expect(GameContent.bossHealthMultiplier, 20);
  });

  test('boss circles provide a visible warning before becoming active', () {
    final circle = BossMagicCircle(1, 2);

    expect(circle.warningRemaining, BossMagicCircle.warningDuration);
    expect(BossMagicCircle.warningDuration, .9);
    expect(BossMagicCircle.activeDuration, greaterThan(0));
    expect(circle.damageApplied, isFalse);
  });

  test('final boss support is reliable and arrives on a short cadence', () {
    expect(GameContent.bossRifleShotInterval, .4);
    expect(GameContent.bossRifleDamage, 15);
    expect(GameContent.bossAirstrikeInterval, 8);
    expect(GameContent.bossNukeFlightDuration, 1.1);
    expect(GameContent.bossNukeDamageFraction, .1);
  });

  test('elderly rescue has enough runners to finish the final boss', () {
    const bossMaxHp = 3080.0;
    final damage = GameContent.elderRescueDamage(bossMaxHp);

    expect(GameContent.elderRescueCount, 50);
    expect(
      damage * GameContent.elderRescueCount,
      greaterThanOrEqualTo(bossMaxHp),
    );
  });

  test('elder rescuers advance toward their target and arrive', () {
    final rescuer = ElderRescuer(0, 0, 0);

    expect(rescuer.advance(1, 0), isFalse);
    expect(rescuer.x, ElderRescuer.speedPerTick);
    var arrived = false;
    for (var tick = 0; tick < 100 && !arrived; tick++) {
      arrived = rescuer.advance(1, 0);
    }

    expect(arrived, isTrue);
  });

  test('boss rifle bullets home directly to the boss', () {
    final boss = Enemy(1, 0, EnemyType.hoodie, 100, isBoss: true);
    final bullet = BossRifleBullet(0, 0, boss);

    bullet.advance();

    expect(bullet.x, BossRifleBullet.speedPerTick);
    expect(bullet.y, 0);
    expect(bullet.life, lessThan(2));
  });

  test('new XP orbs remain visible before they can be collected', () {
    final orb = Orb(0, 0, 0);

    expect(orb.isPickupReady, isFalse);
    expect(orb.xpValue, 3);
    orb.age = Orb.pickupDelay - .001;
    expect(orb.isPickupReady, isFalse);
    orb.age = Orb.pickupDelay;
    expect(orb.isPickupReady, isTrue);
    expect(Orb(0, 0, 4).xpValue, 18);
    expect(Orb(0, 0, 1).xpValue, 0);
  });

  testWidgets('upgrade overlay exposes the remaining rerolls', (tester) async {
    var rerollCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1180,
            height: 760,
            child: Stack(
              children: [
                UpgradeOverlay(
                  level: 2,
                  levels: const {},
                  choices: const [],
                  selectedIndex: 0,
                  rerollsRemaining: 3,
                  onReroll: () => rerollCount++,
                  onChoose: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final rerollButton = find.text('REROLL CHOICES  •  3 LEFT');
    expect(rerollButton, findsOneWidget);
    await tester.tap(rerollButton);
    expect(rerollCount, 1);
  });

  testWidgets('start screen clearly explains run limits and objective', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Stack(children: [StartScreenOverlay(onStart: _noop)]),
        ),
      ),
    );

    expect(find.textContaining('MAX 5 WEAPONS'), findsOneWidget);
    expect(find.textContaining('MAX 3 PASSIVES'), findsOneWidget);
    expect(find.textContaining('SURVIVE 15 MINUTES'), findsOneWidget);
    expect(find.textContaining('DEFEAT THE FINAL BOSS'), findsOneWidget);
  });

  testWidgets('start screen opens the weapons and power-ups catalogue', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(children: [StartScreenOverlay(onStart: _noop)]),
        ),
      ),
    );

    await tester.tap(find.text('VIEW WEAPONS & POWER-UPS'));
    await tester.pumpAndSettle();

    expect(find.text('WEAPONS  •  MAX 5 PER RUN'), findsOneWidget);
    expect(find.text('PASSIVES  •  MAX 3 PER RUN'), findsOneWidget);
    expect(find.text('Cane of Consequences'), findsOneWidget);
    expect(find.text('First Aid Tin'), findsOneWidget);
  });

  testWidgets('pause overlay shows owned power-up descriptions and ranks', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              PauseBanner(
                powerUps: const ['Cane of Consequences', 'Helping Hand'],
                levels: const {'Cane of Consequences': 2, 'Helping Hand': 4},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Cane of Consequences  •  RANK 2/5'), findsOneWidget);
    expect(find.text('Helping Hand  •  RANK 4/5'), findsOneWidget);
    expect(
      find.text('Increases the pickup radius for XP and rations.'),
      findsOneWidget,
    );
    expect(find.text('PRESS SPACE OR ENTER TO RESUME'), findsOneWidget);
  });

  testWidgets('final boss briefing pauses for a clear loadout explanation', (
    tester,
  ) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [BossBriefingOverlay(onContinue: () => continued = true)],
          ),
        ),
      ),
    );

    expect(find.text('FINAL BOSS BRIEFING'), findsOneWidget);
    expect(find.textContaining('Your run power-ups are gone'), findsOneWidget);
    expect(
      find.textContaining('WARPLANE AIRSTRIKE EVERY 8 SECONDS'),
      findsOneWidget,
    );
    expect(continued, isFalse);
    await tester.tap(find.text('LET’S FINISH THIS'));
    expect(continued, isTrue);
  });

  testWidgets('weapon bar includes the starting cane in its slot count', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: Stack(
              children: [
                WeaponBar(
                  title: 'WEAPONS',
                  weapons: const ['Cane of Consequences'],
                  cooldowns: const {},
                  levels: const {'Cane of Consequences': 1},
                  slotLimit: GameContent.maxWeaponSlots,
                  side: Alignment.centerRight,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('WEAPONS  1/5'), findsOneWidget);
    expect(find.text('CANE'), findsOneWidget);
  });
}

void _noop() {}
