import 'package:flutter_test/flutter_test.dart';
import 'package:my_weather/main.dart';

void main() {
  testWidgets('WeatherApp renders app bar and search field', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeatherApp());

    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('Islamabad'), findsOneWidget);
  });
}
