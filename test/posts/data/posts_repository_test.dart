import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_list_rl_example/posts/posts.dart';
import 'package:mocktail/mocktail.dart';

class MockPostsApiClient extends Mock implements PostsApiClient {}

void main() {
  late MockPostsApiClient apiClient;
  late HttpPostsRepository repository;

  const mockPosts = [
    Post(id: 1, userId: 1, title: 'title 1', body: 'body 1'),
    Post(id: 2, userId: 1, title: 'title 2', body: 'body 2'),
  ];

  setUp(() {
    apiClient = MockPostsApiClient();
    repository = HttpPostsRepository(apiClient: apiClient);
  });

  group('HttpPostsRepository', () {
    group('getPosts', () {
      test('calls apiClient.getPosts with the correct page', () async {
        when(() => apiClient.getPosts(page: any(named: 'page')))
            .thenAnswer((_) async => mockPosts);

        await repository.getPosts(page: 3);

        verify(() => apiClient.getPosts(page: 3)).called(1);
      });

      test('returns posts returned by apiClient', () async {
        when(() => apiClient.getPosts(page: any(named: 'page')))
            .thenAnswer((_) async => mockPosts);

        final posts = await repository.getPosts(page: 1);

        expect(posts, equals(mockPosts));
      });

      test('rethrows exception from apiClient', () async {
        when(() => apiClient.getPosts(page: any(named: 'page')))
            .thenThrow(const PostsApiClientException());

        expect(
          () => repository.getPosts(page: 1),
          throwsA(isA<PostsApiClientException>()),
        );
      });
    });
  });
}
