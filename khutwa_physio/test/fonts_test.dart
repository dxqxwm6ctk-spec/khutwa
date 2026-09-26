import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app turns runtime font fetching off (see main.dart), so every weight
/// it uses must be bundled in assets/google_fonts/ under the file name
/// google_fonts looks for.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every font weight used by the app is bundled', () async {
    for (final family in ['Inter', 'IBMPlexSansArabic']) {
      for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
        final data = await rootBundle.load('assets/google_fonts/$family-$weight.ttf');
        expect(data.lengthInBytes, greaterThan(10000), reason: '$family-$weight');
      }
    }
  });
}
