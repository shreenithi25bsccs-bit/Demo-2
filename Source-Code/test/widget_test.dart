import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app/hobby_hunt_app.dart';

void main() {
  testWidgets('HobbyHunt app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const HobbyHuntApp());
    expect(find.text('HobbyHunt'), findsWidgets);
  });
}
