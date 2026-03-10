import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/api_service.dart';
import 'cubits/city_cubit/city_cubit.dart';
import 'repositories/city_repository.dart';
import 'repositories/weather_repository.dart';
import 'screens/city_list/city_list_screen.dart';

/// Entry point. Initialises SharedPreferences and wires up all dependencies
/// before the widget tree is built.
void main() async {
  // Required before any platform channel calls (e.g. SharedPreferences).
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  final cityRepository = CityRepository(prefs);
  final weatherRepository = WeatherRepository(
    apiService: ApiService(
      baseUrl: 'https://api.openweathermap.org/data/2.5/weather',
    ),
  );

  runApp(MyApp(cityRepository: cityRepository, weatherRepository: weatherRepository));
}

/// Root widget. Provides repositories and the top-level [CityCubit] to the
/// entire widget tree via [MultiRepositoryProvider] and [BlocProvider].
///
/// [WeatherCubit] is NOT provided here — each [WeatherInfoScreen] creates
/// its own instance so city weather screens are fully independent.
class MyApp extends StatelessWidget {
  final CityRepository cityRepository;
  final WeatherRepository weatherRepository;

  const MyApp({
    super.key,
    required this.cityRepository,
    required this.weatherRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // Make CityRepository accessible anywhere below via context.read<CityRepository>()
        RepositoryProvider.value(value: cityRepository),
        // Make WeatherRepository accessible to WeatherInfoScreen's local cubit
        RepositoryProvider.value(value: weatherRepository),
      ],
      child: BlocProvider(
        // Create CityCubit and immediately load the persisted city list
        create: (_) => CityCubit(repository: cityRepository)..loadCities(),
        child: MaterialApp(
          title: 'Weather App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
            useMaterial3: true,
          ),
          home: const CityListScreen(),
        ),
      ),
    );
  }
}
