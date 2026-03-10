import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/weather_repository.dart';
import 'weather_state.dart';

/// Fetches current weather for a city and exposes it through [WeatherState].
///
/// Each [WeatherInfoScreen] creates its own instance of this cubit so that
/// multiple city screens can coexist independently.
class WeatherCubit extends Cubit<WeatherState> {
  final WeatherRepository _repository;

  WeatherCubit({required WeatherRepository repository})
      : _repository = repository,
        super(const WeatherInitial());

  /// Fetches weather for [city] from the API.
  ///
  /// Emits [WeatherLoading] immediately, then either [WeatherLoaded] on
  /// success or [WeatherError] if the request fails.
  /// Blank [city] values are silently ignored.
  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) return;

    emit(const WeatherLoading());
    try {
      final data = await _repository.getWeatherByCity(city.trim());
      emit(WeatherLoaded(data));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }
}
