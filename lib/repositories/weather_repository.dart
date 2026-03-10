import '../core/network/api_service.dart';
import '../models/weather_data.dart';

/// Fetches weather data from the OpenWeatherMap API.
///
/// Base URL: https://api.openweathermap.org/data/2.5/weather
/// Temperatures returned by the API are in Kelvin.
class WeatherRepository {
  final ApiService _apiService;

  /// OpenWeatherMap API key. Replace with your own key for production use.
  static const _apiKey = 'd7b950541d7264a3b3df80a8b6f2cbf7';

  WeatherRepository({required ApiService apiService}) : _apiService = apiService;

  /// Fetches current weather for [city] and returns a [WeatherData] object.
  ///
  /// Throws an [ApiException] if the city is not found or the network fails.
  Future<WeatherData> getWeatherByCity(String city) async {
    final response = await _apiService.get('?q=$city&appid=$_apiKey');
    return WeatherData.fromJson(response as Map<String, dynamic>);
  }
}
