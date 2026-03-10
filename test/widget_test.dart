import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:practical_test/main.dart';
import 'package:practical_test/repositories/city_repository.dart';
import 'package:practical_test/repositories/weather_repository.dart';

import 'widget_test.mocks.dart';

@GenerateMocks([CityRepository, WeatherRepository])
void main() {
  testWidgets('CityListScreen renders with empty state', (tester) async {
    final mockCityRepo = MockCityRepository();
    final mockWeatherRepo = MockWeatherRepository();

    when(mockCityRepo.getCities()).thenReturn([]);

    await tester.pumpWidget(MyApp(
      cityRepository: mockCityRepo,
      weatherRepository: mockWeatherRepo,
    ));
    await tester.pump();

    expect(find.text('My Cities'), findsOneWidget);
    expect(find.text('No cities yet'), findsOneWidget);
  });
}
