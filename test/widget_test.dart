import 'package:flutter_test/flutter_test.dart';
import 'package:ui_challenge/main.dart';
import 'package:ui_challenge/splash_screen.dart';

void main() {
  testWidgets('App launches with SplashScreen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the SplashScreen is rendered.
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
