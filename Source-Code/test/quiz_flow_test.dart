import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app/hobby_hunt_app.dart';
import 'package:hobby_hunt/data/local_storage.dart';
import 'package:hobby_hunt/data/quiz_questions.dart';
import 'package:hobby_hunt/services/recommendation_service.dart';
import 'package:hobby_hunt/widgets/hobby_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('quiz completes and shows hobby matches', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Take the interest quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);

    for (var i = 0; i < quizQuestions.length; i++) {
      expect(find.text('Question ${i + 1} of ${quizQuestions.length}'), findsOneWidget);
      final option = quizQuestions[i].options.first;
      await tester.tap(find.text(option.label).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == quizQuestions.length - 1 ? 'See my matches' : 'Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Your hobby matches'), findsOneWidget);
    expect(find.text('Best fits for you'), findsOneWidget);
    expect(find.byType(HobbyCard), findsWidgets);
    final profile = storage.loadProfile();
    expect(profile, isNotNull);
    expect(recommend(profile!).take(3).length, 3);
  });

  testWidgets('optional dislikes question can be skipped', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());

    await tester.pumpWidget(HobbyHuntApp(storage: storage));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take the interest quiz'));
    await tester.pumpAndSettle();

    for (var i = 0; i < quizQuestions.length; i++) {
      if (quizQuestions[i].id != 'dislikes') {
        await tester.tap(find.text(quizQuestions[i].options.first.label).first);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(i == quizQuestions.length - 1 ? 'See my matches' : 'Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Your hobby matches'), findsOneWidget);
    expect(storage.loadProfile()!.dislikes, isEmpty);
  });
}
