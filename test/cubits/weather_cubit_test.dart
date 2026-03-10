import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:practical_test/cubits/wether_cubit/weather_cubit.dart';
import 'package:practical_test/cubits/wether_cubit/weather_state.dart';
import 'package:practical_test/models/weather_data.dart';
import 'package:practical_test/repositories/weather_repository.dart';

import 'weather_cubit_test.mocks.dart';

@GenerateMocks([WeatherRepository])
void main() {
  late MockWeatherRepository mockRepository;

  // Minimal WeatherData that mirrors the real API response shape
  final testWeatherData = WeatherData(
    name: 'Delhi',
    main: Main(
      temp: 308.15,      // 35 °C in Kelvin
      feelsLike: 310.15, // 37 °C
      tempMin: 305.15,
      tempMax: 311.15,
      humidity: 40,
      pressure: 1005,
    ),
    weather: [
      Weather(
        id: 800,
        main: 'Clear',
        description: 'clear sky',
        icon: '01d',
      ),
    ],
    wind: Wind(speed: 3.5, deg: 180),
    visibility: 10000,
    sys: Sys(country: 'IN', sunrise: 1700000000, sunset: 1700043200),
  );

  setUp(() {
    mockRepository = MockWeatherRepository();
  });

  group('WeatherCubit', () {
    test('initial state is WeatherInitial', () {
      final cubit = WeatherCubit(repository: mockRepository);
      expect(cubit.state, isA<WeatherInitial>());
      cubit.close();
    });

    // Test 1 — success path
    blocTest<WeatherCubit, WeatherState>(
      'emits [WeatherLoading, WeatherLoaded] on successful fetch',
      build: () {
        when(mockRepository.getWeatherByCity('Delhi'))
            .thenAnswer((_) async => testWeatherData);
        return WeatherCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.fetchWeather('Delhi'),
      expect: () => [
        isA<WeatherLoading>(),
        isA<WeatherLoaded>(),
      ],
      verify: (_) {
        verify(mockRepository.getWeatherByCity('Delhi')).called(1);
      },
    );

    // Test 2 — failure path
    blocTest<WeatherCubit, WeatherState>(
      'emits [WeatherLoading, WeatherError] when repository throws',
      build: () {
        when(mockRepository.getWeatherByCity(any))
            .thenThrow(Exception('City not found'));
        return WeatherCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.fetchWeather('UnknownCity'),
      expect: () => [
        isA<WeatherLoading>(),
        isA<WeatherError>(),
      ],
      verify: (_) {
        verify(mockRepository.getWeatherByCity('UnknownCity')).called(1);
      },
    );

    // Test 3 — WeatherLoaded carries correct data
    blocTest<WeatherCubit, WeatherState>(
      'WeatherLoaded contains correct city, temperature and description',
      build: () {
        when(mockRepository.getWeatherByCity('Delhi'))
            .thenAnswer((_) async => testWeatherData);
        return WeatherCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.fetchWeather('Delhi'),
      expect: () => [
        isA<WeatherLoading>(),
        predicate<WeatherState>((state) {
          if (state is! WeatherLoaded) return false;
          final d = state.data;
          return d.name == 'Delhi' &&
              d.main?.temp == 308.15 &&
              d.main?.humidity == 40 &&
              d.weather?.first.description == 'clear sky' &&
              d.sys?.country == 'IN';
        }),
      ],
    );

    // Test 4 — blank city is ignored (no emissions)
    blocTest<WeatherCubit, WeatherState>(
      'emits nothing when city is blank',
      build: () => WeatherCubit(repository: mockRepository),
      act: (cubit) => cubit.fetchWeather('   '),
      expect: () => [],
      verify: (_) {
        verifyNever(mockRepository.getWeatherByCity(any));
      },
    );

    // Test 5 — error message is propagated correctly
    blocTest<WeatherCubit, WeatherState>(
      'WeatherError contains the exception message',
      build: () {
        when(mockRepository.getWeatherByCity(any))
            .thenThrow(Exception('Network error'));
        return WeatherCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.fetchWeather('Delhi'),
      expect: () => [
        isA<WeatherLoading>(),
        predicate<WeatherState>((state) =>
            state is WeatherError && state.message.contains('Network error')),
      ],
    );
  });
}
