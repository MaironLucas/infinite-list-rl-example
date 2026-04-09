// Ignore for testing purposes
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_list_rl_example/app/app.dart';
import 'package:infinite_list_rl_example/posts/posts.dart';

void main() {
  group('App', () {
    testWidgets('renders PostsPage', (tester) async {
      await tester.pumpWidget(App());
      expect(find.byType(PostsPage), findsOneWidget);
    });
  });
}
