import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/wether_cubit/weather_cubit.dart';
import '../../cubits/wether_cubit/weather_state.dart';
import '../weather_info/wether_info_screen.dart';

/// A standalone search screen (basic flow) where the user types a city name
/// and taps a button to view weather.
///
/// Navigation to [WeatherInfoScreen] is triggered via [BlocConsumer.listener]
/// on [WeatherLoaded], so the button and text field are always visible
/// regardless of the current state.
class SearchCityScreen extends StatefulWidget {
  const SearchCityScreen({super.key});

  @override
  State<SearchCityScreen> createState() => _SearchCityScreenState();
}

class _SearchCityScreenState extends State<SearchCityScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Delegates the search to [WeatherCubit] using the current text field value.
  void _search(BuildContext context) {
    context.read<WeatherCubit>().fetchWeather(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
      ),
      body: BlocConsumer<WeatherCubit, WeatherState>(
        listener: (context, state) {
          if (state is WeatherLoaded) {
            // Navigate to the info screen; pass the typed city so the screen
            // can create its own WeatherCubit and re-fetch independently
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WeatherInfoScreen(city: _controller.text.trim()),
              ),
            );
          } else if (state is WeatherError) {
            // Show a non-intrusive error banner instead of replacing the UI
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is WeatherLoading;
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud, size: 80, color: Colors.blueAccent),
                const SizedBox(height: 32),
                TextField(
                  controller: _controller,
                  // Disable the field while a request is in flight
                  enabled: !isLoading,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(context),
                  decoration: const InputDecoration(
                    labelText: 'City name',
                    hintText: 'e.g. Delhi, London, New York',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    // Disable the button while loading to prevent duplicate requests
                    onPressed: isLoading ? null : () => _search(context),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Check Weather',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
