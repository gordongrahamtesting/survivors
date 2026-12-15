import 'package:flutter/material.dart';

import 'game_content.dart';

class Hud extends StatelessWidget {
  const Hud({
    super.key,
    required this.level,
    required this.xp,
    required this.xpToLevel,
    required this.hp,
    required this.kills,
    required this.elapsed,
  });
  final int level, xp, xpToLevel, hp, kills;
  final double elapsed;
  @override
  Widget build(BuildContext context) {
    final displayedHp = hp.clamp(0, 100);
    final minutes = (elapsed ~/ 60).toString().padLeft(2, '0');
    final seconds = (elapsed % 60).floor().toString().padLeft(2, '0');
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 15),
        decoration: BoxDecoration(
          color: const Color(0xff121820).withValues(alpha: .92),
          border: Border(
            bottom: BorderSide(color: Colors.white.withValues(alpha: .07)),
          ),
        ),
        child: Row(
          children: [
            const Text(
              'GRANDPA',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                color: Color(0xffffc15b),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'SURVIVORS (version 2.6.7)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            _Stat(label: 'RUN TIME', value: '$minutes:$seconds'),
            const SizedBox(width: 30),
            _Stat(label: 'KILLS', value: '$kills'),
            const SizedBox(width: 30),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'LEVEL $level  •  XP $xp / $xpToLevel',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  width: 190,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (xp / xpToLevel).clamp(0.0, 1.0),
                      minHeight: 6,
                      color: const Color(0xffe6a84d),
                      backgroundColor: Colors.white12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),
            SizedBox(
              width: 100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VITALITY  $displayedHp%',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: displayedHp / 100,
                      minHeight: 6,
                      color: const Color(0xff7fc87f),
                      backgroundColor: Colors.white12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          letterSpacing: 1.2,
          color: Colors.white38,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ],
  );
}

class WeaponBar extends StatelessWidget {
  const WeaponBar({
    super.key,
    required this.title,
    required this.weapons,
    required this.cooldowns,
    required this.levels,
    this.slotLimit,
    this.bottom = 13,
    required this.side,
  });
  final String title;
  final List<String> weapons;
  final Map<String, double> cooldowns;
  final Map<String, int> levels;
  final int? slotLimit;
  final double bottom;
  final Alignment side;

  double _duration(String weapon) {
    if (weapon == 'Canvas Trolleys') return 10;
    final definition = GameContent.find(weapon);
    return definition is WeaponDefinition ? definition.cooldown : 2;
  }

  String _icon(String weapon) {
    return GameContent.find(weapon)?.icon ?? '⌁';
  }

