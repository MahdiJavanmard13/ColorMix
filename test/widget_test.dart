import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:colormix/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('ColorMix opens the color studio', (tester) async {
    await tester.pumpWidget(const ColorMixApp());
    await tester.pumpAndSettle();

    expect(find.text('ColorMix'), findsOneWidget);
    expect(find.text('Your color studio'), findsOneWidget);
    expect(find.text('Your colors'), findsOneWidget);
    expect(find.text('#6750A4'), findsOneWidget);
    expect(find.text('#03A9F4'), findsOneWidget);
  });

  testWidgets('invalid HEX input displays a helpful validation message',
      (tester) async {
    await tester.pumpWidget(const ColorMixApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'not-a-color');
    tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      find.text('Enter a valid HEX value, such as #6750A4.'),
      findsOneWidget,
    );
  });

  testWidgets('a valid HEX color can be added to the mix', (tester) async {
    await tester.pumpWidget(const ColorMixApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '#FF0000');
    tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('#FF0000'), findsOneWidget);
    expect(find.text('The result'), findsOneWidget);
  });

  testWidgets('saving a mix persists it locally without duplicates',
      (tester) async {
    await tester.pumpWidget(const ColorMixApp());
    await tester.pumpAndSettle();

    final saveButton = find.text('Save color');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList('saved_mixes');

    expect(saved, isNotNull);
    expect(saved, hasLength(1));
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('the mix accepts no more than five colors', (tester) async {
    await tester.pumpWidget(const ColorMixApp());
    await tester.pumpAndSettle();

    final input = find.byType(TextField).first;
    for (final hex in <String>['#FF0000', '#00FF00', '#0000FF']) {
      await tester.enterText(input, hex);
      tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await tester.enterText(input, '#FFFFFF');
    tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('5/5'), findsOneWidget);
    expect(find.text('You can mix up to 5 colors.'), findsOneWidget);
  });
}
