import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:practical_test/cubits/city_cubit/city_cubit.dart';
import 'package:practical_test/cubits/city_cubit/city_state.dart';
import 'package:practical_test/repositories/city_repository.dart';

import 'city_cubit_test.mocks.dart';

@GenerateMocks([CityRepository])
void main() {
  late MockCityRepository mockRepository;

  setUp(() {
    mockRepository = MockCityRepository();
  });

  group('CityCubit', () {
    test('initial state is CityInitial', () {
      final cubit = CityCubit(repository: mockRepository);
      expect(cubit.state, isA<CityInitial>());
      cubit.close();
    });

    // Test 1 — loadCities emits CityLoaded with persisted list
    blocTest<CityCubit, CityState>(
      'loadCities emits CityLoaded with cities from repository',
      build: () {
        when(mockRepository.getCities()).thenReturn(['Delhi', 'London']);
        return CityCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadCities(),
      expect: () => [
        predicate<CityState>((s) =>
            s is CityLoaded &&
            s.cities.length == 2 &&
            s.cities.contains('Delhi') &&
            s.cities.contains('London') &&
            !s.isActionMode),
      ],
    );

    // Test 2 — addCity saves and emits updated list
    blocTest<CityCubit, CityState>(
      'addCity appends city and persists it',
      build: () {
        when(mockRepository.getCities()).thenReturn(['Delhi']);
        when(mockRepository.saveCities(any)).thenAnswer((_) async {});
        return CityCubit(repository: mockRepository);
      },
      seed: () => const CityLoaded(cities: ['Delhi']),
      act: (cubit) => cubit.addCity('London'),
      expect: () => [
        predicate<CityState>((s) =>
            s is CityLoaded &&
            s.cities.length == 2 &&
            s.cities.last == 'London'),
      ],
      verify: (_) {
        verify(mockRepository.saveCities(['Delhi', 'London'])).called(1);
      },
    );

    // Test 3 — addCity ignores duplicates
    blocTest<CityCubit, CityState>(
      'addCity does not add duplicate city',
      build: () => CityCubit(repository: mockRepository),
      seed: () => const CityLoaded(cities: ['Delhi']),
      act: (cubit) => cubit.addCity('Delhi'),
      expect: () => [],
      verify: (_) => verifyNever(mockRepository.saveCities(any)),
    );

    // Test 4 — addCity ignores blank input
    blocTest<CityCubit, CityState>(
      'addCity ignores blank input',
      build: () => CityCubit(repository: mockRepository),
      seed: () => const CityLoaded(cities: ['Delhi']),
      act: (cubit) => cubit.addCity('   '),
      expect: () => [],
      verify: (_) => verifyNever(mockRepository.saveCities(any)),
    );

    // Test 5 — enableActionMode sets action mode with first city selected
    blocTest<CityCubit, CityState>(
      'enableActionMode enters action mode with city selected',
      build: () => CityCubit(repository: mockRepository),
      seed: () => const CityLoaded(cities: ['Delhi', 'London']),
      act: (cubit) => cubit.enableActionMode('Delhi'),
      expect: () => [
        predicate<CityState>((s) =>
            s is CityLoaded &&
            s.isActionMode &&
            s.selected.contains('Delhi') &&
            s.selected.length == 1),
      ],
    );

    // Test 6 — toggleSelection adds and removes cities
    blocTest<CityCubit, CityState>(
      'toggleSelection adds unselected city',
      build: () => CityCubit(repository: mockRepository),
      seed: () => const CityLoaded(
        cities: ['Delhi', 'London'],
        selected: {'Delhi'},
        isActionMode: true,
      ),
      act: (cubit) => cubit.toggleSelection('London'),
      expect: () => [
        predicate<CityState>((s) =>
            s is CityLoaded &&
            s.selected.contains('Delhi') &&
            s.selected.contains('London')),
      ],
    );

    blocTest<CityCubit, CityState>(
      'toggleSelection exits action mode when last city is deselected',
      build: () => CityCubit(repository: mockRepository),
      seed: () => const CityLoaded(
        cities: ['Delhi'],
        selected: {'Delhi'},
        isActionMode: true,
      ),
      act: (cubit) => cubit.toggleSelection('Delhi'),
      expect: () => [
        predicate<CityState>((s) => s is CityLoaded && !s.isActionMode && s.selected.isEmpty),
      ],
    );

    // Test 7 — exitActionMode clears selection and action mode
    blocTest<CityCubit, CityState>(
      'exitActionMode clears action mode and selection',
      build: () => CityCubit(repository: mockRepository),
      seed: () => const CityLoaded(
        cities: ['Delhi', 'London'],
        selected: {'Delhi'},
        isActionMode: true,
      ),
      act: (cubit) => cubit.exitActionMode(),
      expect: () => [
        predicate<CityState>((s) =>
            s is CityLoaded && !s.isActionMode && s.selected.isEmpty),
      ],
    );

    // Test 8 — deleteSelected removes selected cities and persists
    blocTest<CityCubit, CityState>(
      'deleteSelected removes selected cities and calls saveCities',
      build: () {
        when(mockRepository.saveCities(any)).thenAnswer((_) async {});
        return CityCubit(repository: mockRepository);
      },
      seed: () => const CityLoaded(
        cities: ['Delhi', 'London', 'Tokyo'],
        selected: {'Delhi', 'Tokyo'},
        isActionMode: true,
      ),
      act: (cubit) => cubit.deleteSelected(),
      expect: () => [
        predicate<CityState>((s) =>
            s is CityLoaded &&
            s.cities.length == 1 &&
            s.cities.first == 'London' &&
            !s.isActionMode),
      ],
      verify: (_) {
        verify(mockRepository.saveCities(['London'])).called(1);
      },
    );
  });
}
