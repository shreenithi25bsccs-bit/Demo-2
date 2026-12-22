import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app/hobby_hunt_app.dart';
import 'package:hobby_hunt/data/hobby_catalog.dart';
import 'package:hobby_hunt/data/local_storage.dart';
import 'package:hobby_hunt/widgets/dashboard_hobby_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('starting a challenge reveals starter list and lets you tick days', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());
    final hobby = hobbyCatalog.first;

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    final cardTitle = find.descendant(
      of: find.byType(DashboardHobbyCard),
      matching: find.text(hobby.name),
    );
    await tester.ensureVisible(cardTitle.first);
    await tester.pumpAndSettle();
    await tester.tap(cardTitle.first);
    await tester.pumpAndSettle();

    expect(find.text('Cheap starter list'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('7-day beginner challenge'), 400);
    expect(find.text('7-day beginner challenge'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Start 7-day challenge'), -400);
    expect(find.text('Start 7-day challenge'), findsOneWidget);

    await tester.tap(find.text('Start 7-day challenge'));
    await tester.pumpAndSettle();

    expect(storage.loadChallenges(), hasLength(1));
    expect(find.text('Continue 7-day challenge'), findsOneWidget);

    await tester.ensureVisible(find.text(hobby.challengeDays.first));
    await tester.pumpAndSettle();
    await tester.tap(find.text(hobby.challengeDays.first));
    await tester.pumpAndSettle();
    expect(storage.loadChallenges().first.completedDays, contains(1));
    expect(find.text('14%'), findsOneWidget);
  });

  testWidgets('challenges tab shows active progress and suggested starts', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Challenges'));
    await tester.pumpAndSettle();
    expect(find.text('No challenge started yet'), findsOneWidget);
    expect(find.text('Start').first, findsOneWidget);

    await tester.tap(find.text('Start').first);
    await tester.pumpAndSettle();
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('0 OF 7 DAYS DONE'), findsOneWidget);
    expect(find.text('Open plan'), findsOneWidget);
  });
}
