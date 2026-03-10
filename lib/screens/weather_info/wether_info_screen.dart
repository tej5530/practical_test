import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/wether_cubit/weather_cubit.dart';
import '../../cubits/wether_cubit/weather_state.dart';
import '../../models/weather_data.dart';
import '../../repositories/weather_repository.dart';

/// Displays current weather for a given [city].
///
/// Creates its own [WeatherCubit] instance scoped to this screen, so
/// multiple city screens can be open simultaneously without shared state.
/// Automatically triggers a fetch when the screen is first built.
class WeatherInfoScreen extends StatelessWidget {
  final String city;

  const WeatherInfoScreen({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Provide a fresh WeatherCubit and immediately trigger the API call
      create: (ctx) => WeatherCubit(
        repository: ctx.read<WeatherRepository>(),
      )..fetchWeather(city),
      child: BlocBuilder<WeatherCubit, WeatherState>(
        builder: (context, state) {
          return switch (state) {
            // Show a loading indicator while the API call is in flight
            WeatherInitial() || WeatherLoading() => Scaffold(
                appBar: AppBar(title: Text(city), centerTitle: true),
                body: const Center(child: CircularProgressIndicator()),
              ),
            // Delegate rendering to the content widget once data is available
            WeatherLoaded(:final data) => _WeatherContent(data: data),
            // Show the error message with a retry button
            WeatherError(:final message) => Scaffold(
                appBar: AppBar(title: Text(city), centerTitle: true),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          // Re-trigger the same fetch on retry
                          onPressed: () =>
                              context.read<WeatherCubit>().fetchWeather(city),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          };
        },
      ),
    );
  }
}

/// Renders the full weather detail layout once [WeatherData] is available.
class _WeatherContent extends StatelessWidget {
  final WeatherData data;

  const _WeatherContent({required this.data});

  /// Converts an API temperature value from Kelvin to Celsius.
  double _kelvinToCelsius(double kelvin) => kelvin - 273.15;

  /// Formats a nullable Kelvin value as a Celsius string, e.g. "28.5°C".
  String _formatTemp(double? kelvin) =>
      kelvin != null ? '${_kelvinToCelsius(kelvin).toStringAsFixed(1)}°C' : '--';

  /// Converts a Unix timestamp (seconds) to a HH:MM string in local time.
  String _formatTime(int? timestamp) {
    if (timestamp == null) return '--';
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final weather = data.weather?.firstOrNull;
    final main = data.main;
    final wind = data.wind;

    // Build the icon URL using the code from the API response
    final iconCode = weather?.icon ?? '01d';
    final iconUrl = 'https://openweathermap.org/img/wn/$iconCode@2x.png';

    // Show "City, Country" in the AppBar title when available
    final title = data.name != null
        ? '${data.name}${data.sys?.country != null ? ', ${data.sys!.country}' : ''}'
        : 'Weather Info';

    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Hero card: icon, temperature, condition, feels-like ──────────
            Card(
              color: Colors.blueAccent,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                child: Column(
                  children: [
                    Image.network(
                      iconUrl,
                      width: 80,
                      height: 80,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.cloud, size: 80, color: Colors.white),
                    ),
                    Text(
                      _formatTemp(main?.temp),
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      weather?.description?.toUpperCase() ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Feels like ${_formatTemp(main?.feelsLike)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Row 1: Min temp / Max temp / Humidity ────────────────────────
            Row(
              children: [
                _StatCard(icon: Icons.arrow_downward, label: 'Min', value: _formatTemp(main?.tempMin), color: Colors.blue),
                const SizedBox(width: 12),
                _StatCard(icon: Icons.arrow_upward, label: 'Max', value: _formatTemp(main?.tempMax), color: Colors.orange),
                const SizedBox(width: 12),
                _StatCard(icon: Icons.water_drop, label: 'Humidity', value: '${main?.humidity ?? '--'}%', color: Colors.teal),
              ],
            ),
            const SizedBox(height: 12),

            // ── Row 2: Wind speed / Visibility / Pressure ────────────────────
            Row(
              children: [
                _StatCard(icon: Icons.air, label: 'Wind', value: '${wind?.speed?.toStringAsFixed(1) ?? '--'} m/s', color: Colors.green),
                const SizedBox(width: 12),
                _StatCard(
                  icon: Icons.visibility,
                  label: 'Visibility',
                  // API returns visibility in metres; convert to kilometres
                  value: data.visibility != null ? '${(data.visibility! / 1000).toStringAsFixed(1)} km' : '--',
                  color: Colors.purple,
                ),
                const SizedBox(width: 12),
                _StatCard(icon: Icons.speed, label: 'Pressure', value: '${main?.pressure ?? '--'} hPa', color: Colors.red),
              ],
            ),
            const SizedBox(height: 12),

            // ── Sunrise / Sunset ─────────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SunTime(icon: Icons.wb_sunny, label: 'Sunrise', time: _formatTime(data.sys?.sunrise)),
                    const SizedBox(width: 8),
                    _SunTime(icon: Icons.nightlight_round, label: 'Sunset', time: _formatTime(data.sys?.sunset)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A compact card showing a single weather metric (icon + value + label).
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays a sunrise or sunset time with an icon and label.
class _SunTime extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;

  const _SunTime({required this.icon, required this.label, required this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.amber),
        const SizedBox(height: 8),
        Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
