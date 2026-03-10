# Weather App — Flutter

A Flutter weather application that lets users maintain a persistent list of cities and view real-time weather information for each one. Built with **Cubit** state management and the **OpenWeatherMap API**.

---

## Features

### City List (Home Screen)
- Displays all saved cities as tappable cards
- **Add** a new city via the FAB (`+` button)
- **Long-press** any card to enter multi-select (action) mode
- In action mode, tap cards to toggle selection; press the delete icon to remove selected cities
- Pressing the system back button exits action mode without deleting
- City list is **persisted** across app restarts using `SharedPreferences`

### Add City Screen
- Text field with validation (rejects blanks and duplicates)
- Submits via button tap or keyboard done action

### Weather Info Screen
- Fetches live weather for the selected city on open
- Displays: temperature (°C), weather condition & icon, feels-like, min/max, humidity, wind speed, visibility, pressure, sunrise and sunset times
- Shows a **Retry** button on network or API errors

---

## Architecture

The project follows a layered architecture:

```
lib/
├── core/
│   └── network/
│       └── api_service.dart          # Generic HTTP client (GET/POST/PUT/DELETE)
│
├── models/
│   ├── item_model.dart               # Generic item data model
│   └── weather_data.dart             # OpenWeatherMap API response model
│
├── repositories/
│   ├── city_repository.dart          # Persists city list via SharedPreferences
│   ├── weather_repository.dart       # Fetches weather from OpenWeatherMap
│   └── item_repository.dart          # Generic item CRUD operations
│
├── cubits/
│   ├── city_cubit/
│   │   ├── city_cubit.dart           # City list + action mode logic
│   │   └── city_state.dart           # CityInitial | CityLoaded
│   ├── wether_cubit/
│   │   ├── weather_cubit.dart        # Weather fetch logic
│   │   └── weather_state.dart        # WeatherInitial | WeatherLoading | WeatherLoaded | WeatherError
│   └── item_cubit/
│       ├── item_cubit.dart           # Item list logic
│       └── item_state.dart           # ItemInitial | ItemLoading | ItemLoaded | ItemError
│
└── screens/
    ├── city_list/
    │   └── city_list_screen.dart     # Home — persistent city list with action mode
    ├── add_city/
    │   └── add_city_screen.dart      # Add a new city
    ├── weather_info/
    │   └── wether_info_screen.dart   # Weather detail for a city
    ├── list_search_city/
    │   └── search_city_screen.dart   # Standalone city search (basic flow)
    ├── home/
    │   └── home_screen.dart          # Generic item list screen
    └── detail/
        └── detail_screen.dart        # Generic item detail screen
```

### State Management

[flutter_bloc](https://pub.dev/packages/flutter_bloc) Cubit is used throughout.

| Cubit | States | Responsibility |
|---|---|---|
| `CityCubit` | `CityInitial`, `CityLoaded` | Saved city list, multi-select, persistence |
| `WeatherCubit` | `WeatherInitial`, `WeatherLoading`, `WeatherLoaded`, `WeatherError` | Per-screen weather fetch |
| `ItemCubit` | `ItemInitial`, `ItemLoading`, `ItemLoaded`, `ItemError` | Generic item list |

`WeatherCubit` is scoped to each `WeatherInfoScreen` instance (created via `BlocProvider` inside the screen), so multiple city screens can coexist independently. `CityCubit` is provided at the app root so the city list persists across navigation.

### Dependency Injection

Repositories are provided at the app root via `MultiRepositoryProvider` and consumed with `context.read<T>()`:

```dart
MultiRepositoryProvider(
  providers: [
    RepositoryProvider.value(value: cityRepository),
    RepositoryProvider.value(value: weatherRepository),
  ],
  ...
)
```

---

## API

Weather data is fetched from the [OpenWeatherMap Current Weather API](https://openweathermap.org/current).

```
GET https://api.openweathermap.org/data/2.5/weather?q={city}&appid={apiKey}
```

- Temperatures are returned in **Kelvin** and converted to **Celsius** in the UI (`K − 273.15`).
- The API key is stored in `WeatherRepository`. Replace it with your own key for production use.

---

## Getting Started

### Prerequisites

- Flutter SDK >= 3.5.4
- Android Studio with Android SDK 34+
- A valid [OpenWeatherMap API key](https://openweathermap.org/api)

### Run the app

```bash
flutter pub get
flutter run
```

### Run tests

```bash
flutter test
```

### Regenerate mocks (after changing repository interfaces)

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_bloc` | ^8.1.3 | Cubit state management |
| `http` | ^1.1.0 | HTTP client for API calls |
| `shared_preferences` | ^2.2.3 | Persistent city list storage |
| `bloc_test` | ^9.1.5 | Cubit unit testing helpers |
| `mockito` | ^5.4.4 | Mock generation for tests |
| `build_runner` | ^2.4.8 | Code generation for mocks |

---

## Tests

Unit tests are located in `test/cubits/` and cover all three cubits.

```
test/
├── cubits/
│   ├── city_cubit_test.dart      # 8 tests: load, add, duplicate, blank, action mode, toggle, exit, delete
│   ├── weather_cubit_test.dart   # 5 tests: success, failure, correct data, blank city, error message
│   └── item_cubit_test.dart      # 4 tests: initial state, success, failure, correct data
└── widget_test.dart              # Smoke test: CityListScreen renders correctly
```

Run a specific test file:

```bash
flutter test test/cubits/city_cubit_test.dart
```

---

## Android Build Notes

If you encounter a `JdkImageTransform` or `shared_preferences_android` build error, the following settings in `android/` resolve the known Java/AGP compatibility issues:

**`android/app/build.gradle`**
```groovy
compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}
kotlinOptions {
    jvmTarget = "17"
}
```

**`android/gradle.properties`**
```properties
org.gradle.java.home=/Applications/Android Studio.app/Contents/jbr/Contents/Home
android.aapt2FromMavenOverride=/Users/<you>/Library/Android/sdk/build-tools/33.0.1/aapt2
```

**`android/settings.gradle`**
```groovy
id "com.android.application" version "8.3.2" apply false
id "org.jetbrains.kotlin.android" version "1.9.25" apply false
```

**`android/gradle/wrapper/gradle-wrapper.properties`**
```properties
distributionUrl=https\://services.gradle.org/distributions/gradle-8.6-all.zip
```
