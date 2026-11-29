import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/data/repositories/pokemon_repository.dart';
import 'package:pokedex/domain/entities/pokemon.dart';
import 'package:pokedex/domain/entities/pokemon_props.dart';
import 'package:pokedex/domain/entities/pokemon_types.dart';
import 'package:pokedex/states/pokemon/pokemon_bloc.dart';
import 'package:pokedex/states/pokemon/pokemon_event.dart';
import 'package:pokedex/states/pokemon/pokemon_state.dart';

Pokemon _pokemon(int n) => Pokemon(
      number: '$n',
      name: 'Mon$n',
      description: '',
      types: const [PokemonTypes.normal],
      image: '',
      height: '1',
      weight: '1',
      genera: '',
      eggGroups: const [],
      gender: PokemonGender(genderless: true, male: 0, female: 0),
      stats: const PokemonStats(
        attack: 1,
        specialAttack: 1,
        defense: 1,
        specialDefense: 1,
        hp: 1,
        speed: 1,
      ),
      baseExp: 1,
      evolutions: const [],
      evolutionReason: '',
    );

class _FakeRepository extends PokemonRepository {
  _FakeRepository(this.total, {this.fail = false});

  final int total;
  final bool fail;

  @override
  Future<List<Pokemon>> getAllPokemons() async =>
      [for (var i = 1; i <= total; i++) _pokemon(i)];

  @override
  Future<List<Pokemon>> getPokemons({required int limit, required int page}) async {
    if (fail) throw Exception('network');
    final start = (page - 1) * limit;
    final end = (start + limit).clamp(0, total);
    if (start >= total) return [];
    return [for (var i = start + 1; i <= end; i++) _pokemon(i)];
  }

  @override
  Future<Pokemon?> getPokemon(String number) async => _pokemon(int.parse(number));
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  test('initial state is empty and can load more', () {
    final bloc = PokemonBloc(_FakeRepository(0));
    expect(bloc.state.status, PokemonStateStatus.initial);
    expect(bloc.state.pokemons, isEmpty);
    expect(bloc.state.canLoadMore, isTrue);
    bloc.close();
  });

  test('first page loads 20 and allows more', () async {
    final bloc = PokemonBloc(_FakeRepository(45));
    bloc.add(const PokemonLoadStarted());
    await _settle();
    expect(bloc.state.status, PokemonStateStatus.loadSuccess);
    expect(bloc.state.pokemons.length, 20);
    expect(bloc.state.canLoadMore, isTrue);
    await bloc.close();
  });

  test('load more appends the next page and stops at the end', () async {
    final bloc = PokemonBloc(_FakeRepository(25));
    bloc.add(const PokemonLoadStarted());
    await _settle();
    bloc.add(PokemonLoadMoreStarted());
    await _settle();
    expect(bloc.state.pokemons.length, 25);
    expect(bloc.state.canLoadMore, isFalse);
    await bloc.close();
  });

  test('a failing repository produces loadFailure', () async {
    final bloc = PokemonBloc(_FakeRepository(10, fail: true));
    bloc.add(const PokemonLoadStarted());
    await _settle();
    expect(bloc.state.status, PokemonStateStatus.loadFailure);
    expect(bloc.state.error, isNotNull);
    await bloc.close();
  });

  test('selecting an unknown id does not change the selection', () async {
    final bloc = PokemonBloc(_FakeRepository(5));
    bloc.add(const PokemonLoadStarted());
    await _settle();
    bloc.add(const PokemonSelectChanged(pokemonId: '999'));
    await _settle();
    expect(bloc.state.selectedPokemonIndex, 0);
    await bloc.close();
  });

  test('selecting a loaded id updates the selected index', () async {
    final bloc = PokemonBloc(_FakeRepository(5));
    bloc.add(const PokemonLoadStarted());
    await _settle();
    bloc.add(const PokemonSelectChanged(pokemonId: '3'));
    await _settle();
    expect(bloc.state.selectedPokemonIndex, 2);
    expect(bloc.state.selectedPokemon.number, '3');
    await bloc.close();
  });
}
