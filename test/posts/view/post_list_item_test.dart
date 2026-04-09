import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_list_rl_example/posts/posts.dart';

import '../../helpers/helpers.dart';

void main() {
  const post = Post(
    id: 42,
    userId: 1,
    title: 'Test Title',
    body: 'Test body text that should appear in the widget.',
  );

  group('PostListItem', () {
    testWidgets('renders post title with id prefix', (tester) async {
      await tester.pumpApp(const PostListItem(post: post));
      expect(find.text('#42 · Test Title'), findsOneWidget);
    });

    testWidgets('renders post body', (tester) async {
      await tester.pumpApp(const PostListItem(post: post));
      expect(
        find.text('Test body text that should appear in the widget.'),
        findsOneWidget,
      );
    });
  });
}
