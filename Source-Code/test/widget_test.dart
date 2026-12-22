import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app/hobby_hunt_app.dart';
import 'package:hobby_hunt/data/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HobbyHunt renders home and quiz invitation', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('HobbyHunt'), findsOneWidget);
    expect(find.text('Feeling stuck or bored?'), findsOneWidget);
    expect(find.text('Take the interest quiz'), findsOneWidget);
    expect(find.text('Browse hobbies'), findsOneWidget);
  });
}
