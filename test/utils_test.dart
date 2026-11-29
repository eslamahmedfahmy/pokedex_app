import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/utils.dart';
import 'package:pokedex/domain/entities/pokemon_types.dart';
import 'package:pokedex/utils/string.dart';

void main() {
  group('removeTrailingZero', () {
    test('drops the decimal part for whole numbers', () {
      expect(removeTrailingZero(7.0), '7');
    });

    test('keeps up to two decimals', () {
      expect(removeTrailingZero(6.9), '6.9');
      expect(removeTrailingZero(1.256), '1.26');
    });
  });

  test('getEnumValue returns the enum member name', () {
    expect(getEnumValue(PokemonTypes.fire), 'fire');
  });

  group('PokemonTypes', () {
    test('value is capitalized', () {
      expect(PokemonTypes.grass.value, 'Grass');
    });

    test('parse is case-insensitive', () {
      expect(PokemonTypesX.parse('Fire'), PokemonTypes.fire);
      expect(PokemonTypesX.parse('WATER'), PokemonTypes.water);
    });

    test('parse falls back to unknown', () {
      expect(PokemonTypesX.parse('not-a-type'), PokemonTypes.unknown);
    });

    test('every type has a color', () {
      for (final type in PokemonTypes.values) {
        expect(() => type.color, returnsNormally);
      }
    });

    test('effectiveness map holds the damage multipliers taken by the type', () {
      expect(PokemonTypes.fire.effectiveness[PokemonTypes.water], 2.0);
      expect(PokemonTypes.fire.effectiveness[PokemonTypes.grass], 0.5);
    });
  });
}
