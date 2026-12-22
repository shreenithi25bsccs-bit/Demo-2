import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app/hobby_hunt_app.dart';
import 'package:hobby_hunt/data/local_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HobbyHunt renders dashboard welcome, today pick and hobby cards', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('HobbyHunt'), findsOneWidget);
    expect(find.textContaining('Good '), findsOneWidget);
    expect(find.text('Take the interest quiz'), findsOneWidget);
    expect(find.text('Browse hobbies'), findsOneWidget);
    expect(find.text('HOBBIES'), findsOneWidget);
    expect(find.text("Today's pick"), findsOneWidget);
    expect(find.text('Explore the field guide'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('dashboard search filters hobby cards', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'gardening');
    await tester.pumpAndSettle();

    expect(find.text('Container Gardening'), findsOneWidget);
    expect(find.text('Simple Home Baking'), findsNothing);
  });
}
