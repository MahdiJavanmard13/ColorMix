import 'package:flutter_test/flutter_test.dart';
import 'package:colormix/main.dart';

void main() {
  testWidgets('ColorMix opens the color studio', (tester) async {
    await tester.pumpWidget(const ColorMixApp());
    expect(find.text('ColorMix'), findsOneWidget);
    expect(find.text('Your color studio'), findsOneWidget);
    expect(find.text('Your colors'), findsOneWidget);
  });
}
