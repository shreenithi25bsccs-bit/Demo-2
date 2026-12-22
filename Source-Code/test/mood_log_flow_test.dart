import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app/hobby_hunt_app.dart';
import 'package:hobby_hunt/data/local_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mood check-in saves scores, tags and note to local storage', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();
    expect(find.text('Mood Check-In'), findsOneWidget);

    await _scrollAndTap(tester, find.byKey(const Key('scale-Mood before-2')));
    await _scrollAndTap(tester, find.byKey(const Key('scale-Mood after-5')));
    await _scrollAndTap(tester, find.byKey(const Key('scale-Energy afterwards-4')));
    await _scrollAndTap(tester, find.byKey(const Key('scale-Enjoyment-5')));
    await _scrollAndTap(tester, find.text('CALM'));
    await tester.scrollUntilVisible(
      find.byType(TextField),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'Felt lighter afterwards');
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, find.text('Save check-in'));

    final logs = storage.loadLogs();
    expect(logs, hasLength(1));
    expect(logs.first.moodBefore, 2);
    expect(logs.first.moodAfter, 5);
    expect(logs.first.moodLift, 3);
    expect(logs.first.energy, 4);
    expect(logs.first.enjoyment, 5);
    expect(logs.first.tags, contains('calm'));
    expect(logs.first.note, 'Felt lighter afterwards');

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Check-in history'), findsOneWidget);
    expect(find.text('+3.0'), findsOneWidget);
  });
}
