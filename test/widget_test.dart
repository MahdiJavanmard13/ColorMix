import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:colormix/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ColorMix opens the color studio', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const ColorMixApp());
    await tester.pumpAndSettle();
    expect(find.text('ColorMix'), findsOneWidget);
    expect(find.text('Your color studio'), findsOneWidget);
    expect(find.text('Your colors'), findsOneWidget);
  });
}
