import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_list_rl_example/posts/posts.dart';

void main() {
  group('Post', () {
    const post = Post(id: 1, userId: 1, title: 'title', body: 'body');

    group('fromJson', () {
      test('deserializes correctly from JSON map', () {
        expect(
          Post.fromJson(const {
            'id': 1,
            'userId': 1,
            'title': 'title',
            'body': 'body',
          }),
          equals(post),
        );
      });
    });

    group('props', () {
      test('includes id, userId, title, and body', () {
        expect(post.props, equals([1, 1, 'title', 'body']));
      });
    });

    group('equality', () {
      test('two posts with identical fields are equal', () {
        const other = Post(id: 1, userId: 1, title: 'title', body: 'body');
        expect(post, equals(other));
      });

      test('two posts with different ids are not equal', () {
        const other = Post(id: 2, userId: 1, title: 'title', body: 'body');
        expect(post, isNot(equals(other)));
      });
    });
  });
}
