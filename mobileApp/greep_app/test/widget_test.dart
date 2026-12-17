import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:greep_app/feed_page.dart';
import 'package:greep_app/main.dart';

void main() {
  testWidgets('main page shows the controls and a feed tab', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Bedien je hand.'), findsOneWidget);
    expect(find.text('Trek alle vingers'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
  });

  testWidgets('feed warns and opens the hand every $forceGripAfterScrolls swipes', (tester) async {
    var grips = 0;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: FeedPage(onForceGrip: () => grips++))),
    );

    Future<void> swipe(int times) async {
      for (var i = 0; i < times; i++) {
        await tester.drag(find.byType(PageView), const Offset(0, -400));
        await tester.pump(); // starts the snap to the next page
        await tester.pump(const Duration(seconds: 1));
      }
    }

    await swipe(forceGripAfterScrolls - 1);
    expect(grips, 0);
    expect(find.text(tooMuchSocialMedia), findsNothing);
    await swipe(1);
    expect(grips, 1);
    expect(find.text(tooMuchSocialMedia), findsOneWidget);
    await tester.pump(warningDuration);
    expect(find.text(tooMuchSocialMedia), findsNothing);
    await swipe(forceGripAfterScrolls);
    expect(grips, 2);
  });
}
