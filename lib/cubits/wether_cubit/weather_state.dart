import 'package:practical_test/models/weather_data.dart';

/// All possible states for [WeatherCubit].
sealed class WeatherState {
  const WeatherState();
}

/// No fetch has been triggered yet.
class WeatherInitial extends WeatherState {
  const WeatherInitial();
}

/// A weather fetch is in progress.
class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

/// The fetch completed successfully. [data] holds the full API response.
class WeatherLoaded extends WeatherState {
  final WeatherData data;

  const WeatherLoaded(this.data);
}

/// The fetch failed. [message] contains the error description.
class WeatherError extends WeatherState {
  final String message;

  const WeatherError(this.message);
}
