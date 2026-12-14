import 'package:flutter_test/flutter_test.dart';
import 'package:grandpa_survivors/game_content.dart';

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
      expect(GameContent.upgradeNames, contains(name));
    }
  });
}
