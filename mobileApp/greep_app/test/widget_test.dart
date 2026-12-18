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

  testWidgets('feed warns and forces the hand open every $forceOpenAfterScrolls swipes', (tester) async {
    var opens = 0;
    var connected = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedPage(onForceOpen: () {
            opens++;
            return connected;
          }),
        ),
      ),
    );

    Future<void> swipe(int times) async {
      for (var i = 0; i < times; i++) {
        await tester.drag(find.byType(PageView), const Offset(0, -400));
        await tester.pump(); // starts the snap to the next page
        await tester.pump(const Duration(seconds: 1));
      }
    }

    await swipe(forceOpenAfterScrolls - 1);
    expect(opens, 0);
    expect(find.text('Genoeg gescrold'), findsNothing);
    await swipe(1);
    expect(opens, 1);
    expect(find.text('Greep opent nu je hand.'), findsOneWidget);

    await swipe(forceOpenAfterScrolls - 1);
    expect(find.text('Genoeg gescrold'), findsNothing); // gone again by itself
    connected = false;
    await swipe(1);
    expect(opens, 2);
    expect(find.textContaining('niet verbonden'), findsOneWidget);
  });
}