  String _label(String weapon) {
    return GameContent.find(weapon)?.label ?? 'ITEM';
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: bottom,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: side,
            child: Text(
              slotLimit == null
                  ? title
                  : '$title  ${weapons.length}/$slotLimit',
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.4,
                color: Colors.white38,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Align(
            alignment: side,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: weapons.map((weapon) {
                final cooldown = cooldowns[weapon] ?? 0;
                final progress = (cooldown / _duration(weapon)).clamp(0.0, 1.0);
                final color = weapon == 'Noisy Grandkid'
                    ? const Color(0xffcf6c68)
                    : weapon == 'Werthers Originals'
                    ? const Color(0xffe6a84d)
                    : weapon == 'Canvas Trolleys'
                    ? const Color(0xff91ad83)
                    : weapon == 'Comfy Slippers'
                    ? const Color(0xffb98d68)
                    : weapon == 'Thermos Tea'
                    ? const Color(0xffc88c62)
                    : weapon == 'Reading Glasses'
                    ? const Color(0xff9ca8d4)
                    : weapon == 'Pocket Radio'
                    ? const Color(0xffd4b35e)
                    : weapon == 'Birdseed Satchel'
                    ? const Color(0xffc7d27b)
                    : weapon == 'Newspaper Whirl'
                    ? const Color(0xffd4d0c3)
                    : const Color(0xff8cb8c8);
                return Container(
                  width: 68,
                  height: 68,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xff111820).withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: color.withValues(alpha: .75),
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 4,
                        color: Colors.white.withValues(alpha: .82),
                        backgroundColor: Colors.white.withValues(alpha: .08),
                      ),
                      Text(
                        _icon(weapon),
                        style: TextStyle(
                          fontSize: 28,
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        child: Text(
                          _label(weapon),
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            letterSpacing: .7,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 1,
                        child: Text(
                          '${levels[weapon] ?? 1}/5',
                          style: const TextStyle(
                            fontSize: 8,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class PauseBanner extends StatelessWidget {
  const PauseBanner({super.key, required this.powerUps, required this.levels});
  final List<String> powerUps;
  final Map<String, int> levels;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 620, maxHeight: 600),
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xff1a222b).withValues(alpha: .98),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffffc15b), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'PAUSED',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Color(0xffffc15b),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'CURRENT POWER-UPS  •  ${powerUps.length}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: powerUps.map((name) {
                  final definition = GameContent.find(name);
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xff111820),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          definition?.icon ?? '•',
                          style: const TextStyle(
                            color: Color(0xffffc15b),
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$name  •  RANK ${levels[name] ?? 1}/5',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                GameContent.description(name),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'PRESS SPACE OR ENTER TO RESUME',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    ),
  );
}

class BossBriefingOverlay extends StatelessWidget {
  const BossBriefingOverlay({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ColoredBox(
      color: const Color(0xff0c1015).withValues(alpha: .92),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xff1a222b),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xffffc15b), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'FINAL BOSS BRIEFING',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xffffc15b),
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'The Giant Teen is here! Your run power-ups are gone, but '
                'Grandpa has a new plan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, height: 1.5),
              ),
              const SizedBox(height: 14),
              const Text(
                'AUTO-LOCK RIFLE  •  WARPLANE AIRSTRIKE EVERY 8 SECONDS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xffffd681),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Move to dodge the Giant Teen while the rifle and air support '
                'do the hard work.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: onContinue,
                child: const Text('LET’S FINISH THIS'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _showPowerUpCatalogue(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    backgroundColor: const Color(0xff1a222b),
    title: const Text(
      'WEAPONS & POWER-UPS',
      style: TextStyle(
        color: Color(0xffffc15b),
        fontWeight: FontWeight.w900,
        letterSpacing: 1,
      ),
    ),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _CatalogueHeading('WEAPONS  •  MAX 5 PER RUN'),
            for (final item in GameContent.definitions.where(
              (item) => item.kind == ContentKind.weapon,
            ))
              _CatalogueItem(item: item),
            const SizedBox(height: 12),
            const _CatalogueHeading('PASSIVES  •  MAX 3 PER RUN'),
            for (final item in GameContent.definitions.where(
              (item) => item.kind == ContentKind.passive,
            ))
              _CatalogueItem(item: item),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('CLOSE'),
      ),
    ],
  ),
);

class _CatalogueHeading extends StatelessWidget {
  const _CatalogueHeading(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Text(
      title,
      style: const TextStyle(
        color: Color(0xffffc15b),
        fontWeight: FontWeight.bold,
        fontSize: 11,
        letterSpacing: 1,
      ),
    ),
  );
}

class _CatalogueItem extends StatelessWidget {
  const _CatalogueItem({required this.item});
  final ContentDefinition item;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: SizedBox(
      width: 28,
      child: Text(
        item.icon,
        style: const TextStyle(color: Colors.white, fontSize: 20),
      ),
    ),
    title: Text(
      item.name,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    subtitle: Text(
      GameContent.description(item.name),
      style: const TextStyle(color: Colors.white70, height: 1.25),
    ),
  );
}

class StartScreenOverlay extends StatelessWidget {
  const StartScreenOverlay({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Container(
      color: const Color(0xff0c1015).withValues(alpha: .94),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xff1a222b),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xffffc15b), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'GRANDPA SURVIVORS',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: Color(0xffffc15b),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Defend the park from unruly visitors!',
                  style: TextStyle(
                    color: Colors.white70,
                    letterSpacing: 1,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'RUN RULES',
                  style: TextStyle(
                    color: Color(0xffffc15b),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'MAX 5 WEAPONS  •  MAX 3 PASSIVES\n'
                  'SURVIVE 15 MINUTES  •  DEFEAT THE FINAL BOSS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffffc15b),
                    foregroundColor: const Color(0xff0c1015),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                  onPressed: onStart,
                  child: const Text(
                    'CLICK OR PRESS START',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _showPowerUpCatalogue(context),
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('VIEW WEAPONS & POWER-UPS'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: .7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    super.key,
    required this.level,
    required this.kills,
    required this.elapsed,
    required this.won,
    required this.onRestart,
  });
  final int level, kills;
  final double elapsed;
  final bool won;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Container(
      color: const Color(0xff0c1015).withValues(alpha: .9),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xff1a222b),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xffd96d62), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  won ? 'PARK SECURED!' : 'GAME OVER',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: won
                        ? const Color(0xffffc15b)
                        : const Color(0xffef8b79),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'RUN TIME ${_formatDuration(elapsed)}',
                  style: const TextStyle(
                    color: Colors.white70,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'LEVEL $level  •  KILLS $kills',
                  style: const TextStyle(
                    color: Colors.white70,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onRestart,
                  child: const Text('TRY AGAIN'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _formatDuration(double elapsed) {
  final minutes = (elapsed ~/ 60).toString().padLeft(2, '0');
  final seconds = (elapsed % 60).floor().toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

class UpgradeOverlay extends StatelessWidget {
  const UpgradeOverlay({
    super.key,
    required this.level,
    required this.levels,
    required this.choices,
    required this.selectedIndex,
    required this.rerollsRemaining,
    required this.onReroll,
    required this.onChoose,
  });
  final int level;
  final Map<String, int> levels;
  final List<String> choices;
  final int selectedIndex;
  final int rerollsRemaining;
  final VoidCallback onReroll;
  final ValueChanged<String> onChoose;

  String _title(String weapon) {
    final rank = levels[weapon] ?? 0;
    return rank == 0 ? weapon : 'Improved $weapon';
  }

  String _rank(String weapon) => '${levels[weapon] ?? 0}/5';

  Widget _choiceCard(String weapon, bool isFocused) {
    switch (weapon) {
      case 'Werthers Originals':
        return _card(
          '◉',
          weapon,
          'Fires a candy projectile at a nearby enemy.',
          const Color(0xffd98f4a),
          isFocused,
        );
      case 'Upgraded Cane':
        return _card(
          '⌁',
          weapon,
          'Replaces the cane with a longer, wider melee swing.',
          const Color(0xff77a8bd),
          isFocused,
        );
      case 'Noisy Grandkid':
        return _card(
          '↻',
          weapon,
          'Launches a slow, loud projectile at a nearby enemy.',
          const Color(0xffcf6c68),
          isFocused,
        );
      case 'Canvas Trolleys':
        return _card(
          '▣',
          weapon,
          'Five carts orbit grandpa and damage enemies on contact; upgrades spin faster.',
          const Color(0xff91ad83),
          isFocused,
        );
      case 'Thermos Tea':
        return _card(
          '☕',
          weapon,
          'Targets an enemy and damages enemies in a large hot splash.',
          const Color(0xffc88c62),
          isFocused,
        );
      case 'Reading Glasses':
        return _card(
          '⌕',
          weapon,
          'A passive upgrade; currently has no additional combat effect.',
          const Color(0xff9ca8d4),
          isFocused,
        );
      case 'Pocket Radio':
        return _card(
          '♫',
          weapon,
          'Stuns every enemy around grandpa for 2.5 seconds.',
          const Color(0xffd4b35e),
          isFocused,
        );
      case 'Comfy Slippers':
        return _card(
          '靴',
          weapon,
          'Increases grandpa’s movement speed.',
          const Color(0xffb98d68),
          isFocused,
        );
      case 'Helping Hand':
        return _card(
          '☝',
          weapon,
          'Increases the pickup radius for XP and rations.',
          const Color(0xffd5a56a),
          isFocused,
        );
      case 'Lucky Sweater':
        return _card(
          '♥',
          weapon,
          'Increases maximum health and reduces enemy contact damage.',
          const Color(0xffd27d88),
          isFocused,
        );
      case 'Silver Watch':
        return _card(
          '◷',
          weapon,
          'Reduces weapon cooldowns by 10% per rank.',
          const Color(0xffb5c5d6),
          isFocused,
        );
      case 'Bingo Blaster':
        return _card(
          '✦',
          weapon,
          'Fires five random-direction bingo balls.',
          const Color(0xffd8b15f),
          isFocused,
        );
      case 'Garden Hose':
        return _card(
          '≈',
          weapon,
          'Fires eight water shots clockwise in all directions.',
          const Color(0xff70b6c4),
          isFocused,
        );
      case 'Birdseed Satchel':
        return _card(
          '❋',
          weapon,
          'Tosses a homing pouch of birdseed at a nearby visitor.',
          const Color(0xffc7d27b),
          isFocused,
        );
      case 'Newspaper Whirl':
        return _card(
          '▤',
          weapon,
          'Sends a spinning ring of folded papers out from grandpa.',
          const Color(0xffd4d0c3),
          isFocused,
        );
      case 'First Aid Tin':
        return _card(
          '✚',
          weapon,
          'Restores 1 health every 30 seconds; ranks improve recovery frequency.',
          const Color(0xff83c58a),
          isFocused,
        );
      case 'Polished Cane':
        return _card(
          '⌁',
          weapon,
          'Improves damage from all of grandpa’s weapons.',
          const Color(0xffc28a5c),
          isFocused,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _card(
    String icon,
    String weapon,
    String copy,
    Color color,
    bool isFocused,
  ) {
    final isPassive =
        weapon == 'Comfy Slippers' ||
        weapon == 'Reading Glasses' ||
        weapon == 'Helping Hand' ||
        weapon == 'Lucky Sweater' ||
        weapon == 'Silver Watch' ||
        weapon == 'First Aid Tin' ||
        weapon == 'Polished Cane';
    return _Card(
      icon: icon,
      title: _title(weapon),
      copy: '${isPassive ? 'PASSIVE' : 'WEAPON'}  •  $copy  ${_rank(weapon)}',
      color: color,
      isFocused: isFocused,
      onTap: () => onChoose(weapon),
    );
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Container(
      color: const Color(0xff0c1015).withValues(alpha: .86),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'A LITTLE SOMETHING EXTRA',
                style: TextStyle(
                  color: Color(0xffffc15b),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'LEVEL $level',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'WEAPON RANKS ADD 8% DAMAGE EACH',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: List.generate(choices.length, (index) {
                  return _choiceCard(choices[index], index == selectedIndex);
                }),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: rerollsRemaining > 0 ? onReroll : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff3d4652),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                ),
                child: Text(
                  'REROLL CHOICES  •  $rerollsRemaining LEFT',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.icon,
    required this.title,
    required this.copy,
    required this.color,
    required this.isFocused,
    required this.onTap,
  });
  final String icon, title, copy;
  final Color color;
  final bool isFocused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 182,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isFocused ? const Color(0xff222e3d) : const Color(0xff18212a),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isFocused ? Colors.white : color.withValues(alpha: .55),
            width: isFocused ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: TextStyle(fontSize: 28, color: color)),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              copy,
              maxLines: 4,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white60,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              isFocused ? 'PRESS A TO SELECT  →' : 'SELECT  →',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: isFocused ? const Color(0xffffc15b) : color,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
